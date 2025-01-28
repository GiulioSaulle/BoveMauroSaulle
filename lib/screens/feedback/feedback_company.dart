import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:swe2/models/internship.dart';
import 'package:swe2/models/student.dart';
import 'package:swe2/models/university.dart';
import '../../models/feedback.dart';
import '../../services/notification_services/notification.dart';

class FeedbackCompany extends StatefulWidget {
  final Internship internship;
  final String companyId;

  const FeedbackCompany({super.key, required this.internship, required this.companyId});

  @override
  _FeedbackCompanyState createState() => _FeedbackCompanyState();
}

class _FeedbackCompanyState extends State<FeedbackCompany> {
  final TextEditingController _commentController = TextEditingController();
  double _punctualityRating = 0;
  double _skillLevelRating = 0;
  double _workEthicRating = 0;

  Future<void> _submitFeedback() async {
    final NotificationService _notificationService = NotificationService();

    try {
      // Create feedback object
      final feedback = CompanyFeedbackModel(
        internshipId: widget.internship.id,
        punctuality: _punctualityRating,
        skillLevel: _skillLevelRating,
        workEthic: _workEthicRating,
        comments: _commentController.text,
        date: DateTime.now(),
      );

      // Save feedback using the model
      await feedback.save(widget.internship.id);

      //send notification to student
      await _notificationService.sendNotificationToStudent(
        studentId: widget.internship.employee,
        title: 'Feedback Received',
        message:
        'You have received a feedback for the internship "${widget.internship.title}" by ${widget.internship.companyName}.',
        sender: widget.internship.companyName,
        internshipId: widget.internship.id,
      );

      //retrieve university id of employee
      Student student = await Student.getStudentByField('uid', widget.internship.employee);
      University university = await University.getUniversityByName(student.university);

      //send notification to university
      await _notificationService.sendNotificationToUniversity(
        universityId: university.uid,
        title: 'Company Feedback Received',
        message:
        'The student ${student.name} ${student.surname} have received a feedback for the internship "${widget.internship.title}" by ${widget.internship.companyName}.',
        sender: widget.internship.companyName,
        collection: 'application',
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Feedback submitted successfully.')),
      );

      Navigator.pop(context);
    } catch (e) {
      print('Error submitting feedback: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error submitting feedback. Please try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Give Company Feedback'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                key: const Key('commentCompany'),
                controller: _commentController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Comments',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Punctuality'),
              Container(
                key: const Key('punctualityRating'),
                child: RatingBar.builder(
                  initialRating: 0,
                  minRating: 1,
                  direction: Axis.horizontal,
                  allowHalfRating: true,
                  itemCount: 5,
                  itemBuilder: (context, _) => const Icon(
                    Icons.star,
                    color: Colors.amber,
                  ),
                  onRatingUpdate: (rating) {
                    setState(() {
                      _punctualityRating = rating;
                    });
                  },
                ),
              ),

              const SizedBox(height: 16),
              const Text('Skill Level'),
              Container(
                key: const Key('skillRating'),
                child: RatingBar.builder(
                  initialRating: 0,
                  minRating: 1,
                  direction: Axis.horizontal,
                  allowHalfRating: true,
                  itemCount: 5,
                  itemBuilder: (context, _) => const Icon(
                    Icons.star,
                    color: Colors.amber,
                  ),
                  onRatingUpdate: (rating) {
                    setState(() {
                      _skillLevelRating = rating;
                    });
                  },
                ),
              ),
              const SizedBox(height: 16),
              const Text('Work Ethic'),
              Container(
                key: const Key('workEthicRating'),
                child: RatingBar.builder(
                  initialRating: 0,
                  minRating: 1,
                  direction: Axis.horizontal,
                  allowHalfRating: true,
                  itemCount: 5,
                  itemBuilder: (context, _) => const Icon(
                    Icons.star,
                    color: Colors.amber,
                  ),
                  onRatingUpdate: (rating) {
                    setState(() {
                      _workEthicRating = rating;
                    });
                  },
                ),
              ),

              const SizedBox(height: 32),
              Center(
                child: ElevatedButton(
                  onPressed: _submitFeedback,
                  child: const Text('Submit Feedback'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
