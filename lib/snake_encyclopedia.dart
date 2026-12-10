// lib/snake_encyclopedia.dart
//
// ULTRA BEGINNER VERSION (with accordion: only one open tile)
// What it does:
// 1) Copies assets/db/snakes.db to app DB folder on first run
// 2) Reads table "snakes", sorted by Name
// 3) Simple search across all fields
// 4) Each snake is an ExpansionTile; only one open at a time

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:sqflite/sqflite.dart';

class SnakeListPage extends StatefulWidget {
  const SnakeListPage({super.key});
  @override
  State<SnakeListPage> createState() => _SnakeListPageState();
}

class _SnakeListPageState extends State<SnakeListPage> {
  bool loading = true;
  List<Map<String, String>> all = <Map<String, String>>[];
  List<Map<String, String>> shown = <Map<String, String>>[];
  int openIndex = -1; // -1 means none is open

  @override
  void initState() {
    super.initState();
    _loadSnakes();
  }

  // Copy DB from assets on first run, then open read-only
  Future<Database> _openDb() async {
    final dir = await getDatabasesPath();
    final path = dir + '/snakes.db';

    final file = File(path);
    final exists = await file.exists();
    if (!exists) {
      final data = await rootBundle.load('assets/db/snakes.db');
      final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
      await file.writeAsBytes(bytes, flush: true);
    }

    return openDatabase(path, readOnly: true);
  }

  Future<void> _loadSnakes() async {
    final db = await _openDb();
    final rows = await db.query('snakes', orderBy: '"Name" COLLATE NOCASE ASC');

    final list = <Map<String, String>>[];

    for (final row in rows) {
      final m = <String, String>{};

      // copy all columns we get as strings (trim)
      row.forEach((k, v) {
        String s = '';
        if (v != null) {
          s = v.toString().trim();
        }
        m[k] = s;
      });

      // ensure all expected keys exist (no null reads later)
      List<String> expect = <String>[
        'Name','Local Name','Scientific Name','Length','Weight','Venom Type',
        'Breeding Season','Habitat','Region','Bangladesh Regions','Diet',
        'Life Span','Image1','Image2'
      ];
      for (int i = 0; i < expect.length; i++) {
        final key = expect[i];
        if (!m.containsKey(key)) {
          m[key] = '';
        }
      }

      // keep only rows with a non-empty Name
      String name = '';
      if (m.containsKey('Name')) {
        final v = m['Name'];
        if (v != null) name = v;
      }
      if (name.isNotEmpty) {
        list.add(m);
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
        openIndex = -1;
      });
      return;
    }

    final res = <Map<String, String>>[];
    for (final m in all) {
      bool hit = false;
      for (final entry in m.entries) {
        final val = entry.value.toLowerCase();
        if (val.contains(q)) {
          hit = true;
          break;
        }
      }
      if (hit) {
        res.add(m);
      }
    }

    setState(() {
      shown = res;
      openIndex = -1; // close anything open after filtering
    });
  }

  // Build one "Label: value" line; skip if value empty
  Widget _detailLine(String label, String value) {
    if (value.trim().isEmpty) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(label + ': ', style: const TextStyle(fontWeight: FontWeight.bold)),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  // Make one ExpansionTile for a snake
  Widget _snakeTile(Map<String, String> m, int index) {
    String name = '';
    String sci = '';
    String region = '';
    String img1 = '';
    String img2 = '';

    if (m.containsKey('Name') && m['Name'] != null) name = m['Name']!;
    if (m.containsKey('Scientific Name') && m['Scientific Name'] != null) sci = m['Scientific Name']!;
    if (m.containsKey('Region') && m['Region'] != null) region = m['Region']!;
    if (m.containsKey('Image1') && m['Image1'] != null) img1 = m['Image1']!;
    if (m.containsKey('Image2') && m['Image2'] != null) img2 = m['Image2']!;

    String subtitle = '';
    if (sci.isNotEmpty) {
      subtitle = sci;
    } else if (region.isNotEmpty) {
      subtitle = region;
    }

    final isOpen = openIndex == index;

    final images = <String>[];
    if (img1.isNotEmpty) images.add(img1);
    if (img2.isNotEmpty) images.add(img2);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ExpansionTile(
        key: ValueKey('snake_' + index.toString()),
        initiallyExpanded: isOpen,
        onExpansionChanged: (open) {
          setState(() {
            if (open) {
              openIndex = index;   // open this one
            } else {
              openIndex = -1;      // close all
            }
          });
        },
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: subtitle.isEmpty ? null : Text(subtitle),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: <Widget>[
          // images (optional)
          if (images.isNotEmpty) const SizedBox(height: 8),
          for (int i = 0; i < images.length; i++)
            Padding(
              padding: EdgeInsets.only(bottom: i == images.length - 1 ? 12 : 8),
              child: Image.asset(
                images[i],
                fit: BoxFit.cover,
                errorBuilder: (context, error, stack) {
                  return Container(
                    height: 160,
                    color: Colors.grey.shade200,
                    alignment: Alignment.center,
                    child: const Icon(Icons.broken_image),
                  );
                },
              ),
            ),

          // details (skip Name; show the rest in a friendly order)
          if (m.containsKey('Local Name'))
            _detailLine('Local Name', m['Local Name'] ?? ''),
          if (m.containsKey('Scientific Name'))
            _detailLine('Scientific Name', m['Scientific Name'] ?? ''),
          if (m.containsKey('Length'))
            _detailLine('Length', m['Length'] ?? ''),
          if (m.containsKey('Weight'))
            _detailLine('Weight', m['Weight'] ?? ''),
          if (m.containsKey('Venom Type'))
            _detailLine('Venom Type', m['Venom Type'] ?? ''),
          if (m.containsKey('Breeding Season'))
            _detailLine('Breeding Season', m['Breeding Season'] ?? ''),
          if (m.containsKey('Habitat'))
            _detailLine('Habitat', m['Habitat'] ?? ''),
          if (m.containsKey('Region'))
            _detailLine('Region', m['Region'] ?? ''),
          if (m.containsKey('Bangladesh Regions'))
            _detailLine('Bangladesh Regions', m['Bangladesh Regions'] ?? ''),
          if (m.containsKey('Diet'))
            _detailLine('Diet', m['Diet'] ?? ''),
          if (m.containsKey('Life Span'))
            _detailLine('Life Span', m['Life Span'] ?? ''),
        ],
      ),
    );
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
        title: const Text('Snake Encyclopedia'),
        centerTitle: true,
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              onChanged: _search,
              decoration: const InputDecoration(
                hintText: 'Search by name, region, habitat, venom, etc.',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          Expanded(
            child: shown.isEmpty
                ? const Center(child: Text('No snakes found'))
                : ListView.builder(
              itemCount: shown.length,
              itemBuilder: (context, i) {
                final snake = shown[i];
                return _snakeTile(snake, i);
              },
            ),
          ),
        ],
      ),
    );
  }
}
