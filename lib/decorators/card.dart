import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import '../models/feedback.dart';
import '../models/interview_evaluation.dart';
import '../services/utility_functions.dart';

//build card for student feedback
Widget buildStudentFeedbackCard({required StudentFeedbackModel feedback, required studentFeedback}) {
  print("Feedback data: ${studentFeedback.length}");
  return Card(
    margin: EdgeInsets.symmetric(vertical: 8),
    child: ListTile(
      title: Text(formatDate(feedback.date), style: TextStyle(),),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 16),
          Text(feedback.comment, style: TextStyle(fontSize: 16)),
          SizedBox(height: 8),
          SizedBox(height: 16),
          Text('Flexibility'),
          RatingBarIndicator(
            rating: feedback.flexibility,
            itemBuilder: (context, _) => Icon(
              Icons.star,
              color: Colors.amber,
            ),
            itemCount: 5,
            itemSize: 20.0,
            direction: Axis.horizontal,
          ),
          SizedBox(height: 16),
          Text('Learning Experience'),
          RatingBarIndicator(
            rating: feedback.learningExperience,
            itemBuilder: (context, _) => Icon(
              Icons.star,
              color: Colors.amber,
            ),
            itemCount: 5,
            itemSize: 20.0,
            direction: Axis.horizontal,
          ),                         SizedBox(height: 16),
          Text('Management Support'),
          RatingBarIndicator(
            rating: feedback.managementSupport,
            itemBuilder: (context, _) => Icon(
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

//build card for company feedback
Widget buildCompanyFeedbackCard({required CompanyFeedbackModel feedback, required companyFeedback}) {
  print("Feedback data: ${companyFeedback.length}");
  return Card(
    margin: EdgeInsets.symmetric(vertical: 8),
    child: ListTile(
      title: Text(formatDate(feedback.date), style: TextStyle(),),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 16),
          Text(feedback.comments, style: TextStyle(fontSize: 16)),
          SizedBox(height: 8),
          SizedBox(height: 16),
          Text('Punctuality'),
          RatingBarIndicator(
            rating: feedback.punctuality,
            itemBuilder: (context, _) => Icon(
              Icons.star,
              color: Colors.amber,
            ),
            itemCount: 5,
            itemSize: 20.0,
            direction: Axis.horizontal,
          ),
          SizedBox(height: 16),
          Text('Skill Level'),
          RatingBarIndicator(
            rating: feedback.skillLevel,
            itemBuilder: (context, _) => Icon(
              Icons.star,
              color: Colors.amber,
            ),
            itemCount: 5,
            itemSize: 20.0,
            direction: Axis.horizontal,
          ),                         SizedBox(height: 16),
          Text('Work Ethic'),
          RatingBarIndicator(
            rating: feedback.workEthic,
            itemBuilder: (context, _) => Icon(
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

//build card for evaluation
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Note: ${evaluation.note}',
                style: const TextStyle(fontSize: 16.0),
              ),
              const SizedBox(height: 8),
              Text('Communication Skills:'),
              RatingBarIndicator(
                rating: evaluation.communicationSkills,
                itemBuilder: (context, _) => Icon(
                  Icons.star,
                  color: Colors.amber,
                ),
                itemCount: 5,
                itemSize: 24.0,
                direction: Axis.horizontal,
              ),
              const SizedBox(height: 8),
              Text('Technical Knowledge:'),
              RatingBarIndicator(
                rating: evaluation.technicalKnowledge,
                itemBuilder: (context, _) => Icon(
                  Icons.star,
                  color: Colors.amber,
                ),
                itemCount: 5,
                itemSize: 24.0,
                direction: Axis.horizontal,
              ),
              const SizedBox(height: 8),
              Text('Problem Solving:'),
              RatingBarIndicator(
                rating: evaluation.problemSolving,
                itemBuilder: (context, _) => Icon(
                  Icons.star,
                  color: Colors.amber,
                ),
                itemCount: 5,
                itemSize: 24.0,
                direction: Axis.horizontal,
              ),
              const SizedBox(height: 8),
              Text('Cultural Fit:'),
              RatingBarIndicator(
                rating: evaluation.culturalFit,
                itemBuilder: (context, _) => Icon(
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

