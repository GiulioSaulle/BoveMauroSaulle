import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import 'package:intl/intl.dart';
import '../../../decorators/header_internship.dart';
import '../../../decorators/tiles.dart';
import '../../../models/student.dart';
import '../../../services/notification_services/notification.dart';
import '../../details/student_details.dart';
import '../../../models/internship.dart';
import 'internship_edit.dart';

//if the status is CVcollection this method is called
class CompanyInternshipStatus extends StatefulWidget {
  final Internship internship;

  const CompanyInternshipStatus({super.key, required this.internship});

  @override
  _CompanyInternshipStatusState createState() =>
      _CompanyInternshipStatusState();
}

class _CompanyInternshipStatusState extends State<CompanyInternshipStatus> {
  late Internship _currentInternship;
  List<Map<String, String>> _applicants = [];
  String _currentStatus = 'CVcollection';

  @override
  void initState() {
    super.initState();
    //parsing is necessary to propagate correctly on page pop
    _currentInternship = widget.internship;
    _currentStatus = _currentInternship.status;
  }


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


  Future<void> _rejectApplicant(String applicantId) async {
    try {
      widget.internship.rejectApplicant(applicantId, widget.internship.id);

      setState(() {
        _applicants.removeWhere((applicant) => applicant['id'] == applicantId);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Applicant rejected successfully.')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error rejecting applicant: $e')),
      );
    }
  }

  double _getProgressValue(DateTime cvDeadline, DateTime creationDate) {
    final DateTime now = DateTime.now();
    final totalDays = cvDeadline.difference(creationDate).inDays.toDouble();
    final remainingDays = cvDeadline.difference(now).inDays;

    //ensure the value is clamped between 0 and 1
    return 1 - (remainingDays / totalDays).clamp(0.0, 1.0);
  }

  Color _getBarColor(double progress) {
    //convert progress back to days for color decision
    print(progress);
    if (progress < 0.35) {
      return Colors.green;
    } else if (progress > 0.35 && progress < 0.75) {
      return Colors.yellow;
    } else {
      return Colors.red;
    }
  }

  Future<void> _deleteInternship() async {
    final NotificationService _notificationService = NotificationService();

    try {
      await Internship.delete(widget.internship.companyId, widget.internship.id);

      //notify each applicant
      for (String studentId in widget.internship.applications) {
        await _notificationService.sendNotificationToStudent(
          studentId: studentId,
          title: 'Internship Deleted',
          message: 'The internship "${widget.internship.title}" has been removed by ${widget.internship.companyName}.',
          sender: widget.internship.companyName,
          internshipId: widget.internship.id,
        );
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Internship deleted successfully.')),
      );
      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error deleting internship: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    //for simplicity we expressed the dates as var
    DateTime cvDeadline = widget.internship.cvCollectionDeadline;
    DateTime creationDate = widget.internship.creationDate;
    final progress = _getProgressValue(cvDeadline, creationDate);

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text("Internship Details"),
        leading: const BackButton(),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              // Navigate to the edit page and await updated internship
              final updatedInternship = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      EditInternshipPage(internship: _currentInternship),
                ),
              );

              //if the internship is updated, reload the current page
              if (updatedInternship != null) {
                setState(() {
                  _currentInternship = updatedInternship;
                  _currentStatus = updatedInternship.status;
                });
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () async {
              bool confirm = await showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text("Delete Internship"),
                  content: const Text(
                      "Are you sure you want to delete this internship?"),
                  actions: [
                    TextButton(
                      child: const Text("Cancel"),
                      onPressed: () => Navigator.of(context).pop(false),
                    ),
                    TextButton(
                      child: const Text("Delete"),
                      onPressed: () => Navigator.of(context).pop(true),
                    ),
                  ],
                ),
              );
              if (confirm) {
                _deleteInternship();
              }
            },
          ),
        ],
      ),
      body: NestedScrollView(
          headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) {
            return [
              //load internship header
              SliverToBoxAdapter(
                child: InternshipHeader(internship: widget.internship),
              ),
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
          body: FutureBuilder<List<Student>>(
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
                    return  ListView.builder(
                      itemCount: applicants.length,
                      itemBuilder: (context, index) {
                        final applicant = applicants[index];
                        return ApplicantTile(
                          student: applicant,
                          onReview: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => StudentDetailPage(
                                  studentId: applicant.uid,
                                  companyId: widget.internship.companyId,
                                ),
                              ),
                            );
                          },
                          onReject: () async {
                            bool confirm = await showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text("Reject Applicant"),
                                content: Text(
                                    "Are you sure you want to reject ${applicant.name} ${applicant.surname}?"),
                                actions: [
                                  TextButton(
                                    child: const Text("Cancel"),
                                    onPressed: () => Navigator.of(context).pop(false),
                                  ),
                                  TextButton(
                                    child: const Text("Reject"),
                                    onPressed: () => Navigator.of(context).pop(true),
                                  ),
                                ],
                              ),
                            );

                            if (confirm) {
                              _rejectApplicant(applicant.uid);
                            }
                          },
                        );
                      },
                    );
                  },
                )
          ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: LinearPercentIndicator(
          lineHeight: 30.0,
          percent: progress,
          backgroundColor: Colors.grey.shade300,
          progressColor: _getBarColor(progress),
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
    );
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
