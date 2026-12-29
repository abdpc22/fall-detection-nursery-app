import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../Services/auth/auth_services.dart';
import '../../Services/user/user_service.dart';
import '../../component/RoleShell.dart';
import '../../models/app_user.dart';
import '../CalendarPage.dart';
import '../ProfilePage.dart';
import '../patient/PatientGridView.dart';

/// Caretaker home: a calendar with the events of ALL their patients, the
/// patient list, and the profile tab.
class Mcaretaker extends StatefulWidget {
  const Mcaretaker({super.key});

  @override
  State<Mcaretaker> createState() => _McaretakerState();
}

class _McaretakerState extends State<Mcaretaker> {
  late final Future<List<AppUser>> _patients =
      context.read<UserService>().getPatientsFor(context.read<AuthService>().profile);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<AppUser>>(
      future: _patients,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        final patients = snapshot.data ?? [];
        return RoleShell(
          pages: [
            CalendarPage(
              patientIds: [for (final p in patients) p.uid],
              patientNames: {for (final p in patients) p.uid: p.name},
            ),
            const PatientGridView(),
            const ProfilePage(),
          ],
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.calendar_month), label: 'cal'),
            BottomNavigationBarItem(icon: ImageIcon(AssetImage('assets/icons/medical.png')), label: 'patients'),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: 'profile'),
          ],
        );
      },
    );
  }
}
