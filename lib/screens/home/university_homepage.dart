import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../authentication/signin.dart';
import '../../services/university_drawer_mapper.dart';
import '../../models/university.dart';

class UniversityHomePage extends StatefulWidget {
  final User? user;
  final University university;

  UniversityHomePage({super.key, this.user, required this.university});

  @override
  State<UniversityHomePage> createState() => _UniversityHomePageState();
}

class _UniversityHomePageState extends State<UniversityHomePage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final PageController _pageController = PageController(viewportFraction: 0.8);
  int _currentPage = 0;

  Future<void> _signOut() async {
    await _auth.signOut();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const SignIn()),
    );
  }

  @override
  void initState() {
    super.initState();

    // Add a listener to the PageController to keep track of the current page
    _pageController.addListener(() {
      setState(() {
        _currentPage = _pageController.page!.round();
      });
    });
  }

  @override
  void dispose() {
    // Dispose of the PageController to prevent memory leaks
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double deviceHeight = MediaQuery.of(context).size.height;
    double deviceWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      extendBodyBehindAppBar: true,
      extendBody: true,
      appBar: AppBar(
        iconTheme: IconThemeData(color: Colors.orange, size: deviceHeight * 0.05),
        backgroundColor: Colors.transparent,
        centerTitle: true,
        title: const Text(''),
      ),
      drawer: customDrawer(context, widget.university), // Use custom drawer for University
      backgroundColor: Colors.white,
      body: Container(
        child: Center(
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.only(
                  top: deviceHeight * 0.15,
                  bottom: deviceHeight * 0.2,
                ),
                child: SizedBox(
                  height: deviceHeight * 0.5,
                  width: deviceWidth,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 0.4),
                child: Text(
                  widget.university.name.isNotEmpty
                      ? 'Welcome ${widget.university.name}'
                      : 'Loading...',
                  style: TextStyle(
                    fontSize: deviceHeight * 0.04,
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
