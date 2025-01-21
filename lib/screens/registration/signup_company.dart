import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:location_picker_text_field/open_street_location_picker.dart';
import 'package:swe2/services/loading_page.dart';

import '../../models/company.dart';

class SignUpCompany extends StatefulWidget {
  const SignUpCompany({super.key});

  @override
  State<SignUpCompany> createState() => _SignUpCompanyState();
}

class _SignUpCompanyState extends State<SignUpCompany> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _locationController= TextEditingController();
  final TextEditingController _webpageController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage = '';

  //signup method permits to load the responses on the textfields (thanks to controllers)
  //and by calling the company method, create on the DB the right document in the collection
  //the user id is set as docId
  //then the progam navigates to the loading page
  Future<void> _signUp() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      //parse controllers
      final String email = _emailController.text.trim();
      final String password = _passwordController.text.trim();
      final String name = _nameController.text.trim();
      final String webpage = _webpageController.text.trim();
      final String location = _locationController.text.trim();

      // Create a new company record using the Company model
      _errorMessage = await Company.createCompany(
        name: name,
        email: email,
        password: password,
        webpage: webpage,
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
          'Company',
          style: TextStyle(color: Colors.black),
        ),
      ),
      backgroundColor: Colors.white,
      body: SafeArea(
        //permits to scroll through the screen, even out of bounds height
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: deviceWidth * 0.2),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                //company logo
                SizedBox(
                  width: deviceWidth * 0.8,
                  height: deviceHeight * 0.3,
                  child: const Image(
                    image: AssetImage("images/company_logo.jpg"),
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
                TextField(
                  cursorColor: Colors.black,
                  controller: _nameController,
                  decoration: const InputDecoration(
                      labelText: 'Name',
                      labelStyle: TextStyle(color: Colors.black),
                      fillColor: Colors.black),
                ),
                SizedBox(height: deviceHeight * 0.05),
                TextField(
                  cursorColor: Colors.black,
                  controller: _emailController,
                  decoration: const InputDecoration(
                      labelText: 'Email',
                      labelStyle: TextStyle(color: Colors.black),
                      fillColor: Colors.black),
                ),
                SizedBox(height: deviceHeight * 0.05),
                TextField(
                  cursorColor: Colors.black,
                  controller: _passwordController,
                  decoration: const InputDecoration(
                      labelText: 'Password',
                      labelStyle: TextStyle(color: Colors.black),
                      fillColor: Colors.black),
                  obscureText: true,
                ),
                SizedBox(height: deviceHeight * 0.05),
                TextField(
                  cursorColor: Colors.black,
                  controller: _webpageController,
                  decoration: const InputDecoration(
                      labelText: 'Webpage',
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
