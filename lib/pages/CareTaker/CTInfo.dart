import 'package:flutter/material.dart';
import '../../component/UserInfoPage.dart';

/// A caretaker's profile (just the header: picture, name, profession).
class CTInfo extends StatelessWidget {
  final String uid;
  final bool isFromProfile;
  const CTInfo({super.key, required this.uid, this.isFromProfile = false});

  @override
  Widget build(BuildContext context) {
    return UserInfoPage(
      uid: uid,
      isFromProfile: isFromProfile,
      sectionsBuilder: (_) => const [],
    );
  }
}
