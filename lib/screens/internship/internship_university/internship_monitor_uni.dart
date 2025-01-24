import 'package:flutter/material.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import 'package:swe2/decorators/tiles.dart';
import 'package:swe2/models/student.dart';
import '../../../decorators/card.dart';
import '../../../decorators/header_internship.dart';
import '../../../models/feedback.dart';
import '../../../models/internship.dart';
import '../../details/student_details.dart';

//this permits the university to see the status of the internship
//and also its applicants, his feedback (ALL feedback MUST be visible to university)
//also the university can STOP the internship, adjusting his status to Terminated
class universityInternshipMonitor extends StatefulWidget {
  final Internship internship;

  const universityInternshipMonitor({super.key, required this.internship});

  @override
  _universityInternshipMonitorState createState() =>
      _universityInternshipMonitorState();
}

class _universityInternshipMonitorState
    extends State<universityInternshipMonitor> {
  String _currentStatus = 'CVcollection';
  List<StudentFeedbackModel> studentFeedback = [];
  List<CompanyFeedbackModel> companyFeedback = [];
  final List<String> _statuses = [
    'CVcollection',
    'Interviewing',
    'Ongoing',
    'Completed',
    'Terminated',
    'Archived'
  ];

  @override
  void initState() {
    super.initState();
    //assign current status of the internship
    _currentStatus = widget.internship.status;
    //load feedback if it is in right state
    if (!(_currentStatus == "CVcollection" ||
        _currentStatus == "Interviewing")) {
      _loadFeedbackData();
    }
    print("feedback:");
    print(studentFeedback);
  }

  //fetch applicants from db
  Future<List<Student>> _fetchStudentApplicants() async {
    final applicants = widget.internship.applications;
    List<Student> students = [];

    for (final applicantId in applicants) {
      try {
        print('Fetching data for applicant ID: $applicantId');
        final student = await Student.getStudentByField('uid', applicantId);

        if (student != null) {
          print('Fetched student: ${student.name} ${student.surname} (ID: ${student.uid})');
          students.add(student);
        } else {
          print('No student found for applicant ID: $applicantId');
        }
      } catch (e) {
        print('Error fetching applicant with ID $applicantId: $e');
      }
    }

    print('Total students fetched: ${students.length}');
    return students;
  }


  //get values for progress bar based of the index of the status
  double _getProgressValue() {
    int currentIndex = _statuses.indexOf(_currentStatus);
    return currentIndex / (_statuses.length - 1);
  }

  //load the feedback of the ongoing internship
  //append the feedback of the company and student
  Future<void> _loadFeedbackData() async {
    try {
      print(widget.internship.status);
      final fetchedStudentFeedback =
          await StudentFeedbackModel.fetchFeedbackForStudent(
              widget.internship.id);
      final fetchedCompanyFeedback =
          await CompanyFeedbackModel.fetchFeedbackForCompany(
              widget.internship.id);

      //update the state
      setState(() {
        studentFeedback = fetchedStudentFeedback;
        companyFeedback = fetchedCompanyFeedback;
      });
    } catch (e) {
      print('Error loading feedback: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        body: NestedScrollView(
          headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) {
            return [
              const SliverAppBar(
                pinned: true,
                centerTitle: true,
                title: Text("Internship Details"),
                leading: BackButton(),
              ),
              //load internship header
              SliverToBoxAdapter(
                child: Container(
                  child: InternshipHeader(internship: widget.internship),
                ),
              ),
              //applicants
              //check on the applicants presence
              //if there are none print a message
              !(_currentStatus == "CVcollection" || _currentStatus == "Interviewing") ?
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _SliverTabBarDelegate(
                    const TabBar(
                      tabs: [
                        Tab(text: "Student Feedback"),
                        Tab(text: "Company Feedback"),
                      ],
                    ),
                  ),
                ) :
                SliverPersistentHeader(
                pinned: true,
                delegate: _SliverHeaderDelegate(
                  child: const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text(
                      "Applicants:",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18.0,
                      ),
                    ),
                  ),
                ),
              ),
            ];
          },
          body: (_currentStatus == "CVcollection" ||
                  _currentStatus == "Interviewing")
              ? FutureBuilder<List<Student>>(
                  future: _fetchStudentApplicants(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    } else if (snapshot.hasError) {
                      return Center(
                        child: Text(
                          'Error fetching applicants: ${snapshot.error}',
                        ),
                      );
                    } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Text("No applicants yet."),
                        ),
                      );
                    }

                    final applicants = snapshot.data!;
                    return ListView.builder(
                      padding: EdgeInsets.all(16.0),
                      itemCount: applicants.length,
                      itemBuilder: (context, index) {
                        final student = applicants[index];
                        return StudentTile(
                          student: student,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => StudentDetailPage(
                                  studentId: student.uid,
                                  source: '',
                                  companyId: widget.internship.companyId,
                                ),
                              ),
                            );
                          },
                        );
                      },
                    );
                  },
                )
              : TabBarView(
                  children: [
                    studentFeedback.isEmpty
                        ? const Center(
                            child: Text("No student feedback available"),
                          )
                        : ListView.builder(
                            itemCount: studentFeedback.length,
                            itemBuilder: (context, index) {
                              return buildStudentFeedbackCard(
                                feedback: studentFeedback[index],
                                studentFeedback: studentFeedback,
                              );
                            },
                          ),
                    companyFeedback.isEmpty
                        ? const Center(
                            child: Text("No company feedback available"),
                          )
                        : ListView.builder(
                            itemCount: companyFeedback.length,
                            itemBuilder: (context, index) {
                              return buildCompanyFeedbackCard(
                                feedback: companyFeedback[index],
                                companyFeedback: companyFeedback,
                              );
                            },
                          ),
                  ],
                ),
        ),
        //bottom bar stating progresses of the application
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.all(16.0),
          child: LinearPercentIndicator(
            lineHeight: 30.0,
            percent: _getProgressValue(),
            backgroundColor: Colors.grey.shade300,
            linearGradient: const LinearGradient(
              colors: [
                Colors.redAccent,
                Colors.yellow,
                Colors.green,
              ],
              stops: [0.0, 0.5, 1.0],
            ),
            barRadius: const Radius.circular(10),
            center: Text(
              _currentStatus,
              style: const TextStyle(
                  fontSize: 16.0,
                  fontWeight: FontWeight.bold,
                  color: Colors.black),
            ),
            animation: true,
            animationDuration: 1500,
          ),
        ),
      ),
    );
  }
}

class _SliverTabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;

  _SliverTabBarDelegate(this.tabBar);

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: Colors.white, // Add background color to TabBar
      child: tabBar,
    );
  }

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) {
    return false;
  }
}

class _SliverHeaderDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;

  _SliverHeaderDelegate({required this.child});

  @override
  double get minExtent => 60.0;

  @override
  double get maxExtent => 100.0;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: Colors.white,
      alignment: Alignment.center,
      child: child,
    );
  }

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) {
    return false;
  }
}
