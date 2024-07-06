import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:senior/Services/auth/auth_services.dart';
import 'package:senior/pages/CareTaker/CaretakerPage.dart';
import '../../pages/Admin/AdminPage.dart';
import '../../pages/doctor/DoctorPage.dart';
import '../../pages/patient/PatientPage.dart';
import 'loginORsignup.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasData && snapshot.data != null) {
            return FutureBuilder<String?>(
              future: AuthService().getCurrentUserRole(),
              builder: (context, roleSnapshot) {
                if (roleSnapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (roleSnapshot.hasData) {
                  final role = roleSnapshot.data;
                  if (role == 'admin') {
                    return const Madmin(); // Navigate to AdminPage
                  } else if (role == 'doctor') {
                    return const Mdoctor(); // Navigate to DoctorPage
                  } else if (role == 'patient') {
                    return const Mpatient(); // Navigate to PatientPage
                  } else if (role == 'caretaker') {
                    return const Mcaretaker(); // Navigate to CareTakerPage
                  } else {
                    return const Center(child: Text('Invalid Role'));
                  }
                } else {
                  return const Center(child: Text('Error retrieving user data'));
                }
              },
            );
          } else {
            return const loginORsignup();
          }
        },
      ),
    );
  }
}
