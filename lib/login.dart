// lib/login.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController emailCtl = TextEditingController();
  final TextEditingController passCtl = TextEditingController();

  bool busy = false;

  @override
  void dispose() {
    emailCtl.dispose();
    passCtl.dispose();
    super.dispose();
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  Future<void> _login() async {
    final email = emailCtl.text.trim();
    final pass = passCtl.text;

    if (email.isEmpty) {
      _showError('Enter your email');
      return;
    }
    if (pass.isEmpty) {
      _showError('Enter your password');
      return;
    }

    setState(() => busy = true);

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: pass,
      );

      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/quiz');
    } on FirebaseAuthException catch (e) {
      String msg = 'Login failed';
      final m = e.message;
      if (m is String && m.isNotEmpty) {
        msg = m;
      }
      _showError(msg);
    } catch (e) {
      _showError(e.toString());
    } finally {
      if (!mounted) return;
      setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final String btnLabel = busy ? 'Signing in...' : 'Login';

    return Scaffold(
      appBar: AppBar(title: const Text('Login'), centerTitle: true),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Email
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

                // Password (kept simple: always obscured)
                TextField(
                  controller: passCtl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Password',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.lock_outline),
                  ),
                  onSubmitted: (_) {
                    if (!busy) _login();
                  },
                ),
                const SizedBox(height: 16),

                // Login button
                ElevatedButton.icon(
                  onPressed: busy ? null : _login,
                  icon: const Icon(Icons.login),
                  label: Text(btnLabel),
                ),
                const SizedBox(height: 12),

                // Go to Register
                OutlinedButton(
                  onPressed: busy
                      ? null
                      : () {
                    Navigator.pushNamed(context, '/register');
                  },
                  child: const Text('New user? Register'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
