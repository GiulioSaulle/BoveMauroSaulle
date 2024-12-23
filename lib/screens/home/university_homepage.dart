import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../models/internship.dart';
import '../../services/sorting_list.dart';
import '../../decorators/drawers/university_drawer_mapper.dart';
import '../../models/university.dart';
import '../../models/student.dart';
import '../../decorators/lists.dart';
import '../../services/fetch_logic.dart';

class UniversityHomePage extends StatefulWidget {
  final User? user;
  final University university;

  UniversityHomePage({super.key, this.user, required this.university});

  @override
  State<UniversityHomePage> createState() => _UniversityHomePageState();
}

class _UniversityHomePageState extends State<UniversityHomePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late ScrollController _scrollController;
  final FetchLogic _fetchLogic = FetchLogic();
  bool _hasMoreData = true;
  String _searchQuery = '';
  String _sortOption = 'Name';
  bool _showMineOnly = false;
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
    _tabController.addListener(() {
      //TODO adjust so that when returning to the other page the value of ismine is set to false
      setState(() {
      });
    });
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


  Future<void> _fetchData() async {
    setState(() {
      _internships = []; //clear the internships list
      _students = [];
      _universities = [];
      _hasMoreData = true; // Reset hasMoreData flag
    });

    final fetchedInternships = await _fetchLogic.fetchInternships(showMineOnly: false, filterByField: '', filterValues: []);
    final students = await _fetchLogic.fetchStudents(showMineOnly: false, universityName: '');
    final universities = await _fetchLogic.fetchUniversities();

    setState(() {
      _internships = fetchedInternships;
      _students = students;
      _universities = universities;
    });
  }

  Future<void> _fetchMoreData() async {
    final moreInternships = await _fetchLogic.fetchInternships(showMineOnly: false, filterByField: '', filterValues: []);
    if (moreInternships.isNotEmpty) {
      setState(() {
        _internships.addAll(moreInternships);
      });
    } else {
      _hasMoreData = false;
    }
  }

  void _onSortChanged(String? newValue) {
    onSortChanged(
      newValue,
          () => sortData(
        tabIndex: _tabController.index,
        internships: _internships,
        students: _students,
        universities: _universities,
        sortOption: _sortOption,
      ),
          (value) => setState(() => _sortOption = value),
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
                              isExpanded: true,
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
                    if(_tabController.index==1)
                    Row(
                      children: [
                        Text('Show Mine Only'),
                        SizedBox(width: 3),
                        Switch(value: _showMineOnly, onChanged: (value) {
                            setState(() {
                              _showMineOnly = value;
                              _fetchData();});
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
      drawer: customDrawer(context, widget.university),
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
                  source: "university_homepage",
                  studentId: "none"
                ),
                buildStudentList(
                  students: _students,
                  searchQuery: _searchQuery,
                  source: "university_homepage",
                  companyId: "",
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
