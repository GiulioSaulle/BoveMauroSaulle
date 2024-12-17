import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/internship.dart';
import '../../models/student.dart';
import '../../models/university.dart';

class FetchLogic {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<List<Internship>> fetchInternships({required bool showMineOnly,
    required String? filterByField, required List<String> filterValues}) async {
    try {
      Query<Map<String, dynamic>> query = FirebaseFirestore.instance.collection(
          'internships');

      if (showMineOnly) {
        if (filterByField != []) {
          query = query.where(FieldPath.documentId, whereIn: filterValues);
        } else {
          return [];
        }
      }
      query = query.orderBy('title');
      QuerySnapshot<Map<String, dynamic>> snapshot = await query.get();
      return snapshot.docs.map((doc) => Internship.fromDocument(doc)).toList();
    } catch (e) {

      print('Error fetching internships: $e');
      return [];
    }
  }

  Future<List<Student>> fetchStudents({required bool showMineOnly, required String? universityName, int pageSize = 10, DocumentSnapshot? lastDocument,}) async {
    try {
      Query<Map<String, dynamic>> query = _firestore.collection('student');

      //this is done to permit the queries based on the email of the student
      //that problably will be institutional mails
      if (showMineOnly && universityName != null) {
        query = query.where('university', isEqualTo: universityName);
      }

      query = query.orderBy('name').limit(pageSize);

      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument);
      }

      QuerySnapshot<Map<String, dynamic>> snapshot = await query.get();

      return snapshot.docs.map((doc) => Student.fromDocument(doc)).toList();
    } catch (e) {
      print('Error fetching students: $e');
      return [];
    }
  }

  Future<List<University>> fetchUniversities() async {
    try {
      Query<Map<String, dynamic>> query = _firestore.collection('university')
          .orderBy('name');

      QuerySnapshot<Map<String, dynamic>> snapshot = await query.get();

      return snapshot.docs.map((doc) => University.fromDocument(doc)).toList();
    } catch (e) {
      print('Error fetching universities: $e');
      return [];
    }
  }
}
