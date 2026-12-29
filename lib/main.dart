import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:senior/Services/Notification/Notification.dart';
import 'package:senior/Services/auth/auth_gate.dart';
import 'package:senior/Services/auth/auth_services.dart';
import 'package:senior/Services/chat/ChatService.dart';
import 'package:senior/Services/event/event_service.dart';
import 'package:senior/Services/user/user_service.dart';
import 'package:senior/firebase_options.dart';
import 'package:senior/style/AppColors.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:senior/Services/migration/schema_migration.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // ONE-TIME: converts an existing database to the new layout. Uncomment, run
  // the app once, then comment it out again (details in schema_migration.dart).
  // await SchemaMigration(FirebaseFirestore.instance).run();

  runApp(const AppProviders(child: MyApp()));

  // Asked after the first frame so a permission dialog can't delay start-up.
  NotificationService().requestNotificationPermission().catchError((Object e) {
    debugPrint('Notification permission unavailable on this platform: $e');
  });
}

/// Services every screen can reach with `context.read<...>()`.
/// They are created once, so there is one Firestore helper per kind of data
/// instead of a new one in every widget.
class AppProviders extends StatelessWidget {
  final Widget child;
  const AppProviders({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<UserService>(create: (_) => UserService()),
        Provider<EventService>(create: (_) => EventService()),
        Provider<ChatService>(create: (_) => ChatService()),
        ChangeNotifierProvider<AuthService>(
          create: (context) => AuthService(users: context.read<UserService>()),
        ),
      ],
      child: child,
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    const light = TextStyle(color: AppColors.wt);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Senior nursery',
      theme: ThemeData(
        textTheme: const TextTheme(
          bodyLarge: light,
          bodyMedium: light,
          displayLarge: light,
          displayMedium: light,
          displaySmall: light,
          headlineMedium: light,
          headlineSmall: light,
          titleLarge: light,
        ),
        fontFamily: 'RobotoMono',
        scaffoldBackgroundColor: AppColors.dark,
        appBarTheme: const AppBarTheme(
          iconTheme: IconThemeData(color: AppColors.wt),
          backgroundColor: AppColors.primary,
          centerTitle: true,
          titleTextStyle: TextStyle(color: AppColors.bt, fontSize: 20),
        ),
      ),
      home: const SafeArea(child: AuthGate()),
    );
  }
}
