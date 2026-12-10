// lib/first_aid.dart
//
// ULTRA BEGINNER + ACCORDION (only one open)
// - Copies assets/db/first_aid.db on first run
// - Reads table "items" (id, title, body)
// - Simple search across id/title/body
// - Opening one ExpansionTile closes others

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:sqflite/sqflite.dart';

class FirstAidPage extends StatefulWidget {
  const FirstAidPage({super.key});
  @override
  State<FirstAidPage> createState() => _FirstAidPageState();
}

class _FirstAidPageState extends State<FirstAidPage> {
  bool loading = true;
  List<Map<String, String>> all = <Map<String, String>>[];
  List<Map<String, String>> shown = <Map<String, String>>[];
  int openIndex = -1; // -1 = none open

  @override
  void initState() {
    super.initState();
    _load();
  }

  // Copy DB from assets on first run, then open read-only
  Future<Database> _openDb() async {
    final dir = await getDatabasesPath();
    final path = dir + '/first_aid.db';

    final file = File(path);
    final exists = await file.exists();
    if (!exists) {
      final data = await rootBundle.load('assets/db/first_aid.db');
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
      if (rawId != null) id = rawId.toString().trim();

      final rawTitle = r['title'];
      if (rawTitle != null) title = rawTitle.toString().trim();

      final rawBody = r['body'];
      if (rawBody != null) body = rawBody.toString().trim();

      if (title.isNotEmpty && body.isNotEmpty) {
        list.add({'id': id, 'title': title, 'body': body});
      }
    }

    if (!mounted) return;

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
        openIndex = -1; // close any open card
      });
      return;
    }

    final res = <Map<String, String>>[];
    for (final m in all) {
      String id = '';
      String title = '';
      String body = '';

      if (m.containsKey('id') && m['id'] != null) id = m['id']!.toLowerCase();
      if (m.containsKey('title') && m['title'] != null) title = m['title']!.toLowerCase();
      if (m.containsKey('body') && m['body'] != null) body = m['body']!.toLowerCase();

      if (id.contains(q) || title.contains(q) || body.contains(q)) {
        res.add(m);
      }
    }

    setState(() {
      shown = res;
      openIndex = -1; // close after filtering
    });
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return Scaffold(body: Center(child: Text('Loading...')));
    }

    return Scaffold(
      appBar: AppBar(title: Text('First Aid'), centerTitle: true),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(12),
            child: TextField(
              onChanged: _search,
              decoration: InputDecoration(
                hintText: 'Search by id, title or text...',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          Expanded(
            child: shown.isEmpty
                ? Center(child: Text('No first-aid tips found.'))
                : ListView.builder(
              itemCount: shown.length,
              itemBuilder: (context, i) {
                final item = shown[i];

                String id = '';
                String title = '';
                String body = '';
                if (item.containsKey('id') && item['id'] != null) id = item['id']!;
                if (item.containsKey('title') && item['title'] != null) title = item['title']!;
                if (item.containsKey('body') && item['body'] != null) body = item['body']!;

                final isOpen = openIndex == i;

                return Card(
                  margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: ExpansionTile(
                    initiallyExpanded: isOpen,
                    onExpansionChanged: (open) {
                      setState(() {
                        if (open) {
                          openIndex = i;   // open this
                        } else {
                          openIndex = -1;  // close all
                        }
                      });
                    },
                    title: Text(id + '. ' + title,
                        style: TextStyle(fontWeight: FontWeight.w700)),
                    childrenPadding: EdgeInsets.fromLTRB(16, 0, 16, 16),
                    children: [
                      SizedBox(height: 8),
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
