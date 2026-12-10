// lib/awareness.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:sqflite/sqflite.dart';

class AwarenessPage extends StatefulWidget {
  const AwarenessPage({super.key});
  @override
  State<AwarenessPage> createState() => _AwarenessPageState();
}

class _AwarenessPageState extends State<AwarenessPage> {
  bool loading = true;
  List<Map<String, String>> all = <Map<String, String>>[];
  List<Map<String, String>> shown = <Map<String, String>>[];
  int openIndex = -1; // -1 means none is open

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<Database> _openDb() async {
    final dir = await getDatabasesPath();
    final path = dir + '/awareness.db';

    final file = File(path);
    final exists = await file.exists();
    if (!exists) {
      final data = await rootBundle.load('assets/db/awareness.db');
      final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
      await file.writeAsBytes(bytes, flush: true);
    }

    return openDatabase(path, readOnly: true);
  }

  Future<void> _load() async {
    final db = await _openDb();
    final rows = await db.query('items', orderBy: 'id ASC');

    final list = <Map<String, String>>[];
    for (final r in rows) {
      String id = '';
      String title = '';
      String body = '';

      final rawId = r['id'];
      if (rawId != null) {
        id = rawId.toString().trim();
      }

      final rawTitle = r['title'];
      if (rawTitle != null) {
        title = rawTitle.toString().trim();
      }

      final rawBody = r['body'];
      if (rawBody != null) {
        body = rawBody.toString().trim();
      }

      if (title.isNotEmpty && body.isNotEmpty) {
        list.add({'id': id, 'title': title, 'body': body});
      }
    }

    if (!mounted) {
      return;
    }

    setState(() {
      all = list;
      shown = list;
      loading = false;
      openIndex = -1;
    });
  }

  void _search(String text) {
    final q = text.trim().toLowerCase();

    if (q.isEmpty) {
      setState(() {
        shown = all;
        openIndex = -1;
      });
      return;
    }

    final res = <Map<String, String>>[];
    for (final m in all) {
      final id = m['id']!.toLowerCase();
      final title = m['title']!.toLowerCase();
      final body = m['body']!.toLowerCase();

      if (id.contains(q) || title.contains(q) || body.contains(q)) {
        res.add(m);
      }
    }

    setState(() {
      shown = res;
      openIndex = -1; // close anything open after filtering
    });
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(child: Text('Loading...')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Awareness'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              onChanged: _search,
              decoration: const InputDecoration(
                hintText: 'Search by id, title or text',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          Expanded(
            child: shown.isEmpty
                ? const Center(child: Text('No awareness items found'))
                : ListView.builder(
              itemCount: shown.length,
              itemBuilder: (context, i) {
                final item = shown[i];
                final id = item['id']!;
                final title = item['title']!;
                final body = item['body']!;
                final isOpen = openIndex == i;

                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: ExpansionTile(
                    initiallyExpanded: isOpen,
                    onExpansionChanged: (open) {
                      setState(() {
                        if (open) {
                          openIndex = i; // open this one
                        } else {
                          openIndex = -1; // close all
                        }
                      });
                    },
                    title: Text(
                      id + '. ' + title,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    children: [
                      const SizedBox(height: 8),
                      Text(body),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
