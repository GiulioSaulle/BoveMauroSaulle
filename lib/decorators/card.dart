import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import '../models/feedback.dart';
import '../services/utility_functions.dart';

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

