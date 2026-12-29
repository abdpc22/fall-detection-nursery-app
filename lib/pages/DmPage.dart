import '../utils/helpers.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../Services/auth/auth_services.dart';
import '../Services/chat/ChatService.dart';
import '../component/ChatBubble.dart';
import '../component/Message.dart';
import '../component/MyTextField.dart';
import '../style/AppColors.dart';
import 'VideoCallScreen.dart';

/// One-to-one conversation with [receiverId].
class DmPage extends StatefulWidget {
  final String receiverId;
  final String displayName;
  const DmPage({super.key, required this.receiverId, required this.displayName});

  @override
  State<DmPage> createState() => _DmPageState();
}

class _DmPageState extends State<DmPage> {
  final _messageController = TextEditingController();
  late final ChatService _chat = context.read<ChatService>();
  late final String _myUid = context.read<AuthService>().currentUser!.uid;

  // Created once so rebuilds (e.g. keyboard opening) don't re-subscribe.
  late final Stream<List<Msg>> _messages = _chat.messages(widget.receiverId);

  Future<void> _send() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;
    _messageController.clear();
    await _chat.sendMessage(widget.receiverId, text);
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.displayName,
          style: const TextStyle(letterSpacing: 1, fontSize: 24),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.video_call),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const VideoCallScreen()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(child: _buildMessageList()),
          _buildMessageInput(),
        ],
      ),
    );
  }

  Widget _buildMessageList() {
    return StreamBuilder<List<Msg>>(
      stream: _messages,
      builder: (context, snapshot) {
        if (snapshot.hasError) return const Center(child: Text('Error'));
        if (!snapshot.hasData) return const LoadingView();
        final messages = snapshot.data!; // newest first
        return ListView.builder(
          reverse: true, // newest message sits at the bottom
          itemCount: messages.length,
          itemBuilder: (context, i) => _buildMessageItem(messages[i]),
        );
      },
    );
  }

  Widget _buildMessageItem(Msg msg) {
    final isMine = msg.senderID == _myUid;
    return Container(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
        child: Column(
          crossAxisAlignment: isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 15),
            ChatBubble(
              message: msg.message,
              color: isMine ? Colors.blue : Colors.grey.shade800,
            ),
            const SizedBox(height: 8),
            Text(
              DateFormat('h:mm a').format(msg.timestamp.toDate()),
              style: const TextStyle(fontSize: 18, color: AppColors.wt),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageInput() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: MyTextField(
              controller: _messageController,
              hintText: 'Send a message',
              obscureText: false,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 10),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(50),
                color: AppColors.bt,
              ),
              child: IconButton(
                onPressed: _send,
                icon: const Icon(Icons.send_sharp, color: AppColors.dark),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
