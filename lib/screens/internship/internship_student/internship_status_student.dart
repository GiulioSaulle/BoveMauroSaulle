import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../models/feedback.dart';
import '../../../models/internship.dart';
import '../../../services/notification_services/notification.dart';
import '../../feedback/feedback_student.dart';
import '../../../decorators/card.dart';

//this page is dedicated to all information's to visualize
//about the internship by the student
//this is diverse for student which is part of the internship and the one who is not
class InternshipDetailPage extends StatefulWidget {
  final Internship internship;
  final String studentId;

  InternshipDetailPage({required this.internship, required this.studentId});

  @override
  _InternshipDetailPageState createState() => _InternshipDetailPageState();
}

class _InternshipDetailPageState extends State<InternshipDetailPage> {
  bool _isApplied = false;
  final NotificationService _notificationService = NotificationService();
  final PageController _pageController = PageController(viewportFraction: 0.8);
  List<StudentFeedbackModel> studentFeedback = [];
  List<CompanyFeedbackModel> companyFeedback = [];
  int _currentIndex = 0;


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
      DocumentSnapshot? internshipDoc = await Internship.checkStatus(widget.internship.id);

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
      //notify the application to the company
      await _notificationService.notifyApplication(
        internshipId: widget.internship.id,
        studentId: widget.studentId,
        internshipTitle: widget.internship.title,
      );

      //add the application to the internship
      await widget.internship.update({
        'applications': FieldValue.arrayUnion([widget.studentId]),
      });

      //change local state of application
      setState(() {
        _isApplied = true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Applied successfully')),
      );
    } catch (e) {
      print("Error applying: $e");
    }
  }

  //handle retirement by student form internship
  Future<void> _retire() async {
    try {
      //notify the retirement to the company
      await _notificationService.notifyWithdrawal(
        internshipId: widget.internship.id,
        studentId: widget.studentId,
        internshipTitle: widget.internship.title,
      );

      //remove the application
      await widget.internship.update({
        'applications': FieldValue.arrayRemove([widget.studentId]),
      });

      //change local state of application
      setState(() {
        _isApplied = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Retired from application')),
      );
    } catch (e) {
      print("Error retiring: $e");
    }
  }

  //load the feedback of the ongoing internship
  //append the feedback of the company and student
  Future<void> _loadFeedbackData() async {
    try {
      print(widget.internship.status);
      if (widget.internship.status == "Ongoing") {
        studentFeedback = await StudentFeedbackModel.fetchFeedbackForStudent(widget.studentId);
        print(studentFeedback);
      } else if (widget.internship.status == "Terminated" || widget.internship.status == "Archived") {
        studentFeedback = await StudentFeedbackModel.fetchFeedbackForStudent(widget.studentId);
        companyFeedback = await CompanyFeedbackModel.fetchFeedbackForCompany(widget.internship.id);
      }
    } catch (e) {
      print('Error loading feedback: $e');
    }
  }

  //format the date
  String _formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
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
        title: Text(""),
        leading: BackButton(),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            //title of internship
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
            //company
            Text(
              "Company: ${widget.internship.companyName}",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),
            //start date
            Text(
              "Start Date: ${_formatDate(startDate)}",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            //end date
            Text(
              "End Date: ${_formatDate(endDate)}",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),
            Text(widget.internship.description),
            //if ongoing show load feedbacks
            if (widget.internship.status == "Ongoing")
              FutureBuilder<void>(
                future: _loadFeedbackData(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return Center(child: Text("Error loading feedback"));
                  } else if (studentFeedback.isEmpty) {
                    return Center(child: Text("No feedback available"));
                  } else {
                    return Expanded(
                      child: PageView.builder(
                        controller: _pageController,
                        itemCount: studentFeedback.length,
                        itemBuilder: (context, index) {
                          return buildStudentFeedbackCard(feedback: studentFeedback[index], studentFeedback: studentFeedback);
                        },
                      ),
                    );
                  }
                },
              ),
            if (widget.internship.status == "Terminated" || widget.internship.status == "Archived")
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: companyFeedback.length,
                  itemBuilder: (context, index) {
                    //return _buildAllFeedbackCard(feedback: companyFeedback[index]);
                  },
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.internship.status == "CVcollection")
            Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Text( !_isApplied ?
              "Application Deadline: ${_formatDate(cvDeadline)}" :
              "You applied for this internship!",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (_isApplied && widget.internship.status == "CVcollection")
                    ElevatedButton(
                      onPressed: _retire,
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                      child: Text(
                        "Retire",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  if (!_isApplied && DateTime.now().isBefore(cvDeadline) && widget.internship.status == "CVcollection")
                    ElevatedButton(
                      onPressed: _apply,
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                      child: Text(
                        "Apply",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  if (widget.internship.status == "Ongoing" &&  widget.internship.employee.contains(widget.studentId))
                    Padding(
                      padding: const EdgeInsets.only(top: 16.0),
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => FeedbackStudent(
                                internshipId: widget.internship.id,
                                studentId: widget.studentId,
                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                        ),
                        child: Text(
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
