import 'package:flutter/material.dart';
import '../../component/RoleShell.dart';
import '../CareTaker/CT_GridView.dart';
import '../ProfilePage.dart';
import '../doctor/DocGridView.dart';
import '../patient/PatientGridView.dart';
import 'AddUserPage.dart';

/// Admin home: browse doctors / caretakers / patients, add users, profile.
class Madmin extends StatelessWidget {
  const Madmin({super.key});

  @override
  Widget build(BuildContext context) {
    return const RoleShell(
      pages: [
        DocGridView(),
        CTGridView(),
        PatientGridView(),
        AddUserPage(),
        ProfilePage(),
      ],
      items: [
        BottomNavigationBarItem(icon: ImageIcon(AssetImage('assets/icons/doctor.png')), label: 'doc'),
        BottomNavigationBarItem(icon: ImageIcon(AssetImage('assets/icons/care.png')), label: 'careTaker'),
        BottomNavigationBarItem(icon: ImageIcon(AssetImage('assets/icons/medical.png')), label: 'patient'),
        BottomNavigationBarItem(icon: Icon(Icons.add), label: 'add user'),
        BottomNavigationBarItem(icon: Icon(Icons.person_pin), label: 'profile'),
      ],
    );
  }
}
