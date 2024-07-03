import 'package:flutter/material.dart';
import 'package:senior/pages/LoginPage.dart';
import 'package:senior/pages/SignUpPage.dart';

class loginORsignup extends StatefulWidget {
  const loginORsignup({super.key});
  @override
  State<loginORsignup> createState() => _loginORsignupState();
}

class _loginORsignupState extends State<loginORsignup> {
  bool showlogin = true;
  void togglepage(){
    setState(() {
      showlogin = !showlogin;
    });
  }
  @override
  Widget build(BuildContext context) {
    if(showlogin){
      return LoginPage(ontap:togglepage,);
    }
    else{
      return SignUpPage(ontap: togglepage,);
    }
  }
}

