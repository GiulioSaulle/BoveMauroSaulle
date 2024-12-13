import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../decorators/lists.dart';
import '../../models/university.dart';
import '../../models/internship.dart';
import '../../decorators/drawers/student_drawer_mapper.dart';
import '../../models/student.dart';
import '../../services//sorting_list.dart';
import '../../services//fetch_logic.dart';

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
  String _sortOption = 'Name';
  List<Internship> _internships = [];
  List<Student> _students = [];
  List<University> _universities = [];
  final int _pageSize = 10;
  DocumentSnapshot? _lastInternshipDoc;
  DocumentSnapshot? _lastStudentDoc;
  DocumentSnapshot? _lastUniversityDoc;
  bool _isFetchingMore = false;

  final FetchLogic _fetchLogic = FetchLogic();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _scrollController = ScrollController();
    _scrollController.addListener(() => onScroll(
      scrollController: _scrollController,
      isFetchingMore: _isFetchingMore,
      hasMoreData: _hasMoreData,
      fetchMoreData: _fetchMoreData,
    ));
    _fetchData();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  void _updateSortOption(String newValue) {
    setState(() {
      _sortOption = newValue;
    });
  }

  Future<void> _fetchData() async {
    await _fetchLogic.fetchData(
      showMineOnly: false,
      universityName: '',
      pageSize: _pageSize,
      setInternships: (data) => setState(() => _internships = data),
      setStudents: (data) => setState(() => _students = data),
      setUniversities: (data) => setState(() => _universities = data),
    );
  }

  Future<void> _fetchMoreData() async {
    await _fetchLogic.fetchMoreData(
      tabIndex: _tabController.index,
      showMineOnly: false,
      universityName: '',
      pageSize: _pageSize,
      lastInternshipDoc: _lastInternshipDoc,
      lastStudentDoc: _lastStudentDoc,
      lastUniversityDoc: _lastUniversityDoc,
      updateInternships: (data) => setState(() => _internships.addAll(data)),
      updateStudents: (data) => setState(() => _students.addAll(data)),
      updateUniversities: (data) => setState(() => _universities.addAll(data)),
    );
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
                    SizedBox(width: 20),
                    DropdownButton<String>(
                      value: _sortOption,
                      items: [
                        DropdownMenuItem(value: 'Name', child: Text('Name')),
                        DropdownMenuItem(value: 'Ending First', child: Text('Ending First')),
                        DropdownMenuItem(value: 'First to Begin', child: Text('First to Begin')),
                      ],
                      onChanged: (newValue) => onSortChanged(newValue, () => sortData(
                        tabIndex: _tabController.index,
                        internships: _internships,
                        students: _students,
                        universities: _universities,
                        sortOption: _sortOption,
                      ), _updateSortOption),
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
            onTap: (index) => setState(() => sortData(
              tabIndex: index,
              internships: _internships,
              students: _students,
              universities: _universities,
              sortOption: _sortOption,
            )),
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
                  source: "student_homepage",
                  studentId: widget.student.uid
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
