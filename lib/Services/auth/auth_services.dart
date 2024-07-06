import 'dart:convert';
import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;

import '../../component/Event.dart';

const serverkey = '''''';


class AuthService extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  User? get currentUser {
    return _auth.currentUser;
  }


  Future<void> updateUserToken(String token) async {
    final user = _auth.currentUser;
    if (user != null) {
      await _firestore.collection('users').doc(user.uid).update({
        'token': token,
      });
    }
  }

  // Add this method to initialize Firebase Messaging
  void initializeFCM() async {
    FirebaseMessaging messaging = FirebaseMessaging.instance;

    // Request permissions if needed
    NotificationSettings settings = await messaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: true,
      provisional: false,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      print('User granted permission');
      // Get the token each time the application loads
      String? token = await messaging.getToken();
      if (token != null) {
        updateUserToken(token);
      }

      // Subscribe to topic (optional)
      //await messaging.subscribeToTopic('events'); // how to do topics if need be
    } else {
      print('User declined or has not accepted permission');
    }
  }

  // Sign in
  Future<UserCredential> signInWithEmailPassword(String email, String password) async {
    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      await _firestore.collection("users").doc(userCredential.user!.uid).set(
        {
          'uid': userCredential.user!.uid,
          'email': userCredential.user!.email,
        }, SetOptions(merge: true),
      );
      initializeFCM();
      return userCredential;
    } on FirebaseException catch (e) {
      throw Exception(e.code);
    }
  }

  // Sign up
  Future<UserCredential> signUpWithEmailPassword(String email, String password, String displayName, {String role = 'patient'}) async {
    try {
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(email: email, password: password);
      await userCredential.user?.updateDisplayName(displayName);

      Map<String, dynamic> userData = {
        'uid': userCredential.user!.uid,
        'email': userCredential.user!.email,
        'displayName': displayName,
        "role": role,
        'profession': null,
        'medicalRecords': null,
        'photoUrl': null,  // Add this line
        'degree': null,// Add this line
        'about': null,
        'supervising':null,
        'assignedDoctor':null,
        'token': null
      };
      await _firestore.collection("users").doc(userCredential.user!.uid).set(userData, SetOptions(merge: true));

      initializeFCM();
      return userCredential;
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<void> adminCreateUserWithEmailPassword(String email, String password, String displayName, {String role = 'patient'}) async {
    FirebaseApp secondaryApp;
    try {
      // Initialize secondary app
      secondaryApp = await Firebase.initializeApp(
        name: 'SecondaryApp',
        options: Firebase.app().options,
      );

      FirebaseAuth secondaryAuth = FirebaseAuth.instanceFor(app: secondaryApp);

      // Create user with secondary app
      UserCredential userCredential = await secondaryAuth.createUserWithEmailAndPassword(email: email, password: password);
      await userCredential.user?.updateDisplayName(displayName);

      // Save user data to Firestore
      Map<String, dynamic> userData = {
        'uid': userCredential.user!.uid,
        'email': userCredential.user!.email,
        'displayName': displayName,
        "role": role,
        'profession': null,
        'medicalRecords': null,
        'photoUrl': null,  //pfp
        'degree': null,
        'about' :null,
        'supervising':null,
        'assignedDoctor':null,
        'token': null
      };

      await _firestore.collection("users").doc(userCredential.user!.uid).set(userData, SetOptions(merge: true));

      // Sign out from the secondary app to avoid session interference
      await secondaryAuth.signOut();
      await secondaryApp.delete();

      // Notify listeners of changes
      notifyListeners();
    } catch (e) {
      if (Firebase.apps.any((app) => app.name == 'SecondaryApp')) {
        await Firebase.app('SecondaryApp').delete();
      }
      throw Exception(e);
    }
  }

  // Update user photo URL
  Future<void> updateUserphotoUrl(String uid, String photoUrl) async {
    await _firestore.collection('users').doc(uid).update({
      'photoUrl': photoUrl,
    });
  }

  // Upload profile picture
  Future<void> uploadProfilePicture(File image) async {
    final user = _auth.currentUser;
    if (user != null) {
      final ref = _storage.ref().child('user_images').child('${user.uid}.jpg');
      await ref.putFile(image);
      final url = await ref.getDownloadURL();
      await user.updatePhotoURL(url);
      await updateUserphotoUrl(user.uid, url);
    }
  }

  // Update profession
  Future<void> updateProfession(String uid, String profession) async {
    await _firestore.collection('users').doc(uid).update({
      'profession': profession,
    });
  }

  // Update medical records
  Future<void> updateMedicalRecords(String uid, List<File> medicalRecords) async {
    List<String> medicalRecordsURLs = [];
    for (File file in medicalRecords) {
      String filePath = 'medical_records/$uid/${file.path.split('/').last}';
      String fileURL = await uploadFile(file, filePath);
      medicalRecordsURLs.add(fileURL);
    }

    await _firestore.collection('users').doc(uid).update({
      'medicalRecords': FieldValue.arrayUnion(medicalRecordsURLs),
    });
  }

  Future<String> uploadFile(File file, String path) async {
    try {
      FirebaseStorage storage = FirebaseStorage.instance;
      Reference ref = storage.ref().child(path);
      UploadTask uploadTask = ref.putFile(file);
      TaskSnapshot taskSnapshot = await uploadTask;
      String downloadURL = await taskSnapshot.ref.getDownloadURL();
      return downloadURL;
    } catch (e) {
      throw Exception('Error uploading file: $e');
    }
  }

  // Logout
  Future<void> logout() async {
    await _auth.signOut();
  }

  // Get user document from Firestore
  Future<DocumentSnapshot> getUserDocument(String uid) async {
    try {
      DocumentSnapshot userDoc = await _firestore.collection('users').doc(uid).get();
      return userDoc;
    } catch (e) {
      throw Exception('Error getting user document: $e');
    }
  }

  // Add fields to existing users
  Future<void> addFieldsToExistingUsers() async {
    final QuerySnapshot querySnapshot = await _firestore.collection('users').get();
    for (QueryDocumentSnapshot doc in querySnapshot.docs) {
      await _firestore.collection('users').doc(doc.id).set({
        'medicine': null
      }, SetOptions(merge: true));
    }
  }

  // Update user display name
  Future<void> updateUserName(String uid, String displayName) async {
    await _firestore.collection('users').doc(uid).update({
      'displayName': displayName,
    });
    await currentUser?.updateDisplayName(displayName);
  }

// Update user profession
  Future<void> updateUserProfession(String uid, String profession) async {
    await _firestore.collection('users').doc(uid).update({
      'profession': profession,
    });
  }

// Update user about
  Future<void> updateUserAbout(String uid, String about) async {
    await _firestore.collection('users').doc(uid).update({
      'about': about,
    });
  }
// Upload degree picture
  Future<void> uploadDegreePicture(File image, String uid) async {
    final ref = _storage.ref().child('degree_images').child('$uid-${image.path.split('/').last}');
    await ref.putFile(image);
    final url = await ref.getDownloadURL();
    await _firestore.collection('users').doc(uid).update({
      'degree': FieldValue.arrayUnion([url]),
    });
  }
  // Delete degree picture
  Future<void> deleteDegreePicture(String uid, String url) async {
    final ref = _storage.refFromURL(url);
    await ref.delete();
    await _firestore.collection('users').doc(uid).update({
      'degree': FieldValue.arrayRemove([url]),
    });
  }

  Future<void> assignPatientToDoctor(String patientUid, String doctorUid) async {
    final patientDoc = _firestore.collection('users').doc(patientUid);
    final doctorDoc = _firestore.collection('users').doc(doctorUid);

    await _firestore.runTransaction((transaction) async {
      final patientSnapshot = await transaction.get(patientDoc);
      final doctorSnapshot = await transaction.get(doctorDoc);

      if (!patientSnapshot.exists || !doctorSnapshot.exists) {
        throw Exception('Patient or doctor does not exist');
      }

      transaction.update(patientDoc, {'assignedDoctor': doctorUid});
      transaction.update(doctorDoc, {'supervising': FieldValue.arrayUnion([patientUid])});
    });
  }

  Future<QuerySnapshot> getDoctors() async {
    return await _firestore.collection('users')
        .where('role', isEqualTo: 'doctor')
        .get();
  }
  // for doc giving patient medicine
  Future<String?> getCurrentUserRole() async {
    User? user = _auth.currentUser;
    if (user != null) {
      DocumentSnapshot userDoc = await _firestore.collection('users').doc(user.uid).get();
      return userDoc.get('role');
    }
    return null;
  }

  Future<List<String>?> getSupervisedPatients(String doctorUid) async {
    DocumentSnapshot doctorDoc = await _firestore.collection('users').doc(doctorUid).get();
    if (doctorDoc.exists) {
      List<String> supervising = List<String>.from(doctorDoc.get('supervising') ?? []);
      return supervising;
    }
    return null;
  }

  Future<void> sendNotification(String title, String body, String token) async {
    const String serverToken = serverkey;
    await http.post(
      Uri.parse('https://fcm.googleapis.com/fcm/send'),
      headers: <String, String>{
        'Content-Type': 'application/json',
        'Authorization': 'key=$serverToken',
      },
      body: constructFCMPayload(token, title, body),
    );
  }

  String constructFCMPayload(String token, String title, String body) {
    return jsonEncode({
      'to': token,
      'notification': {
        'title': title,
        'body': body,
      },
    });
  }

  Future<void> createEvent(Map<String, dynamic> eventData) async {
    final eventRef = _firestore.collection('events').doc();
    await eventRef.set(eventData);

    // Send notification to users
    QuerySnapshot usersSnapshot = await _firestore.collection('users')
        .where('role', isEqualTo: 'patient')
        .get();
    for (var user in usersSnapshot.docs) {
      String? token = user.get('token');
      if (token != null) {
        await sendNotification('New Event Created', 'An event has been created by your doctor.', token);
      }
    }
  }

  Future<void> updateEvent(String eventId, Map<String, dynamic> eventData) async {
    final eventRef = _firestore.collection('events').doc(eventId);
    await eventRef.update(eventData);

    // Send notification to users
    QuerySnapshot usersSnapshot = await _firestore.collection('users')
        .where('role', isEqualTo: 'patient')
        .get();
    for (var user in usersSnapshot.docs) {
      String? token = user.get('token');
      if (token != null) {
        await sendNotification('Event Updated', 'An event has been updated by your doctor.', token);
      }
    }
  }

  Future<Map<DateTime, List<Event>>> getEventsForUsers(List<String> userUids) async {
    Map<DateTime, List<Event>> events = {};

    for (String uid in userUids) {
      QuerySnapshot snapshot = await _firestore.collection('events')
          .where('userUid', isEqualTo: uid)
          .get();

      for (var doc in snapshot.docs) {
        DateTime eventDate = (doc['startTime'] as Timestamp).toDate();
        DateTime eventDay = DateTime(eventDate.year, eventDate.month, eventDate.day);

        events.putIfAbsent(eventDay, () => []);
        events[eventDay]!.add(Event.fromDocument(doc));
      }
    }

    return events;
  }

  Future<Map<DateTime, List<Event>>> getEventsForDay(Timestamp dayStart, Timestamp dayEnd, List<String> userUids) async {
    Map<DateTime, List<Event>> events = {};

    for (String uid in userUids) {
      QuerySnapshot snapshot = await _firestore.collection('events')
          .where('userUid', isEqualTo: uid)
          .where('startTime', isGreaterThanOrEqualTo: dayStart)
          .where('endTime', isLessThanOrEqualTo: dayEnd)
          .get();

      for (var doc in snapshot.docs) {
        DateTime eventDate = (doc['startTime'] as Timestamp).toDate();
        DateTime eventDay = DateTime(eventDate.year, eventDate.month, eventDate.day);

        events.putIfAbsent(eventDay, () => []);
        events[eventDay]!.add(Event.fromDocument(doc));
      }
    }

    return events;
  }

  Future<DocumentReference?> findEventByDetails(Event event) async {
    QuerySnapshot snapshot = await _firestore.collection('events')
        .where('title', isEqualTo: event.title)
        .where('description', isEqualTo: event.description)
        .where('startTime', isEqualTo: Timestamp.fromDate(event.startTime))
        .where('endTime', isEqualTo: Timestamp.fromDate(event.endTime))
        .get();

    if (snapshot.docs.isNotEmpty) {
      return snapshot.docs.first.reference;
    }

    return null;
  }
}