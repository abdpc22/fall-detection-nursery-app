import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../style/AppColors.dart';
import 'DmPage.dart';

final FirebaseAuth _auth = FirebaseAuth.instance;

class ChatPage extends StatefulWidget {
  final String role;
  const ChatPage({super.key, required this.role});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Chat Page'), centerTitle: true),
      body: _buildUserList(),
    );
  }

  Widget _buildUserList() {
    return StreamBuilder<DocumentSnapshot>(
      // Get the current user's document from the 'users' collection
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(_auth.currentUser!.uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Text('Error');
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Text('Loading...');
        }

        // Retrieve the current user's data
        Map<String, dynamic> userData = snapshot.data!.data() as Map<String, dynamic>;

        // Determine the field to filter by based on the role
        String filterField = widget.role == "doctor" ? "supervising" : "assignedDoctor";

        // Get the list of uids to filter, ensure it is a list
        List<dynamic> filteredUIDs = [];
        if (userData[filterField] != null) {
          if (userData[filterField] is String) {
            filteredUIDs = [userData[filterField]];
          } else if (userData[filterField] is List) {
            filteredUIDs = userData[filterField];
          }
        }

        return StreamBuilder<QuerySnapshot>(
          // Get data from Firestore from the collection called 'users'
          stream: FirebaseFirestore.instance.collection('users').snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Text('Error');
            }
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Text('Loading...');
            }
            return ListView(
              // Return the list of all the users in the collection 'users' and if the list is empty return text empty
              children: snapshot.data?.docs
                  .where((doc) => filteredUIDs.contains(doc.id))
                  .map<Widget>((doc) => _buildUserListItem(context, doc))
                  .toList() ??
                  [const Text('Empty list', style: TextStyle(color: Colors.white, fontSize: 40))],
            );
          },
        );
      },
    );
  }

  Widget _buildUserListItem(BuildContext context, DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data()! as Map<String, dynamic>;
    if (_auth.currentUser!.email != data['email']) {
      return GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DmPage(
                displayName: data['displayName'],
                receiver_id: data['uid'],
              ),
            ),
          );
        },
        child: Container(
          decoration: BoxDecoration(
              color: AppColors.primary, borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.only(top: 30, left: 25, right: 25),
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              const Icon(
                Icons.person,
                color: AppColors.wt,
              ),
              const SizedBox(width: 5),
              Text(
                data['displayName'] ?? 'Name not found',
                style: const TextStyle(color: AppColors.wt),
              ),
            ],
          ),
        ),
      );
    }
    return const SizedBox(height: 1);
  }
}
