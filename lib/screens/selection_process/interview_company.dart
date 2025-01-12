import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import '../../services/videocall.dart';
import '../../models/interview_evaluation.dart';
import '../../models/student.dart';
import '../../models/internship.dart';
import '../details/student_details.dart';

//this page is the actual page where the company can
//give an evaluation on the internship and make a videocall
class InterviewCompanyPage extends StatefulWidget {
  final String studentName;
  final Internship internship;

  const InterviewCompanyPage({
    Key? key,
    required this.studentName,
    required this.internship,
  }) : super(key: key);

  @override
  _InterviewCompanyPageState createState() => _InterviewCompanyPageState();
}

class _InterviewCompanyPageState extends State<InterviewCompanyPage> {
  Internship? internship;
  Student? student;
  final TextEditingController _noteController = TextEditingController();

  //initial values for ratings
  double _communicationSkillsRating = 0.0;
  double _technicalKnowledgeRating = 0.0;
  double _problemSolvingRating = 0.0;
  double _culturalFitRating = 0.0;

  @override
  void initState() {
    super.initState();
    _loadStudent();
  }

  Future<void> _loadStudent() async {
    try {
      print(widget.studentName);
      Student? student = await Student.getStudentByField('name', widget.studentName);
      print(student.uid);
      if (student != null) {
          this.student = student;
      } else {
        print('No student found with the name ${widget.studentName}');
      }
    } catch (e) {
      print('Error fetching student: $e');
    }
  }

  //videocall handler
  Future<void> _startVideoCall() async {
    if (student?.uid == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Student ID not found!')),
      );
      return;
    }

    try {
      //extract student details for the call
      final roomName = "${widget.internship.id}-${student!.uid}";
      final email = student!.email ?? "unknown mail";
      final userName = "${student!.name} ${student!.surname}";

      //call the joinMeeting method from videocall.dart
      await joinMeeting(roomName, email, userName);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Video call started with ${student!.name}.')),
      );
    } catch (e) {
      print('Error starting video call: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error starting video call.')),
      );
    }
  }

  //save the evaluation on the db
  Future<void> _saveEvaluation() async {
    if (student?.uid == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Student ID not found!')),
      );
      return;
    }

    final note = _noteController.text.trim();
    if (note.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a note.')),
      );
      return;
    }

    try {
      //call the addEvaluation method
      await InterviewEvaluation.addEvaluation(
        studentId: student!.uid,
        internshipId: widget.internship.id,
        note: note,
        communicationSkills: _communicationSkillsRating,
        technicalKnowledge: _technicalKnowledgeRating,
        problemSolving: _problemSolvingRating,
        culturalFit: _culturalFitRating);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Feedback saved successfully!')),
      );
      _noteController.clear();
    } catch (e) {
      print('Error saving feedback: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error saving feedback.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Interview')),
      body: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ElevatedButton(
                        onPressed: _startVideoCall,
                        child: const Text('Start Video Call'),
                      ),
                      const Text(
                        'Add Evaluation',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      TextField(
                        controller: _noteController,
                        decoration: const InputDecoration(
                          hintText: 'Enter your note here',
                        ),
                        maxLines: 6,
                      ),
                      const SizedBox(height: 16),
                      const Text('Communication Skills'),
                      RatingBar.builder(
                        initialRating: _communicationSkillsRating,
                        minRating: 0,
                        direction: Axis.horizontal,
                        allowHalfRating: true,
                        itemCount: 5,
                        itemBuilder: (context, _) => const Icon(
                          Icons.star,
                          color: Colors.amber,
                        ),
                        onRatingUpdate: (rating) {
                          setState(() {
                            _communicationSkillsRating = rating;
                          });
                        },
                      ),
                      const SizedBox(height: 16),
                      const Text('Technical Knowledge'),
                      RatingBar.builder(
                        initialRating: _technicalKnowledgeRating,
                        minRating: 0,
                        direction: Axis.horizontal,
                        allowHalfRating: true,
                        itemCount: 5,
                        itemBuilder: (context, _) => const Icon(
                          Icons.star,
                          color: Colors.amber,
                        ),
                        onRatingUpdate: (rating) {
                          setState(() {
                            _technicalKnowledgeRating = rating;
                          });
                        },
                      ),
                      const SizedBox(height: 16),
                      const Text('Problem Solving'),
                      RatingBar.builder(
                        initialRating: _problemSolvingRating,
                        minRating: 0,
                        direction: Axis.horizontal,
                        allowHalfRating: true,
                        itemCount: 5,
                        itemBuilder: (context, _) => const Icon(
                          Icons.star,
                          color: Colors.amber,
                        ),
                        onRatingUpdate: (rating) {
                          setState(() {
                            _problemSolvingRating = rating;
                          });
                        },
                      ),
                      const SizedBox(height: 16),
                      const Text('Cultural Fit'),
                      RatingBar.builder(
                        initialRating: _culturalFitRating,
                        minRating: 0,
                        direction: Axis.horizontal,
                        allowHalfRating: true,
                        itemCount: 5,
                        itemBuilder: (context, _) => const Icon(
                          Icons.star,
                          color: Colors.amber,
                        ),
                        onRatingUpdate: (rating) {
                          setState(() {
                            _culturalFitRating = rating;
                          });
                        },
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _saveEvaluation,
                        child: const Text('Save Evaluation'),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          ElevatedButton(
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            child: const Text('Close'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
