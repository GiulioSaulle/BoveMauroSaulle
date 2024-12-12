import 'package:flutter/material.dart';
import '../../screens/authentication/signin.dart';
import '../../screens/home/student_homepage.dart';
import '../../screens/info/student_info.dart';
import '../../models/student.dart';
import '../../screens/student_cv.dart';


//TODO use current user authid to get a flag.
// based on that flag, return the correct homepage


Widget getPageByIndex(int index, Student student) {
  switch (index) {
    case 0:
      return studentHomePage(student: student); // Replace with your HomePage widget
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

Widget customDrawer(BuildContext context, Student student){
  return Drawer(
    child: ListView(
      padding: EdgeInsets.zero,
      children: <Widget>[
        const DrawerHeader(
          decoration: BoxDecoration(
            //TODO fix with profile image, if not present, load with default img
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
          onTap: () => _onDrawerItemTapped(0,context, student),
        ),
        ListTile(
          leading: const Icon(Icons.info),
          title: Text('Student Info'),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => StudentInfo()),
            );
          },
        ),
        ListTile(
          leading: Icon(Icons.upload_file),

          title: Text('Modify CV'),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => StudentCVPage()),
            );
          },
        ),
        ListTile(
          leading: const Icon(Icons.logout),
          title: const Text('Logout'),
          onTap: () => _onDrawerItemTapped(-1, context, student),
        ),
      ],
    ),
  );
}