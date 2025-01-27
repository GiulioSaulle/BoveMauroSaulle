import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import '../../models/feedback.dart';

class FeedbackStudent extends StatefulWidget {
  final String internshipId;
  final String studentId;

  const FeedbackStudent({super.key, required this.internshipId, required this.studentId});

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
      // Create feedback object
      final feedback = StudentFeedbackModel(
        internshipId: widget.internshipId,
        studentId: widget.studentId,
        flexibility: _flexibilityRating,
        learningExperience: _learningExperienceRating,
        managementSupport: _managementSupportRating,
        comment: _commentController.text,
        date: DateTime.now(),
      );

      // Save feedback using the model
      await feedback.save(widget.internshipId);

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
