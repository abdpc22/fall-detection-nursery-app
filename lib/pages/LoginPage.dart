import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../Services/auth/auth_services.dart';
import '../component/AuthFormLayout.dart';
import '../component/MyButton.dart';
import '../component/MyTextField.dart';
import '../utils/helpers.dart';

class LoginPage extends StatefulWidget {
  final VoidCallback? ontap; // switches to the sign-up screen

  const LoginPage({super.key, this.ontap});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _isLoading = false;

  Future<void> _signIn() async {
    setState(() => _isLoading = true);
    try {
      await context.read<AuthService>().signInWithEmailPassword(
            _email.text.trim(),
            _password.text,
          );
      // On success AuthGate swaps this screen out by itself.
    } catch (e) {
      if (mounted) showSnack(context, e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuthFormLayout(
      title: 'Login',
      titleSize: 40,
      isLoading: _isLoading,
      fields: [
        MyTextField(controller: _email, hintText: 'Enter Email', obscureText: false),
        MyTextField(controller: _password, hintText: 'password', obscureText: true),
      ],
      button: MyButton(text: 'login', ontap: _signIn),
      switchPrompt: "Don't have an account?",
      switchLabel: 'Sign Up',
      onSwitch: widget.ontap,
    );
  }
}
