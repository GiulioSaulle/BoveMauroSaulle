import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'models/company.dart';
import 'screens/home/company_homepage.dart';
import 'models/university.dart';
import 'screens/home/university_homepage.dart';
import 'screens/home/student_homepage.dart';
import 'screens/authentication/signin.dart';
import 'models/student.dart';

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
        await FirebaseFirestore.instance.collection('tokens').doc(uid).set({
          'token': token,
          'createdAt': FieldValue.serverTimestamp(),
          'platform': defaultTargetPlatform.toString(),
        });
        print('Token saved for user $uid');

      }
    } catch (e) {
      if (kDebugMode) {
        print('Error saving FCM token: $e');
      }
    }
  }

  //check user role if it is already authenticated
  Future<void> _checkUserRole() async {
    User? user = _auth.currentUser;

    //check on user if an error occurred
    if (user == null) {
      _redirectTo(const SignIn());
      return;
    }

    try {
      String uid = user.uid;

      //check user role and navigate, if it exist, login
      //student case
      DocumentSnapshot studentDoc = await _firestore.collection('student').doc(uid).get();
      if (studentDoc.exists) {
        Student student = await Student.createStudent();
        _redirectTo(studentHomePage(student: student));
        return;
      }

      //university case
      DocumentSnapshot universityDoc = await _firestore.collection('university').doc(uid).get();
      if (universityDoc.exists) {
        University university = await University.createUniversity();
        _redirectTo(UniversityHomePage(university: university));
        return;
      }

      //company case
      DocumentSnapshot companyDoc = await _firestore.collection('company').doc(uid).get();
      if (companyDoc.exists) {
        Company company = await Company.createCompany();
        _redirectTo(CompanyHomePage(company: company));
        return;
      }

      //sign out if the previous if are all false, and redirect to correct page
      await _auth.signOut();
      _redirectTo(const SignIn());
    } catch (e) {
      print("Error checking user role: $e");
      await _auth.signOut();
      _redirectTo(const SignIn());
    }
  }

  //helper function to redirect on desired page
  void _redirectTo(Widget page) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      setState(() {
        //called to handle the token
        //notice: the token retrieval could take a minute
        handleFCMToken(_auth.currentUser!.uid);
      });
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => page),
      );
    });
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          //wait for the page to load
          Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }
}
