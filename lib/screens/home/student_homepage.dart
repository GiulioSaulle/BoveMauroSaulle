import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../models/university.dart';
import '../../services/utility_functions.dart';
import '../internship/internship_detail_page.dart';
import '../../models/internship.dart'; // Import the Internship class
import '../../services/student_drawer_mapper.dart';
import '../info/student_info.dart';
import '../../models/student.dart';

class studentHomePage extends StatefulWidget {
  final User? user;
  final Student student;

  studentHomePage({super.key, this.user, required this.student});

  @override
  State<studentHomePage> createState() => _studentHomePageState();
}

class _studentHomePageState extends State<studentHomePage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late ScrollController _scrollController;
  bool _hasMoreData = true;
  String _searchQuery = '';
  List<Internship> _internships = []; // Updated to use Internship objects
  List<Student> _students = [];
  List<University> _universities = [];
  final int _pageSize = 10;
  DocumentSnapshot? _lastDocument;
  bool _isFetchingMore = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);

    _fetchData();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  String formatDate(DateTime date) {
    String month = date.month.toString().padLeft(2, '0'); // Ensure two-digit month
    String year = date.year.toString();
    return '$month/$year';
  }

  Future<void> _fetchData() async {
    _internships = await _fetchInternships();
    _students = await _fetchStudents();
    _universities = await _fetchUniversities();
    setState(() {});
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent &&
        !_isFetchingMore &&
        _hasMoreData) {
      _fetchMoreInternships();
    }
  }

  Future<void> _fetchMoreInternships() async {
    final moreData = await _fetchInternships(fetchMore: true);
    if (moreData.isNotEmpty) {
      setState(() {
        _internships.addAll(moreData);
      });
    } else {
      _hasMoreData = false;
    }
  }

  Future<List<Internship>> _fetchInternships({bool fetchMore = false}) async {
    if (_isFetchingMore && fetchMore) return []; // Prevent concurrent fetches

    try {
      Query<Map<String, dynamic>> query = FirebaseFirestore.instance
          .collection('internships')
          .withConverter<Map<String, dynamic>>(
        fromFirestore: (snapshot, _) => snapshot.data()!,
        toFirestore: (data, _) => data,
      )
          .orderBy('title')
          .limit(_pageSize);

      if (fetchMore && _lastDocument != null) {
        query = query.startAfterDocument(_lastDocument!);
      }

      QuerySnapshot<Map<String, dynamic>> snapshot = await query.get();

      if (snapshot.docs.isNotEmpty) {
        _lastDocument = snapshot.docs.last; // Update the last document
      }

      return snapshot.docs.map((doc) => Internship.fromDocument(doc)).toList();
    } catch (e) {
      print('Error fetching internships: $e');
      return [];
    } finally {
      _isFetchingMore = false;
    }
  }

  Future<List<Student>> _fetchStudents() async {
    try {
      QuerySnapshot<Map<String, dynamic>> snapshot =
      await FirebaseFirestore.instance.collection('students').get();

      return snapshot.docs.map((doc) => Student.fromDocument(doc)).toList();
    } catch (e) {
      print('Error fetching students: $e');
      return [];
    }
  }

  Future<List<University>> _fetchUniversities() async {
    try {
      QuerySnapshot<Map<String, dynamic>> snapshot =
      await FirebaseFirestore.instance.collection('universities').get();

      return snapshot.docs.map((doc) => University.fromDocument(doc)).toList();
    } catch (e) {
      print('Error fetching universities: $e');
      return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      appBar: AppBar(
        iconTheme: IconThemeData(color: Colors.orange),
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
      drawer: customDrawer(context, widget.student),
      body: Column(
        children: [
          TabBar(
            controller: _tabController,
            tabs: [
              Tab(text: "Internships"),
              Tab(text: "Students"),
              Tab(text: "Universities"),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                //THERE MUST BE AS MUCH _buildBlockListView AS TILES
                _buildInternshipList(_internships),
                _buildStudentList(_students),
                _buildUniversityList(_universities),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInternshipList(List<Internship> internships) {
    final filteredInternships = internships.where((internship) {
      final title = internship.title.toLowerCase();
      final description = internship.description.toLowerCase();
      return title.contains(_searchQuery) || description.contains(_searchQuery);
    }).toList();

    if (filteredInternships.isEmpty) {
      return const Center(child: Text('No results found.'));
    }

    return ListView.builder(
      controller: _scrollController,
      itemCount: filteredInternships.length,
      padding: const EdgeInsets.all(16.0),
      itemBuilder: (context, index) {
        final internship = filteredInternships[index];
        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => InternshipDetailPage(
                  internship: internship,
                  studentId: widget.student.uid,
                ),
              ),
            );
          },
          child: CustomTile(
            title: internship.title,
            params: [
              internship.description,
              "",
              "",
              'Start: ${formatDate(internship.startingDate)}',
              'End: ${formatDate(internship.endingDate)}',
            ],
            image: 'images/default_icon.png',
            footer: 'Internship',
          ),
        );
      },
    );
  }

  Widget _buildStudentList(List<Student> students) {
    final filteredStudents = students.where((student) {
      final name = student.name.toLowerCase();
      final email = student.email.toLowerCase();
      return name.contains(_searchQuery) || email.contains(_searchQuery);
    }).toList();

    return ListView.builder(
      itemCount: filteredStudents.length,
      itemBuilder: (context, index) {
        final student = filteredStudents[index];
        return ListTile(
          title: Text(student.name),
          subtitle: Text(student.email),
        );
      },
    );
  }

  Widget _buildUniversityList(List<University> universities) {
    final filteredUniversities = universities.where((university) {
      final name = university.name.toLowerCase();
      final location = university.location.toLowerCase();
      return name.contains(_searchQuery) || location.contains(_searchQuery);
    }).toList();

    return ListView.builder(
      itemCount: filteredUniversities.length,
      itemBuilder: (context, index) {
        final university = filteredUniversities[index];
        return ListTile(
          title: Text(university.name),
          subtitle: Text(university.location),
        );
      },
    );
  }
}
