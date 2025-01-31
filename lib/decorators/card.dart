import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import '../models/feedback.dart';
import '../models/interview_evaluation.dart';
import '../services/utility_functions.dart';

//ATTENTION to double parsing is necessary
//cause the db set numbers as "number" var
//while on mobile it needs double var.
// if not handled this error can cause the card to not render

//build card for student feedback with ratings and notes.

/// Builds a widget to display student feedback.
///
/// [feedback] contains the specific feedback model to update some attribute of it
/// [studentFeedback] represents the full list of feedback items
Widget buildStudentFeedbackCard(
    {required StudentFeedbackModel feedback, required studentFeedback}) {
  print("Feedback data: ${studentFeedback.length}"); // print length for debugging
  return Card(
    margin: const EdgeInsets.symmetric(vertical: 8), //graphical setting of margin
    child: ListTile(
      title: Text(
        formatDate(feedback.date),
        style: const TextStyle(),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          Text(feedback.comment, style: const TextStyle(fontSize: 16)),
          const SizedBox(height: 8),
          const SizedBox(height: 16),
          const Text('Flexibility'),
          RatingBarIndicator(
            rating: feedback.flexibility.toDouble(),
            itemBuilder: (context, _) => const Icon(
              Icons.star,
              color: Colors.amber,
            ),
            itemCount: 5,
            itemSize: 20.0,
            direction: Axis.horizontal,
          ),
          const SizedBox(height: 16),
          const Text('Learning Experience'),
          RatingBarIndicator(
            rating: feedback.learningExperience.toDouble(),
            itemBuilder: (context, _) => const Icon(
              Icons.star,
              color: Colors.amber,
            ),
            itemCount: 5,
            itemSize: 20.0,
            direction: Axis.horizontal,
          ),
          const SizedBox(height: 16),
          const Text('Management Support'),
          RatingBarIndicator(
            rating: feedback.managementSupport.toDouble(),
            itemBuilder: (context, _) => const Icon(
              Icons.star,
              color: Colors.amber,
            ),
            itemCount: 5,
            itemSize: 20.0,
            direction: Axis.horizontal,
          ),
        ],
      ),
    ),
  );
}

/// Builds a widget to display company feedback on internship to complete.
///
/// [feedback] contains the specific feedback model to update some attribute of it
/// [companyFeedback] represents the full list of feedback items

//build card for company feedback
Widget buildCompanyFeedbackCard(
    {required CompanyFeedbackModel feedback, required companyFeedback}) {
  print("Feedback data: ${companyFeedback.length}");
  return Card(
    margin: const EdgeInsets.symmetric(vertical: 8),
    child: ListTile(
      title: Text(
        formatDate(feedback.date),
        style: const TextStyle(),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          Text(feedback.comments, style: const TextStyle(fontSize: 16)),
          const SizedBox(height: 8),
          const SizedBox(height: 16),
          const Text('Punctuality'),
          RatingBarIndicator(
            rating: feedback.punctuality.toDouble(),
            itemBuilder: (context, _) => const Icon(
              Icons.star,
              color: Colors.amber,
            ),
            itemCount: 5,
            itemSize: 20.0,
            direction: Axis.horizontal,
          ),
          const SizedBox(height: 16),
          const Text('Skill Level'),
          RatingBarIndicator(
            rating: feedback.skillLevel.toDouble(),
            itemBuilder: (context, _) => const Icon(
              Icons.star,
              color: Colors.amber,
            ),
            itemCount: 5,
            itemSize: 20.0,
            direction: Axis.horizontal,
          ),
          const SizedBox(height: 16),
          const Text('Work Ethic'),
          RatingBarIndicator(
            rating: feedback.workEthic.toDouble(),
            itemBuilder: (context, _) => const Icon(
              Icons.star,
              color: Colors.amber,
            ),
            itemCount: 5,
            itemSize: 20.0,
            direction: Axis.horizontal,
          ),
        ],
      ),
    ),
  );
}

//build card for evaluation of the interview. With this kind of card companies
//can evaluate how the interview of a student went. Then companies can
// retrieve the student and their evaluation
// sorted (best evaluation first) to select the right candidate to hire.
Widget buildEvaluationCards(List<InterviewEvaluation> evaluations) {
  return ListView.builder(
    itemCount: evaluations.length,
    itemBuilder: (context, index) {
      final evaluation = evaluations[index];
      return Card(
        margin: const EdgeInsets.symmetric(vertical: 8.0),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, // Aligns children widget to the left.
            children: [
              Text(
                'Note: ${evaluation.note}',
                style: const TextStyle(fontSize: 16.0),
              ),
              const SizedBox(height: 8),
              const Text('Communication Skills:'),
              RatingBarIndicator(
                rating: evaluation.communicationSkills.toDouble(),
                itemBuilder: (context, _) => const Icon(
                  Icons.star,
                  color: Colors.amber,
                ),
                itemCount: 5,
                itemSize: 24.0,
                direction: Axis.horizontal,
              ),
              const SizedBox(height: 8),
              const Text('Technical Knowledge:'),
              RatingBarIndicator(
                rating: evaluation.technicalKnowledge.toDouble(),
                itemBuilder: (context, _) => const Icon(
                  Icons.star,
                  color: Colors.amber,
                ),
                itemCount: 5,
                itemSize: 24.0,
                direction: Axis.horizontal,
              ),
              const SizedBox(height: 8),
              const Text('Problem Solving:'),
              RatingBarIndicator(
                rating: evaluation.problemSolving.toDouble(),
                itemBuilder: (context, _) => const Icon(
                  Icons.star,
                  color: Colors.amber,
                ),
                itemCount: 5,
                itemSize: 24.0,
                direction: Axis.horizontal,
              ),
              const SizedBox(height: 8),
              const Text('Cultural Fit:'),
              RatingBarIndicator(
                rating: evaluation.culturalFit.toDouble(),
                itemBuilder: (context, _) => const Icon(
                  Icons.star,
                  color: Colors.amber,
                ),
                itemCount: 5,
                itemSize: 24.0,
                direction: Axis.horizontal,
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.bottomRight,
                child: Text(
                  'Date: ${evaluation.date.toString()}',
                  style: const TextStyle(fontSize: 12.0, color: Colors.grey),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
