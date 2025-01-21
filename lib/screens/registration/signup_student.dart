import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:location_picker_text_field/open_street_location_picker.dart';
import 'package:swe2/services/loading_page.dart';

import '../../models/student.dart';

class SignUpStudent extends StatefulWidget {
  const SignUpStudent({super.key});

  @override
  State<SignUpStudent> createState() => _SignUpStudentState();
}

class _SignUpStudentState extends State<SignUpStudent> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _surnameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _universityController = TextEditingController();
  bool _isLoading = false;
  bool _isUniversitySelected = false;
  String? _errorMessage = '';

  //signup method permits to load the responses on the textfields (thanks to controllers)
  //and by calling the student method, create on the DB the right document in the collection
  //the user id is set as docId
  //then the program navigates to the loading page
  //if there is no university selected a student CAN NOT sign up
  Future<void> _signUp() async {
    //check for university selection
    if (!_isUniversitySelected) {
      setState(() {
        _errorMessage = 'Please select a university from the list.';
      });
      return;
    }

    //load animation & visuals update
    _isLoading = true;
    _errorMessage = '';

    //retrieve the strings
    try {
      final String name = _nameController.text.trim();
      final String surname = _surnameController.text.trim();
      final String email = _emailController.text.trim();
      final String password = _passwordController.text.trim();
      final String university = _universityController.text.trim();
      final String location = _locationController.text.trim();

      _errorMessage = await Student.createStudent(
        name: name,
        surname: surname,
        email: email,
        password: password,
        university: university,
        location: location,
      );

      //check if there is an error message
      if(_errorMessage==null){
        //navigate to loading page if successful registration
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => LoadingPage()),
        );
      }
      //print generic error
    } on FirebaseAuthException catch (e) {
      print(e);
    }finally {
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
                //student logo
                SizedBox(
                  width: deviceWidth * 0.8,
                  height: deviceHeight * 0.3,
                  child: const Image(
                    image: AssetImage("images/student_logo.jpg"),
                    fit: BoxFit.contain,
                  ),
                ),
                SizedBox(height: deviceHeight * 0.05),
                //error message
                if(_errorMessage != null)
                  Padding(
                  padding: const EdgeInsets.only(top: 20),
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
                SizedBox(height: deviceHeight * 0.05),
                //location
                Container(
                  child: LocationPicker(
                    label: "Location",
                    controller: _locationController,
                    onSelect: (data) {
                      _locationController.text = data.displayname;
                    },
                  ),
                ),
                SizedBox(height: deviceHeight * 0.05),
                //name
                TextField(
                  cursorColor: Colors.black,
                  controller: _nameController,
                  decoration: const InputDecoration(
                      labelText: 'Name',
                      labelStyle: TextStyle(color: Colors.black),
                      fillColor: Colors.black),
                ),
                SizedBox(height: deviceHeight * 0.05),
                //surname
                TextField(
                  cursorColor: Colors.black,
                  controller: _surnameController,
                  decoration: const InputDecoration(
                      labelText: 'Surname',
                      labelStyle: TextStyle(color: Colors.black),
                      fillColor: Colors.black),
                ),
                SizedBox(height: deviceHeight * 0.05),
                //using a stream to autofill universities
                StreamBuilder<List<String>>(
                  stream: Student.getUniversities(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const Text(
                        'No university registered yet!',
                        style: TextStyle(color: Colors.redAccent),
                      );
                    }

                    List<String> universityNames = snapshot.data!;

                    return Autocomplete<String>(
                      optionsBuilder: (TextEditingValue textEditingValue) {
                        if (textEditingValue.text.isEmpty) {
                          return const Iterable<String>.empty();
                        }
                        return universityNames.where((String option) {
                          return option
                              .toLowerCase()
                              .contains(textEditingValue.text.toLowerCase());
                        });
                      },
                      onSelected: (String selection) {
                        _universityController.text = selection;
                        _isUniversitySelected = true;
                      },
                      fieldViewBuilder:
                          (context, controller, focusNode, onFieldSubmitted) {
                        _universityController.text = controller.text;
                        return TextField(
                          controller: controller,
                          focusNode: focusNode,
                          decoration: const InputDecoration(
                            labelText: 'University',
                          ),
                          onChanged: (value) {
                            _isUniversitySelected = false;
                          },
                        );
                      },
                    );
                  },
                ),
                SizedBox(height: deviceHeight * 0.05),
                //email
                TextField(
                  cursorColor: Colors.black,
                  controller: _emailController,
                  decoration: const InputDecoration(
                      labelText: 'Email',
                      labelStyle: TextStyle(color: Colors.black),
                      fillColor: Colors.black),
                ),
                SizedBox(height: deviceHeight * 0.05),
                //password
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
                    // Navigate back to the login screen
                    Navigator.pop(context);
                  },
                  child: const Text("Already have an account? Login",
                      style: TextStyle(color: Colors.black)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
