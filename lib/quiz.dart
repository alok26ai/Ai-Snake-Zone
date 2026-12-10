import 'package:flutter/material.dart';

// Import your quiz pages from lib/
import 'myth_quiz.dart';
import 'awareness_quiz.dart';
import 'laws_quiz.dart';
import 'first_aid_quiz.dart';

class QuizScreen extends StatelessWidget {
  const QuizScreen({super.key});

  void _goHome(BuildContext context) {
    // Always go to home_page.dart (your '/' route) and clear back stack
    Navigator.of(context, rootNavigator: true)
        .pushNamedAndRemoveUntil('/', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      // Handle Android system back
      onWillPop: () async {
        _goHome(context);
        return false; // prevent default pop
      },
      child: Stack(
        children: [
          // soft blue gradient like the design
          const _SoftBlueBackground(),
          Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              backgroundColor: const Color(0xFF2B2B2B),
              elevation: 0,
              centerTitle: true,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
                onPressed: () => _goHome(context), // ← go home instead of pop
              ),
              title: Image.asset(
                'assets/images/snakezone_title.png',
                height: 26,
                fit: BoxFit.contain,
              ),
            ),
            body: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // "Quiz" banner (center-aligned)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.7),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.quiz_outlined,
                                color: Color(0xFF4C8BF5)),
                            const SizedBox(width: 8),
                            Text(
                              'Quiz',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: Colors.black.withOpacity(0.9),
                                letterSpacing: 0.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Four centered cards
                      _QuizCard(
                        iconAsset: 'assets/images/myth.png',
                        label: 'Myth vs Fact',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const MythQuizPage(),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 14),
                      _QuizCard(
                        iconAsset: 'assets/images/awareness.png',
                        label: 'Awareness',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const AwarenessQuizPage(),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 14),
                      _QuizCard(
                        iconAsset: 'assets/images/laws.png',
                        label: 'Snake Conservation Laws',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const LawsQuizPage(),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 14),
                      _QuizCard(
                        iconAsset: 'assets/images/firstaid.png',
                        label: 'First Aid',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const FirstAidQuizPage(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuizCard extends StatelessWidget {
  final String iconAsset;
  final String label;
  final VoidCallback? onTap;

  const _QuizCard({
    required this.iconAsset,
    required this.label,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [
            BoxShadow(
              color: Color(0x14000000),
              blurRadius: 10,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // small light circular icon holder
            Container(
              width: 56,
              height: 56,
              decoration: const BoxDecoration(
                color: Color(0xFFF2F7FF),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              clipBehavior: Clip.antiAlias,
              child: Image.asset(
                iconAsset,
                width: 30,
                height: 30,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16.5,
                fontWeight: FontWeight.w800,
                color: Colors.black.withOpacity(0.8),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SoftBlueBackground extends StatelessWidget {
  const _SoftBlueBackground();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFEFF6FF), Color(0xFFDCEBFF)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
    );
  }
}
