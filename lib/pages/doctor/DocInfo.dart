import 'package:flutter/material.dart';
import '../../component/ProfileSections.dart';
import '../../component/UserInfoPage.dart';

/// A doctor's profile: about text and degree pictures.
class DoctorInfo extends StatelessWidget {
  final String uid;
  final bool isFromProfile;
  const DoctorInfo({super.key, required this.uid, this.isFromProfile = false});

  @override
  Widget build(BuildContext context) {
    return UserInfoPage(
      uid: uid,
      isFromProfile: isFromProfile,
      sectionsBuilder: (doctor) => [
        AboutSection(text: doctor.about ?? ''),
        ImageStrip(title: 'Degrees:', urls: doctor.degrees),
      ],
    );
  }
}
