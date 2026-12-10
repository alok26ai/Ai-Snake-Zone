// lib/myth_quiz_page.dart
import 'package:flutter/material.dart';

class MythQuizPage extends StatefulWidget {
  const MythQuizPage({super.key});
  @override
  State<MythQuizPage> createState() => _MythQuizPageState();
}

class _MythQuizPageState extends State<MythQuizPage> {
  // super simple state
  int step = 1;        // 1..3
  int score = 0;       // correct answers
  bool answered = false;
  bool done = false;
  String q = '';       // current question text
  bool correctAns = false; // true means TRUE is correct, false means FALSE is correct
  String msg = '';     // "Correct!" or "Wrong."
  String exp = '';     // short explanation

  // set the current question by step (no lists, just if/else)
  void setQuestion() {
    if (step == 1) {
      q = 'All snakes are venomous.';
      correctAns = false; // FALSE is correct
      exp = 'Only a fraction of species are venomous.';
    } else if (step == 2) {
      q = 'You should suck out snake venom.';
      correctAns = false; // FALSE is correct
      exp = 'Ineffective and dangerous; don’t do this.';
    } else {
      q = 'Pythons are non-venomous.';
      correctAns = true; // TRUE is correct
      exp = 'Correct — pythons kill by constriction.';
    }
  }

  @override
  Widget build(BuildContext context) {
    // pick question for this step
    setQuestion();

    // FINAL SCREEN
    if (done) {
      int total = 3;
      int pct = ((score / total) * 100).round();

      return Scaffold(
        appBar: AppBar(title: const Text('Myth vs Fact'), centerTitle: true),
        body: Center(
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
                    step = 1;
                    score = 0;
                    answered = false;
                    done = false;
                    msg = '';
                    exp = '';
                    setQuestion();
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
      );
    }

    // QUIZ SCREEN (one Scaffold, super basic)
    String top = 'Question $step of 3';
    String nextLabel = (step == 3) ? 'Finish' : 'Next';

    return Scaffold(
      appBar: AppBar(title: const Text('Myth vs Fact'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(top),
            const SizedBox(height: 12),
            Text(q, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),

            // TRUE button
            ElevatedButton(
              onPressed: () {
                if (answered) return;
                bool correct = (correctAns == true);
                setState(() {
                  answered = true;
                  if (correct) {
                    score = score + 1;
                    msg = 'Correct!';
                  } else {
                    msg = 'Wrong.';
                  }
                });
                if (step == 3) {
                  setState(() { done = true; });
                }
              },
              child: const Text('TRUE'),
            ),
            const SizedBox(height: 10),

            // FALSE button
            ElevatedButton(
              onPressed: () {
                if (answered) return;
                bool correct = (correctAns == false);
                setState(() {
                  answered = true;
                  if (correct) {
                    score = score + 1;
                    msg = 'Correct!';
                  } else {
                    msg = 'Wrong.';
                  }
                });
                if (step == 3) {
                  setState(() { done = true; });
                }
              },
              child: const Text('FALSE'),
            ),

            // feedback + explanation
            if (answered) ...<Widget>[
              const SizedBox(height: 16),
              Center(child: Text(msg)),
              const SizedBox(height: 6),
              Text(exp),
            ],

            const Spacer(),

            // Next / Finish (only after you answer)
            ElevatedButton(
              onPressed: () {
                if (!answered) return;
                if (step < 3) {
                  setState(() {
                    step = step + 1;
                    answered = false;
                    msg = '';
                    exp = '';
                    setQuestion();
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
