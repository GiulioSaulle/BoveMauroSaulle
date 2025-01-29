import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:swe2/services/loading_page.dart';
import '../../services/auth_service.dart';
import '../registration/signup.dart';

bool _obscurePassword = true; // State to toggle password visibility

//regulates the sign in of the user, permitting to access via mail and password
//permits also to access the sign up selection page for different type of user
class SignIn extends StatefulWidget {
  final AuthService authService;

  SignIn({super.key, AuthService? authService}): authService=authService??AuthService();

  @override
  _SignInState createState() => _SignInState();
}

class _SignInState extends State<SignIn> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  //check if is loading already
  bool _isLoading = false;
  //stores error message
  String _errorMessage = '';
  //show reset button
  bool _showResetButton = false;

  //manage the signin process with firebase
  Future<void> _signIn() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
      _showResetButton = false;
    });

    try {
      //firebase auth function to sign in a user with email and password
      UserCredential userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        //Remove any leading and trailing spaces from email and password
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      print("Login successful: ${userCredential.user?.email}");
      // Navigate to the next screen
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => LoadingPage(authService: widget.authService,)),
      );
    } on FirebaseAuthException catch (e) {
      //error handling from firebase auth function
      //if an error is caught, clear the textfields for email and password
      switch (e.code) {
        case 'invalid-email':
          _errorMessage = 'The email address is badly formatted.';
          break;
        case 'user-not-found':
          _errorMessage = 'No user found for this email.';
          break;
        case 'invalid-credential':
          _errorMessage = 'Incorrect email or password provided.';
          _showResetButton = true;
          break;
        case 'network-request-failed':
          _errorMessage = 'Network error. Please try again.';
          break;
        default:
          _errorMessage = 'An unexpected error occurred: Please try again.';
      }
      //clear the content of email and password fields and print the error
      //code and message to the console
      _emailController.clear();
      _passwordController.clear();
      print('Error: ${e.code}, Message: ${e.message}');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  //reset password function
  Future<void> _resetPassword() async {
    String email = _emailController.text.trim();

    //check email emptiness
    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter your email first.")),
      );
      return;
    }

    try {
      //check if the user exists by attempting sign-in without a password
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: "trythis",
      );
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("No account found with this email.")),
        );
        //stop if no existence
        return;
      }
    }

    try {
      //if email exists, send the password reset email
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Password reset email sent! Check your inbox.")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: ${e.toString()}")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    //dimensions of the screen dynamically instantiated
    double deviceHeight = MediaQuery.of(context).size.height;
    double deviceWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        //center image padded
        padding: EdgeInsets.symmetric(horizontal: deviceWidth*0.2),
        //used to scroll the page up and down
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                // Screen sizes responsive
                width: MediaQuery.of(context).size.width * 0.5,
                height: MediaQuery.of(context).size.height * 0.5,
                child: Image(
                  image: AssetImage(
                    kIsWeb
                        ? "images/S&Clogo.jpeg"  // Image for the web
                        : (Platform.isAndroid
                        ? "images/logo_for_smartphone.jpg"  // Image for Android
                        : "images/S&Clogo.jpeg" // Default or other platform image
                    ),
                  ),
                  fit: BoxFit.contain,
                ),
              ),
              //email textfield
              TextField(
                style: const TextStyle(color: Colors.black),
                cursorColor: Colors.black,
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Email', labelStyle: TextStyle(color: Colors.black), fillColor: Colors.white),
              ),
              Padding(padding: EdgeInsets.only(top: deviceHeight*0.05)),
              //password textfield
              TextField(
                style: const TextStyle(color: Colors.black),
                cursorColor: Colors.black,
                controller: _passwordController,
                obscureText: _obscurePassword, // Toggle visibility based on state
                decoration: InputDecoration(
                  labelText: 'Password',
                  labelStyle: const TextStyle(color: Colors.black),
                  fillColor: Colors.white,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword ? Icons.visibility_off : Icons.visibility,
                      color: Colors.grey,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),
                ),
              ),

              const SizedBox(height: 20),
              //handle loading if button is not pressed (useful for errors)
              //if not => loading button
              _isLoading
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                    onPressed: _signIn,
                    child: Text('Login',
                      key:  Key("LoginButton"),
                    ),
              ),
              const SizedBox(height: 20),
              //sign up button
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const SignUp()),
                  );
                },
                child: const Text("Not registered yet? Sign up!", style: TextStyle(color: Colors.black),),
              ),
              //display error message if it exists
              if (_errorMessage.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 20),
                  child: Column(
                    children: [
                      Text(
                        _errorMessage,
                        style: const TextStyle(color: Colors.red),
                      ),
                      if (_showResetButton)
                        TextButton(
                          onPressed: _resetPassword,
                          child: const Text(
                            "Forgot password? Reset here",
                            style: TextStyle(color: Colors.redAccent),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
