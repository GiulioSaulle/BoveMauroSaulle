import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'models/company.dart';
import 'screens/home/company_homepage.dart';
import 'models/university.dart';
import 'screens/home/university_homepage.dart';
import 'screens/home/student_homepage.dart';
//import 'university_homepage.dart';
//import 'company_homepage.dart';
import 'screens/authentication/signin.dart';
import 'models/student.dart';
//TODO add signup pages

class LoadingPage extends StatefulWidget {
  User? user;

  LoadingPage({super.key, this.user});

  @override
  _LoadingPageState createState() => _LoadingPageState();
}

class _LoadingPageState extends State<LoadingPage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
    _checkUserRole();
  }

  Future<void> _checkUserRole() async {
    User? user = _auth.currentUser;

    if (user == null) {
      //take back user if not existing (this should happen if exception occurs)
      _redirectTo(const SignIn());
      return;
    }

    String uid = user.uid;

    try {
      // Check if user exists in the "student" collection
      DocumentSnapshot studentDoc = await _firestore.collection('student').doc(uid).get();
      if (studentDoc.exists) {
        //create local student instance
        Student student = await Student.createStudent();

        _redirectTo(studentHomePage(student: student));
        return;
      }

      // Check if user exists in the "university" collection
      DocumentSnapshot universityDoc = await _firestore.collection('university').doc(uid).get();
      if (universityDoc.exists) {
        University university = await University.createUniversity();

        _redirectTo(UniversityHomePage(university: university));
        return;
      }

      // Check if user exists in the "company" collection
      DocumentSnapshot companyDoc = await _firestore.collection('company').doc(uid).get();
      if (companyDoc.exists) {
        Company company = await Company.createCompany();

        _redirectTo(CompanyHomePage(company: company,));
        return;
      }

      // If no matching role is found, log out the user
      await _auth.signOut();
      _redirectTo(const SignIn());
    } catch (e) {
      print("Error checking user role: $e");
      await _auth.signOut();
      _redirectTo(const SignIn());
    }
  }

  void _redirectTo(Widget page) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => page),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
