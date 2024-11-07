import 'dart:math';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'services/drawer_mapper.dart';

class HomePage extends StatefulWidget {
  User? user;

  HomePage({super.key, this.user});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final PageController _pageController = PageController(viewportFraction: 0.8);
  int _currentPage = 0;

  Future<void> _signOut() async {
    await _auth.signOut();
    // Handle post sign-out navigation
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
    // Dispose the PageController when the widget is disposed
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
      drawer: customDrawer(context),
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
                  'Welcome ',
                  style: TextStyle(
                      fontSize: deviceHeight * 0.04,
                      color: Colors.black,
                      fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

