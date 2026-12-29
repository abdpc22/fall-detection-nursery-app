import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../Services/auth/auth_services.dart';
import '../../Services/user/user_service.dart';
import '../../component/ProfileSections.dart';
import '../../component/UserInfoPage.dart';
import '../../models/app_user.dart';
import '../../style/AppColors.dart';
import '../../utils/helpers.dart';
import '../AddEventPage.dart';
import '../CalendarPage.dart';
import '../CareTaker/CT_GridView.dart';
import '../doctor/DocGridView.dart';

/// A patient's profile. The buttons in the app bar depend on who is looking:
///  - doctor:    add an event to this patient's calendar
///  - caretaker: open this patient's calendar
///  - admin:     assign a caretaker or a doctor to this patient
class PatientInfo extends StatelessWidget {
  final String uid;
  final bool isFromProfile;
  const PatientInfo({super.key, required this.uid, this.isFromProfile = false});

  @override
  Widget build(BuildContext context) {
    final viewerRole = context.read<AuthService>().role;

    return UserInfoPage(
      uid: uid,
      isFromProfile: isFromProfile,
      actions: [
        if (viewerRole == Roles.doctor)
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => AddEventPage(patientId: uid)),
            ),
          ),
        if (viewerRole == Roles.caretaker)
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => CalendarPage(patientIds: [uid])),
            ),
          ),
        if (viewerRole == Roles.admin) ...[
          IconButton(
            icon: const ImageIcon(AssetImage('assets/icons/care.png')),
            onPressed: () => _pickAndAssign(context, const CTGridView(selectMode: true)),
          ),
          IconButton(
            icon: const ImageIcon(AssetImage('assets/icons/doctor.png')),
            onPressed: () => _pickAndAssign(context, const DocGridView(selectMode: true)),
          ),
        ],
      ],
      sectionsBuilder: (patient) => [
        ImageStrip(title: 'Medical Records:', urls: patient.medicalRecords),
      ],
    );
  }

  /// Opens [picker] (a doctor or caretaker list in select mode), asks the admin
  /// to confirm, then links the chosen person to this patient.
  Future<void> _pickAndAssign(BuildContext context, Widget picker) async {
    final users = context.read<UserService>();
    final providerUid = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => picker),
    );
    if (providerUid == null) return;

    final [patient, provider] = await Future.wait([users.getUser(uid), users.getUser(providerUid)]);
    if (patient == null || provider == null || !context.mounted) return;

    final isDoctor = provider.role == Roles.doctor;
    final message = isDoctor
        ? 'Are you sure you want to assign ${patient.name} to Dr. ${provider.name}?'
        : 'Are you sure you want to assign ${provider.name} as ${patient.name}\'s caretaker?';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.primary,
        title: const Text('Confirm Assignment', style: TextStyle(color: AppColors.txt)),
        content: Text(message, style: const TextStyle(color: AppColors.txt)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel', style: TextStyle(color: AppColors.txt)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Assign', style: TextStyle(color: AppColors.txt)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    await users.assignCareProvider(uid, provider);
    if (context.mounted) showSnack(context, '${provider.name} assigned');
  }
}
