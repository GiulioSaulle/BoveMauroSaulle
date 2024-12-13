import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../decorators/drawers/company_drawer_mapper.dart';
import '../../decorators/lists.dart';
import '../../models/internship.dart';
import '../../models/student.dart';
import '../../models/university.dart';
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
  late ScrollController _scrollController;
  bool _hasMoreData = true;
  String _searchQuery = '';
  String _sortOption = 'Name'; // Default sorting option
  bool _showMineOnly = true; // Show only current company's internships by default
  List<Internship> _internships = [];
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

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent &&
        !_isFetchingMore &&
        _hasMoreData) {
      _fetchMoreData();
    }
  }

  Future<void> _fetchMoreData() async {
    final moreInternships = await _fetchInternships(fetchMore: true);
    if (moreInternships.isNotEmpty) {
      setState(() {
        _internships.addAll(moreInternships);
      });
    } else {
      _hasMoreData = false;
    }
  }

  void _fetchData() async {
    setState(() {
      _internships = []; //clear the internships list
      _students = [];
      _universities = [];
      _lastInternshipDoc = null;
      _lastStudentDoc = null;
      _lastUniversityDoc = null;
      _hasMoreData = true; // Reset hasMoreData flag
    });

    final fetchedInternships = await _fetchInternships();
    final students = await _fetchStudents();
    final universities = await _fetchUniversities();

    setState(() {
      _internships = fetchedInternships;
      _students = students;
      _universities = universities;
    });
  }

  Future<List<Internship>> _fetchInternships({bool fetchMore = false}) async {
    if (_isFetchingMore && fetchMore) return [];
    try {
      Query<Map<String, dynamic>> query = FirebaseFirestore.instance.collection('internships');

      if (_showMineOnly) {
        if (widget.company.internshipIds.isNotEmpty) {
          query = query.where(FieldPath.documentId, whereIn: widget.company.internshipIds);
        } else {
          return [];
        }
      }

      query = query.orderBy('title').limit(_pageSize);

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
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Text(
                            'Sort by:',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: DropdownButton<String>(
                              value: _sortOption,
                              isExpanded: true, // Allow dropdown to expand horizontally
                              items: [
                                DropdownMenuItem(value: 'Name', child: Text('Name')),
                                DropdownMenuItem(value: 'Ending First', child: Text('Ending First')),
                                DropdownMenuItem(value: 'First to Begin', child: Text('First to Begin')),
                              ],
                              onChanged: _onSortChanged,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        Text('Show Mine Only'),
                        SizedBox(width: 3),
                        Switch(
                          value: _showMineOnly,
                          onChanged: (value) {
                            setState(() {
                              _showMineOnly = value;
                              _fetchData();
                            });
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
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
              Tab(text: "Universities"),
            ],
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
                  source: "company_homepage",
                  studentId: "none",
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
