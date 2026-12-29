import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../../config/app_config.dart';
import '../../models/app_user.dart';
import '../../utils/helpers.dart';

/// The lists of images a user can own, and where they are kept in Storage.
enum UserImages {
  degrees('degrees', 'Degrees'),
  medicalRecords('medicalRecords', 'Medical Records');

  const UserImages(this.field, this.title);

  /// Name of the array field on the user document.
  final String field;
  final String title;

  /// The image list a role keeps (doctors: degrees, patients: records).
  static UserImages? forRole(String role) => switch (role) {
        Roles.doctor => degrees,
        Roles.patient => medicalRecords,
        _ => null,
      };

  List<String> of(AppUser user) => switch (this) {
        UserImages.degrees => user.degrees,
        UserImages.medicalRecords => user.medicalRecords,
      };

  String storagePath(String uid, String fileName) => switch (this) {
        UserImages.degrees => 'degree_images/$uid-$fileName',
        UserImages.medicalRecords => 'medical_records/$uid/$fileName',
      };
}

/// Everything that reads or writes the `users` collection (and the profile
/// pictures / documents in Firebase Storage).
///
/// Every method is a ONE-TIME read (`get()`), not a live snapshot listener.
/// Profile data rarely changes while a screen is open, and listeners on whole
/// collections were the main cause of the app's slowness.
class UserService {
  UserService({FirebaseFirestore? firestore, FirebaseStorage? storage})
      : _db = firestore ?? FirebaseFirestore.instance,
        _storage = storage ?? FirebaseStorage.instance;

  final FirebaseFirestore _db;
  final FirebaseStorage _storage;

  CollectionReference<Map<String, dynamic>> get _users => _db.collection('users');

  // ------------------------------------------------------------------ reads

  Future<AppUser?> getUser(String uid) async {
    final doc = await _users.doc(uid).get();
    return doc.exists ? AppUser.fromDoc(doc) : null;
  }

  /// All users with a given role (e.g. every doctor).
  Future<List<AppUser>> getUsersByRole(String role) async {
    final snap = await _users.where('role', isEqualTo: role).get();
    return snap.docs.map(AppUser.fromDoc).toList();
  }

  /// Fetches several users by id with as few queries as possible
  /// (Firestore only allows 30 ids per `whereIn`, so big lists are chunked).
  Future<List<AppUser>> getUsersByIds(Iterable<String> ids) async {
    final unique = ids.toSet().toList();
    final snaps = await Future.wait(chunked(unique, AppConfig.firestoreWhereInLimit)
        .map((c) => _users.where(FieldPath.documentId, whereIn: c).get()));
    return [
      for (final snap in snaps) ...snap.docs.map(AppUser.fromDoc),
    ];
  }

  /// The patients [viewer] is allowed to see:
  ///  - admin     -> every patient
  ///  - doctor    -> patients whose doctorId is the doctor
  ///  - caretaker -> patients whose caretakerId is the caretaker
  Future<List<AppUser>> getPatientsFor(AppUser? viewer) async {
    if (viewer == null) return [];
    final careField = Roles.careField(viewer.role);
    if (careField == null && viewer.role != Roles.admin) return [];

    var query = _users.where('role', isEqualTo: Roles.patient);
    if (careField != null) query = query.where(careField, isEqualTo: viewer.uid);
    final snap = await query.get();
    return snap.docs.map(AppUser.fromDoc).toList();
  }

  /// People [me] may chat with: a patient talks to their doctor/caretaker,
  /// a doctor talks to their patients.
  Future<List<AppUser>> getChatPartners(AppUser me) async {
    switch (me.role) {
      case Roles.doctor:
        return getPatientsFor(me);
      case Roles.patient:
        return getUsersByIds([
          if (me.doctorId != null) me.doctorId!,
          if (me.caretakerId != null) me.caretakerId!,
        ]);
      default:
        return [];
    }
  }

  // ----------------------------------------------------------------- writes

  Future<void> createUser(AppUser user) =>
      _users.doc(user.uid).set(_newUserData(user));

  /// Only the fields that are passed are written.
  Future<void> updateProfile(
    String uid, {
    String? displayName,
    String? profession,
    String? about,
  }) {
    final data = <String, dynamic>{
      if (displayName != null) 'displayName': displayName,
      if (profession != null) 'profession': profession,
      if (about != null) 'about': about,
    };
    return data.isEmpty ? Future.value() : _users.doc(uid).update(data);
  }

  Future<void> saveFcmToken(String uid, String token) =>
      _users.doc(uid).update({'token': token});

  /// Links a patient to a doctor or caretaker. One write on the patient's
  /// document – the provider's patient list is derived from it by a query.
  Future<void> assignCareProvider(String patientId, AppUser provider) {
    final field = Roles.careField(provider.role) ??
        (throw ArgumentError('${provider.role} cannot look after patients'));
    return _users.doc(patientId).update({field: provider.uid});
  }

  // ---------------------------------------------------------------- storage

  Future<String> uploadProfilePicture(String uid, File image) async {
    var url = await _upload(image, 'user_images/$uid.jpg');
    // Same storage path every time => same URL => Flutter would keep showing
    // the cached old picture. A throw-away query parameter busts that cache.
    url = '$url&v=${DateTime.now().millisecondsSinceEpoch}';
    await _users.doc(uid).update({'photoUrl': url});
    return url;
  }

  /// Uploads [file] and appends its URL to the user's [images] list.
  Future<String> addImage(String uid, UserImages images, File file) async {
    final name = '${DateTime.now().millisecondsSinceEpoch}_${file.uri.pathSegments.last}';
    final url = await _upload(file, images.storagePath(uid, name));
    await _users.doc(uid).update({
      images.field: FieldValue.arrayUnion([url]),
    });
    return url;
  }

  /// Removes the URL from the user's list and deletes the file from Storage.
  Future<void> removeImage(String uid, UserImages images, String url) async {
    await _users.doc(uid).update({
      images.field: FieldValue.arrayRemove([url]),
    });
    try {
      await _storage.refFromURL(url).delete();
    } on FirebaseException {
      // File already gone – nothing else to clean up.
    }
  }

  Future<String> _upload(File file, String path) async {
    final ref = _storage.ref(path);
    await ref.putFile(file);
    return ref.getDownloadURL();
  }

  // ---------------------------------------------------------------- helpers

  /// Only fields that have a value are stored (no pages of `null`s).
  Map<String, dynamic> _newUserData(AppUser u) => {
        'uid': u.uid,
        'email': u.email,
        'displayName': u.displayName,
        'role': u.role,
        if (u.role == Roles.doctor) 'degrees': <String>[],
        if (u.role == Roles.patient) 'medicalRecords': <String>[],
      };
}
