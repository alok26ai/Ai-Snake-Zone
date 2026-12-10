// lib/home_page.dart
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart'; // Location package
import 'package:latlong2/latlong.dart';     // For location (lat, lng)
import 'scanner.dart';                      // Ensure you have this screen available

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      // === APP BAR ===
      appBar: AppBar(
        backgroundColor: Colors.black87,
        elevation: 0,
        titleSpacing: 8,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              "assets/images/snakezone_title.png",
              height: 28,
              errorBuilder: (_, __, ___) => const SizedBox(),
            ),
            const SizedBox(width: 6),
          ],
        ),
        centerTitle: false,
        actions: const [], // admin button removed
      ),

      // === BODY ===
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Top hero image
            _boxedImage("assets/images/snake_top.png", height: 140),
            const SizedBox(height: 14),

            // Scanner button
            _ScannerButton(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SnakeScannerScreen()),
                );
              },
            ),

            const SizedBox(height: 16),

            // Resource card
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: _ResourceCard(
                onEncyclopedia: () => Navigator.pushNamed(context, '/encyclopedia'),
                onHospital: () => _goToHospital(context), // uses current location if possible
              ),
            ),

            const SizedBox(height: 22),

            // Snake Education section
            Container(
              width: double.infinity,
              color: const Color(0xFFF2F7F7),
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Icons.menu_book_outlined, color: Color(0xFF111827)),
                      SizedBox(width: 8),
                      Text(
                        "Snake Education",
                        style: TextStyle(color: Color(0xFF111827), fontSize: 20, fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _EduTile(
                        icon: Icons.fact_check_outlined,
                        title: "Myths vs Facts",
                        onTap: () => Navigator.pushNamed(context, '/myths'),
                      ),
                      _EduTile(
                        icon: Icons.campaign_outlined,
                        title: "Awareness",
                        onTap: () => Navigator.pushNamed(context, '/awareness'),
                      ),
                      _EduTile(
                        icon: Icons.balance_outlined,
                        title: "Conservation Laws",
                        onTap: () => Navigator.pushNamed(context, '/laws'),
                      ),
                      _EduTile(
                        icon: Icons.health_and_safety_outlined,
                        title: "First Aid",
                        onTap: () => Navigator.pushNamed(context, '/firstaid'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // CTA button (Quiz → Login first)
                  SizedBox(
                    width: 220,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pushNamed(context, '/login'); // go to login before quiz
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF25A18E),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                        elevation: 3,
                        shadowColor: const Color(0xFF25A18E).withOpacity(.35),
                      ),
                      icon: const Icon(Icons.quiz_outlined),
                      label: const Text(
                        "Take Quiz",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Bottom image
            Container(
              width: double.infinity,
              color: const Color(0xFFF2F7F7),
              child: _boxedImage("assets/images/snake_bottom.png", height: 160),
            ),
          ],
        ),
      ),
    );
  }

  // Navigate to Hospital page with current location (if available)
  Future<void> _goToHospital(BuildContext context) async {
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please turn on location (GPS)')),
        );
        Navigator.pushNamed(context, '/hospital'); // let page retry
        return;
      }

      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Location permission denied')),
        );
        Navigator.pushNamed(context, '/hospital'); // page can ask again
        return;
      }

      final pos = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      final me = LatLng(pos.latitude, pos.longitude);

      Navigator.pushNamed(
        context,
        '/hospital',
        arguments: {'lat': me.latitude, 'lng': me.longitude},
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not get location: $e')),
      );
      Navigator.pushNamed(context, '/hospital');
    }
  }

  // Shared image helper
  static Widget _boxedImage(String path, {double height = 160}) {
    return Image.asset(
      path,
      height: height,
      width: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Container(
        height: height,
        color: Colors.grey.shade300,
        alignment: Alignment.center,
        child: const Text("Image not found"),
      ),
    );
  }
}

// ====== Widgets ======

// Scanner Button
class _ScannerButton extends StatelessWidget {
  final VoidCallback onTap;
  const _ScannerButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Image.asset(
          "assets/images/scanner.png",
          height: 120,
          width: 120,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.high,
        ),
      ),
    );
  }
}

// Resource Card
class _ResourceCard extends StatelessWidget {
  final VoidCallback onEncyclopedia;
  final VoidCallback onHospital;
  const _ResourceCard({
    required this.onEncyclopedia,
    required this.onHospital,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            blurRadius: 16,
            offset: const Offset(0, 8),
            color: Colors.black.withOpacity(0.07),
          )
        ],
      ),
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Text(
            "Resources",
            style: TextStyle(
              color: Color(0xFF111827),
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 14),
          _DarkPillButton(
            icon: Icons.menu_book_rounded,
            label: "Snake Encyclopedia",
            onTap: onEncyclopedia,
          ),
          const SizedBox(height: 12),
          _DarkPillButton(
            icon: Icons.local_hospital_outlined,
            label: "Hospital Info",
            onTap: onHospital,
          ),
        ],
      ),
    );
  }
}

// Dark Pill Button
class _DarkPillButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _DarkPillButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                blurRadius: 8,
                offset: const Offset(0, 4),
                color: Colors.black.withOpacity(0.2),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white),
              const SizedBox(width: 10),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Educational Tile
class _EduTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  const _EduTile({required this.icon, required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: 160,
          height: 140,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                blurRadius: 8,
                offset: const Offset(0, 4),
                color: Colors.black.withOpacity(0.06),
              )
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 28, color: const Color(0xFF111827)),
              const SizedBox(height: 10),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF111827),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
