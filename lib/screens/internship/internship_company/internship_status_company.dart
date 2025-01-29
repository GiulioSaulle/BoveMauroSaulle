import 'package:flutter/material.dart';
import '../../../decorators/card.dart';
import '../../../decorators/header_internship.dart';
import '../../../models/feedback.dart';
import '../../../models/internship.dart';
import '../../../models/student.dart';
import '../../../models/university.dart';
import '../../../services/notification_services/notification.dart';
import '../../feedback/feedback_company.dart';

//this page is for the internship to fetch the feedback from the company
class InternshipCompanyDetailPage extends StatefulWidget {
  final Internship internship;
  final String companyId;

  const InternshipCompanyDetailPage(
      {super.key, required this.internship, required this.companyId});

  @override
  _InternshipCompanyDetailPageState createState() =>
      _InternshipCompanyDetailPageState();
}

class _InternshipCompanyDetailPageState
    extends State<InternshipCompanyDetailPage> {
  List<StudentFeedbackModel> studentFeedback = [];
  List<CompanyFeedbackModel> companyFeedback = [];

  @override
  void initState() {
    super.initState();
    _loadFeedbackData();
  }

  //load feedback data for the internship
  Future<void> _loadFeedbackData() async {
    try {
      //if internship ended, the company can see the feedbacks given by student
      if (widget.internship.status == "Completed" ||
          widget.internship.status == "Archived") {
        final studentFeedbackData =
            await StudentFeedbackModel.fetchFeedbackForStudent(
                widget.internship.id);
        setState(() {
          studentFeedback = studentFeedbackData;
        });
      }
      final companyFeedbackData =
          await CompanyFeedbackModel.fetchFeedbackForCompany(
              widget.internship.id);
      setState(() {
        companyFeedback = companyFeedbackData;
      });
    } catch (e) {
      print('Error loading feedback: $e');
    }
  }

  //terminate the internship
  Future<void> _terminateInternship() async {
    final NotificationService notificationService = NotificationService();

    try {
      //update status
      await Internship.updateStatus(widget.internship.id, "Completed");

      Student student =
          await Student.getStudentByField("uid", widget.internship.employee);
      University university =
          await University.getUniversityByName(student.university);

      //notify company
      await notificationService.sendNotificationToStudent(
        studentId: widget.internship.employee,
        title: 'Internship Early Termination',
        message:
            'The internship "${widget.internship.title}" from ${widget.internship.companyName} has been terminated by the company.',
        sender: "${widget.internship.companyName}",
        internshipId: widget.internship.id,
      );

      //notify university
      await notificationService.sendNotificationToUniversity(
        universityId: university.uid,
        title: 'Internship Early Termination',
        message:
            'The internship "${widget.internship.title}" from ${widget.internship.companyName} has been terminated by the company.',
        sender: "${widget.internship.companyName}",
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
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text("Internship Details"),
        leading: const BackButton(),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () async {
              bool confirm = await showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text("Terminate Internship"),
                  content: const Text(
                      "Are you sure you want to terminate this internship?\nWARNING: This can not be undone"),
                  actionsAlignment: MainAxisAlignment.spaceEvenly,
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
                  ),
                ];
              },
              body: TabBarView(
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
            bottomNavigationBar: widget.internship.status != "Archived"
                ? Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => FeedbackCompany(
                              internship: widget.internship,
                              companyId: widget.companyId,
                            ),
                          ),
                        ).then((_) {
                          _loadFeedbackData();
                        });
                      },
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green),
                      child: const Text(
                        "Give Feedback",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  )
                : null,
          )),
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
