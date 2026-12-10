// lib/first_aid_quiz_page.dart
import 'package:flutter/material.dart';

class FirstAidQuizPage extends StatefulWidget {
  const FirstAidQuizPage({super.key});
  @override
  State<FirstAidQuizPage> createState() => _FirstAidQuizPageState();
}

class _FirstAidQuizPageState extends State<FirstAidQuizPage> {
  // super simple state (no lists)
  int step = 1;           // 1..3
  int score = 0;          // correct answers
  bool answered = false;  // did we answer current?
  bool done = false;      // finished quiz?
  String q = '';          // current question text
  bool correctYes = false; // is YES the correct answer?
  String msg = '';        // "Correct!" or "Wrong."
  String exp = '';        // small explanation

  // set question for the current step (plain if/else)
  void setQuestion() {
    if (step == 1) {
      q = 'First step after a suspected snakebite is to keep the patient calm and still.';
      correctYes = true; // YES is correct
      exp = 'Reassure and restrict movement; stress spreads venom.';
    } else if (step == 2) {
      q = 'You should apply a tight tourniquet for snakebites.';
      correctYes = false; // NO is correct
      exp = 'Do not cut, suck, or use tourniquets.';
    } else {
      q = 'The best place for snakebite care is the nearest hospital with antivenom.';
      correctYes = true; // YES is correct
      exp = 'Seek medical care that can manage snakebite.';
    }
  }

  @override
  Widget build(BuildContext context) {
    // pick the right question text/answer/explanation
    setQuestion();

    // FINAL SCREEN
    if (done) {
      int total = 3;
      int pct = ((score / total) * 100).round();

      return Scaffold(
        appBar: AppBar(title: const Text('First Aid'), centerTitle: true),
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
        ),
      );
    }

    // RUNNING QUIZ SCREEN
    String top = 'Question $step of 3';
    String nextLabel = 'Next';
    if (step == 3) {
      nextLabel = 'Finish';
    }

    return Scaffold(
      appBar: AppBar(title: const Text('First Aid'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(top),
            const SizedBox(height: 12),
            Text(q, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),

            // YES
            ElevatedButton(
              onPressed: () {
                if (answered) return;
                bool correct = (correctYes == true);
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
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('YES', style: TextStyle(fontSize: 18)),
              ),
            ),
            const SizedBox(height: 12),

            // NO
            ElevatedButton(
              onPressed: () {
                if (answered) return;
                bool correct = (correctYes == false);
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
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('NO', style: TextStyle(fontSize: 18)),
              ),
            ),

            // feedback + explanation
            if (answered) ...<Widget>[
              const SizedBox(height: 16),
              Center(child: Text(msg)),
              const SizedBox(height: 6),
              Text(exp),
            ],

            const Spacer(),

            // NEXT / FINISH (only works after you answer)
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
