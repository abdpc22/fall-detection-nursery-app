import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../Services/auth/auth_services.dart';
import '../component/MyButton.dart';
import '../component/MyTextField.dart';
import '../style/AppColors.dart';

class LoginPage extends StatefulWidget {
  final void Function()? ontap;

  const LoginPage({super.key, this.ontap});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailc = TextEditingController();
  final passc = TextEditingController();
  bool isLoading = false;

  signin() async {
    setState(() {
      isLoading = true;
    });
    final authService = Provider.of<AuthService>(context, listen: false);
    try {
      await authService.signInWithEmailPassword(emailc.text, passc.text);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
        ),
      );
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SizedBox(
        height: MediaQuery.of(context).size.height,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Spacer(),
              const Text(
                "Login",
                style: TextStyle(color: AppColors.bt, fontSize: 40),
              ),
              const Spacer(),
              MyTextField(
                controller: emailc,
                obscureText: false,
                hintText: 'Enter Email',
              ),
              const SizedBox(
                height: 16,
              ),
              MyTextField(
                  controller: passc,
                  hintText: "password",
                  obscureText: true),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                    onPressed: () {},
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.white,
                    ),
                    child: const Text("forgot password ?")),
              ),
              SizedBox(
                  width: 250, child: MyButton(text: "login", ontap: signin)),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "Don't have an account?",
                    style: TextStyle(color: AppColors.wt),
                  ),
                  const SizedBox(
                    width: 5,
                  ),
                  GestureDetector(
                    onTap: widget.ontap,
                    child: const Text(
                      'Sign Up',
                      style: TextStyle(color: AppColors.bt),
                    ),
                  )
                ],
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
