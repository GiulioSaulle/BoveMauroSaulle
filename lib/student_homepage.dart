import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'services/utility_functions.dart';
import 'services/student_drawer_mapper.dart';
import 'student_info.dart';
import 'services/student.dart';

/*
class _studentHomePageState extends State<studentHomePage> {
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

    // Initialize the TabController
    _tabController = TabController(length: 3, vsync: this);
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
      drawer: customDrawer(context, widget.student),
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
                  widget.student.name.isNotEmpty
                      ? 'Welcome ${widget.student.name}'
                      : 'Loading...',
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
*/
class studentHomePage extends StatefulWidget {
  final User? user;
  final Student student;

  studentHomePage({super.key, this.user, required this.student});

  @override
  State<studentHomePage> createState() => _studentHomePageState();
}

class _studentHomePageState extends State<studentHomePage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();

    // Initialize the TabController
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    // Dispose the TabController to prevent memory leaks
    _tabController.dispose();
    super.dispose();
  }

  Future<List<Map<String, dynamic>>> _fetchStudentData() async {
    try {
      // Query the Firestore `student` collection
      QuerySnapshot<Map<String, dynamic>> snapshot =
      await FirebaseFirestore.instance.collection('student').get();

      // Parse the data into a list of maps
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'title': data['name'] ?? 'Unknown',
          'params': [data['email'] ?? 'No email provided'],
          'image': data['photoUrl'] ?? 'assets/images/default_icon.png', // Default photo if none is provided
          'footer': 'Student',
        };
      }).toList();
    } catch (e) {
      print('Error fetching student data: $e');
      return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    double deviceHeight = MediaQuery.of(context).size.height;
    double deviceWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      extendBody: true,
      appBar: AppBar(
        iconTheme: IconThemeData(color: Colors.orange, size: deviceHeight * 0.05),
        backgroundColor: Colors.transparent,
        centerTitle: true,
        title: const Text(''),
      ),
      drawer: customDrawer(context, widget.student), // Use custom drawer for Student
      backgroundColor: Colors.white,
      body: Column(
        children: [
          CustomTabBar(
            tabController: _tabController,
            tabTitles: ["Internship", "Student", "University"],
          ),
          // TabBarView for the corresponding content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                //THERE MUST BE AS MUCH _buildBlockListView AS TILES
                _buildBlockListView([
                  {
                    'title': 'Block 3',
                    'params': ['Parameter X', 'Parameter Y'],
                    'image': 'assets/images/sample3.png',
                    'footer': 'Footer Text 3',
                  },
                ]),
                FutureBuilder<List<Map<String, dynamic>>>(
                  future: _fetchStudentData(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      return Center(child: Text('Error: ${snapshot.error}'));
                    }
                    if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return const Center(child: Text('No students found.'));
                    }
                    return _buildBlockListView(snapshot.data!);
                  },
                ),
                _buildBlockListView([
                  {
                    'title': 'Block 4',
                    'params': ['Parameter 4', 'Parameter 5'],
                    'image': 'assets/images/sample4.png',
                    'footer': 'Footer Text 4',
                  },
                ]),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Helper method to build a ListView of CustomTile widgets
  Widget _buildBlockListView(List<Map<String, dynamic>> items) {
    return ListView.builder(
      itemCount: items.length,
      padding: const EdgeInsets.all(16.0),
      itemBuilder: (context, index) {
        final item = items[index];
        return CustomTile(
          title: item['title'],
          params: List<String>.from(item['params']),
          image: item['image'],
          footer: item['footer'],
        );
      },
    );
  }
}