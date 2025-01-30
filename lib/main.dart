import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:swe2/models/student.dart';
import 'package:swe2/models/university.dart';
import 'package:swe2/screens/notification/company_notification.dart';
import 'package:swe2/screens/notification/student_notification.dart';
import 'package:swe2/screens/notification/university_notification.dart';
import 'package:swe2/services/loading_page.dart';
import 'package:swe2/screens/authentication/signin.dart';
import 'package:swe2/firebase_options.dart';
import 'package:swe2/services/utility_functions.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';


import 'models/company.dart';

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print("Received background message: ${message.notification?.title}");
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  //define user
  FirebaseAuth auth = FirebaseAuth.instance;
  User? user = auth.currentUser;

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

  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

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
      //THE FOLLOWING CODE IS TO DEFINE THE STANDARD STYLE OF BUTTON, WIDGET ETC...
      theme: ThemeData(
        primarySwatch: Colors.teal,
        // Updated primary color
        scaffoldBackgroundColor: Colors.grey[50],
        // Lighter background color for better contrast
        appBarTheme: AppBarTheme(
          color: Colors.teal[700], // AppBar background color
          iconTheme: IconThemeData(color: Colors.white), // Icon color
          titleTextStyle:
              TextStyle(color: Colors.white, fontSize: 20), // Title style
        ),
        drawerTheme: DrawerThemeData(backgroundColor: Colors.white),
        cardTheme: CardTheme(
          color: Colors.white,
          // Default card background color
          shadowColor: Colors.grey.withOpacity(0.2),
          // Shadow color with transparency
          elevation: 4,
          // Default elevation
          margin: EdgeInsets.all(8),
          // Default margin
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12), // Rounded corners
            side: BorderSide(color: Colors.grey[300]!), // Border color
          ),
        ),
        cardColor: Colors.white,
        listTileTheme: ListTileThemeData(
          tileColor: Colors.white,
          selectedTileColor: Colors.teal[100],
        ),
        inputDecorationTheme: InputDecorationTheme(
          fillColor: Colors.grey[200],
          filled: true,
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.teal),
          ),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.grey),
          ),
        ),
        bottomNavigationBarTheme: BottomNavigationBarThemeData(
          backgroundColor: Colors.teal[50],
          // Background for BottomNavigationBar
          selectedItemColor: Colors.teal[900],
          // Selected item color
          unselectedItemColor: Colors.grey[600], // Unselected item color
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.teal[700], // Default background color
            foregroundColor: Colors.white, // Default text (and icon) color
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: Colors.teal[800], // Teal shade for text buttons
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor:
                Colors.teal[700], // Teal shade for outlined buttons
          ),
        ),
        tabBarTheme: TabBarTheme(
          indicator: BoxDecoration(
            color: Colors.teal[300], // Background color for the selected tab
          ),
          indicatorSize: TabBarIndicatorSize.tab,
          // Ensures the indicator spans the entire tab
          labelColor: Colors.white,
          // Text color for the selected tab
          unselectedLabelColor: Colors.teal[900],
          // Text color for unselected tabs
          labelStyle: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
          // Style for selected tab
          unselectedLabelStyle: TextStyle(
            fontSize: 12,
          ), // Style for unselected tabs
        ),
        switchTheme: SwitchThemeData(
          thumbColor: MaterialStateProperty.resolveWith((states) {
            if (states.contains(MaterialState.selected)) {
              return Colors.teal[700]; // Thumb color when switch is on
            }
            return Colors.grey; // Thumb color when switch is off
          }),
          trackColor: MaterialStateProperty.resolveWith((states) {
            if (states.contains(MaterialState.selected)) {
              return Colors.teal[300]; // Track color when switch is on
            }
            return Colors.grey[400]; // Track color when switch is off
          }),
          overlayColor: MaterialStateProperty.resolveWith((states) {
            if (states.contains(MaterialState.pressed)) {
              return Colors.teal.withOpacity(0.2); // Ripple effect on press
            }
            return null; // Default ripple effect
          }),
        ),
        dialogTheme: DialogTheme(
          backgroundColor: Colors.white,
          // Dialog background color
          elevation: 5,
          // Shadow elevation
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16), // Rounded corners
          ),
          titleTextStyle: TextStyle(
            color: Colors.teal[900], // Title text color
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
          contentTextStyle: TextStyle(
            color: Colors.black87, // Content text color
            fontSize: 16,
          ),
        ),
      ),
      home: NotificationHandler(user: user),
    );
  }
}

class NotificationHandler extends StatefulWidget {
  final User? user;

  const NotificationHandler({super.key, required this.user});

  @override
  _NotificationHandlerState createState() => _NotificationHandlerState();
}

class _NotificationHandlerState extends State<NotificationHandler> {
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
  FlutterLocalNotificationsPlugin();

  @override
  void initState() {
    super.initState();

    //initialize local notifications for foreground messages
    const AndroidInitializationSettings androidSettings =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
    InitializationSettings(android: androidSettings);

    flutterLocalNotificationsPlugin.initialize(initializationSettings);

    //listener for notification foreground
    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      print("📨 Notification received in foreground: ${message.notification?.title}");

      if (message.notification != null) {
        const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
          'channel_id',
          'Channel Name',
          importance: Importance.high,
          priority: Priority.high,
        );

        const NotificationDetails notificationDetails =
        NotificationDetails(android: androidDetails);

        await flutterLocalNotificationsPlugin.show(
          0,
          message.notification?.title ?? "New Notification",
          message.notification?.body ?? "No content",
          notificationDetails,
        );
      }
    });

    //listener for background + on tap
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) async {
      print("user tapped on notification: ${message.notification?.title}");

      bool isCompany = await currentUserIsCompany();
      bool isUniversity = await currentUserIsUniversity();

      //open message page
      if(widget.user == null ){
        return;
      }
      else if (isCompany) {
        Company company = await Company.fetchCompany(widget.user!.uid);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                CompanyNotificationPage(company: company),
          ),
        );
      } else if (isUniversity) {
        University university = await University.fetchUniversity(widget.user!.uid);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                UniversityNotificationPage(university: university),
          ),
        );
      } else {
        Student student = await Student.fetchStudent(widget.user!.uid);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                StudentNotificationPage(student: student),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return widget.user != null ? LoadingPage(user: widget.user!) : SignIn();
  }
}
