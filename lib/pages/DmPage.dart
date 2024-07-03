import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:senior/component/ChatBubble.dart';
import 'package:senior/component/MyTextField.dart';
import 'package:intl/intl.dart'; // only for timestamp mod
import 'package:senior/pages/VideoCallScreen.dart';
import 'package:senior/style/AppColors.dart';
import '../Services/chat/ChatService.dart';

class DmPage extends StatefulWidget {
  final String receiver_id;
  final String displayName;
  const DmPage(
      {super.key, required this.receiver_id, required this.displayName});

  @override
  State<DmPage> createState() => _DmPageState();
}

class _DmPageState extends State<DmPage> {
  final TextEditingController messagec = TextEditingController();
  final ChatService service = ChatService();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  void SendMessages() async {
    //only send if theres something to send
    if (messagec.text.isNotEmpty) {
      await service.SendMessage(widget.receiver_id, messagec.text);
      //clear controller after msg is sent
      messagec.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.displayName,
          style: const TextStyle(
            letterSpacing: 1,
            fontSize: 24,
          ),
        ),

        ///widget.displayName.tostring() if it stops working
        centerTitle: true,
        actions: [IconButton(onPressed:() => Navigator.of(context).push(MaterialPageRoute(builder: (context) => const VideoCallScreen(),)), icon: const Icon(Icons.video_call))],
      ),
      body: Column(
        children: [
          //messages
          Expanded(
            child: _BuildMessageList(),
          ),

          //text field for inputs
          _BuildMessageInput(),
        ],
      ),
    );
  }

// the whole list of messages
  Widget _BuildMessageList() {
    return StreamBuilder(
      stream: service.getMessages(
        widget.receiver_id,
        _auth.currentUser!.uid,
      ),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Text('Error');
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Text('loading..');
        }
        return ListView(
          // go to the documents in firebase/ read them as a map/get the item from each doc and add it to the list of messages
          children: snapshot.data!.docs
              .map((document) => _BuildMessageItem(document))
              .toList(),
        );
      },
    );
  }

//the Messages themselves
  Widget _BuildMessageItem(DocumentSnapshot doc) {
    //this is how u access the data inside of the firebase doc
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    var alignment = (data['senderID'] == _auth.currentUser!.uid)
        ? Alignment.centerRight
        : Alignment.centerLeft;
    //so timestamp doesnt show time in nano seconds
    DateTime timestamp = data['timestamp'].toDate();
    String formattedtime = DateFormat('h:mm a').format(timestamp);
    return Container(
      alignment: alignment,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
        child: Column(
          crossAxisAlignment: (data['senderID'] == _auth.currentUser!.uid)
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 15),
            ChatBubble(
                message: data['message'],
                color: (data['senderID'] == _auth.currentUser!.uid)
                    ? Colors.blue
                    : Colors.grey.shade800),
            const SizedBox(height: 8),
            Text(
              formattedtime,
              style: const TextStyle(fontSize: 18, color: AppColors.wt),
            ),
          ],
        ),
      ),
    );
  }

//the text field we write in
  Widget _BuildMessageInput() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: MyTextField(
              controller: messagec,
              hintText: 'Send a message',
              obscureText: false,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 10.0),
            child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(50),
                  color: AppColors.bt,
                ),
                child: IconButton(
                    onPressed: SendMessages,
                    icon: const Icon(
                      Icons.send_sharp,
                      color: AppColors.dark,
                    ))),
          )
        ],
      ),
    );
  }
}
