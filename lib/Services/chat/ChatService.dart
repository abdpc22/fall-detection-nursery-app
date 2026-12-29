import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../component/Message.dart';
import '../../config/app_config.dart';

/// Sending and receiving chat messages.
///
/// ChatRooms/{roomId}/messages/{messageId}
/// where roomId = both user ids, sorted and joined with "_", so the same two
/// people always share one room no matter who writes first.
class ChatService {
  ChatService({FirebaseAuth? auth, FirebaseFirestore? firestore})
      : _auth = auth ?? FirebaseAuth.instance,
        _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  static String roomId(String uidA, String uidB) => ([uidA, uidB]..sort()).join('_');

  CollectionReference<Map<String, dynamic>> _messages(String otherUid) => _db
      .collection('ChatRooms')
      .doc(roomId(_auth.currentUser!.uid, otherUid))
      .collection('messages');

  Future<void> sendMessage(String receiverId, String text) {
    final me = _auth.currentUser!;
    final msg = Msg(
      senderID: me.uid,
      senderEmail: me.email ?? '',
      receiverID: receiverId,
      message: text,
      timestamp: Timestamp.now(),
    );
    return _messages(receiverId).add(msg.toMap());
  }

  /// Live stream of the newest messages with [otherUid], NEWEST FIRST.
  /// Only the latest [AppConfig.chatMessageLimit] are loaded, not the whole
  /// history. This is the one place a live listener makes sense.
  Stream<List<Msg>> messages(String otherUid) => _messages(otherUid)
      .orderBy('timestamp', descending: true)
      .limit(AppConfig.chatMessageLimit)
      .snapshots()
      .map((snap) => snap.docs.map(Msg.fromDoc).toList());
}
