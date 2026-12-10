// lib/hospital_info.dart
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:flutter/services.dart' show ByteData, rootBundle;
import 'package:url_launcher/url_launcher.dart';
import 'package:geolocator/geolocator.dart';

class HospitalInfoPage extends StatefulWidget {
  const HospitalInfoPage();
  @override
  State<HospitalInfoPage> createState() {
    return _HospitalInfoPageState();
  }
}

class _HospitalInfoPageState extends State<HospitalInfoPage> {
  // DB
  late Database db;
  List rows = [];
  bool loading = true;
  String errorText = '';

  // location
  bool locating = false;
  String locError = '';
  double myLat = 0.0;  // 0.0 মানে এখনো লোকেশন নেই
  double myLng = 0.0;
  bool haveLoc = false;

  @override
  void initState() {
    super.initState();
    boot();
  }

  Future<void> boot() async {
    await loadDb();
    await getLocation();
    setState(() {});
  }

  Future<void> loadDb() async {
    try {
      File file = await ensureDbCopied();
      db = await openDatabase(file.path);

      List data = await db.query(
        'hospitals',
        columns: ['id','name','lat','lng','city','has_antivenom','open_24_7','phone','maps_url'],
        orderBy: 'city, name',
      );

      List temp = [];
      int i = 0;
      while (i < data.length) {
        Map m = Map.from(data[i]);
        HospitalRow h = HospitalRow.fromMap(m);
        temp.add(h);
        i = i + 1;
      }

      rows = temp;
      loading = false;
      errorText = '';
    } catch (e) {
      loading = false;
      errorText = 'DB load failed: ' + e.toString();
    }
  }

  Future<File> ensureDbCopied() async {
    Directory docs = await getApplicationDocumentsDirectory();
    String dbPath = docs.path + '/hospitals.db';
    File f = File(dbPath);
    bool exists = await f.exists();
    if (!exists) {
      ByteData bytes = await rootBundle.load('assets/db/hospitals.db');
      List<int> list = bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes);
      await f.writeAsBytes(list);
    }
    return f;
  }

  Future<void> getLocation() async {
    locating = true;
    locError = '';
    setState(() {});

    try {
      bool enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        locError = 'Location off. Turn on GPS.';
      } else {
        LocationPermission p = await Geolocator.checkPermission();
        if (p == LocationPermission.denied) {
          p = await Geolocator.requestPermission();
        }
        if (p == LocationPermission.denied || p == LocationPermission.deniedForever) {
          locError = 'Location denied.';
        } else {
          // last known fail করলেও চলবে
          Position pos = await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.low, // কম একুরেসি = কম ক্র্যাশ
            timeLimit: const Duration(seconds: 10),
          );
          myLat = pos.latitude;
          myLng = pos.longitude;
          haveLoc = true;
        }
      }
    } catch (e) {
      if (locError.isEmpty) {
        locError = e.toString();
      }
    }

    locating = false;

    if (haveLoc) {
      int i = 0;
      while (i < rows.length) {
        HospitalRow h = rows[i];
        double km = distanceKm(myLat, myLng, h.lat, h.lng);
        h.distanceKmVal = km;
        h.etaTextVal = etaFromKm(km);
        rows[i] = h;
        i = i + 1;
      }

      rows.sort((a, b) {
        HospitalRow ha = a;
        HospitalRow hb = b;

        int pa = priority(ha.hasAntivenom);
        int pb = priority(hb.hasAntivenom);
        if (pa != pb) {
          return pa.compareTo(pb);
        }

        double da = ha.distanceKmVal;
        double db = hb.distanceKmVal;
        return da.compareTo(db);
      });
    }

    setState(() {});
  }

  int priority(int v) {
    if (v == 1) return 0;   // yes
    if (v == -1) return 1;  // unknown
    return 2;               // no
  }

  double distanceKm(double lat1, double lng1, double lat2, double lng2) {
    // Haversine
    double p = 3.141592653589793 / 180.0;
    double a1 = lat1 * p;
    double a2 = lat2 * p;
    double dlat = (lat2 - lat1) * p;
    double dlng = (lng2 - lng1) * p;

    double s1 = sin(dlat / 2.0);
    double s2 = sin(dlng / 2.0);
    double h = s1 * s1 + cos(a1) * cos(a2) * s2 * s2;

    double r = 6371.0;
    double c = 2.0 * asin(min(1.0, sqrt(h)));
    return r * c;
  }

  String etaFromKm(double km) {
    // সহজ ধরা: 30 km/h
    double mins = (km / 30.0) * 60.0;
    if (mins < 1.0) return '1 min';
    return mins.round().toString() + ' min';
  }

  Future<void> openMaps(HospitalRow h) async {
    String url = h.mapsUrl;
    if (url.isEmpty) {
      url = 'https://www.google.com/maps/search/?api=1&query='
          + h.lat.toString() + ',' + h.lng.toString();
    }
    Uri u = Uri.parse(url);
    bool ok = await canLaunchUrl(u);
    if (ok) {
      await launchUrl(u, mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open Maps')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Hospitals')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (errorText.isNotEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Hospitals')),
        body: Center(child: Text(errorText)),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hospitals'),
        actions: [
          IconButton(
            onPressed: locating ? null : () { getLocation(); },
            icon: const Icon(Icons.my_location),
            tooltip: locating ? 'Detecting...' : 'Refresh location',
          ),
        ],
      ),
      body: rows.isEmpty
          ? const Center(child: Text('No data'))
          : ListView.builder(
        itemCount: rows.length,
        itemBuilder: (context, i) {
          HospitalRow h = rows[i];

          String av = 'Antivenom: Unknown';
          if (h.hasAntivenom == 1) av = 'Antivenom: Yes';
          if (h.hasAntivenom == 0) av = 'Antivenom: No';

          String hrs = 'Hours vary';
          if (h.open247 == 1) hrs = 'Open 24/7';

          String info = h.city + ' • ' + av + ' • ' + hrs;
          if (h.phone.isNotEmpty) {
            info = info + ' • ' + h.phone;
          }

          String distEta = '';
          if (haveLoc) {
            String kmTxt = h.distanceKmVal.toStringAsFixed(1) + ' km';
            if (h.etaTextVal.isNotEmpty) {
              distEta = kmTxt + ' • ' + h.etaTextVal;
            } else {
              distEta = kmTxt;
            }
          }

          return Card(
            margin: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    h.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    info,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (distEta.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      distEta,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton(
                      onPressed: () { openMaps(h); },
                      child: const Text('Map'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class HospitalRow {
  String id;
  String name;
  double lat;
  double lng;
  String city;
  int hasAntivenom; // 1 yes, 0 no, -1 unknown
  int open247;      // 1 yes, 0 no
  String phone;
  String mapsUrl;

  double distanceKmVal;
  String etaTextVal;

  HospitalRow({
    this.id = '',
    this.name = '',
    this.lat = 0.0,
    this.lng = 0.0,
    this.city = '',
    this.hasAntivenom = -1,
    this.open247 = 0,
    this.phone = '',
    this.mapsUrl = '',
    this.distanceKmVal = 0.0,
    this.etaTextVal = '',
  });

  static HospitalRow fromMap(Map m) {
    HospitalRow h = HospitalRow();

    if (m['id'] == null) h.id = ''; else h.id = m['id'].toString();
    if (m['name'] == null) h.name = ''; else h.name = m['name'].toString();

    if (m['lat'] == null) h.lat = 0.0; else h.lat = (m['lat'] as num).toDouble();
    if (m['lng'] == null) h.lng = 0.0; else h.lng = (m['lng'] as num).toDouble();

    if (m['city'] == null) h.city = ''; else h.city = m['city'].toString();

    if (m['has_antivenom'] == null) h.hasAntivenom = -1;
    else h.hasAntivenom = (m['has_antivenom'] as num).toInt();

    if (m['open_24_7'] == null) h.open247 = 0;
    else h.open247 = (m['open_24_7'] as num).toInt();

    if (m['phone'] == null) h.phone = ''; else h.phone = m['phone'].toString();
    if (m['maps_url'] == null) h.mapsUrl = ''; else h.mapsUrl = m['maps_url'].toString();

    return h;
  }
}
