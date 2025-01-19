import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/company.dart';
import '../models/university.dart';
import 'firestore_service.dart';

class CustomTabBar extends StatelessWidget {
  final TabController tabController;
  final List<String> tabTitles;

  const CustomTabBar({
    super.key,
    required this.tabController,
    required this.tabTitles,
  });

  @override
  Widget build(BuildContext context) {
    return TabBar(
      controller: tabController,
      indicator: BoxDecoration(
        color: Colors.orange.withOpacity(0.2), // Highlight background color
        borderRadius: BorderRadius.circular(10),
      ),
      labelColor: Colors.orange,
      unselectedLabelColor: Colors.black,
      tabs: tabTitles
          .map((title) =>
          Tab(
            text: title,
          ))
          .toList(),
    );
  }
}

//NOT USED??
class CustomTile extends StatelessWidget {
  final String title;
  final List<String> params;
  final String image;
  final String footer;

  //TODO decide if this design is deprecated
  const CustomTile({
    super.key,
    required this.title,
    required this.params,
    required this.image,
    required this.footer,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.0),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.5),
            spreadRadius: 2,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Parameters
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: params
                      .map((param) =>
                      Text(
                        param,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ))
                      .toList(),
                ),
              ),
              // Image and footer
              Expanded(
                child: Column(
                  children: [
                    Image.asset(
                      image,
                      height: 80,
                      width: 80,
                      fit: BoxFit.cover,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      footer,
                      style: const TextStyle(
                        fontSize: 14,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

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

Future<void> cleanUp({
  required String email,
  required String password,
  required FirestoreService firestoreService,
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
    final snapshot = await firestoreService.getDocument('student', user!.uid);
    if (snapshot.exists) {
      await firestoreService.deleteDocument('student', user.uid);
    }

    print('Cleanup completed: User and Firestore document deleted.');
  } catch (e) {
    print('Error during cleanup: $e');
  }
}

