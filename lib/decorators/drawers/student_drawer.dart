import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../screens/authentication/signin.dart';
import '../../screens/bug_report.dart';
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
            SizedBox(
              height: 250, // Total header height
              child: DrawerHeader(
                decoration: const BoxDecoration(
                  color: Colors.white,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Logo Row (Top Section)
                    Expanded(
                      flex: 3, // Takes 75% of available space
                      child: Image.asset(
                        "images/default_icon.png",
                        fit: BoxFit.contain,
                      ),
                    ),

                    // Company Name Row (Bottom Section)
                    Expanded(
                      flex: 1, // Takes 25% of available space
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: Text(
                            (student.name.isNotEmpty || student.surname.isNotEmpty)
                                ? '${student.name} ${student.surname}'.trim()
                                : 'Student Name',
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 20, // Larger font size
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            //homepage
            // now it begins the posssible options from the drawer of the student.
            // function and their scope are explained better in the company drawer
            // and at the end this is very similar to company drawer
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
            ListTile(
              leading: const Icon(Icons.bug_report),
              title: const Text('Report a Bug'),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const BugReportPage(),
                ),
              ),            ),
          ],
        );
      },
    ),
  );
}
