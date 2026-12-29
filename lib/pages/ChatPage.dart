import '../utils/helpers.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../Services/auth/auth_services.dart';
import '../Services/user/user_service.dart';
import '../component/UserAvatar.dart';
import '../models/app_user.dart';
import '../style/AppColors.dart';
import 'DmPage.dart';

/// Who can I talk to? (patient -> their doctor/caretaker, doctor -> patients)
/// The list is fetched once; only the open conversation is a live stream.
class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  late final Future<List<AppUser>> _partners = _loadPartners();

  Future<List<AppUser>> _loadPartners() {
    final me = context.read<AuthService>().profile;
    return me == null ? Future.value([]) : context.read<UserService>().getChatPartners(me);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Chat Page'), centerTitle: true),
      body: FutureBuilder<List<AppUser>>(
        future: _partners,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingView();
          }
          if (snapshot.hasError) return const Center(child: Text('Error'));
          final partners = snapshot.data ?? [];
          if (partners.isEmpty) return const Center(child: Text('No one to chat with yet'));
          return ListView(children: [for (final u in partners) _tile(context, u)]);
        },
      ),
    );
  }

  Widget _tile(BuildContext context, AppUser user) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => DmPage(receiverId: user.uid, displayName: user.name),
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(12),
        ),
        margin: const EdgeInsets.only(top: 30, left: 25, right: 25),
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            UserAvatar.of(user, radius: 16),
            const SizedBox(width: 10),
            Text(user.name, style: const TextStyle(color: AppColors.wt)),
          ],
        ),
      ),
    );
  }
}
