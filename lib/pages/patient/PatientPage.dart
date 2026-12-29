import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import '../../component/RoleShell.dart';
import '../../utils/helpers.dart';
import '../CalendarPage.dart';
import '../ChatPage.dart';
import '../ProfilePage.dart';
import '../ai_page.dart';

/// Patient home: AI motion detection, chat, calendar, profile.
/// Opens on the calendar tab.
class Mpatient extends StatelessWidget {
  const Mpatient({super.key});

  @override
  Widget build(BuildContext context) {
    return const RoleShell(
      initialIndex: 2,
      pages: [
        _AiTab(),
        ChatPage(),
        CalendarPage(),
        ProfilePage(),
      ],
      items: [
        BottomNavigationBarItem(icon: Icon(Icons.person_2), label: 'AI'),
        BottomNavigationBarItem(icon: Icon(Icons.chat), label: 'chat'),
        BottomNavigationBarItem(icon: Icon(Icons.calendar_month), label: 'calendar'),
        BottomNavigationBarItem(icon: Icon(Icons.person), label: 'profile'),
      ],
    );
  }
}

/// The AI tab looks for a camera only when it is opened, so the home screen
/// (which starts on the calendar) doesn't wait for the camera lookup.
class _AiTab extends StatefulWidget {
  const _AiTab();

  @override
  State<_AiTab> createState() => _AiTabState();
}

class _AiTabState extends State<_AiTab> {
  late final Future<CameraDescription?> _camera = _findCamera();

  Future<CameraDescription?> _findCamera() async {
    try {
      final cameras = await availableCameras();
      return cameras.isEmpty ? null : cameras.first;
    } catch (_) {
      return null; // no camera / permission problem: shown as a message below
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<CameraDescription?>(
      future: _camera,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const LoadingView();
        final camera = snapshot.data;
        return camera == null
            ? const Center(child: Text('No camera available'))
            : AiPage(camera: camera);
      },
    );
  }
}
