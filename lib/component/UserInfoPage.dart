import '../utils/helpers.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/app_user.dart';
import '../pages/EditProfilePage.dart';
import '../Services/user/user_service.dart';
import '../style/AppColors.dart';
import 'ProfileSections.dart';

/// Shared "info page" used for doctors, caretakers and patients.
/// It loads the user once, shows the [ProfileHeader] and then whatever
/// role-specific [sectionsBuilder] returns (about box, degrees, records...).
class UserInfoPage extends StatefulWidget {
  final String uid;

  /// True when opened from the user's own profile tab: shows the edit button.
  final bool isFromProfile;

  /// Extra buttons in the app bar (e.g. "add event" for doctors).
  final List<Widget> actions;

  final List<Widget> Function(AppUser user) sectionsBuilder;

  const UserInfoPage({
    super.key,
    required this.uid,
    required this.isFromProfile,
    required this.sectionsBuilder,
    this.actions = const [],
  });

  @override
  State<UserInfoPage> createState() => _UserInfoPageState();
}

class _UserInfoPageState extends State<UserInfoPage> {
  late Future<AppUser?> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  // The future lives in the state so rebuilds don't hit Firestore again.
  Future<AppUser?> _load() => context.read<UserService>().getUser(widget.uid);

  Future<void> _edit() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EditProfilePage(uid: widget.uid)),
    );
    if (mounted) setState(() => _future = _load());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Info Page'),
        actions: [
          ...widget.actions,
          if (widget.isFromProfile)
            IconButton(onPressed: _edit, icon: const Icon(Icons.edit)),
        ],
      ),
      body: FutureBuilder<AppUser?>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingView();
          }
          if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}'));
          final user = snapshot.data;
          if (user == null) return const Center(child: Text('No data found'));

          return SingleChildScrollView(
            child: Column(
              children: [
                ProfileHeader(user: user),
                const Divider(thickness: 2, color: AppColors.primary),
                const SizedBox(height: 10),
                ...widget.sectionsBuilder(user),
              ],
            ),
          );
        },
      ),
    );
  }
}
