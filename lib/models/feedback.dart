import 'package:cloud_firestore/cloud_firestore.dart';

class CompanyFeedbackModel {
  final String internshipId;
  final double punctuality;
  final double skillLevel;
  final double workEthic;
  final String comments;
  final DateTime date;

  CompanyFeedbackModel({
    required this.internshipId,
    required this.punctuality,
    required this.skillLevel,
    required this.workEthic,
    required this.comments,
    required this.date,
  });

  //convert FeedbackModel to a map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'internshipId': internshipId,
      'punctuality': punctuality,
      'skillLevel': skillLevel,
      'workEthic': workEthic,
      'comments': comments,
      'date': date,
    };
  }

  //save feedback to db
  Future<void> save(String internshipId) async {
    try {
      //save the feedback to the specified subcollection
      await FirebaseFirestore.instance
          .collection('feedback')
          .doc(internshipId)
          .collection('company_feedback')
          .add(toMap());
    } catch (e) {
      throw Exception('Error saving feedback: $e');
    }
  }

  //create FeedbackModel from Firestore document
  factory CompanyFeedbackModel.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CompanyFeedbackModel(
      internshipId: data['internshipId'],
      punctuality: data['punctuality'],
      skillLevel: data['skillLevel'],
      workEthic: data['workEthic'],
      comments: data['comments'],
      date: (data['date'] as Timestamp).toDate(),
    );
  }

  // Fetch all feedback for a specific company
  static Future<List<CompanyFeedbackModel>> fetchFeedbackForCompany(String internshipId) async {
    try {
      final querySnapshot = await FirebaseFirestore.instance
          .collection('feedback')
          .doc(internshipId)
          .collection('company_feedback')
          .orderBy('date')
          .get();

      return querySnapshot.docs
          .map((doc) => CompanyFeedbackModel.fromDocument(doc))
          .toList();
    } catch (e) {
      throw Exception('Error fetching feedback: $e');
    }
  }
}

class StudentFeedbackModel {
  final String internshipId;
  final String studentId;
  final double flexibility;
  final double learningExperience;
  final double managementSupport;
  final String comment;
  final DateTime date;

  StudentFeedbackModel({
    required this.internshipId,
    required this.studentId,
    required this.flexibility,
    required this.learningExperience,
    required this.managementSupport,
    required this.comment,
    required this.date,
  });

  //convert FeedbackStudentModel to a map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'internshipId': internshipId,
      'studentId': studentId,
      'flexibility': flexibility,
      'learningExperience': learningExperience,
      'managementSupport': managementSupport,
      'comment': comment,
      'date': date,
    };
  }

  //save feedback to db
  Future<void> save(String internshipId) async {
    try {
      //save the feedback to the specified subcollection
      await FirebaseFirestore.instance
          .collection('feedback')
          .doc(internshipId)
          .collection('student_feedback')
          .add(toMap());
    } catch (e) {
      throw Exception('Error saving feedback: $e');
    }
  }

  //create FeedbackStudentModel from Firestore document
  factory StudentFeedbackModel.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return StudentFeedbackModel(
      internshipId: data['internshipId'],
      studentId: data['studentId'],
      flexibility: data['flexibility'],
      learningExperience: data['learningExperience'],
      managementSupport: data['managementSupport'],
      comment: data['comment'],
      date: (data['date'] as Timestamp).toDate(),
    );
  }

  //fetch feedback for student
  static Future<List<StudentFeedbackModel>> fetchFeedbackForStudent(String internshipId) async {
    try {
      final querySnapshot = await FirebaseFirestore.instance
          .collection('feedback')
          .doc(internshipId)
          .collection('student_feedback')
          .orderBy('date')
          .get();

      return querySnapshot.docs
          .map((doc) => StudentFeedbackModel.fromDocument(doc))
          .toList();
    } catch (e) {
      throw Exception('Error fetching feedback: $e');
    }
  }
}


