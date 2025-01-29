import 'package:cloud_firestore/cloud_firestore.dart';

final FirebaseFirestore _firestore = FirebaseFirestore.instance;

class InterviewEvaluation {
  final String studentId;
  final String internshipId;
  final String note;
  final double communicationSkills;
  final double technicalKnowledge;
  final double problemSolving;
  final double culturalFit;
  final DateTime date;

  InterviewEvaluation({
    required this.studentId,
    required this.internshipId,
    required this.note,
    required this.communicationSkills,
    required this.technicalKnowledge,
    required this.problemSolving,
    required this.culturalFit,
    required this.date,
  });

  //convert FeedbackModel to a map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'studentId': studentId,
      'internshipId': internshipId,
      'note': note,
      'communicationSkills': communicationSkills,
      'technicalKnowledge': technicalKnowledge,
      'problemSolving': problemSolving,
      'culturalFit': culturalFit,
      'date': date,
    };
  }

  //create an InterviewEvaluation object from Firestore data
  factory InterviewEvaluation.fromMap(Map<String, dynamic> data) {
    return InterviewEvaluation(
      studentId: data['studentId'] ?? '',
      internshipId: data['internshipId'] ?? '',
      note: data['note'] ?? '',
      communicationSkills: data['communicationSkills']?.toDouble() ?? 0.0,
      technicalKnowledge: data['technicalKnowledge']?.toDouble() ?? 0.0,
      problemSolving: data['problemSolving']?.toDouble() ?? 0.0,
      culturalFit: data['culturalFit']?.toDouble() ?? 0.0,
      date: (data['date'] as Timestamp).toDate(),
    );
  }

  //add a new feedback document to the 'interview_evaluation' collection
  static Future<void> addEvaluation({
    required String studentId,
    required String internshipId,
    required String note,
    required double communicationSkills,
    required double technicalKnowledge,
    required double problemSolving,
    required double culturalFit,
    required double newRating,
  }) async {
    try {
      // Convert the passed parameters into a map
      final evaluationData = {
        'studentId': studentId,
        'internshipId': internshipId,
        'note': note,
        'communicationSkills': communicationSkills,
        'technicalKnowledge': technicalKnowledge,
        'problemSolving': problemSolving,
        'culturalFit': culturalFit,
        'date': DateTime.now(),
      };

      //main collection with internship Id
      final interviewEvaluationRef =
      _firestore.collection('interview_evaluation').doc(internshipId);

      //sub collection with student Id
      final studentEvaluationRef =
      interviewEvaluationRef.collection(studentId);

      //add evaluation
      await studentEvaluationRef.add(evaluationData);

      //update "total_rating"
      //rating is passed as average of stars value
      final totalRatingDocRef = studentEvaluationRef.doc('total_rating');
      final snapshot = await totalRatingDocRef.get();

      if (snapshot.exists) {
        //existing values
        final data = snapshot.data()!;
        double currentTotalRating = data['totalRating'] ?? 0.0;
        int currentTotalCount = data['totalCount'] ?? 0;

        //calculate new rating as
        //previous one * times it has been updated
        //plus new rating
        //averaged by new total count
        double updatedTotalRating = ((currentTotalRating * currentTotalCount) + newRating) / (currentTotalCount + 1);
        int updatedTotalCount = currentTotalCount + 1;

        //now update total_rating
        await totalRatingDocRef.set({
          'totalRating': updatedTotalRating,
          'totalCount': updatedTotalCount,
          'timestamp': FieldValue.serverTimestamp(),
        });

        print('Rating updated successfully!');
      } else {
        //if total_rating does not exist
        //means it's the first rating
        await totalRatingDocRef.set({
          'totalRating': newRating,
          'totalCount': 1,
          'timestamp': FieldValue.serverTimestamp(),
        });

        print('New total rating created successfully!');
      }

      print(
          'Feedback added successfully for student $studentId on internship $internshipId.');
    } catch (e) {
      throw Exception('Error adding feedback: $e');
    }
  }


  //get evaluations for a specific student and internship
  static Future<List<InterviewEvaluation>> getEvaluations(
      String studentId, String internshipId) async {
    try {
      CollectionReference studentEvaluationRef = _firestore
          .collection('interview_evaluation')
          .doc(internshipId)
          .collection(studentId);

      QuerySnapshot snapshot = await studentEvaluationRef.get();

      return snapshot.docs
          .where((doc) => doc.id != 'total_rating')
          .map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return InterviewEvaluation.fromMap(data);
      }).toList();
    } catch (e) {
      throw Exception('Error retrieving single evaluation: $e');
    }
  }



  static Future<List<InterviewEvaluation>> getPreviousEvaluations(
      String studentId) async {
    try {
      //list of evaluations
      List<InterviewEvaluation> evaluations = [];

      //access all internship IDs
      QuerySnapshot mainSnapshot = await _firestore.collection('interview_evaluation').get();


      for (var internshipDoc in mainSnapshot.docs) {
        CollectionReference studentEvaluationRef =
        _firestore.collection('interview_evaluation').doc(internshipDoc.id).collection(studentId);

        QuerySnapshot snapshot = await studentEvaluationRef.get();

        evaluations.addAll(snapshot.docs.where((doc) => doc.id != 'total_rating').map((doc) {
          final data = doc.data() as Map<String, dynamic>;
          return InterviewEvaluation.fromMap(data);
        }));
      }

      return evaluations;
    } catch (e) {
      throw Exception('Error retrieving evaluations: $e');
    }
  }

  //get total rating for a specific tuple student, internship
  static Future<Map<String, dynamic>?> getTotalRating(
      String studentId, String internshipId) async {
    try {
      //get total_rating doc
      DocumentReference totalRatingDoc = _firestore
          .collection('interview_evaluation')
          .doc(internshipId)
          .collection(studentId)
          .doc('total_rating');

      DocumentSnapshot snapshot = await totalRatingDoc.get();

      if (snapshot.exists) {
        return snapshot.data() as Map<String, dynamic>;
      } else {
        return null;
      }
    } catch (e) {
      throw Exception('Error retrieving total rating: $e');
    }
  }
}
