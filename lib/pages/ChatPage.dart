import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../style/AppColors.dart';
import 'DmPage.dart';


final FirebaseAuth _auth = FirebaseAuth.instance;

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildUserList(),
    );
  }
}
//builds a list of users except the logged in users
Widget _buildUserList() {
  return StreamBuilder<QuerySnapshot>(
      // get data from firebase from the collection called users
      stream: FirebaseFirestore.instance.collection('users').snapshots(),
      builder: (context, snapshot) {
        if(snapshot.hasError){return const Text('error');}
        if(snapshot.connectionState == ConnectionState.waiting){
          return const Text('loading..');
        }
        return ListView(
          //return the list of all the users in the collection 'users' and if the list is empty return text empty
          children: snapshot.data?.docs.map<Widget>((doc) => _buildUserListItem(context,doc)).toList() ?? [ const Text('empty list',style: TextStyle(color: Colors.white , fontSize: 40),)],
        );
      },
  );
}

Widget _buildUserListItem(BuildContext context ,DocumentSnapshot doc) {
  Map<String,dynamic> data = doc.data()! as Map<String , dynamic>;
  if(_auth.currentUser!.email != data['email']){
    return GestureDetector(
      onTap: (){
             Navigator.push(context,MaterialPageRoute(builder: (context) => DmPage(displayName: data['displayName'], receiver_id: data['uid'],),));
          },
      child: Container(
        decoration: BoxDecoration(
            color: AppColors.primary, borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.only(top: 30, left: 25,right: 25),
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            ///once u get the custom pic working u put it here
            //Image.network(data[''])
            const Icon(
              Icons.person,
              color: AppColors.wt,
            ),
            const SizedBox(width: 5,),
            Text(
              data['displayName'] ?? 'name not found',
              style: const TextStyle(color: AppColors.wt),
            ),
          ],
        ),
      ),
    );
    // return ListTile(
    //   title:Text(data['displayName'] ?? 'name not found',style: const TextStyle(color: Colors.white),) ,
    //   onTap: (){
    //     Navigator.push(context,MaterialPageRoute(builder: (context) => DmPage(displayName: data['displayName'], receiver_id: data['uid'],),));
    //   },
    // );
  }
  return const SizedBox(height: 1,);
}

