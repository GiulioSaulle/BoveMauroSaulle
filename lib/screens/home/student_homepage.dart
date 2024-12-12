import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../decorators/lists.dart';
import '../../models/university.dart';
import '../../models/internship.dart';
import '../../decorators/drawers/student_drawer_mapper.dart';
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
  String _sortOption = 'Name'; //default sorting option
  List<Internship> _internships = []; // Updated to use Internship objects
  List<Student> _students = [];
  List<University> _universities = [];
  final int _pageSize = 10;
  DocumentSnapshot? _lastInternshipDoc;
  DocumentSnapshot? _lastStudentDoc;
  DocumentSnapshot? _lastUniversityDoc;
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

  void _onSortChanged(String? newValue) {
    setState(() {
      _sortOption = newValue!;
      _sortData();
    });
  }

  void _sortData() {
    if (_tabController.index == 0) {
      _internships.sort((a, b) {
        switch (_sortOption) {
          case 'Ending First':
            return a.endingDate.compareTo(b.endingDate);
          case 'First to Begin':
            return a.startingDate.compareTo(b.startingDate);
          default: // 'Name' defined at start
            return a.title.toLowerCase().compareTo(b.title.toLowerCase());
        }
      });
    } else if (_tabController.index == 1) {
      _students.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    } else if (_tabController.index == 2) {
      _universities.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    }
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
      _fetchMoreData();
    }
  }

  Future<void> _fetchMoreData() async {
    if (_tabController.index == 0) {
      final moreInternships = await _fetchInternships(fetchMore: true);
      if (moreInternships.isNotEmpty) {
        setState(() {
          _internships.addAll(moreInternships);
        });
      } else {
        _hasMoreData = false;
      }
    } else if (_tabController.index == 1) {
      final moreStudents = await _fetchStudents(fetchMore: true);
      if (moreStudents.isNotEmpty) {
        setState(() {
          _students.addAll(moreStudents);
        });
      } else {
        _hasMoreData = false;
      }
    } else if (_tabController.index == 2) {
      final moreUniversities = await _fetchUniversities(fetchMore: true);
      if (moreUniversities.isNotEmpty) {
        setState(() {
          _universities.addAll(moreUniversities);
        });
      } else {
        _hasMoreData = false;
      }
    }
  }

  Future<List<Internship>> _fetchInternships({bool fetchMore = false}) async {
    if (_isFetchingMore && fetchMore) return [];
    try {
      Query<Map<String, dynamic>> query = FirebaseFirestore.instance
          .collection('internships')
          .orderBy('title')
          .limit(_pageSize);

      if (fetchMore && _lastInternshipDoc != null) {
        query = query.startAfterDocument(_lastInternshipDoc!);
      }

      QuerySnapshot<Map<String, dynamic>> snapshot = await query.get();

      if (snapshot.docs.isNotEmpty) {
        _lastInternshipDoc = snapshot.docs.last;
      }

      return snapshot.docs.map((doc) => Internship.fromDocument(doc)).toList();
    } catch (e) {
      print('Error fetching internships: $e');
      return [];
    }
  }

  Future<List<Student>> _fetchStudents({bool fetchMore = false}) async {
    if (_isFetchingMore && fetchMore) return [];
    try {
      Query<Map<String, dynamic>> query = FirebaseFirestore.instance
          .collection('student')
          .orderBy('name')
          .limit(_pageSize);

      if (fetchMore && _lastStudentDoc != null) {
        query = query.startAfterDocument(_lastStudentDoc!);
      }

      QuerySnapshot<Map<String, dynamic>> snapshot = await query.get();

      if (snapshot.docs.isNotEmpty) {
        _lastStudentDoc = snapshot.docs.last;
      }

      return snapshot.docs.map((doc) => Student.fromDocument(doc)).toList();
    } catch (e) {
      print('Error fetching students: $e');
      return [];
    }
  }

  Future<List<University>> _fetchUniversities({bool fetchMore = false}) async {
    if (_isFetchingMore && fetchMore) return [];
    try {
      Query<Map<String, dynamic>> query = FirebaseFirestore.instance
          .collection('university')
          .orderBy('name')
          .limit(_pageSize);

      if (fetchMore && _lastUniversityDoc != null) {
        query = query.startAfterDocument(_lastUniversityDoc!);
      }

      QuerySnapshot<Map<String, dynamic>> snapshot = await query.get();

      if (snapshot.docs.isNotEmpty) {
        _lastUniversityDoc = snapshot.docs.last;
      }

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
          preferredSize: Size.fromHeight(120),
          child: Column(
            children: [
              Padding(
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
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    Text(
                      'Sort\n by:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    SizedBox(width:20),
                    DropdownButton<String>(
                      value: _sortOption,
                      items: [
                        DropdownMenuItem(value: 'Name', child: Text('Name')),
                        DropdownMenuItem(value: 'Ending First', child: Text('Ending First')),
                        DropdownMenuItem(value: 'First to Begin', child: Text('First to Begin')),
                      ],
                      onChanged: _onSortChanged,
                    ),
                  ],
                ),
              ),
            ],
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
            onTap: (index) => setState(() => _sortData()), // Re-sort when changing tabs
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                buildInternshipList(
                  internships: _internships,
                  searchQuery: _searchQuery,
                  scrollController: _scrollController,
                  context: context,
                ),
                buildStudentList(
                  students: _students,
                  searchQuery: _searchQuery,
                ),
                buildUniversityList(
                  universities: _universities,
                  searchQuery: _searchQuery,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
