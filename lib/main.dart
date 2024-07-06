import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:senior/Services/Notification/Notification.dart';
import 'package:senior/Services/auth/auth_gate.dart';
import 'package:senior/Services/auth/auth_services.dart';
import 'package:senior/firebase_options.dart';
import 'package:senior/style/AppColors.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';



List<CameraDescription>? cameras;


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  cameras = await availableCameras();
  final notificationService = NotificationService();
  await notificationService.requestNotificationPermission();
  await notificationService.init();




//change the values in the auth service and run this once afterwards to update new fields to all existing users
 //final auth = AuthService();
 //await auth.addFieldsToExistingUsers();

  runApp(ChangeNotifierProvider(
    create: (context) => AuthService(),
    child: const MyApp(),
  ));
}


//firebase messaging code
/*
FirebaseMessaging.onBackgroundMessage(_firebaseMessageHandler);
Future<void> _firebaseMessageHandler(RemoteMessage message) async{
  await Firebase.initializeApp();
  print("handling message: ${message.messageId}");
}
*/

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Senior nursery',
      theme: ThemeData(
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: AppColors.wt),
          bodyMedium: TextStyle(color: AppColors.wt),
          displayLarge: TextStyle(color: AppColors.wt),
          displayMedium: TextStyle(color: AppColors.wt),
          displaySmall: TextStyle(color: AppColors.wt),
          headlineMedium: TextStyle(color: AppColors.wt),
          headlineSmall: TextStyle(color: AppColors.wt),
          titleLarge: TextStyle(color:AppColors.wt),
        ),
        fontFamily: 'RobotoMono',
        scaffoldBackgroundColor: AppColors.dark,
        appBarTheme: const AppBarTheme(
          iconTheme: IconThemeData(color: AppColors.wt),
          color: AppColors.primary,
          centerTitle: true,
          titleTextStyle: TextStyle(color: AppColors.bt,fontSize:20),
        ),
      ),
      /*
      ///TODO: local notifications for calendar / chat restriction for who are u able to text
        admin : abd@admin.com
        doctor: oudai@doctor.com
        patient: abd@patient.com
       */
      home:  const SafeArea(child: AuthGate()),//supposed to be SafeArea(child: AuthGate());
    );
  }
}
