import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/internship.dart';
import '../models/student.dart';

//score calculated based on the sum of the weighted values of the match
//60 % task matching
//20 % location matching
//10 % additional terms matching
//10 % additional bonus
double calculateMatchingScore(Internship internship, Student student) {
  double score = 0.0;

  //task matching
  int matchedTasks = internship.tasks.where((task) =>
  student.cv['skills'].contains(task) ||
      student.cv['experience'].contains(task)
  ).length;
  score += (matchedTasks / internship.tasks.length) * 60;

  //location matching
  if (internship.terms?['location'] == student.location) {
    score += 20;
  }

  //additional terms matching
  if (internship.terms?['providesTraining'] == true && student.cv['attitudes'].contains('learning')) {
    score += 10;
  }

  //bonus for extra competences
  if (student.cv['skills'].contains('teamwork')) {
    score += 10;
  }

  return score;
}

//find best matches for passed student
Future<List<Map<String, dynamic>>> findBestMatches(Student student) async {
  List<Internship> internships = await Internship.getAll();

  List<Map<String, dynamic>> matches = internships.map((internship) {
    double score = calculateMatchingScore(internship, student);
    return {
      'internship': internship,
      'score': score,
    };
  }).toList();

  //order by score
  matches.sort((a, b) => b['score'].compareTo(a['score']));

  return matches;
}

//add a new interaction to the 'interactions' collection.
Future<void> addInteraction({
  required String studentId,
  required String internshipId,
  required String action,
}) async {
  try {
    await FirebaseFirestore.instance.collection('interactions').add({
      'studentId': studentId,
      'internshipId': internshipId,
      'action': action,
      'timestamp': Timestamp.now(),
    });
  } catch (e) {
    throw Exception('Error adding interaction: $e');
  }
}
