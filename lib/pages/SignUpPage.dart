import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../Services/auth/auth_services.dart';
import '../component/AuthFormLayout.dart';
import '../component/MyButton.dart';
import '../component/MyTextField.dart';
import '../utils/helpers.dart';

class SignUpPage extends StatefulWidget {
  final VoidCallback? ontap; // switches to the login screen

  const SignUpPage({super.key, this.ontap});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _username = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();
  bool _isLoading = false;

  Future<void> _signUp() async {
    if (_password.text != _confirmPassword.text) {
      showSnack(context, 'Passwords do not match');
      return;
    }
    setState(() => _isLoading = true);
    try {
      await context.read<AuthService>().signUpWithEmailPassword(
            _email.text.trim(),
            _password.text,
            _username.text.trim(),
          );
    } catch (e) {
      if (mounted) showSnack(context, e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _username.dispose();
    _email.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuthFormLayout(
      title: 'Sign up',
      isLoading: _isLoading,
      fields: [
        MyTextField(controller: _username, hintText: 'username', obscureText: false),
        MyTextField(controller: _email, hintText: 'email', obscureText: false),
        MyTextField(controller: _password, hintText: 'password', obscureText: true),
        MyTextField(controller: _confirmPassword, hintText: 'confirm password', obscureText: true),
      ],
      button: MyButton(text: 'sign up', ontap: _signUp),
      switchPrompt: 'you have an account already ?',
      switchLabel: 'Login',
      onSwitch: widget.ontap,
    );
  }
}
