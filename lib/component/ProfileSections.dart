import 'package:flutter/material.dart';
import '../models/app_user.dart';
import '../style/AppColors.dart';
import 'UserAvatar.dart';

/// Big avatar on the left, name + profession on the right.
class ProfileHeader extends StatelessWidget {
  final AppUser user;
  const ProfileHeader({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 15),
          child: UserAvatar.of(user, radius: 70),
        ),
        Column(
          children: [
            Text(user.name, style: const TextStyle(color: AppColors.txt, fontSize: 20)),
            const SizedBox(height: 5),
            Text(
              user.profession ?? 'No profession',
              style: const TextStyle(color: AppColors.txt, fontSize: 16),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ],
    );
  }
}

/// "About :" title followed by a rounded text box.
class AboutSection extends StatelessWidget {
  final String text;
  const AboutSection({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SectionTitle('About :'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Container(
            constraints: const BoxConstraints(minWidth: double.infinity, minHeight: 150),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: Colors.white10,
            ),
            child: Text(text, style: const TextStyle(fontSize: 20)),
          ),
        ),
      ],
    );
  }
}

/// Title followed by a horizontally scrolling row of network images
/// (degrees, medical records...).
class ImageStrip extends StatelessWidget {
  final String title;
  final List<String> urls;
  const ImageStrip({super.key, required this.title, required this.urls});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SectionTitle(title),
        Container(
          height: 200,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: urls.length,
            itemBuilder: (context, index) => Padding(
              padding: const EdgeInsets.all(8),
              child: Image.network(
                urls[index],
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const Icon(Icons.error, color: Colors.red),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String text;
  const SectionTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.topLeft,
        child: Text(text, style: const TextStyle(fontSize: 20)),
      );
}
