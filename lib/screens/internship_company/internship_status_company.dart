import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import 'package:intl/intl.dart';
import '../../models/internship.dart';
import 'internship_edit.dart';

class CompanyInternshipStatus extends StatefulWidget {
  final Internship internship;

  CompanyInternshipStatus({required this.internship});

  @override
  _CompanyInternshipStatusState createState() => _CompanyInternshipStatusState();
}

class _CompanyInternshipStatusState extends State<CompanyInternshipStatus> {
  late Internship _currentInternship;
  List<Map<String, String>> _applicants = [];
  String _currentStatus = 'Open';
  final List<String> _statuses = [
    // old
    'Open',
    'Applied',
    'Interviewing',
    'Accepted',
    'Ongoing',
    // new
    'SavedAsDraft', // optional
    'CVcollection',
    'ChangingTerms',
    'Interviewing',
    'OfferMade',
    'ReconsiderCandidates',
    'Ongoing',
    'Completed',
    'Archived'
  ];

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

  Future<void> _rejectApplicant(String applicantId) async {
    try {
      await FirebaseFirestore.instance.collection('internships').doc(_currentInternship.id).update({
        'applications': FieldValue.arrayRemove([applicantId]),
      });

      setState(() {
        _applicants.removeWhere((applicant) => applicant['id'] == applicantId);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Applicant rejected successfully.')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error rejecting applicant: $e')),
      );
    }
  }

  double _getProgressValue() {
    int currentIndex = _statuses.indexOf(_currentStatus);
    return currentIndex / (_statuses.length - 1);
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
    DateTime cvDeadline = widget.internship.cvCollectionDeadline;
    DateTime startDate = widget.internship.startingDate;
    DateTime endDate = widget.internship.endingDate;
    List<String> tasks = widget.internship.tasks;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text("Internship Details"),
        leading: BackButton(),
        actions: [
          IconButton(
            icon: Icon(Icons.edit),
            onPressed: () async {
              // Navigate to the edit page and await updated internship
              final updatedInternship = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => EditInternshipPage(internship: _currentInternship),
                ),
              );

              // If the internship is updated, reload the current page
              if (updatedInternship != null) {
                setState(() {
                  _currentInternship = updatedInternship;
                  _currentStatus = updatedInternship.status;
                  _applicants = []; // Clear applicants to refetch updated data
                  _fetchApplicants();
                });
              }
            },
          ),          IconButton(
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
                  trailing: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      foregroundColor: Colors.white, backgroundColor: Colors.red, // Text color
                    ),
                    child: Text("Reject"),
                    onPressed: () async {
                      bool confirm = await showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: Text("Reject Applicant"),
                          content: Text(
                              "Are you sure you want to reject ${applicant['name']} ${applicant['surname']}?"),
                          actions: [
                            TextButton(
                              child: Text("Cancel"),
                              onPressed: () => Navigator.of(context).pop(false),
                            ),
                            TextButton(
                              child: Text("Reject"),
                              onPressed: () => Navigator.of(context).pop(true),
                            ),
                          ],
                        ),
                      );

                      if (confirm) {
                        _rejectApplicant(applicant['id']!);
                      }
                    },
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
          percent: _getProgressValue(),
          backgroundColor: Colors.grey.shade300,
          linearGradient: LinearGradient(
            colors: [
              Colors.redAccent,
              Colors.yellow,
              Colors.green,
            ],
            stops: [0.0, 0.5, 1.0],
          ),
          barRadius: Radius.circular(10),
          center: Text(
            _currentStatus,
            style: TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold, color: Colors.black),
          ),
          animation: true,
          animationDuration: 1500,
        ),
      ),
    );  }
}
