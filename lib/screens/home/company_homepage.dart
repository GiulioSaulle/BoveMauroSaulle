import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:swe2/decorators/drawers/company_drawer.dart';
import 'package:swe2/decorators/lists.dart';
import 'package:swe2/models/internship.dart';
import 'package:swe2/models/student.dart';
import 'package:swe2/models/university.dart';
import 'package:swe2/models/company.dart';
import 'package:swe2/services/sorting_list.dart';
import 'package:swe2/services/fetch_logic.dart';

//homepage of the company
//this is the central part of the application, from here we fetch, check and interact with users
//and other agents of the application
class CompanyHomePage extends StatefulWidget {
  final User? user;
  final Company company;

  const CompanyHomePage({super.key, this.user, required this.company});

  @override
  State<CompanyHomePage> createState() => _CompanyHomePageState();
}

class _CompanyHomePageState extends State<CompanyHomePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late ScrollController _scrollController;
  String _searchQuery = '';

  //default sorting option
  String _sortOption = 'Name';

  //show only current company's internships by default
  bool _showMineOnly = true;
  bool _isLoading = true;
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
      _isLoading = true;
      _internships = [];
      _companies = [];
      _students = [];
      _universities = [];
    });

    //this ensures that the internships are
    //always updated, also when passed from other pages
    Company fetchedCompany = await Company.fetchCompany(widget.company.uid);

    //lists fetching requests
    final internships = await _fetchLogic.fetchInternships(
        showMineOnly: _showMineOnly,
        filterValues: fetchedCompany.internshipIds);
    final companies = await _fetchLogic.fetchCompanies(
        showMineOnly: false, filterByField: '', filterValues: []);
    final students = await _fetchLogic.fetchStudents(
        showMineOnly: false, universityName: '');
    final universities = await _fetchLogic.fetchUniversities();

    //set local Lists correctly
    setState(() {
      //DO NOT take internships with states Completed, Archived or Interviewing that are NOT of this company
      //also don't take Interviewing that this student is not applied to
      _internships = internships
          .where((internship) => (!(internship.status == 'Completed' &&
                  internship.companyId != widget.company.uid) &&
              !(internship.status == 'Archived' &&
                  internship.companyId != widget.company.uid) &&
              !(internship.status == 'Interviewing' &&
                  internship.companyId != widget.company.uid)))
          .toList();
      _companies = companies;
      _students = students;
      _universities = universities;
      _isLoading = false;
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
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          const Text(
                            'Sort by:',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors
                                  .white, // Change this to your desired color
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: DropdownButton<String>(
                              key: Key('sortBy'),
                              value: _sortOption,
                              isExpanded: true,
                              // Allow dropdown to expand horizontally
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
                              dropdownColor: Colors.teal[800],
                              // Dropdown menu background color
                              iconEnabledColor:
                                  Colors.white, // Dropdown icon color
                            ),
                          ),
                        ],
                      ),
                    ),
                    _tabController.index == 0
                        ? Row(
                            children: [
                              const Text('Show Mine Only',
                                  style: TextStyle(
                                    color: Colors
                                        .white, // Change this to your desired color
                                  )),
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
                          )
                        : const Row(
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
      body: _isLoading
          ? const Center(
              child:
                  CircularProgressIndicator(),
            )
          : Column(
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
