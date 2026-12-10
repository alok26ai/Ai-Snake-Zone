// lib/myth_vs_fact.dart
//
// ULTRA BEGINNER + ACCORDION (only one open)
// - Copies assets/db/myth_vs_fact.db on first run
// - Reads table "myths" (id, myth, fact)
// - Simple search across myth/fact
// - ExpansionTile shows fact; opening one closes others

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:sqflite/sqflite.dart';

class MythVsFactPage extends StatefulWidget {
  const MythVsFactPage({super.key});
  @override
  State<MythVsFactPage> createState() => _MythVsFactPageState();
}

class _MythVsFactPageState extends State<MythVsFactPage> {
  bool loading = true;
  List<Map<String, String>> all = <Map<String, String>>[];
  List<Map<String, String>> shown = <Map<String, String>>[];
  int openIndex = -1; // -1 = none open

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<Database> _openDb() async {
    final dir = await getDatabasesPath();
    final path = dir + '/myth_vs_fact.db';

    final file = File(path);
    final exists = await file.exists();
    if (!exists) {
      final data = await rootBundle.load('assets/db/myth_vs_fact.db');
      final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
      await file.writeAsBytes(bytes, flush: true);
    }

    return openDatabase(path, readOnly: true);
  }

  Future<void> _load() async {
    final db = await _openDb();
    final rows = await db.query('myths', orderBy: 'id ASC');

    final list = <Map<String, String>>[];
    for (final r in rows) {
      String myth = '';
      String fact = '';

      final rawMyth = r['myth'];
      if (rawMyth != null) {
        myth = rawMyth.toString().trim();
      }

      final rawFact = r['fact'];
      if (rawFact != null) {
        fact = rawFact.toString().trim();
      }

      if (myth.isNotEmpty && fact.isNotEmpty) {
        list.add({'myth': myth, 'fact': fact});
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
        openIndex = -1; // close any open tile
      });
      return;
    }

    final res = <Map<String, String>>[];
    for (final m in all) {
      String myth = '';
      String fact = '';

      if (m.containsKey('myth')) {
        final v = m['myth'];
        if (v != null) myth = v;
      }
      if (m.containsKey('fact')) {
        final v = m['fact'];
        if (v != null) fact = v;
      }

      final mythL = myth.toLowerCase();
      final factL = fact.toLowerCase();

      if (mythL.contains(q) || factL.contains(q)) {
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
      return const Scaffold(
        body: Center(child: Text('Loading...')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Snake Myths vs Facts'), centerTitle: true),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              onChanged: _search,
              decoration: const InputDecoration(
                hintText: 'Search myth or fact...',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          Expanded(
            child: shown.isEmpty
                ? const Center(child: Text('No myths found.'))
                : ListView.builder(
              itemCount: shown.length,
              itemBuilder: (context, i) {
                final item = shown[i];

                String myth = '';
                String fact = '';
                if (item.containsKey('myth')) {
                  final v = item['myth'];
                  if (v != null) myth = v;
                }
                if (item.containsKey('fact')) {
                  final v = item['fact'];
                  if (v != null) fact = v;
                }

                final isOpen = openIndex == i;

                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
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
                    title: Text(
                      myth,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    children: <Widget>[
                      const SizedBox(height: 8),
                      const Text(
                        'Fact',
                        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
                      ),
                      const SizedBox(height: 6),
                      Text(fact),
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
