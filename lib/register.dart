// lib/register.dart
//
// SUPER SIMPLE BEGINNER VERSION
// - Two fields: Email, Password
// - "Register" button
// - If success -> go to /quiz
// - If error -> show error text
//
// Needs Firebase Auth set up in your app.

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});
  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  // text boxes
  final TextEditingController emailCtl = TextEditingController();
  final TextEditingController passCtl = TextEditingController();

  // simple state
  bool busy = false;
  bool hidePass = true;
  String errorText = '';

  @override
  void dispose() {
    emailCtl.dispose();
    passCtl.dispose();
    super.dispose();
  }

  // very small register function
  Future<void> _register() async {
    final email = emailCtl.text.trim();
    final pass = passCtl.text;

    // super basic checks
    if (email.isEmpty) {
      setState(() { errorText = 'Enter email'; });
      return;
    }
    if (pass.isEmpty) {
      setState(() { errorText = 'Enter password'; });
      return;
    }
    if (pass.length < 6) {
      setState(() { errorText = 'Password must be at least 6 characters'; });
      return;
    }

    setState(() {
      busy = true;
      errorText = '';
    });

    try {
      // Firebase create user
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: pass,
      );

      // go to app screen
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/quiz');
    } on FirebaseAuthException catch (e) {
      String msg = 'Registration failed';
      final m = e.message;
      if (m is String && m.isNotEmpty) {
        msg = m;
      }
      setState(() {
        errorText = msg;
        busy = false;
      });
    } catch (e) {
      setState(() {
        errorText = e.toString();
        busy = false;
      });
    } finally {
      setState(() {
        busy = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final String btnLabel = busy ? 'Creating account...' : 'Register';

    return Scaffold(
      appBar: AppBar(title: const Text('Register'), centerTitle: true),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // show error if any
                if (errorText.isNotEmpty) ...[
                  Text(errorText, style: const TextStyle(color: Colors.red)),
                  const SizedBox(height: 8),
                ],

                // email box
                TextField(
                  controller: emailCtl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                ),
                const SizedBox(height: 12),

                // password box
                TextField(
                  controller: passCtl,
                  obscureText: hidePass,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(
                        hidePass
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                      onPressed: () {
                        setState(() {
                          hidePass = !hidePass;
                        });
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // register button
                ElevatedButton.icon(
                  onPressed: () {
                    if (busy) return;
                    _register();
                  },
                  icon: const Icon(Icons.person_add_alt),
                  label: Text(btnLabel),
                ),
                const SizedBox(height: 12),

                // go to login
                OutlinedButton(
                  onPressed: () {
                    if (busy) return;
                    Navigator.pushReplacementNamed(context, '/login');
                  },
                  child: const Text('Already have an account? Login'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
