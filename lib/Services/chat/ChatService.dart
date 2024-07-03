import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:senior/component/Message.dart';

// this is where the send and receive msg code is


class ChatService extends ChangeNotifier {
  // get instance of auth and firestore
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  //send message
  Future<void> SendMessage(String ReceiverID, String msg) async {
    //get curruser info
    final String CurruserID = _auth.currentUser!.uid;
    final String Email = _auth.currentUser!.email.toString();
    final Timestamp timestamp = Timestamp.now();

    //create new msg
    Msg newMessage = Msg(
        senderID: CurruserID,
        senderEmail: Email,
        receiverID: ReceiverID,
        message: msg,
        timestamp: timestamp);

    //construct chatroom for curruser and recieverid (sorted for uniqueness)
    List<String> ids = [CurruserID, ReceiverID];
    ids.sort(); // enusre the chatroom is always the same between the same 2 ppl (dont create a different chatroom depending on which 1 sent the text that day)
    String ChatRoomID =
        ids.join("_"); // combine ids to single string to use as chatroomID

    // add new msg to DB
    //make a new collection called ChatRooms then inside it make another collection "messages" and add the new message to it (in map format cause thats how firebase works)
    await _firestore
        .collection('ChatRooms')
        .doc(ChatRoomID)
        .collection('messages')
        .add(newMessage.toMap());
  }

  //get message
  Stream<QuerySnapshot> getMessages(String UserID, String OtherUserID) {
    // we construct that chat room id from user id (make sure to sort so it matches the send message function above)
    List<String> ids = [UserID, OtherUserID];
    ids.sort();
    String ChatRoomID = ids.join("_");
    // go into firestore in the chatrooms collection find the 1 that has the id we want then get the messages and order them by the timestamp
    return _firestore
        .collection('ChatRooms')
        .doc(ChatRoomID)
        .collection('messages')
        .orderBy("timestamp", descending: false)
        .snapshots();
  }
}
