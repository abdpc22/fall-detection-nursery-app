import 'package:flutter/material.dart';
import 'package:senior/pages/ChatPage.dart';
import '../../style/AppColors.dart';
import '../ProfilePage.dart';
import 'DocGridView.dart';
import '../patient/PatientGridView.dart';
class Mdoctor extends StatefulWidget {
  const Mdoctor({super.key});

  @override
  State<Mdoctor> createState() => _DoctorPageState();
}

class _DoctorPageState extends State<Mdoctor> {
  int selectedIndex = 0;

  final List<Widget> pages = [
    const ChatPage(role: "doctor"),
    DocGridView(),
    PatientGridView(),
    const ProfilePage(),
  ];

  void onItemTapped(int index) {
    if (index != selectedIndex) {
      setState(() {
        selectedIndex = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        showUnselectedLabels: false,
        showSelectedLabels: false,
        unselectedItemColor: AppColors.grayy,
        selectedItemColor: AppColors.bt,
        backgroundColor:AppColors.primary,
        currentIndex: selectedIndex,
        onTap: onItemTapped,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.chat),
            label: 'chat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'doc',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add),
            label: 'patients',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_pin),
            label: 'profile',
          ),
        ],
      ),
    );
  }
}

