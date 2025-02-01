import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:swe2/models/student.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/company.dart';
import '../models/university.dart';

String formatDate(DateTime date) {
  String day = date.day.toString().padLeft(2, '0');
  String month = date.month.toString().padLeft(
      2, '0'); // Ensure two-digit month
  String year = date.year.toString();
  return '$day/$month/$year';
}

String getCurrentUserId() {
  return FirebaseAuth.instance.currentUser?.uid ?? "";
}

Future<bool> currentUserIsCompany() async {
  try {
    final company = await Company.fetchCompany(
        FirebaseAuth.instance.currentUser!.uid);
    return company != null;
  } catch (e) {
    print("Error checking if current user is a company: $e");
    return false;
  }
}

Future<bool> currentUserIsUniversity() async {
  try {
    final university = await University.fetchUniversity(
        FirebaseAuth.instance.currentUser!.uid);
    return university != null;
  } catch (e) {
    print("Error checking if current user is a university: $e");
    return false;
  }
}

Future<bool> currentUserIsStudent() async {
  try {
    final student = await Student.fetchStudent(
        FirebaseAuth.instance.currentUser!.uid);
    return student != null;
  } catch (e) {
    print("Error checking if current user is a student: $e");
    return false;
  }
}

Future<void> cleanUp({
  required String email,
  required String password,
}) async {
  try {
    //delete the user from Firebase Authentication
    User? user = (await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: email,
      password: password,
    )).user;

    if (user != null) {
      await user.delete();
    }

    //delete the user document from Firestore
    final snapshot = await FirebaseFirestore.instance.collection('student').doc(user!.uid).get();
    if (snapshot.exists) {
      await FirebaseFirestore.instance.collection('student').doc(user.uid).delete();
    }

    print('Cleanup completed: User and Firestore document deleted.');
  } catch (e) {
    print('Error during cleanup: $e');
  }
}

//function for email
Future<void> sendBugReportEmail(String email, String bugMessage) async {
  final Uri params = Uri(
    scheme: 'mailto',
    path: email,
    query: 'subject=Bug Report&body=$bugMessage',
  );

  if (await canLaunchUrl(params)) {
    await launchUrl(params);
  } else {
    print("could not launch email app.");
  }
}

