import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import 'package:intl/intl.dart';
import 'package:swe2/screens/selection_process/student_detail_evaluation.dart';
import '../../models/student.dart';
import '../../models/status.dart';
import 'interview_company.dart';
import '../details/student_details.dart';
import '../../models/internship.dart';
import '../internship/internship_company/internship_edit.dart';


class CompanyInternshipInterview extends StatefulWidget {
  final Internship internship;

  CompanyInternshipInterview({required this.internship});

  @override
  _CompanyInternshipInterviewState createState() => _CompanyInternshipInterviewState();
}

class _CompanyInternshipInterviewState extends State<CompanyInternshipInterview> {
  late Internship _currentInternship;
  List<Map<String, String>> _applicants = [];
  late String _currentStatus;
  bool hasFeedback = false;

  @override
  void initState() {
    super.initState();
    //parsing is necessary to propagate correctly on page pop
    _currentInternship = widget.internship;
    _fetchApplicants();
    _currentStatus =  _currentInternship.status;
  }

  Future<void> _fetchApplicants() async {
    try {
      DocumentSnapshot<Map<String, dynamic>> internshipDoc = await FirebaseFirestore.instance
          .collection('internships')
          .doc(_currentInternship.id)
          .get();

      if (internshipDoc.exists) {
        List<dynamic> applications = internshipDoc['applications'] ?? [];
        List<Map<String, String>> applicants = [];

        for (String studentId in applications) {
          DocumentSnapshot<Map<String, dynamic>> studentDoc = await FirebaseFirestore.instance
              .collection('student')
              .doc(studentId)
              .get();

          if (studentDoc.exists) {
            Map<String, dynamic> studentData = studentDoc.data()!;
            applicants.add({
              'id': studentId,
              'name': studentData['name'] ?? 'Unknown',
              'surname': studentData['surname'] ?? 'Unknown',
            });
          }
        }

        setState(() {
          _applicants = applicants;
        });
      }
    } catch (e) {
      print("Error fetching applicants: $e");
    }
  }


  double _getProgressValue(DateTime startDate, DateTime cvDeadline) {
    final DateTime now = DateTime.now();
    final progress = startDate.difference(DateTime.now()).inDays;
    final total = startDate.difference(cvDeadline).inDays;

    print(total/progress);
    return (progress/total).clamp(0, 1);
  }

  Color _getBarColor(double progress) {
    // Assuming progress is a value between 0.0 and 1.0
    print(progress);
      if (progress > 0.5) {
        // Interpolate between red and yellow
        return Color.lerp(Colors.red, Colors.yellow, progress * 2)!;
      } else {
        // Interpolate between yellow and green
        return Color.lerp(Colors.yellow, Colors.green, (progress - 0.5) * 2)!;
      }
  }



  Future<void> _deleteInternship() async {
    try {
      await FirebaseFirestore.instance
          .collection('internships')
          .doc(_currentInternship.id)
          .delete();

      //TODO send notification to user
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Internship deleted successfully.')),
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
    DateTime startDate = widget.internship.startingDate;
    DateTime endDate = widget.internship.endingDate;
    DateTime cvDeadline = widget.internship.cvCollectionDeadline;
    List<String> tasks = widget.internship.tasks;
    final progress = _getProgressValue(startDate, cvDeadline);

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text("Internship Interview phase"),
        leading: BackButton(),
        actions: [
          IconButton(
            icon: Icon(Icons.delete),
            onPressed: () async {
              bool confirm = await showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text("Delete Internship"),
                  content: Text("Are you sure you want to delete this internship?"),
                  actions: [
                    TextButton(
                      child: Text("Cancel"),
                      onPressed: () => Navigator.of(context).pop(false),
                    ),
                    TextButton(
                      child: Text("Delete"),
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
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Text(
                widget.internship.title,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: 8),
            Wrap(
              spacing: 8.0,
              runSpacing: 4.0,
              children: tasks.map((task) {
                return Chip(
                  label: Text(task),
                  backgroundColor: Colors.blue.shade100,
                );
              }).toList(),
            ),
            SizedBox(height: 16),
            Text(
              "Start Date: ${DateFormat('dd/MM/yyyy').format(startDate)}",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              "End Date: ${DateFormat('dd/MM/yyyy').format(endDate)}",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),
            Text(
              "Description:",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            Text(widget.internship.description),
            SizedBox(height: 16),
            Text(
              "Applicants:",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            _applicants.isEmpty
                ? Text("No applicants yet.")
                : ListView.builder(
              shrinkWrap: true,
              itemCount: _applicants.length,
              itemBuilder: (context, index) {
                final applicant = _applicants[index];
                return ListTile(
                  title: Text("${applicant['name']} ${applicant['surname']}"),
                  trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            foregroundColor: Colors.white, backgroundColor: Colors.green,
                          ),
                          child: Text("Review"),
                          onPressed: () async {
                            // Navigate to the StudentDetailPage
                            Student? student = await Student.getStudentByField("name", applicant['name']!);
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => StudentDetailEvaluation(student: student, companyId: widget.internship.companyId, internship: widget.internship),
                              ),
                            );
                          },
                        ),
                        SizedBox(width: 8), // Add spacing between buttons

                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            foregroundColor: Colors.white, backgroundColor: Colors.blue, // Text color
                          ),
                          child: Text("Interview"),
                          onPressed: () {
                            // Navigate to the StudentDetailPage
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => InterviewCompanyPage(studentName: applicant['name']!, internship: widget.internship,),
                              ),
                            );
                          },
                        ),
                      ]
                  ),
                );
              },
            ),

          ],
        ),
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
            "Internship starts in: ${-DateTime.now().difference(startDate).inDays} days",
            style: const TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold, color: Colors.black),
          ),
          animation: true,
          animationDuration: 1500,
        ),
      ),    );  }
}
