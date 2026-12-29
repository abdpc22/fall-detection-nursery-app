import '../../utils/helpers.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/app_user.dart';
import '../../pages/Admin/AdminPage.dart';
import '../../pages/CareTaker/CaretakerPage.dart';
import '../../pages/doctor/DoctorPage.dart';
import '../../pages/patient/PatientPage.dart';
import 'auth_services.dart';
import 'loginORsignup.dart';

/// Decides what to show first: a spinner while we find out who is signed in,
/// the login screen if nobody is, otherwise the home page for their role.
/// AuthService already holds the answer, so no Firestore call happens here.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();

    final Widget body;
    if (auth.isLoading) {
      body = const LoadingView();
    } else if (!auth.isSignedIn) {
      body = const LoginOrSignup();
    } else {
      body = switch (auth.role) {
        Roles.admin => const Madmin(),
        Roles.doctor => const Mdoctor(),
        Roles.patient => const Mpatient(),
        Roles.caretaker => const Mcaretaker(),
        null => const Center(child: Text('Error retrieving user data')),
        _ => const Center(child: Text('Invalid Role')),
      };
    }
    return Scaffold(body: body);
  }
}
