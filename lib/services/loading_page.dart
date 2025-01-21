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
import 'package:swe2/services/auth_service.dart';
import 'package:swe2/services/firestore_service.dart';
import 'package:swe2/services/notification_services/messaging_service.dart';

//this loading page is needed to differentiate between student/company/university type of user.
//this is a common page to fetch the main page of the app (homepage) of every entity, being called
//by both sign in and sign up pages.
class LoadingPage extends StatefulWidget {
  User? user;
  final AuthService authService;
  final FirestoreService firestoreService;


  LoadingPage({super.key, this.user, AuthService? authService, FirestoreService? firestoreService})
      : authService=authService??AuthService(), firestoreService=firestoreService??FirestoreService();

  @override
  _LoadingPageState createState() => _LoadingPageState();
}

//this uses the auth option of fireauth to create an authenticated user
//also create a corresponding insance in the DB as a Doc with the same id as the user id
class _LoadingPageState extends State<LoadingPage> {
  late final MessagingService _messagingService = FirebaseMessagingService();

  @override
  void initState() {
    super.initState();
    _checkUserRole();
  }

  //handle token and save it on DB, used for notifications badge
  //takes note of creation date and platform
  Future<void> handleFCMToken(String uid) async {
    try {
      String? token = await _messagingService.getToken();
      if (token != null) {
        final tokenData = {
          'token': token,
          'createdAt': FieldValue.serverTimestamp(),
          'platform': defaultTargetPlatform.toString(),
        };

        await widget.firestoreService.setDocument('tokens', uid, tokenData);
        print('Token saved for user $uid');

      }
    } catch (e) {
      if (kDebugMode) {
        print('Error saving FCM token: $e');
      }
    }
  }

  //check the existence of a document in a given collection
  Future<bool> checkExistence(String collection, String uid) async {
    try {
      DocumentSnapshot doc = await widget.firestoreService.getDocument(collection, uid);
      return doc.exists;
    } catch (e) {
      print("Error checking existence in $collection: $e");
      return false;
    }
  }

  //check user role if it is already authenticated
  Future<void> _checkUserRole() async {
    dynamic user = await widget.authService.getCurrentUser();

    //check on user if an error occurred
    if (user == null) {
        _redirectTo(SignIn(authService: widget.authService,));
      return;
    }

    try {
      String uid = user.uid;

      //check user role and navigate, if it exist, login
      //student
      if (await checkExistence('student', uid)) {
        Student student = await Student.fetchStudent(uid, widget.firestoreService);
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
      await widget.authService.signOut();
      print("Error saving user document");
      //_redirectTo(const SignIn());
    } catch (e) {
      print("Error checking user role: $e");
      await widget.authService.signOut();
     // _redirectTo(const SignIn());
    }
  }

  //helper function to redirect on desired page
  void _redirectTo(Widget page) {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      dynamic user = await widget.authService.getCurrentUser();
      if (mounted) {
        if (user != null) {
          await handleFCMToken(user.uid);
        }
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => page),
        );
      }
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
