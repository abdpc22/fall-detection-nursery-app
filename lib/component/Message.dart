import 'package:cloud_firestore/cloud_firestore.dart';

/// One chat message.
///
/// ChatRooms/{userA_userB (sorted)}/messages/{messageId}
///   senderID, senderEmail, receiverID, message, timestamp
class Msg {
  final String senderID;
  final String senderEmail;
  final String receiverID;
  final String message;
  final Timestamp timestamp;

  Msg({
    required this.senderID,
    required this.senderEmail,
    required this.receiverID,
    required this.message,
    required this.timestamp,
  });

  factory Msg.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    return Msg(
      senderID: d['senderID'],
      senderEmail: d['senderEmail'] ?? '',
      receiverID: d['receiverID'] ?? d['reciverID'] ?? '', // old docs had a typo
      message: d['message'] ?? '',
      // A just-sent message has no server timestamp for a split second.
      timestamp: d['timestamp'] ?? Timestamp.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'senderID': senderID,
        'senderEmail': senderEmail,
        'receiverID': receiverID,
        'message': message,
        'timestamp': timestamp,
      };
}
