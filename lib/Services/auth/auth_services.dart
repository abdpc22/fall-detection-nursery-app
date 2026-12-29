import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import '../../models/app_user.dart';
import '../user/user_service.dart';

/// Login state + the signed-in user's profile.
///
/// The profile (name, role, photo, doctorId...) is loaded ONCE when the auth
/// state changes and cached in [profile]. Screens read it from here instead of
/// each fetching `users/{uid}` again (the old code did that on every rebuild).
class AuthService extends ChangeNotifier {
  AuthService({FirebaseAuth? auth, UserService? users})
      : _auth = auth ?? FirebaseAuth.instance,
        _users = users ?? UserService() {
    _subscription = _auth.authStateChanges().listen(_onAuthChanged);
  }

  final FirebaseAuth _auth;
  final UserService _users;
  late final StreamSubscription<User?> _subscription;

  AppUser? _profile;
  bool _loading = true;

  /// While signing up, the Firestore document doesn't exist yet when Firebase
  /// announces the new login – this flag stops the listener loading too early.
  bool _creatingAccount = false;

  User? get currentUser => _auth.currentUser;
  AppUser? get profile => _profile;
  String? get role => _profile?.role;

  /// True until we know whether someone is signed in (and who).
  bool get isLoading => _loading;
  bool get isSignedIn => _auth.currentUser != null;

  Future<void> _onAuthChanged(User? user) async {
    if (_creatingAccount) return;
    if (user == null) {
      _profile = null;
    } else {
      await refreshProfile(notify: false);
    }
    _loading = false;
    notifyListeners();
  }

  /// Re-reads the signed-in user's document (call after editing the profile).
  Future<void> refreshProfile({bool notify = true}) async {
    final user = _auth.currentUser;
    try {
      _profile = user == null ? null : await _users.getUser(user.uid);
    } catch (e) {
      debugPrint('Could not load profile: $e');
      _profile = null;
    }
    if (notify) notifyListeners();
  }

  // ------------------------------------------------------------- sign in/out

  Future<void> signInWithEmailPassword(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      throw Exception(e.code);
    }
    unawaited(_registerFcmToken());
  }

  /// Self sign-up (always creates a patient unless [role] says otherwise).
  Future<void> signUpWithEmailPassword(
    String email,
    String password,
    String displayName, {
    String role = Roles.patient,
  }) async {
    _creatingAccount = true;
    try {
      _profile = await _createAccount(_auth, email, password, displayName, role);
    } finally {
      _creatingAccount = false;
    }
    _loading = false;
    notifyListeners();
    unawaited(_registerFcmToken());
  }

  /// Lets an admin create an account WITHOUT being signed out: the new user is
  /// created through a temporary second Firebase app instance.
  Future<void> adminCreateUser(
    String email,
    String password,
    String displayName, {
    required String role,
  }) async {
    final secondaryApp = await Firebase.initializeApp(
      name: 'SecondaryApp',
      options: Firebase.app().options,
    );
    try {
      final secondaryAuth = FirebaseAuth.instanceFor(app: secondaryApp);
      await _createAccount(secondaryAuth, email, password, displayName, role);
      await secondaryAuth.signOut();
    } finally {
      await secondaryApp.delete();
    }
  }

  /// Creates the Firebase login on [auth] and the matching `users` document.
  Future<AppUser> _createAccount(
    FirebaseAuth auth,
    String email,
    String password,
    String displayName,
    String role,
  ) async {
    try {
      final credential = await auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      await credential.user?.updateDisplayName(displayName);
      final user = AppUser(
        uid: credential.user!.uid,
        email: email,
        displayName: displayName,
        role: role,
      );
      await _users.createUser(user);
      return user;
    } on FirebaseAuthException catch (e) {
      throw Exception(e.code);
    }
  }

  Future<void> logout() => _auth.signOut();

  // --------------------------------------------------------------------- FCM

  /// Stores this device's push token on the user document so a server (e.g. a
  /// Cloud Function) could send push notifications later. Failure is ignored –
  /// emulators without Google Play services can't get a token.
  Future<void> _registerFcmToken() async {
    try {
      final messaging = FirebaseMessaging.instance;
      final settings = await messaging.requestPermission();
      if (settings.authorizationStatus != AuthorizationStatus.authorized) return;
      final token = await messaging.getToken();
      final uid = _auth.currentUser?.uid;
      if (token != null && uid != null) await _users.saveFcmToken(uid, token);
    } catch (e) {
      debugPrint('FCM token registration skipped: $e');
    }
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
