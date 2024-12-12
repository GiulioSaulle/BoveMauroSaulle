import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../screens/authentication/signin.dart';
import '../../screens/home/university_homepage.dart';
import '../../screens/info/university_info.dart';
import '../../models/university.dart';

// Function to return pages based on index
Widget getPageByIndex(int index, University university) {
  switch (index) {
    case 0:
      return UniversityHomePage(university: university); // Navigate to UniversityHomePage
    default:
      return const SignIn(); // Default to SignIn page
  }
}

// Function to handle drawer item taps
void _onDrawerItemTapped(int index, BuildContext context, University university) {
  Navigator.pushReplacement(
    context,
    MaterialPageRoute(builder: (context) => getPageByIndex(index, university)),
  );
}

// Custom Drawer for University
Widget customDrawer(BuildContext context, University university) {
  return Drawer(
    child: ListView(
      padding: EdgeInsets.zero,
      children: <Widget>[
        DrawerHeader(
          decoration: const BoxDecoration(
            // Placeholder for profile image or default image
            image: DecorationImage(
              image: AssetImage("images/default_university_icon.png"),
              fit: BoxFit.cover,
            ),
            color: Colors.black,
          ),
          child: Text(
            university.name.isNotEmpty ? university.name : 'University Name',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
            ),
          ),
        ),
        ListTile(
          leading: const Icon(Icons.home),
          title: const Text('Home'),
          onTap: () => _onDrawerItemTapped(0, context, university),
        ),
        ListTile(
          leading: const Icon(Icons.info),
          title: const Text('University Info'),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => universityInfo(university: university,)),
            );
          },
        ),
        ListTile(
          leading: const Icon(Icons.logout),
          title: const Text('Logout'),
          onTap: () async {
            await FirebaseAuth.instance.signOut();
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const SignIn()),
            );
          },
        ),
      ],
    ),
  );
}
