import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../decorators/drawers/company_drawer.dart';
import '../../decorators/lists.dart';
import '../../models/internship.dart';
import '../../models/student.dart';
import '../../models/university.dart';
import '../../models/company.dart';
import '../../services/sorting_list.dart';
import '../../services/fetch_logic.dart';

//homepage of the company
//this is the central part of the application, from here we fetch, check and interact with users
//and other agents of the application
class CompanyHomePage extends StatefulWidget {
  final User? user;
  final Company company;

  CompanyHomePage({super.key, this.user, required this.company});

  @override
  State<CompanyHomePage> createState() => _CompanyHomePageState();
}

class _CompanyHomePageState extends State<CompanyHomePage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late ScrollController _scrollController;String _searchQuery = '';
  //default sorting option
  String _sortOption = 'Name';
  //show only current company's internships by default
  bool _showMineOnly = true;
  List<Internship> _internships = [];
  List<Company> _companies = [];
  List<Student> _students = [];
  List<University> _universities = [];
  final FetchLogic _fetchLogic = FetchLogic();

  //initialize the object
  //scroll controller to get actual position
  //tab controller to get actual set
  @override
  void initState() {
    _fetchData();
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _scrollController = ScrollController();

    //add listener to rebuild the page if tab index changes
    _tabController.addListener(() {
      //rebuild UI when tab changes
      setState(() {});
    });
  }

  //dispose local content
  @override
  void dispose() {
    _scrollController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  //handler for changing the order
  void _updateSortOption(String newValue) {
    setState(() {
      _sortOption = newValue;
    });
  }

  //fetch the data from the db
  void _fetchData() async {
    setState(() {
      _internships = [];
      _companies = [];
      _students = [];
      _universities = [];
    });

    //lists fetching requests
    final internships = await _fetchLogic.fetchInternships(showMineOnly: _showMineOnly, filterValues: widget.company.internshipIds);
    final companies = await _fetchLogic.fetchCompanies(showMineOnly: false, filterByField: '', filterValues: []);
    final students = await _fetchLogic.fetchStudents(showMineOnly: false, universityName: '');
    final universities = await _fetchLogic.fetchUniversities();

    //set local Lists correctly
    setState(() {
      //DO NOT take internships with states Terminated, Archived or Interviewing that are NOT of this company
      //also don't take Interviewing that this student is not applied to
      _internships = internships
          .where((internship) => (!(internship.status == 'Terminated' && internship.companyId != widget.company.uid) &&
          !(internship.status == 'Archived' && internship.companyId != widget.company.uid) &&
          !(internship.status == 'Interviewing' && internship.companyId != widget.company.uid)
      ))
          .toList();      _companies = companies;
      _students = students;
      _universities = universities;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      appBar: AppBar(
        iconTheme: IconThemeData(color: Colors.black),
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
                              onChanged: (newValue) => onSortChanged(newValue, () => sortData(
                                tabIndex: _tabController.index,
                                internships: _internships,
                                companies: _companies,
                                students: _students,
                                universities: _universities,
                                sortOption: _sortOption,
                              ), _updateSortOption),
                              isDense: true,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _tabController.index == 0 ?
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
                    ) :
                    Row(
                      children: [
                        SizedBox(width: 3),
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
              Tab(text: "Companies"),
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
                  onRefresh: _fetchData,
                ),
                buildCompanyList(
                    companies: _companies,
                    searchQuery: _searchQuery,
                    source: "company_homepage"),
                buildStudentList(
                  students: _students,
                  searchQuery: _searchQuery,
                  source: "company_homepage",
                  companyId: widget.company.uid,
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
