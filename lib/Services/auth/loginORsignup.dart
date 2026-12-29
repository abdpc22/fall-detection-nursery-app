import 'package:flutter/material.dart';
import '../../pages/LoginPage.dart';
import '../../pages/SignUpPage.dart';

/// Shows the login screen, with a link that swaps it for the sign-up screen
/// (and back).
class LoginOrSignup extends StatefulWidget {
  const LoginOrSignup({super.key});

  @override
  State<LoginOrSignup> createState() => _LoginOrSignupState();
}

class _LoginOrSignupState extends State<LoginOrSignup> {
  bool _showLogin = true;

  void _toggle() => setState(() => _showLogin = !_showLogin);

  @override
  Widget build(BuildContext context) =>
      _showLogin ? LoginPage(ontap: _toggle) : SignUpPage(ontap: _toggle);
}
