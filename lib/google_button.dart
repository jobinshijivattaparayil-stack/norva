import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

class GoogleButton extends StatefulWidget {
  const GoogleButton({super.key, required this.onSignedIn});

  final VoidCallback onSignedIn;

  @override
  State<GoogleButton> createState() => _GoogleButtonState();
}

class _GoogleButtonState extends State<GoogleButton> {
  static bool _ready = false;
  bool _busy = false;

  Future<void> _signIn() async {
    setState(() => _busy = true);
    try {
      if (!_ready) {
        await Firebase.initializeApp();
        await GoogleSignIn.instance.initialize();
        _ready = true;
      }
      final account = await GoogleSignIn.instance.authenticate();
      final credential = GoogleAuthProvider.credential(
        idToken: account.authentication.idToken,
      );
      await FirebaseAuth.instance.signInWithCredential(credential);
      if (mounted) widget.onSignedIn();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Google sign-in failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: _busy ? null : _signIn,
      icon: const Icon(Icons.login),
      label: Text(_busy ? 'Signing in...' : 'Continue with Google'),
    );
  }
}
