import 'package:flutter/material.dart';
import 'package:swe2/screens/registration/signup_company.dart';
import 'package:swe2/screens/registration/signup_student.dart';
import 'package:swe2/screens/registration/signup_university.dart';

//select which type of user want to sign up
class SignUp extends StatefulWidget {
  const SignUp({super.key});

  @override
  State<SignUp> createState() => _SignUpState();
}

class _SignUpState extends State<SignUp> {
  @override
  Widget build(BuildContext context) {
    //dynamic sizes of screen
    double deviceHeight = MediaQuery.of(context).size.height;
    double deviceWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.white,
        centerTitle: true,
        title: const Text(
          'Choose your role',
          style: TextStyle(color: Colors.black),
        ),
      ),
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          //used to center the buttons
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            //student button
            ElevatedButton(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const SignUpStudent()),
                );
              },
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.black,
                backgroundColor: Colors.white,
                padding: EdgeInsets.symmetric(
                  horizontal: deviceWidth * 0.1,
                  vertical: deviceHeight * 0.02,
                ),
              ),
              child: const Text('Student'),
            ),
            SizedBox(height: deviceHeight * 0.05),
            //company button
            ElevatedButton(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const SignUpCompany()),
                );
              },
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.black,
                backgroundColor: Colors.white,
                padding: EdgeInsets.symmetric(
                  horizontal: deviceWidth * 0.1,
                  vertical: deviceHeight * 0.02,
                ),
              ),
              child: const Text('Company'),
            ),
            SizedBox(height: deviceHeight * 0.05),
            //university button
            ElevatedButton(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const SignUpUniversity()),
                );
              },
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.black,
                backgroundColor: Colors.white,
                padding: EdgeInsets.symmetric(
                  horizontal: deviceWidth * 0.1,
                  vertical: deviceHeight * 0.02,
                ),
              ),
              child: const Text('University'),
            ),
          ],
        ),
      ),
    );
  }
}
