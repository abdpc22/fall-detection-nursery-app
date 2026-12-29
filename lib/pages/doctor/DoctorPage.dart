import 'package:flutter/material.dart';
import '../../component/RoleShell.dart';
import '../ChatPage.dart';
import '../ProfilePage.dart';
import '../patient/PatientGridView.dart';
import 'DocGridView.dart';

/// Doctor home: chat with my patients, doctors list, my patients, profile.
class Mdoctor extends StatelessWidget {
  const Mdoctor({super.key});

  @override
  Widget build(BuildContext context) {
    return const RoleShell(
      pages: [
        ChatPage(),
        DocGridView(),
        PatientGridView(),
        ProfilePage(),
      ],
      items: [
        BottomNavigationBarItem(icon: Icon(Icons.chat), label: 'chat'),
        BottomNavigationBarItem(icon: ImageIcon(AssetImage('assets/icons/doctor.png'), size: 30), label: 'doc'),
        BottomNavigationBarItem(icon: ImageIcon(AssetImage('assets/icons/medical.png')), label: 'patients'),
        BottomNavigationBarItem(icon: Icon(Icons.person), label: 'profile'),
      ],
    );
  }
}
