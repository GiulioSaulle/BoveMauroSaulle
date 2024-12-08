import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:swe2/loading_page.dart';
import '../home/student_homepage.dart';
import '../registration/signup.dart';

//TODO implement a more secure approach for password check

class SignIn extends StatefulWidget {
  const SignIn({super.key});

  @override
  _SignInState createState() => _SignInState();
}

class _SignInState extends State<SignIn> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;
  String _errorMessage = ''; // Variable to store error message

  Future<void> _signIn() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
      print("Login successful: ${userCredential.user?.email}");
      // Navigate to the next screen
    } on FirebaseAuthException catch (e) {
      setState(() {
        if (e.code == 'user-not-found') {
          _errorMessage = 'No user found for that email.';
        } else if (e.code == 'wrong-password') {
          _errorMessage = 'Wrong password provided.';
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
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => LoadingPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    double deviceHeight = MediaQuery.of(context).size.height;
    double deviceWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        centerTitle: true,
        title: const Text('Login', style: TextStyle(color: Colors.black),),
      ),
      backgroundColor: Colors.white,
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: deviceWidth*0.2),
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image(image: AssetImage("images/S&Clogo.jpeg")),
              TextField(
                style: const TextStyle(color: Colors.black),
                cursorColor: Colors.black,
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Email', labelStyle: TextStyle(color: Colors.black), fillColor: Colors.white),
              ),
              Padding(padding: EdgeInsets.only(top: deviceHeight*0.05)),
              TextField(
                style: const TextStyle(color: Colors.black),
                cursorColor: Colors.black,
                controller: _passwordController,
                decoration: const InputDecoration(labelText: 'Password', labelStyle: TextStyle(color: Colors.black), fillColor: Colors.white),
                obscureText: true,
              ),
              const SizedBox(height: 20),
              _isLoading
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                    onPressed: _signIn,
                    child: const Text('Login', style: TextStyle(color: Colors.black),),
              ),
              const SizedBox(height: 20),
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const SignUp()),
                  );
                },
                child: const Text("Not registered yet? Sign up!", style: TextStyle(color: Colors.black),),
              ),
              if (_errorMessage.isNotEmpty) // Display error message if it exists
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
    );
  }
}
