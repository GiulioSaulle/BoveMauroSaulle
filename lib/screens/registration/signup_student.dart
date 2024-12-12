import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:swe2/loading_page.dart';
import 'package:swe2/screens/home/student_homepage.dart';

class SignUpStudent extends StatefulWidget {
  const SignUpStudent({super.key});

  @override
  State<SignUpStudent> createState() => _SignUpStudentState();
}

class _SignUpStudentState extends State<SignUpStudent> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _surnameController = TextEditingController(); // New Surname Field
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _universityController = TextEditingController();
  bool _isLoading = false;
  bool _isUniversitySelected = false;
  String _errorMessage = '';

  Future<void> _signUp() async {
    // Check for university selection
    if (!_isUniversitySelected) {
      setState(() {
        _errorMessage = 'Please select a university from the list.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      // Create a new user with email and password
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      User? user = userCredential.user;

      if (user != null) {
        // Save student information in the 'student' collection
        await FirebaseFirestore.instance.collection('student').doc(user.uid).set({
          'uid': user.uid,
          'name': _nameController.text.trim(),
          'surname': _surnameController.text.trim(), // Add surname to Firestore
          'email': _emailController.text.trim(),
          'university': _universityController.text.trim(), // Save selected university
        });

        // Query the university document based on the selected university name
        QuerySnapshot universitySnapshot = await FirebaseFirestore.instance
            .collection('university')
            .where('name', isEqualTo: _universityController.text.trim())
            .get();

        if (universitySnapshot.docs.isNotEmpty) {
          // Get the first matching university document
          DocumentSnapshot universityDoc = universitySnapshot.docs.first;

          // Add the student's UID to the 'students' collection inside the university document
          await FirebaseFirestore.instance
              .collection('university')
              .doc(universityDoc.id)
              .collection('students')
              .doc(user.uid) // Use student's UID as the document ID
              .set({'uid': user.uid}); // Save the student's UID
        } else {
          setState(() {
            _errorMessage = 'Selected university not found.';
          });
          return;
        }
      }

      print("Sign-up successful: ${userCredential.user?.email}");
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
          'Student',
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
                Image(image: AssetImage("images/student_logo.jpg")),
                TextField(
                  cursorColor: Colors.black,
                  controller: _nameController,
                  decoration: const InputDecoration(
                      labelText: 'Name',
                      labelStyle: TextStyle(color: Colors.black),
                      fillColor: Colors.black),
                ),
                Padding(padding: EdgeInsets.only(top: deviceHeight * 0.05)),

                // New Surname Field
                TextField(
                  cursorColor: Colors.black,
                  controller: _surnameController,
                  decoration: const InputDecoration(
                      labelText: 'Surname',
                      labelStyle: TextStyle(color: Colors.black),
                      fillColor: Colors.black),
                ),
                Padding(padding: EdgeInsets.only(top: deviceHeight * 0.05)),

                // Using a stream to autofill universities
                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance.collection('university').snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return Text(
                        'No university registered yet!',
                        style: TextStyle(color: Colors.redAccent),
                      );
                    }

                    List<String> universityNames = snapshot.data!.docs
                        .map((doc) => doc['name'].toString())
                        .toList();

                    return Autocomplete<String>(
                      optionsBuilder: (TextEditingValue textEditingValue) {
                        if (textEditingValue.text.isEmpty) {
                          return const Iterable<String>.empty();
                        }
                        return universityNames.where((String option) {
                          return option.toLowerCase().contains(textEditingValue.text.toLowerCase());
                        });
                      },
                      onSelected: (String selection) {
                        _universityController.text = selection;
                        _isUniversitySelected = true;
                      },
                      fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
                        _universityController.text = controller.text;
                        return TextField(
                          controller: controller,
                          focusNode: focusNode,
                          decoration: const InputDecoration(
                            labelText: 'University',
                            labelStyle: TextStyle(color: Colors.black),
                            fillColor: Colors.black,
                          ),
                          onChanged: (value) {
                            _isUniversitySelected = false;
                          },
                        );
                      },
                      optionsViewBuilder: (context, onSelected, options) {
                        return Align(
                          alignment: Alignment.topLeft,
                          child: Material(
                            elevation: 4.0,
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                  maxHeight: 200,
                                  maxWidth: MediaQuery.of(context).size.width * 0.6),
                              child: ListView.builder(
                                padding: EdgeInsets.zero,
                                itemCount: options.length,
                                itemBuilder: (BuildContext context, int index) {
                                  final String option = options.elementAt(index);

                                  return InkWell(
                                    onTap: () => onSelected(option),
                                    child: Container(
                                      color: Colors.white,
                                      padding: const EdgeInsets.all(8.0),
                                      child: Text(
                                        option,
                                        style: const TextStyle(fontSize: 16, color: Colors.black),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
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
                    Navigator.pop(context);
                  },
                  child: const Text("Already have an account? Login",
                      style: TextStyle(color: Colors.black)),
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
