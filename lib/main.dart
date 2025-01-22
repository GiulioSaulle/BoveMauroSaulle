import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:swe2/services/loading_page.dart';
import 'package:swe2/screens/authentication/signin.dart';
import 'package:swe2/firebase_options.dart';
import 'package:swe2/services/auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  //define authService to get fireAuth methods
  final authService = AuthService();

  //call dedicated function to get the user
  User? user = await authService.getCurrentUser();


  //obtain push notification permissions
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
        primarySwatch: Colors.blueGrey, // Change the primary color
        scaffoldBackgroundColor: Colors.white, // Default background color
        appBarTheme: AppBarTheme(
          color: Colors.blueGrey[700], // AppBar background color
          iconTheme: IconThemeData(color: Colors.white), // Icon color
          titleTextStyle: TextStyle(color: Colors.white, fontSize: 20), // Title style
        ),
        drawerTheme: DrawerThemeData(
          backgroundColor: Colors.blueGrey[50], // Drawer background color
        ),
        cardColor: Colors.white, // Default Card background
        listTileTheme: ListTileThemeData(
          tileColor: Colors.grey[200], // Background color for ListTile
          selectedTileColor: Colors.blueGrey[100], // Selected tile color
        ),
        inputDecorationTheme: InputDecorationTheme(
          fillColor: Colors.grey[100], // Background for TextField
          filled: true,
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.blueGrey),
          ),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.grey),
          ),
        ),
        bottomNavigationBarTheme: BottomNavigationBarThemeData(
          backgroundColor: Colors.blueGrey[100], // Background for BottomNavigationBar
          selectedItemColor: Colors.blueGrey[900], // Selected item color
          unselectedItemColor: Colors.grey[600], // Unselected item color
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blueGrey,  // Default background color
            foregroundColor: Colors.white,     // Default text (and icon) color
            // You can also configure additional properties like padding, shape, etc.
          ),
        ),

        textButtonTheme: TextButtonThemeData(
           style: TextButton.styleFrom(
             foregroundColor: Colors.blueGrey,
           ),
        ),

        outlinedButtonTheme: OutlinedButtonThemeData(
           style: OutlinedButton.styleFrom(
             foregroundColor: Colors.blueGrey,
           ),
        ),
      ),
      // Charge loading page if user is already logged in
      // Charge sign-in page if user has logged out or is visiting for the first time
      home: user != null ? LoadingPage(user: user!) : SignIn(),
      routes: {
        '/signIn': (context) => SignIn(),
      },
    );
  }


}
