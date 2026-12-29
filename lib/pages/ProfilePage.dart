import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../Services/auth/auth_services.dart';
import '../Services/user/user_service.dart';
import '../component/UserAvatar.dart';
import '../models/app_user.dart';
import '../style/AppColors.dart';
import '../utils/helpers.dart';
import 'CareTaker/CTInfo.dart';
import 'doctor/DocInfo.dart';
import 'patient/PatientInfo.dart';

/// "Me" tab: profile picture, link to my info page and logout.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  /// Lets the user choose gallery or camera, then uploads the new picture.
  Future<void> _changePicture(BuildContext context) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Gallery'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Camera'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;

    final picked = await ImagePicker().pickImage(source: source);
    if (picked == null || !context.mounted) return;

    final auth = context.read<AuthService>();
    try {
      await context.read<UserService>().uploadProfilePicture(auth.profile!.uid, File(picked.path));
      await auth.refreshProfile();
    } catch (e) {
      if (context.mounted) showSnack(context, 'Error uploading image: $e');
    }
  }

  /// Opens the info page that matches the user's role.
  void _openInfo(BuildContext context, AppUser me) {
    final page = switch (me.role) {
      Roles.doctor => DoctorInfo(uid: me.uid, isFromProfile: true),
      Roles.caretaker => CTInfo(uid: me.uid, isFromProfile: true),
      _ => PatientInfo(uid: me.uid, isFromProfile: true),
    };
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final me = auth.profile;
    if (me == null) return const LoadingView();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile', style: TextStyle(color: AppColors.bt)),
      ),
      body: Center(
        child: Column(
          children: [
            const SizedBox(height: 20),
            GestureDetector(
              onTap: () => _changePicture(context),
              child: UserAvatar.of(me, radius: 75),
            ),
            const SizedBox(height: 10),
            Text(me.displayName, style: const TextStyle(color: AppColors.wt, fontSize: 20)),
            const Divider(thickness: 2, color: AppColors.primary),
            const SizedBox(height: 20),
            if (me.role != Roles.admin)
              ListTile(
                onTap: () => _openInfo(context, me),
                title: const Text('Info', style: TextStyle(color: Colors.white, fontSize: 18)),
                leading: const Icon(Icons.person),
              ),
            ListTile(
              onTap: auth.logout,
              title: const Text('Logout', style: TextStyle(color: Colors.white, fontSize: 18)),
              leading: const Icon(Icons.logout),
            ),
          ],
        ),
      ),
    );
  }
}
