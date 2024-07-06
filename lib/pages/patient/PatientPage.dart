import 'package:flutter/material.dart';
import 'package:senior/pages/CalendarPage.dart';
import 'package:senior/pages/ChatPage.dart';
import '../../style/AppColors.dart';
import '../ProfilePage.dart';
import '../ai_page.dart';
import 'package:camera/camera.dart';

class Mpatient extends StatefulWidget {
  const Mpatient({super.key});

  @override
  State<Mpatient> createState() => _MPatientPageState();
}

class _MPatientPageState extends State<Mpatient> {
  int selectedIndex = 2;
  late CameraDescription _camera;
  bool _isCameraInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    final cameras = await availableCameras();
    setState(() {
      _camera = cameras.first;
      _isCameraInitialized = true;
    });
  }

  void onItemTapped(int index) {
    if (index != selectedIndex) {
      setState(() {
        selectedIndex = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isCameraInitialized) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final List<Widget> pages = [
      AiPage(camera: _camera),
      const ChatPage(role: "patient",),
      const CalendarPage(),
      const ProfilePage(),
    ];

    return Scaffold(
      body: pages[selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        showUnselectedLabels: false,
        showSelectedLabels: false,
        unselectedItemColor: AppColors.grayy,
        selectedItemColor: AppColors.bt,
        backgroundColor: AppColors.primary,
        currentIndex: selectedIndex,
        onTap: onItemTapped,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'AI',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat),
            label: 'chat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add),
            label: 'caretaker',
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
