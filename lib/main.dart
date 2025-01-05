import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:swe2/loading_page.dart';
import 'screens/authentication/signin.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  FirebaseAuth auth = FirebaseAuth.instance;
  User? user = auth.currentUser;

  // Obtain push notification permissions
  final messaging = FirebaseMessaging.instance;
  final settings = await messaging.requestPermission(
    alert: true,
    announcement: false,
    badge: true,
    carPlay: false,
    criticalAlert: false,
    provisional: false,
    sound: true,
  );

  //to debug purpose on authorization
  if (kDebugMode) {
    print('Permission granted: ${settings.authorizationStatus}');
  }

  // Handle token asynchronously while running the app
  //debug print of user
  print("user is:");
  print(user);

  //call app method
  runApp(MyApp(user: user));
}

//App initialization with current user param
class MyApp extends StatelessWidget {
  User? user;

  MyApp({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Students & Companies',
      theme: ThemeData(
        primarySwatch: Colors.orange,
        primaryColor: Colors.white,
      ),
      //charge loading page if user is not null => if user is already logged in
      //charge sign in page if user has logged out or is his first time
      home: user != null ? LoadingPage(user: user!) : const SignIn(),
      routes: {
        '/signIn': (context) => const SignIn(),
      },
    );
  }
}
