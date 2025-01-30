import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:swe2/models/company.dart';
import 'package:swe2/screens/home/company_homepage.dart';
import 'package:swe2/models/university.dart';
import 'package:swe2/screens/home/university_homepage.dart';
import 'package:swe2/screens/home/student_homepage.dart';
import 'package:swe2/screens/authentication/signin.dart';
import 'package:swe2/models/student.dart';
import 'package:swe2/services/notification_services/messaging_service.dart';

//this loading page is needed to differentiate between student/company/university type of user.
//this is a common page to fetch the main page of the app (homepage) of every entity, being called
//by both sign in and sign up pages.
class LoadingPage extends StatefulWidget {
  User? user;



  LoadingPage({super.key, this.user});

  @override
  _LoadingPageState createState() => _LoadingPageState();
}

//this uses the auth option of fireauth to create an authenticated user
//also create a corresponding insance in the DB as a Doc with the same id as the user id
class _LoadingPageState extends State<LoadingPage> {
  late final MessagingService _messagingService = FirebaseMessagingService();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
    _checkUserRole();
  }

  //handle token and save it on DB, used for notifications badge
  //takes note of creation date and platform
  Future<void> handleFCMToken(String uid) async {
    try {
      String? token = await FirebaseMessaging.instance.getToken();
      if (token != null) {
        await _saveToken(uid, token);
      }

      FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
        await _saveToken(uid, newToken);
      });
    } catch (e) {
      if (kDebugMode) {
        print('Error saving FCM token: $e');
      }
    }
  }

  Future<void> _saveToken(String uid, String token) async {
    await FirebaseFirestore.instance.collection('tokens').doc(uid).set({
      'token': token,
      'createdAt': FieldValue.serverTimestamp(),
      'platform': defaultTargetPlatform.toString(),
      //setoptions merge permits to save it when a user
      //changes a device
    },SetOptions(merge: true));
    print('Token FCM saved for $uid');
  }

  //check the existence of a document in a given collection
  Future<bool> checkExistence(String collection, String uid) async {
    try {
      DocumentSnapshot doc = await _firestore.collection(collection).doc(uid).get();
      return doc.exists;
    } catch (e) {
      print("Error checking existence in $collection: $e");
      return false;
    }
  }

  //check user role if it is already authenticated
  Future<void> _checkUserRole() async {
    User? user = _auth.currentUser;

    //check on user if an error occurred
    if (user == null) {
        _redirectTo(SignIn());
      return;
    }

    try {
      String uid = user.uid;

      //check user role and navigate, if it exist, login
      //student
      if (await checkExistence('student', uid)) {
        Student student = await Student.fetchStudent(uid);
        _redirectTo(StudentHomePage(student: student));
        return;
      }


      //university
      if (await checkExistence('university', uid)) {
        University university = await University.fetchUniversity(uid);
        _redirectTo(UniversityHomePage(university: university));
        return;
      }

      //company
      if (await checkExistence('company', uid)) {
        Company company = await Company.fetchCompany(uid);
        _redirectTo(CompanyHomePage(company: company));
        return;
      }



      //sign out if the previous if are all false, and redirect to correct page
      await _auth.signOut();
      print("Error saving user document");
      //_redirectTo(const SignIn());
    } catch (e) {
      print("Error checking user role: $e");
      await _auth.signOut();
     // _redirectTo(const SignIn());
    }
  }

  //helper function to redirect on desired page
  void _redirectTo(Widget page) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      //called to handle the token
      //notice: the token retrieval could take a minute
      handleFCMToken(_auth.currentUser!.uid);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => page),
      );
    });
  }


  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Stack(
        children: [
          //wait for the page to load
          Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }
}
