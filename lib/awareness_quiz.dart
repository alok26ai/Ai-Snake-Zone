// lib/awareness_quiz.dart
import 'package:flutter/material.dart';

class AwarenessQuizPage extends StatefulWidget {
  const AwarenessQuizPage({super.key});
  @override
  State<AwarenessQuizPage> createState() => _AwarenessQuizPageState();
}

class _AwarenessQuizPageState extends State<AwarenessQuizPage> {
  // questions (yes/no) and correct answers
  final List<String> qs = <String>[
    'If you see a snake, should you keep your distance?',
    'Is it safe to try catching a wild snake?',
    'Do closed shoes help reduce snakebite risk?',
    'Should you throw stones to scare a snake?',
  ];
  final List<bool> ans = <bool>[true, false, true, false];

  // tiny state
  int i = 0;             // which question
  int score = 0;         // correct count
  bool answered = false; // answered current question?
  bool done = false;     // finished all questions?
  String msg = '';       // "Correct!" or "Wrong."

  @override
  Widget build(BuildContext context) {
    // FINAL SCREEN
    if (done) {
      int total = qs.length;
      int pct = ((score / total) * 100).round();

      return Scaffold(
        appBar: AppBar(title: const Text('Yes / No Quiz'), centerTitle: true),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Text('Quiz Finished', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                Text('Score: $score / $total ($pct%)'),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      i = 0;
                      score = 0;
                      answered = false;
                      done = false;
                      msg = '';
                    });
                  },
                  child: const Text('Retry'),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: () { Navigator.pop(context); },
                  child: const Text('Back'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // QUIZ SCREEN
    String top = 'Question ${i + 1} of ${qs.length}';
    String nextLabel = 'Next';
    if (i == qs.length - 1) {
      nextLabel = 'Finish';
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Yes / No Quiz'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(top, style: const TextStyle(color: Colors.black54)),
            const SizedBox(height: 12),
            Text(
              qs[i],
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 24),

            // YES
            ElevatedButton(
              onPressed: () {
                if (answered || done) { return; }
                bool correct = ans[i] == true;
                setState(() {
                  answered = true;
                  if (correct) {
                    score = score + 1;
                    msg = 'Correct!';
                  } else {
                    msg = 'Wrong.';
                  }
                });
                if (i == qs.length - 1) {
                  setState(() { done = true; });
                }
              },
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Text('YES', style: TextStyle(fontSize: 18)),
              ),
            ),
            const SizedBox(height: 12),

            // NO
            ElevatedButton(
              onPressed: () {
                if (answered || done) { return; }
                bool correct = ans[i] == false;
                setState(() {
                  answered = true;
                  if (correct) {
                    score = score + 1;
                    msg = 'Correct!';
                  } else {
                    msg = 'Wrong.';
                  }
                });
                if (i == qs.length - 1) {
                  setState(() { done = true; });
                }
              },
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Text('NO', style: TextStyle(fontSize: 18)),
              ),
            ),

            // feedback (only when answered)
            if (answered) ...<Widget>[
              const SizedBox(height: 16),
              Center(child: Text(msg, style: const TextStyle(fontWeight: FontWeight.w600))),
            ],

            const Spacer(),

            // NEXT / FINISH (works only after answered)
            ElevatedButton(
              onPressed: () {
                if (!answered) { return; }
                if (i < qs.length - 1) {
                  setState(() {
                    i = i + 1;
                    answered = false;
                    msg = '';
                  });
                } else {
                  setState(() { done = true; });
                }
              },
              child: Text(nextLabel),
            ),
          ],
        ),
      ),
    );
  }
}
