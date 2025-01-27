import 'package:flutter/material.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import 'package:swe2/screens/selection_process/student_detail_evaluation.dart';
import '../../decorators/header_internship.dart';
import '../../decorators/tiles.dart';
import '../../models/student.dart';
import '../../services/notification_services/notification.dart';
import '../details/student_details.dart';
import 'interview_company.dart';
import '../../models/internship.dart';

//this permits the internship to see the student enrolled
//when the status is interviewing
class CompanyInternshipInterview extends StatefulWidget {
  final Internship internship;

  const CompanyInternshipInterview({super.key, required this.internship});

  @override
  _CompanyInternshipInterviewState createState() =>
      _CompanyInternshipInterviewState();
}

class _CompanyInternshipInterviewState
    extends State<CompanyInternshipInterview> {
  late Internship _currentInternship;
  bool hasFeedback = false;

  @override
  void initState() {
    super.initState();
    //parsing is necessary to propagate correctly on page pop
    _currentInternship = widget.internship;
  }

  Future<List<Student>> _fetchStudentApplicants() async {
    final applicantsData = await Internship.fetchApplicants(widget.internship.id);
    widget.internship.applications = applicantsData.map((e) => e['id']!).toList();

    List<Student> students = [];

    for (final applicantId in widget.internship.applications) {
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


  //get progress value for bottom bar
  double _getProgressValue(DateTime startDate, DateTime cvDeadline) {
    final progress = startDate.difference(DateTime.now()).inDays;
    final total = startDate.difference(cvDeadline).inDays;

    return 1 - (progress / total).clamp(0, 1);
  }

  //get colors for bottom bar
  Color _getBarColor(double progress, DateTime startDate, DateTime cvDeadline) {
    //assuming progress is a value between 0.0 and 1.0
    print("progress");
    print(progress);
    if (progress > 0.5) {
      //interpolate between red and yellow
      return Color.lerp(Colors.red, Colors.yellow, progress/2)!;
    } else {
      //interpolate between yellow and green
      return Color.lerp(Colors.yellow, Colors.green, progress/2)!;
    }
  }

  //delete the internship
  Future<void> _deleteInternship() async {
    final NotificationService _notificationService = NotificationService();

    try {
      //call method to delete the internship
      await Internship.delete(
          _currentInternship.companyId, _currentInternship.id);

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
    //dates to calculate values for bottom bar
    DateTime startDate = widget.internship.startingDate;
    DateTime endDate = widget.internship.endingDate;
    DateTime cvDeadline = widget.internship.cvCollectionDeadline;
    final progress = _getProgressValue(startDate, cvDeadline);

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text("Internship Interview"),
        leading: const BackButton(),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () async {
              bool confirm = await showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text("Delete Internship"),
                  content:
                      const Text("Are you sure you want to delete this internship?"),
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
              delegate: SliverHeaderDelegate(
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

              final interviewed_all = snapshot.data!;
              return  Padding(
                padding: EdgeInsets.only(top: 0.0),
                child: ListView.builder(
                  itemCount: interviewed_all.length,
                  itemBuilder: (context, index) {
                    final interviewed = interviewed_all[index];
                    return InterviewedTile(
                      student: interviewed,
                      onReview: () {
                        //go to StudentDetailPage
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => StudentDetailEvaluation(
                                student: interviewed,
                                companyId: widget.internship.companyId,
                                internship: widget.internship),
                          ),
                        ).then((_) {
                          //reload applicants
                          setState(() {
                            _fetchStudentApplicants();
                          });
                        });
                      },
                      onInterview:  () {
                        //navigate to the StudentDetailPage
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => InterviewCompanyPage(
                              studentName: interviewed.name,
                              internship: widget.internship,
                            ),
                          ),
                        );
                      },
                      internship: widget.internship,
                    );
                  },
                ),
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
          progressColor: _getBarColor(progress, startDate, endDate),
          barRadius: const Radius.circular(10),
          center: Text(
            "Internship starts in: ${-DateTime.now().difference(startDate).inDays} days",
            style: const TextStyle(
                fontSize: 16.0,
                fontWeight: FontWeight.bold,
                color: Colors.black),
          ),
          animation: true,
          animationDuration: 1500,
        ),
      ),
    );
  }
}

