import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:intl/intl.dart';

class FeedbackInternship extends StatefulWidget {
  final String internshipId;
  final String companyId;

  const FeedbackInternship({super.key, required this.internshipId, required this.companyId});

  @override
  _FeedbackInternshipState createState() => _FeedbackInternshipState();
}

class _FeedbackInternshipState extends State<FeedbackInternship> {
  final TextEditingController _commentController = TextEditingController();
  double _communicationSkillsRating = 0;
  double _technicalKnowledgeRating = 0;
  double _problemSolvingRating = 0;
  double _culturalFitRating = 0;

  Future<void> _submitFeedback() async {
    try {
      // Replace with actual Firebase save logic
      print('Feedback submitted:');
      print('Comment: ${_commentController.text}');
      print('Communication Skills: $_communicationSkillsRating');
      print('Technical Knowledge: $_technicalKnowledgeRating');
      print('Problem Solving: $_problemSolvingRating');
      print('Cultural Fit: $_culturalFitRating');
      print('Date: ${DateFormat('yyyy-MM-dd').format(DateTime.now())}');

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
                controller: _commentController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Personal Comment',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Communication Skills'),
              RatingBar.builder(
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
                    _communicationSkillsRating = rating;
                  });
                },
              ),
              const SizedBox(height: 16),
              const Text('Technical Knowledge'),
              RatingBar.builder(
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
                    _technicalKnowledgeRating = rating;
                  });
                },
              ),
              const SizedBox(height: 16),
              const Text('Problem Solving'),
              RatingBar.builder(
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
                    _problemSolvingRating = rating;
                  });
                },
              ),
              const SizedBox(height: 16),
              const Text('Cultural Fit'),
              RatingBar.builder(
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
                    _culturalFitRating = rating;
                  });
                },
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
