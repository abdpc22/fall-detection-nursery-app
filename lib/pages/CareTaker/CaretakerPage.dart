import 'package:flutter/material.dart';
import 'package:senior/pages/CalendarPage.dart';
import 'package:senior/pages/ChatPage.dart';
import '../../style/AppColors.dart';
import '../ProfilePage.dart';
class Mcaretaker extends StatefulWidget {
  const Mcaretaker({super.key});

  @override
  State<Mcaretaker> createState() => _CTPageState();
}

class _CTPageState extends State<Mcaretaker> {
  int selectedIndex = 0;

  final List<Widget> pages = [
    const ChatPage(role: "caretaker",),
    const CalendarPage(),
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
            icon: Icon(Icons.calendar_today_sharp),
            label: 'calendar',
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

