import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../screens/authentication/signin.dart';
import '../../screens/home/student_homepage.dart';
import '../../screens/info/student_info.dart';
import '../../models/student.dart';
import '../../screens/student_cv.dart';
import '../../screens/messages/student_notification.dart';

//TODO use current user authid to get a flag.
// based on that flag, return the correct homepage

Widget getPageByIndex(int index, Student student) {
  switch (index) {
    case 0:
      return studentHomePage(student: student); // Replace with your HomePage widget
    case 1:
      return StudentNotificationPage(student: student,); // Add the notifications page
    default:
      return const SignIn();
  }
}

void _onDrawerItemTapped(int index, BuildContext context, Student student) {
  Navigator.pushReplacement(
    context,
    MaterialPageRoute(builder: (context) => getPageByIndex(index, student)),
  );
}



Widget customDrawer(BuildContext context, Student student) {
  return Drawer(
    child: StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('messages')
          .doc(student.uid)
          .collection('application')
          .where('isRead', isEqualTo: false)
          .snapshots(),

      builder: (context, snapshot) {
        bool hasUnreadMessages = snapshot.hasData && snapshot.data!.docs.isNotEmpty;

        return ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            const DrawerHeader(
              decoration: BoxDecoration(
                image: DecorationImage(image: AssetImage("images/default_icon.png")),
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
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Home'),
              onTap: () => Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => studentHomePage(student: student),
                ),
              ),
            ),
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
                  builder: (context) => StudentNotificationPage(student: student),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.info),
              title: Text('Student Info'),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => StudentInfo(student: student),
                ),
              ),
            ),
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
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Logout'),
              onTap: () => Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => const SignIn(),
                ),
              ),
            ),
          ],
        );
      },
    ),
  );
}
