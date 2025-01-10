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

      // Add the evaluation data to Firestore
      await _firestore.collection('interview_evaluation').add(evaluationData);

      print(
          'Feedback added successfully for student $studentId on internship $internshipId.');
    } catch (e) {
      throw Exception('Error adding feedback: $e');
    }
  }


  // Get evaluations for a specific student and internship
  static Future<List<InterviewEvaluation>> getEvaluations(
      String studentId, String internshipId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('interview_evaluation')
          .where('studentId', isEqualTo: studentId)
          .where('internshipId', isEqualTo: internshipId)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return InterviewEvaluation.fromMap(data);
      }).toList();
    } catch (e) {
      throw Exception('Error retrieving evaluations: $e');
    }
  }

  static Future<List<InterviewEvaluation>> getPreviousEvaluations(
      String studentId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('interview_evaluation')
          .where('studentId', isEqualTo: studentId)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return InterviewEvaluation.fromMap(data);
      }).toList();
    } catch (e) {
      throw Exception('Error retrieving evaluations: $e');
    }
  }
}
