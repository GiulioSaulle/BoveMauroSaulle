import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
//import 'package:jitsi_meet_wrapper/jitsi_meet_wrapper.dart';
import '../../models/student.dart';
import '../../models/internship.dart';
import '../internship_company/student_detail.dart';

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

  @override
  void initState() {
    super.initState();
    _loadStudent();
  }

  Future<void> _loadStudent() async {
    try {
      Student? student = await Student.getStudentByField('name', widget.studentName);
      if (student != null) {
        setState(() {
          this.student = student;
        });
      } else {
        print('No student found with the name ${widget.studentName}');
      }
    } catch (e) {
      print('Error fetching student: $e');
    }
  }
  Future<void> _startVideoCall() async {
    if (student?.uid == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Student ID not found!')),
      );
      return;
    }

    try {
    } catch (e) {
      print('Error starting video call: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error starting video call.')),
      );
    }
  }

  Future<void> _saveFeedback() async {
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
      print(widget.internship.id);
      print(student!.uid);
      print(_noteController.text);
      /*await FirebaseFirestore.instance.collection('feedback').add({
        'studentId': student!.uid,
        'internshipId': widget.internshipId,
        'note': note,
      });

       */
      await widget.internship.addFeedback(student!.uid, widget.internship.id, _noteController.text);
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

  Future<void> _handleHiring() async {

  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Interview')),
      body: student?.uid == null
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Add Feedback',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                TextField(
                  controller: _noteController,
                  decoration: const InputDecoration(
                    hintText: 'Enter your note here',
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _saveFeedback,
                  child: const Text('Save Feedback'),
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
