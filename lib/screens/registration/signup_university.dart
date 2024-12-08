import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:location_picker_text_field/open_street_location_picker.dart';
import 'package:swe2/loading_page.dart';
import 'package:swe2/screens/home/university_homepage.dart';

class SignUpUniversity extends StatefulWidget {
  const SignUpUniversity({super.key});

  @override
  State<SignUpUniversity> createState() => _SignUpUniversityState();
}

class _SignUpUniversityState extends State<SignUpUniversity> {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _locationName = TextEditingController();
  final TextEditingController _webpageController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  bool _isLoading = false;
  String _errorMessage = '';


  //sending pending request to be accepted by supervisor
  Future<void> _submitRequest() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      //await FirebaseFirestore.instance.collection('pendingRequests').add({
      await FirebaseFirestore.instance.collection('university').add({
        'email': _emailController.text.trim(),
        'location': _locationName.text,
        'webpage': _webpageController.text.trim(),
        'status': 'pending',
        'timestamp': FieldValue.serverTimestamp(),
      });

      setState(() {
        _errorMessage = 'Request submitted successfully. Await confirmation.';
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'An error occurred. Please try again.';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _signUp() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      User? user = userCredential.user;

      if (user != null) {
        await FirebaseFirestore.instance.collection('university').doc(user.uid).set({
          'email': _emailController.text.trim(),
          'location': _locationName.text.trim(),
          'webpage': _webpageController.text.trim(),
          'name': _nameController.text.trim(),
          'timestamp': FieldValue.serverTimestamp(),
        });

        print("University data saved: ${user.uid}");
      }

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => LoadingPage()),
      );
    } on FirebaseAuthException catch (e) {
      setState(() {
        if (e.code == 'weak-password') {
          _errorMessage = 'The password provided is too weak.';
        } else if (e.code == 'email-already-in-use') {
          _errorMessage = 'The account already exists for that email.';
        } else if (e.code == 'invalid-email') {
          _errorMessage = 'The email address is badly formatted.';
        } else {
          _errorMessage = 'An unexpected error occurred. Please try again.';
        }
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    double deviceHeight = MediaQuery.of(context).size.height;
    double deviceWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.white,
        centerTitle: true,
        title: const Text(
          'University',
          style: TextStyle(color: Colors.black),
        ),
      ),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: deviceWidth * 0.2),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image(image: AssetImage("images/university_logo.jpg")),
                Container(
                  child: LocationPicker(
                    label: "Location",
                    controller: _locationName,
                    onSelect: (data){
                      _locationName.text = data.displayname;
                    },

                  ),
                ),
                Padding(padding: EdgeInsets.only(top: deviceHeight * 0.05)),
                TextField(
                  cursorColor: Colors.black,
                  controller: _nameController,
                  decoration: const InputDecoration(
                      labelText: 'Name of the University',
                      labelStyle: TextStyle(color: Colors.black),
                      fillColor: Colors.black),
                ),
                Padding(padding: EdgeInsets.only(top: deviceHeight * 0.05)),
                TextField(
                  cursorColor: Colors.black,
                  controller: _emailController,
                  decoration: const InputDecoration(
                      labelText: 'Email',
                      labelStyle: TextStyle(color: Colors.black),
                      fillColor: Colors.black),
                ),
                Padding(padding: EdgeInsets.only(top: deviceHeight * 0.05)),
                TextField(
                  cursorColor: Colors.black,
                  controller: _passwordController,
                  decoration: const InputDecoration(
                      labelText: 'Password',
                      labelStyle: TextStyle(color: Colors.black),
                      fillColor: Colors.black),
                  obscureText: true,
                ),
                Padding(padding: EdgeInsets.only(top: deviceHeight * 0.05)),
                TextField(
                  cursorColor: Colors.black,
                  controller: _webpageController,
                  decoration: const InputDecoration(
                      labelText: 'Web page',
                      labelStyle: TextStyle(color: Colors.black),
                      fillColor: Colors.black),
                ),




                const SizedBox(height: 20),
                _isLoading
                    ? const CircularProgressIndicator()
                    : ElevatedButton(
                  onPressed: _signUp,
                    child: const Text(
                    'Sign Up',
                    style: TextStyle(color: Colors.black),
                  ),
                ),
                const SizedBox(height: 20),
                TextButton(
                  onPressed: () {
                    // Navigate back to the login screen
                    Navigator.pop(context);
                  },
                  child: const Text("Already have an account? Login",
                      style: TextStyle(color: Colors.white)),
                ),
                if (_errorMessage.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 20),
                    child: Text(
                      _errorMessage,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
