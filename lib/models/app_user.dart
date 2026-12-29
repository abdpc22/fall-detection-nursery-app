import 'package:cloud_firestore/cloud_firestore.dart';

/// The four kinds of account the app supports.
class Roles {
  Roles._();
  static const admin = 'admin';
  static const doctor = 'doctor';
  static const patient = 'patient';
  static const caretaker = 'caretaker';
  static const all = [doctor, caretaker, patient, admin];

  /// Field on a patient's document that points at this kind of care provider
  /// (null for roles that don't look after patients).
  static String? careField(String role) => switch (role) {
        doctor => 'doctorId',
        caretaker => 'caretakerId',
        _ => null,
      };

  /// Picture shown when a user has not uploaded a profile photo.
  static String defaultAvatar(String role) => switch (role) {
        doctor => 'assets/img/doc2.jpg',
        caretaker => 'assets/img/defaultpic.jpg',
        _ => 'assets/img/ogskel2.png',
      };
}

/// One document of the `users` collection.
///
/// users/{uid}
///   uid, email, displayName, role          – every user
///   photoUrl, profession, about            – optional profile info
///   token                                  – FCM device token
///   degrees: [url]                         – doctors only
///   medicalRecords: [url]                  – patients only
///   doctorId, caretakerId                  – patients only (who looks after them)
///
/// The patient owns the relationship ("my doctor is X"). A doctor's or
/// caretaker's patient list is a query (`where doctorId == me`) instead of a
/// second copy of the data, so the two sides can never disagree.
class AppUser {
  final String uid;
  final String email;
  final String displayName;
  final String role;
  final String? photoUrl;
  final String? profession;
  final String? about;
  final String? doctorId;
  final String? caretakerId;
  final List<String> degrees;
  final List<String> medicalRecords;

  const AppUser({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.role,
    this.photoUrl,
    this.profession,
    this.about,
    this.doctorId,
    this.caretakerId,
    this.degrees = const [],
    this.medicalRecords = const [],
  });

  /// Name to show in the UI (never empty).
  String get name => displayName.isEmpty ? 'No name' : displayName;

  bool get isPatient => role == Roles.patient;

  factory AppUser.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    List<String> list(String key) => List<String>.from(d[key] ?? const []);
    return AppUser(
      uid: doc.id,
      email: d['email'] ?? '',
      displayName: d['displayName'] ?? '',
      role: d['role'] ?? '',
      photoUrl: d['photoUrl'],
      profession: d['profession'],
      about: d['about'],
      doctorId: d['doctorId'],
      caretakerId: d['caretakerId'],
      degrees: list('degrees'),
      medicalRecords: list('medicalRecords'),
    );
  }
}
