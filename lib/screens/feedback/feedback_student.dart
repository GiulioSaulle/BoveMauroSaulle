import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:swe2/models/internship.dart';
import '../../models/feedback.dart';
import '../../models/student.dart';
import '../../models/university.dart';
import '../../services/notification_services/notification.dart';

class FeedbackStudent extends StatefulWidget {
  final Internship internship;
  final String studentId;

  const FeedbackStudent({super.key, required this.internship, required this.studentId});

  @override
  _FeedbackStudentState createState() => _FeedbackStudentState();
}

class _FeedbackStudentState extends State<FeedbackStudent> {
  final TextEditingController _commentController = TextEditingController();
  double _flexibilityRating = 0;
  double _learningExperienceRating = 0;
  double _managementSupportRating = 0;

  Future<void> _submitFeedback() async {
    final NotificationService _notificationService = NotificationService();
    try {
      //create feedback
      final feedback = StudentFeedbackModel(
        internshipId: widget.internship.id,
        studentId: widget.studentId,
        flexibility: _flexibilityRating,
        learningExperience: _learningExperienceRating,
        managementSupport: _managementSupportRating,
        comment: _commentController.text,
        date: DateTime.now(),
      );

      //save feedback
      await feedback.save(widget.internship.id);

      Student student = await Student.getStudentByField('uid', widget.studentId);

      //send notification to student
      await _notificationService.sendNotificationToCompany(
        companyId: widget.internship.companyId,
        title: 'Feedback Received',
        message:
        'You have received a feedback for the internship "${widget.internship.title}" by ${student.name} ${student.surname}.',
        sender: "${student.name} ${student.surname}",
        collection: 'application',
      );

      //retrieve university id of employee
      University university = await University.getUniversityByName(student.university);

      //send notification to university
      await _notificationService.sendNotificationToUniversity(
        universityId: university.uid,
        title: 'Student Feedback Received',
        message:
        'The company ${widget.internship.companyName} have received a feedback for the internship "${widget.internship.title}" by ${student.name} ${student.surname}.',
        sender: "${student.name} ${student.surname}",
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
        title: const Text('Give Feedback'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                key: const Key('commentStudent'),
                controller: _commentController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Comment',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Flexibility'),
          Container(
             key: const Key('Flexibility'),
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
                    _flexibilityRating = rating;
                  });
                },
              ),
          ),
              const SizedBox(height: 16),
              const Text('Learning Experience'),
          Container(
            key: const Key('Learning Experience'),
              child:RatingBar.builder(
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
                    _learningExperienceRating = rating;
                  });
                },
              ),
          ),
              const SizedBox(height: 16),
              const Text('Management Support'),
          Container(
            key: const Key('Management Support'),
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
                    _managementSupportRating = rating;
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
