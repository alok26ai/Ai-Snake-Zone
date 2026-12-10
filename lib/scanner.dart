// lib/scanner.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'snake_classifier.dart';

class SnakeScannerScreen extends StatefulWidget {
  const SnakeScannerScreen({super.key});

  @override
  State<SnakeScannerScreen> createState() => _SnakeScannerScreenState();
}

class _SnakeScannerScreenState extends State<SnakeScannerScreen> {
  final ImagePicker picker = ImagePicker();

  // ক্লাসিফায়ার: তোমারটা যেমন ছিল, তেমনই
  final SnakeClassifier clf = SnakeClassifier(
    modelAsset: 'assets/ml/snakes_model.tflite',
    labelsAsset: 'assets/ml/labels.txt',
    inputSize: 256,
    topK: 5,
    numThreads: 2,
  );

  bool busy = false;
  String imagePath = ''; // খালি মানে ছবি নেই
  List<Map<String, dynamic>> results = <Map<String, dynamic>>[];

  @override
  void initState() {
    super.initState();
    loadModel();
  }

  Future<void> loadModel() async {
    setState(() { busy = true; });
    try {
      await clf.load();
    } catch (e) {
      showMsg('Model load hoy nai: ' + e.toString());
    }
    setState(() { busy = false; });
  }

  void showMsg(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> pickFromCamera() async {
    await pick(ImageSource.camera);
  }

  Future<void> pickFromGallery() async {
    await pick(ImageSource.gallery);
  }

  Future<void> pick(ImageSource src) async {
    try {
      final XFile? x = await picker.pickImage(source: src, maxWidth: 2000, imageQuality: 90);
      if (x == null) {
        return; // ইউজার ক্যান্সেল করেছে
      }
      if (x.path.isEmpty) {
        return;
      }
      setState(() {
        imagePath = x.path;
        results = <Map<String, dynamic>>[];
      });
      await runOn(File(imagePath));
    } catch (e) {
      showMsg('Chobi nite parlam na: ' + e.toString());
    }
  }

  Future<void> runOn(File f) async {
    if (clf.isLoaded == false) {
      await loadModel();
    }
    setState(() { busy = true; });
    try {
      final List<Map<String, dynamic>> out = await clf.classifyFile(f);
      setState(() {
        results = out;
      });
    } catch (e) {
      showMsg('Chinuk kaj korlo na: ' + e.toString());
    }
    setState(() { busy = false; });
  }

  @override
  void dispose() {
    clf.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Snake Scanner')),
      body: Column(
        children: <Widget>[
          const SizedBox(height: 10),

          // বোতাম দুইটা
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              ElevatedButton(
                onPressed: busy ? null : () { pickFromCamera(); },
                child: const Text('Camera'),
              ),
              const SizedBox(width: 10),
              OutlinedButton(
                onPressed: busy ? null : () { pickFromGallery(); },
                child: const Text('Gallery'),
              ),
            ],
          ),

          if (busy) const Padding(
            padding: EdgeInsets.all(8.0),
            child: LinearProgressIndicator(minHeight: 3),
          ),

          const SizedBox(height: 8),

          // ছবি
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(12),
              children: <Widget>[
                buildImage(),
                const SizedBox(height: 12),
                buildResults(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ====== UI helper ======

  Widget buildImage() {
    if (imagePath.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.only(top: 40),
          child: Text(
            'Camera ba Gallery theke ekta chobi nin.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16),
          ),
        ),
      );
    }
    final File f = File(imagePath);
    return Image.file(f, fit: BoxFit.cover);
  }

  Widget buildResults() {
    if (results.isEmpty) {
      if (imagePath.isEmpty) {
        return const SizedBox();
      }
      return const Text(
        'Result ashলে ekhanei dekhabe.',
        textAlign: TextAlign.center,
      );
    }

    // টপ ৩ টা দেখাই, খুব সোজা টেক্সটে
    final List<Widget> lines = <Widget>[];
    lines.add(const Text('Top result:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)));
    lines.add(const SizedBox(height: 6));

    int i = 0;
    while (i < results.length && i < 3) {
      final Map<String, dynamic> e = results[i];

      String label = '';
      if (e.containsKey('label') && e['label'] is String) {
        label = e['label'];
      }

      double p = 0.0;
      if (e.containsKey('score')) {
        final v = e['score'];
        if (v is double) p = v;
        if (v is int) p = v.toDouble();
      }
      if (p < 0.0) p = 0.0;
      if (p > 1.0) p = 1.0;

      final String line = (i + 1).toString() + '. ' + label + '  (' + (p * 100).toStringAsFixed(1) + '%)';

      lines.add(Text(line));
      i = i + 1;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: lines,
    );
  }
}
