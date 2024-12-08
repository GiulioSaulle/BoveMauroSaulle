import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../services/company_drawer_mapper.dart';
import '../../services/utility_functions.dart';
import '../../models/company.dart';

class CompanyHomePage extends StatefulWidget {
  final User? user;
  final Company company;

  CompanyHomePage({super.key, this.user, required this.company});

  @override
  State<CompanyHomePage> createState() => _CompanyHomePageState();
}

class _CompanyHomePageState extends State<CompanyHomePage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = '';
  List<Map<String, dynamic>> _internships = [];
  List<Map<String, dynamic>> _student = [];
  List<Map<String, dynamic>> _applications = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _fetchData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _fetchData() async {
    _internships = await _fetchInternships();
    _student = await _fetchStudent();
    _applications = [
      {
        'title': 'Application 1',
        'params': ['Status: Pending'],
        'image': 'assets/images/sample1.png',
        'footer': 'Application',
      },
    ];

    setState(() {});
  }

  Future<List<Map<String, dynamic>>> _fetchInternships() async {
    try {
      QuerySnapshot<Map<String, dynamic>> snapshot =
      await FirebaseFirestore.instance.collection('internships').get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'title': data['title'] ?? 'Unknown Internship',
          'params': [data['description'] ?? 'No description provided'],
          'image': 'assets/images/default_icon.png',
          'footer': 'Internship',
        };
      }).toList();
    } catch (e) {
      print('Error fetching internships: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> _fetchStudent() async {
    try {
      QuerySnapshot<Map<String, dynamic>> snapshot =
      await FirebaseFirestore.instance.collection('student').get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'title': data['name'] ?? 'Unknown Student',
          'params': [data['email'] ?? 'No email provided'],
          'image': 'assets/images/default_icon.png',
          'footer': 'Student',
        };
      }).toList();
    } catch (e) {
      print('Error fetching student: $e');
      return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    double deviceHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: AppBar(
        iconTheme: IconThemeData(color: Colors.orange, size: deviceHeight * 0.05),
        backgroundColor: Colors.transparent,
        centerTitle: true,
        title: const Text(''),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              onChanged: (value) {
                setState(() {
                  _searchQuery = value.toLowerCase();
                });
              },
              decoration: InputDecoration(
                hintText: 'Search...',
                prefixIcon: Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25.0),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ),
      ),
      drawer: customDrawer(context, widget.company),
      body: Column(
        children: [
          TabBar(
            controller: _tabController,
            tabs: [
              Tab(text: "Internships"),
              Tab(text: "Students"),
              Tab(text: "Applications"),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildFilteredList(_internships),
                _buildFilteredList(_student),
                _buildFilteredList(_applications),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilteredList(List<Map<String, dynamic>> items) {
    final filteredItems = items.where((item) {
      final title = item['title']?.toLowerCase() ?? '';
      final params = item['params'].join(' ').toLowerCase();
      return title.contains(_searchQuery) || params.contains(_searchQuery);
    }).toList();

    if (filteredItems.isEmpty) {
      return const Center(child: Text('No results found.'));
    }

    return ListView.builder(
      itemCount: filteredItems.length,
      padding: const EdgeInsets.all(16.0),
      itemBuilder: (context, index) {
        final item = filteredItems[index];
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
