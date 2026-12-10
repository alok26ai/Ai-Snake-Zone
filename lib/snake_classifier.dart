// lib/snake_classifier.dart
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/services.dart' show rootBundle;
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

class SnakeClassifier {
  SnakeClassifier({
    this.modelAsset = 'assets/ml/snakes_model.tflite',
    this.labelsAsset = 'assets/ml/labels.txt',
    this.inputSize = 256,
    this.topK = 1,
    this.numThreads = 2,
  });

  final String modelAsset;
  final String labelsAsset;
  final int inputSize;
  final int topK;
  final int numThreads;

  late Interpreter _interpreter;
  List<String> _labels = <String>[];
  bool _loaded = false;

  bool get isLoaded {
    return _loaded;
  }

  List<String> get labels {
    return _labels;
  }

  Future<void> load() async {
    // Interpreter
    final InterpreterOptions opts = InterpreterOptions();
    opts.threads = numThreads;
    _interpreter = await Interpreter.fromAsset(modelAsset, options: opts);

    // Labels
    final String txt = await rootBundle.loadString(labelsAsset);
    final List<String> lines = txt.split('\n');

    final List<String> clean = <String>[];
    int i = 0;
    while (i < lines.length) {
      String s = lines[i].trim();
      if (s.isNotEmpty) {
        clean.add(s);
      }
      i = i + 1;
    }
    _labels = clean;

    _loaded = true;
  }

  // Read file -> decode -> resize -> RGB bytes as Uint8List
  Uint8List _preprocessToRgbBytes(File file) {
    // file bytes -> Uint8List
    final List<int> raw = file.readAsBytesSync();
    final Uint8List rawU8 = Uint8List.fromList(raw);

    // decode
    final img.Image? decoded = img.decodeImage(rawU8);
    if (decoded == null) {
      throw Exception('Cannot decode image');
    }

    // resize
    final img.Image resized = img.copyResize(decoded, width: inputSize, height: inputSize);

    // RGB bytes (image package returns List<int>) -> convert to Uint8List
    final List<int> rgbList = resized.getBytes(order: img.ChannelOrder.rgb);
    final Uint8List rgb = Uint8List.fromList(rgbList);
    return rgb;
  }

  // Build NHWC uint8 tensor: [1, H, W, 3]
  List _toNHWC(Uint8List rgb, int h, int w) {
    final List out = List.generate(
      1,
          (_) => List.generate(h, (_) => List.generate(w, (_) => List<int>.filled(3, 0))),
    );

    int i = 0;
    int y = 0;
    while (y < h) {
      int x = 0;
      while (x < w) {
        final int r = rgb[i];
        final int g = rgb[i + 1];
        final int b = rgb[i + 2];
        i = i + 3;

        out[0][y][x] = <int>[r, g, b];
        x = x + 1;
      }
      y = y + 1;
    }
    return out;
  }

  Future<List<Map<String, dynamic>>> classifyFile(File file) async {
    if (_loaded == false) {
      throw StateError('Call load() first.');
    }

    // Preprocess
    final Uint8List rgb = _preprocessToRgbBytes(file);
    final List nhwc = _toNHWC(rgb, inputSize, inputSize);

    // Output buffer: [1, numClasses]
    final int numClasses = _labels.length;
    final List<List<double>> output = <List<double>>[
      List<double>.filled(numClasses, 0.0)
    ];

    // Inference
    _interpreter.run(nhwc, output);

    // Rank scores
    final List<double> scores = output[0];
    final List<Map<String, dynamic>> ranked = <Map<String, dynamic>>[];

    int i = 0;
    while (i < scores.length) {
      ranked.add(<String, dynamic>{
        'index': i,
        'score': scores[i],
      });
      i = i + 1;
    }

    ranked.sort((a, b) {
      final double bs = b['score'] as double;
      final double as_ = a['score'] as double;
      if (bs > as_) return 1;
      if (bs < as_) return -1;
      return 0;
    });

    // Top-K
    final List<Map<String, dynamic>> top = <Map<String, dynamic>>[];
    int k = 0;
    while (k < ranked.length && k < topK) {
      final Map<String, dynamic> e = ranked[k];
      final int idx = e['index'] as int;
      final double p = e['score'] as double;

      String label = 'unknown_' + idx.toString();
      if (idx >= 0) {
        if (idx < _labels.length) {
          label = _labels[idx];
        }
      }

      top.add(<String, dynamic>{'label': label, 'score': p});
      k = k + 1;
    }

    return top;
  }

  void close() {
    if (_loaded) {
      _interpreter.close();
      _loaded = false;
    }
  }
}
