import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../screens/authentication/signin.dart';
import '../../screens/home/student_homepage.dart';
import '../../screens/info/student_info.dart';
import '../../models/student.dart';
import '../../screens/student_cv.dart';
import '../../screens/notification/student_notification.dart';

//definition of the custom drawer for the student user
//this fetch the messages from the db to see if there is any unread one
//the time complexity is O(n), where n is the number of matching documents.
Widget customDrawer(BuildContext context, Student student) {
  return Drawer(
    key: Key("Student Drawer"),
    child: StreamBuilder<QuerySnapshot>(
      //call the stream fetch from model file
      stream: student.getUnreadMessagesStream(student.uid),
      builder: (context, snapshot) {
        //check if there are unread messages
        bool hasUnreadMessages = snapshot.hasData && snapshot.data!.docs.isNotEmpty;

        return ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            //header of the drawer
            //image can be implemented for user
            const DrawerHeader(
              decoration: BoxDecoration(
                image: DecorationImage
                  (image: AssetImage("images/default_icon.png"),
                  fit: BoxFit.scaleDown,
                ),
                color: Colors.white,
              ),
              child: Text(
                '',
                style: TextStyle(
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
                  builder: (context) => StudentHomePage(student: student),
                ),
              ),
            ),
            //notification page
            ListTile(
              leading: Stack(
                children: [
                  const Icon(Icons.notifications),
                  if (hasUnreadMessages)
                    const Positioned(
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
                  builder: (context) => StudentNotificationPage(student: student),
                ),
              ),
            ),
            //student info page
            ListTile(
              leading: const Icon(Icons.info),
              title: const Text('Student Info'),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => StudentInfo(student: student),
                ),
              ),
            ),
            //cv update page
            ListTile(
              leading: const Icon(Icons.upload_file),
              title: const Text('Modify CV'),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => StudentCVPage(student: student),
                ),
              ),
            ),
            //logout
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Logout'),
              onTap: () async {
                await FirebaseAuth.instance.signOut();
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => SignIn()),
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
