import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import 'package:swe2/models/university.dart';
import '../../../decorators/header_internship.dart';
import '../../../decorators/tiles.dart';
import '../../../models/feedback.dart';
import '../../../models/internship.dart';
import '../../../models/student.dart';
import '../../../services/notification_services/notification.dart';
import '../../details/student_details.dart';
import '../../feedback/feedback_student.dart';
import '../../../decorators/card.dart';

//this page is dedicated to all information's to visualize
//about the internship by the student
//this is different for student which is part of the internship and the one who is not
class InternshipDetailPage extends StatefulWidget {
  final Internship internship;
  final String studentId;

  const InternshipDetailPage(
      {super.key, required this.internship, required this.studentId});

  @override
  _InternshipDetailPageState createState() => _InternshipDetailPageState();
}

class _InternshipDetailPageState extends State<InternshipDetailPage> {
  bool _isApplied = false;
  final NotificationService _notificationService = NotificationService();
  final PageController _pageController = PageController(viewportFraction: 0.8);
  List<StudentFeedbackModel> studentFeedback = [];
  List<CompanyFeedbackModel> companyFeedback = [];
  late int daysUntil;

  @override
  void initState() {
    //check the actual status of the application
    _checkApplicationStatus();
    //load the feedback
    _loadFeedbackData();
    super.initState();
  }

  //check the status of the application
  Future<void> _checkApplicationStatus() async {
    try {
      DocumentSnapshot? internshipDoc =
          await Internship.checkStatus(widget.internship.id);

      //check on existence of the doc
      if (internshipDoc != null && internshipDoc.exists) {
        List<dynamic> applications = internshipDoc['applications'] ?? [];
        if (applications.contains(widget.studentId)) {
          setState(() {
            _isApplied = true;
          });
        }
      }
    } catch (e) {
      print("Error checking application status: $e");
    }
  }

  //handle application by student to internship
  Future<void> _apply() async {
    try {
      //call the model method
      await widget.internship.apply(widget.studentId);

      //notify the application to the company
      await _notificationService.notifyApplication(
        internshipId: widget.internship.id,
        studentId: widget.studentId,
        internshipTitle: widget.internship.title,
      );

      //change state
      setState(() {
        _isApplied = true;
      });

      //scaffold message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Applied successfully')),
      );
    } catch (e) {
      print("Error applying: $e");
    }
  }

  //handle retirement by student form internship
  Future<void> _retire() async {
    try {
      //call the model method
      await widget.internship.retire(widget.studentId);

      //notify the retirement to the company
      await _notificationService.notifyWithdrawal(
        internshipId: widget.internship.id,
        studentId: widget.studentId,
        internshipTitle: widget.internship.title,
      );

      //change local state of application
      setState(() {
        _isApplied = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Retired from application')),
      );
    } catch (e) {
      print("Error retiring: $e");
    }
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
          print(
              'Fetched student: ${student.name} ${student.surname} (ID: ${student.uid})');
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

  double _getProgressValue(DateTime cvDeadline, DateTime creationDate) {
    final DateTime now = DateTime.now();
    final totalDays = cvDeadline.difference(creationDate).inDays.toDouble();
    final remainingDays = cvDeadline.difference(now).inDays;

    setState(() {
      daysUntil = remainingDays;
    });

    //ensure the value is clamped between 0 and 1
    return 1 - (remainingDays / totalDays).clamp(0.0, 1.0);
  }

  //terminate the internship
  Future<void> _terminateInternship() async {
    final NotificationService notificationService = NotificationService();

    try {
      //update status
      await Internship.updateStatus(widget.internship.id, "Completed");

      Student student =
          await Student.getStudentByField("uid", widget.studentId);
      University university =
          await University.getUniversityByName(student.university);

      //notify company
      await notificationService.sendNotificationToCompany(
        companyId: widget.internship.companyId,
        title: 'Internship Early Termination',
        message:
            'The internship "${widget.internship.title}" from ${widget.internship.companyName} has been terminated by ${student.name} ${student.surname}.',
        sender: "${student.name} ${student.surname}",
        collection: 'application',
      );

      //notify university
      await notificationService.sendNotificationToUniversity(
        universityId: university.uid,
        title: 'Internship Early Termination',
        message:
            'The internship "${widget.internship.title}" from ${widget.internship.companyName} has been terminated by ${student.name} ${student.surname}.',
        sender: "${student.name} ${student.surname}",
        collection: 'application',
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Internship terminated successfully.')),
      );
      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error terminating internship: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    DateTime cvDeadline = widget.internship.cvCollectionDeadline;
    DateTime creationDate = widget.internship.creationDate;
    final progress = _getProgressValue(cvDeadline, creationDate);

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text("Internship Details"),
        leading: const BackButton(),
        actions: [
          if (widget.internship.status == "Ongoing" &&
              widget.studentId == widget.internship.employee)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () async {
                bool confirm = await showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text("Terminate Internship"),
                    content: const Text(
                        "Are you sure you want to terminate this internship?\nWARNING: This can not be undone"),
                    actions: [
                      TextButton(
                        child: const Text(
                          "Terminate",
                          style: TextStyle(color: Colors.red),
                        ),
                        onPressed: () => Navigator.of(context).pop(true),
                      ),
                      TextButton(
                        child: const Text("Cancel"),
                        onPressed: () => Navigator.of(context).pop(false),
                      ),
                    ],
                  ),
                );
                if (confirm) {
                  _terminateInternship();
                }
              },
            ),
        ],
      ),
      body: DefaultTabController(
          length: 2,
          child: Scaffold(
            body: NestedScrollView(
              headerSliverBuilder:
                  (BuildContext context, bool innerBoxIsScrolled) {
                return [
                  //header scrollable
                  SliverToBoxAdapter(
                    child: Container(
                      child: InternshipHeader(internship: widget.internship),
                    ),
                  ),
                  //tabs
                  !(widget.internship.status == "CVcollection" ||
                          widget.internship.status == "Interviewing")
                      ? SliverPersistentHeader(
                          pinned: true,
                          delegate: _SliverTabBarDelegate(
                            const TabBar(
                              tabs: [
                                Tab(text: "Student Feedback"),
                                Tab(text: "Company Feedback"),
                              ],
                            ),
                          ),
                        )
                      : SliverPersistentHeader(
                          delegate: SliverHeaderDelegate(
                            showBar: false,
                            child: const SizedBox.shrink(),
                          ),
                        ),
                ];
              },
              body: (widget.internship.status == "CVcollection" ||
                      widget.internship.status == "Interviewing")
                  ? FutureBuilder<List<Student>>(
                      future: _fetchStudentApplicants(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                              child: CircularProgressIndicator());
                        } else if (snapshot.hasError) {
                          return Center(
                            child: Text(
                              'Error fetching applicants: ${snapshot.error}',
                            ),
                          );
                        } else if (!snapshot.hasData ||
                            snapshot.data!.isEmpty) {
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
          )),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.internship.status == "CVcollection")
            Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: !_isApplied
                    ? Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(
                                top: 16.0, right: 16.0, left: 16.0),
                            child: LinearPercentIndicator(
                              lineHeight: 30.0,
                              percent: progress,
                              backgroundColor: Colors.grey.shade300,
                              linearGradient: const LinearGradient(
                                colors: [
                                  Colors.teal,
                                  Colors.tealAccent,
                                  Colors.greenAccent,
                                ],
                                stops: [0.0, 0.5, 1.0],
                              ),
                              barRadius: const Radius.circular(10),
                              center: Text(
                                "Can submit CV until: ${DateFormat('dd/MM/yyyy').format(cvDeadline)}",
                                style: const TextStyle(
                                  fontSize: 16.0,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              animation: true,
                              animationDuration: 1500,
                            ),
                          ),
                        ],
                      )
                    : Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(
                                top: 16.0, right: 16.0, left: 16.0),
                            child: LinearPercentIndicator(
                              lineHeight: 30.0,
                              percent: progress,
                              backgroundColor: Colors.grey.shade300,
                              linearGradient: const LinearGradient(
                                colors: [
                                  Colors.teal,
                                  Colors.tealAccent,
                                  Colors.greenAccent,
                                ],
                                stops: [0.0, 0.5, 1.0],
                              ),
                              barRadius: const Radius.circular(10),
                              center: Text(
                                "Interview phase starts in ${daysUntil} days",
                                style: const TextStyle(
                                  fontSize: 16.0,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              animation: true,
                              animationDuration: 1500,
                            ),
                          ),
                        ],
                      )),
          Padding(
            padding: const EdgeInsets.only(
                top: 4.0, right: 16.0, left: 16.0, bottom: 10.0),
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (_isApplied && widget.internship.status == "CVcollection")
                    ElevatedButton(
                      onPressed: _retire,
                      style:
                          ElevatedButton.styleFrom(backgroundColor: Colors.red),
                      child: const Text(
                        "Retire",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  if (!_isApplied &&
                      DateTime.now().isBefore(cvDeadline) &&
                      widget.internship.status == "CVcollection")
                    ElevatedButton(
                      onPressed: _apply,
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue),
                      child: const Text(
                        "Apply",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  if ((widget.internship.status == "Ongoing" ||
                      widget.internship.status == "Completed") &&
                      widget.internship.employee == widget.studentId)
                    Padding(
                      padding: const EdgeInsets.only(top: 16.0),
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => FeedbackStudent(
                                internship: widget.internship,
                                studentId: widget.studentId,
                              ),
                            ),
                          ).then((_) {
                            _loadFeedbackData();
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                        ),
                        child: const Text(
                          "Give Feedback",
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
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
      color: Colors.white,
      child: tabBar,
    );
  }

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) {
    return false;
  }
}
