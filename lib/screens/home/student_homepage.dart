import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:swe2/models/company.dart';
import '../../decorators/lists.dart';
import '../../models/university.dart';
import '../../models/internship.dart';
import '../../decorators/drawers/student_drawer.dart';
import '../../models/student.dart';
import '../../services//sorting_list.dart';
import '../../services//fetch_logic.dart';

//TODO IMPLEMENT THE INTERNSHIP SELECTION
//YOU'LL NEED TO ADD A COLLECTION IN STUDENT WITH ALL ITS APPLICATIONS

//homepage of the student
//this is the central part of the application, from here we fetch, check and interact with users
//and other agents of the application
class StudentHomePage extends StatefulWidget {
  final User? user;
  final Student student;

  const StudentHomePage({super.key, this.user, required this.student});

  @override
  State<StudentHomePage> createState() => _StudentHomePageState();
}

class _StudentHomePageState extends State<StudentHomePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late ScrollController _scrollController;
  String _searchQuery = '';
  String _sortOption = 'Name';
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
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _scrollController = ScrollController();
    _fetchData();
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

  //fetch data from the db
  Future<void> _fetchData() async {
    //clear to avoid inconsistencies
    setState(() {
      _internships = [];
      _companies = [];
      _students = [];
      _universities = [];
    });

    //call to fetch methods in fetchLogic
    final internships = await _fetchLogic.fetchInternships(showMineOnly: false, filterValues: []);
    final companies = await _fetchLogic.fetchCompanies(showMineOnly: false, filterByField: '', filterValues: []);
    final students = await _fetchLogic.fetchStudents(showMineOnly: false, universityName: '');
    final universities = await _fetchLogic.fetchUniversities();

    //set local Lists correctly
    setState(() {
      //DO NOT take internships with states Terminated or Archived that are NOT of this student
      //also don't take Interviewing that this student is not applied to
      _internships = internships
          .where((internship) => (!(internship.status == 'Terminated' && internship.employee != widget.student.uid) &&
          !(internship.status == 'Archived' && internship.employee != widget.student.uid) &&
          !(internship.status == 'Interviewing' && !(internship.applications.contains(widget.student.uid)))
      ))
          .toList();
      print(_internships);
      _companies = companies;
      print(_companies);
      _students = students;
      _universities = universities;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: true,
        title: const Text(''),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(120),
          child: Column(
            children: [
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: TextField(
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value.toLowerCase();
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'Search...',
                    prefixIcon: const Icon(Icons.search),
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
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    const Text(
                      'Sort by:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white, // Change this to your desired color
                      ),
                    ),

                    const SizedBox(width: 20),
                    //selector
                    DropdownButton<String>(
                      value: _sortOption,
                      items: const [
                        //name
                        DropdownMenuItem(value: 'Name', child: Text('Name')),
                        //ending first
                        DropdownMenuItem(
                            value: 'Ending First', child: Text('Ending First')),
                        //first to begin
                        DropdownMenuItem(
                            value: 'First to Begin',
                            child: Text('First to Begin')),
                      ],
                      onChanged: (newValue) => onSortChanged(
                          newValue,
                          () => sortData(
                                tabIndex: _tabController.index,
                                internships: _internships,
                                companies: _companies,
                                students: _students,
                                universities: _universities,
                                sortOption: _sortOption,
                              ),
                          _updateSortOption),
                      isDense: true,
                      style: const TextStyle(
                        fontSize: 16, // Set text size
                        color: Colors.white, // Dropdown text color
                      ),
                      dropdownColor: Colors.teal[800], // Dropdown menu background color
                      iconEnabledColor: Colors.white, // Dropdown icon color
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
            tabs: const [
              Tab(text: "Internships"),
              Tab(text: "Companies"),
              Tab(text: "Students"),
              Tab(text: "Universities"),
            ],
            onTap: (index) => setState(() => sortData(
                  tabIndex: index,
                  internships: _internships,
                  companies: _companies,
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
                    studentId: widget.student.uid),
                buildCompanyList(
                    companies: _companies,
                    searchQuery: _searchQuery,
                    source: "student_homepage"),
                buildStudentList(
                  students: _students,
                  searchQuery: _searchQuery,
                  source: "student_homepage",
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
