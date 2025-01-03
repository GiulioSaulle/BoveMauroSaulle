import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:intl/intl.dart';

class FeedbackStudent extends StatefulWidget {
  final String internshipId;
  final String studentId;

  FeedbackStudent({required this.internshipId, required this.studentId});

  @override
  _FeedbackStudentState createState() => _FeedbackStudentState();
}

class _FeedbackStudentState extends State<FeedbackStudent> {
  final TextEditingController _commentController = TextEditingController();
  double _flexibilityRating = 0;
  double _learningExperienceRating = 0;
  double _managementSupportRating = 0;

  Future<void> _submitFeedback() async {
    // Submit feedback logic (e.g., save to Firestore)
    try {
      // Replace with actual Firebase save logic
      print('Feedback submitted:');
      print('Comment: ${_commentController.text}');
      print('Flexibility: $_flexibilityRating');
      print('Learning Experience: $_learningExperienceRating');
      print('Management Support: $_managementSupportRating');
      print('Date: ${DateFormat('yyyy-MM-dd').format(DateTime.now())}');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Feedback submitted successfully.')),
      );

      Navigator.pop(context);
    } catch (e) {
      print('Error submitting feedback: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error submitting feedback. Please try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Give Feedback'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _commentController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Comment',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 16),
              Text('Flexibility'),
              RatingBar.builder(
                initialRating: 0,
                minRating: 1,
                direction: Axis.horizontal,
                allowHalfRating: true,
                itemCount: 5,
                itemBuilder: (context, _) => Icon(
                  Icons.star,
                  color: Colors.amber,
                ),
                onRatingUpdate: (rating) {
                  setState(() {
                    _flexibilityRating = rating;
                  });
                },
              ),
              SizedBox(height: 16),
              Text('Learning Experience'),
              RatingBar.builder(
                initialRating: 0,
                minRating: 1,
                direction: Axis.horizontal,
                allowHalfRating: true,
                itemCount: 5,
                itemBuilder: (context, _) => Icon(
                  Icons.star,
                  color: Colors.amber,
                ),
                onRatingUpdate: (rating) {
                  setState(() {
                    _learningExperienceRating = rating;
                  });
                },
              ),
              SizedBox(height: 16),
              Text('Management Support'),
              RatingBar.builder(
                initialRating: 0,
                minRating: 1,
                direction: Axis.horizontal,
                allowHalfRating: true,
                itemCount: 5,
                itemBuilder: (context, _) => Icon(
                  Icons.star,
                  color: Colors.amber,
                ),
                onRatingUpdate: (rating) {
                  setState(() {
                    _managementSupportRating = rating;
                  });
                },
              ),
              SizedBox(height: 32),
              Center(
                child: ElevatedButton(
                  onPressed: _submitFeedback,
                  child: Text('Submit Feedback'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
