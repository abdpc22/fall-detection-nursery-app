import 'package:flutter/material.dart';
import 'package:senior/Services/auth/auth_services.dart';
import 'package:senior/component/MyTextField.dart';
import '../style/AppColors.dart';

class SignUpPage extends StatefulWidget {
  final void Function()? ontap;
  const SignUpPage({
    super.key,
    this.ontap,
  });

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final username = TextEditingController();
  final emailc = TextEditingController();
  final passc = TextEditingController();
  final conpassc = TextEditingController();

  //sign up user
  void Signup() async {
    if (passc.text != conpassc.text) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Passwords do not match')));
      return;
    }
    //get authservice
    try {
      final auth = AuthService();
      auth.signUpWithEmailPassword(emailc.text, passc.text, username.text);
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: SizedBox(
          height: MediaQuery.of(context).size.height,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const Spacer(),
                const Text("Sign up",
                    style: TextStyle(color: AppColors.bt, fontSize: 30)),
                const Spacer(),
                MyTextField(
                    controller: username,
                    hintText: "username",
                    obscureText: false),
                const SizedBox(
                  height: 16,
                ),
                MyTextField(
                    controller: emailc, hintText: "email", obscureText: false),
                const SizedBox(
                  height: 16,
                ),
                MyTextField(
                    controller: passc, hintText: "password", obscureText: true),
                const SizedBox(
                  height: 16,
                ),
                MyTextField(
                    controller: conpassc,
                    hintText: "confirm password",
                    obscureText: true),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                      onPressed: () {
                        ///TODO:to do forget password
                        // decided on not doing it as it would mean that we have to fill the database with real Gmail/hotmail accounts
                      },
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white,
                      ),
                      child: const Text("forgot password ?")),
                ),
                SizedBox(
                  width: 250,
                  child: ElevatedButton(
                    onPressed: () {
                      Signup();
                    },
                    style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.black,
                        backgroundColor: Colors.amberAccent),
                    child: const Text(
                      "sign up",
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const Spacer(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "you have an account already ?",
                      style: TextStyle(color: AppColors.wt),
                    ),
                    const SizedBox(
                      width: 5,
                    ),
                    GestureDetector(
                      onTap: widget.ontap,
                      child: const Text(
                        'Login',
                        style: TextStyle(color: AppColors.bt, letterSpacing: 1),
                      ),
                    )
                  ],
                ),
                const Spacer(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
