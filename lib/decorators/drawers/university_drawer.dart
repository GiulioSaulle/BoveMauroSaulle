import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../screens/authentication/signin.dart';
import '../../screens/home/university_homepage.dart';
import '../../screens/info/university_info.dart';
import '../../models/university.dart';
import '../../screens/notification/university_notification.dart';

//definition of the custom drawer for the university user
//this fetch the messages from the db to see if there is any unread one
//the time complexity is O(n), where n is the number of matching documents.
Widget customDrawer(BuildContext context, University university) {
  return Drawer(
    child: StreamBuilder<QuerySnapshot>(
      //call the stream fetch from model file
      stream: university.getUnreadMessagesStream(university.uid),
      builder: (context, snapshot) {
        //check if there are unread messages
        bool hasUnreadMessages =
            snapshot.hasData && snapshot.data!.docs.isNotEmpty;
        return ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            //header of the drawer
            // image can be implemented for user
            DrawerHeader(
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage("images/university_logo.jpg"),
                  fit: BoxFit.scaleDown,
                ),
                color: Colors.white,
              ),
              child: Text(
                university.name.isNotEmpty
                    ? university.name
                    : 'University Name',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                ),
              ),
            ),
            //homepage
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Home'),
              onTap: () => Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => UniversityHomePage(university: university),
                ),
              ),
            ),
            //notification page
            ListTile(
              leading: Stack(
                children: [
                  const Icon(Icons.notifications),
                  if (hasUnreadMessages)
                    Positioned(
                      right: 0,
                      child: CircleAvatar(
                        radius: 5,
                        backgroundColor: Colors.red,
                      ),
                    ),
                ],
              ),
              title: const Text('Notifications'),
              onTap: () => Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      UniversityNotificationPage(university: university),
                ),
              ),
            ),
            //university info page
            ListTile(
              leading: const Icon(Icons.info),
              title: const Text('University Info'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => universityInfo(
                            university: university,
                          )),
                );
              },
            ),
            //logout
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Logout'),
              onTap: () async {
                await FirebaseAuth.instance.signOut();
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const SignIn()),
                  (Route<dynamic> route) => false,
                );
              },
            ),
          ],
        );
      },
    ),
  );
}
