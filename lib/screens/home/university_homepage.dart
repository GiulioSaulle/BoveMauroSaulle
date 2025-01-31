import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../models/company.dart';
import '../../models/internship.dart';
import '../../decorators/drawers/university_drawer.dart';
import '../../models/university.dart';
import '../../models/student.dart';
import '../../decorators/lists.dart';
import '../../services/fetch_logic.dart';

//homepage of the university
//this is the central part of the application, from here we fetch, check and interact with users
//and other agents of the application
class UniversityHomePage extends StatefulWidget {
  final User? user;
  final University university;

  const UniversityHomePage({super.key, this.user, required this.university});

  @override
  State<UniversityHomePage> createState() => _UniversityHomePageState();
}

class _UniversityHomePageState extends State<UniversityHomePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late ScrollController _scrollController;
  final String _searchQuery = '';
  String _sortOption = 'Name';
  bool _showMineOnly = false;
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

    //lists fetching requests
    final internships = await _fetchLogic.fetchInternships(
        showMineOnly: false, filterValues: []);
    final companies = await _fetchLogic.fetchCompanies(
        showMineOnly: false, filterByField: '', filterValues: []);
    final students = await _fetchLogic.fetchStudents(
        showMineOnly: false, universityName: '');
    final universities = await _fetchLogic.fetchUniversities();

    //set local Lists correctly
    setState(() {
      _internships = internships;
      _companies = companies;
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
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          const Text(
                            'Sort by:',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.white, // Change this to your desired color
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: DropdownButton<String>(
                              key: Key('sortBy'),
                              value: _sortOption,
                              isExpanded: true,
                              items: const [
                                DropdownMenuItem(
                                    value: 'Name', child: Text('Name')),
                                DropdownMenuItem(
                                    value: 'Ending First',
                                    child: Text('Ending First')),
                                DropdownMenuItem(
                                    value: 'First to Begin',
                                    child: Text('First to Begin')),
                              ],
                              onChanged: (value) {},
                              isDense: true,
                              style: const TextStyle(
                                fontSize: 16, // Set text size
                                color: Colors.white, // Dropdown text color
                              ),
                              dropdownColor: Colors.teal[800], // Dropdown menu background color
                              iconEnabledColor: Colors.white, // Dropdown icon color
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_tabController.index == 1)
                      Row(
                        children: [
                          const Text('Show Mine Only'),
                          const SizedBox(width: 3),
                          Switch(
                            key: Key('mySwitch'),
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
      drawer: customDrawer(context, widget.university),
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
                    studentId: "none"),
                buildCompanyList(
                    companies: _companies,
                    searchQuery: _searchQuery,
                    source: "university_homepage"),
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
