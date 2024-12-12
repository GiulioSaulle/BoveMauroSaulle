import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/internship.dart';
import '../../models/student.dart';
import '../../models/university.dart';

class FetchLogic {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<List<Internship>> fetchInternships({required bool showMineOnly, required String? filterByField, required List<String> filterValues, int pageSize = 10, DocumentSnapshot? lastDocument,}) async {
    try {
      Query<Map<String, dynamic>> query = _firestore.collection('internships');

      if (showMineOnly && filterByField != null && filterValues.isNotEmpty) {
        query = query.where(FieldPath.documentId, whereIn: filterValues);
      }

      query = query.orderBy('title').limit(pageSize);

      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument);
      }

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

  Future<List<University>> fetchUniversities({int pageSize = 10, DocumentSnapshot? lastDocument,}) async {
    try {
      Query<Map<String, dynamic>> query = _firestore.collection('university')
          .orderBy('name')
          .limit(pageSize);

      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument);
      }

      QuerySnapshot<Map<String, dynamic>> snapshot = await query.get();

      return snapshot.docs.map((doc) => University.fromDocument(doc)).toList();
    } catch (e) {
      print('Error fetching universities: $e');
      return [];
    }
  }

  Future<void> fetchMoreData({required int tabIndex, required bool showMineOnly, required String universityName, required int pageSize, required DocumentSnapshot? lastInternshipDoc, required DocumentSnapshot? lastStudentDoc, required DocumentSnapshot? lastUniversityDoc, required Function(List<Internship>) updateInternships, required Function(List<Student>) updateStudents, required Function(List<University>) updateUniversities,}) async {
    switch (tabIndex) {
      case 0:
        final moreInternships = await fetchInternships(
          showMineOnly: showMineOnly,
          filterByField: 'university',
          filterValues: [universityName],
          pageSize: pageSize,
          lastDocument: lastInternshipDoc,
        );
        updateInternships(moreInternships);
        break;
      case 1:
        final moreStudents = await fetchStudents(
          showMineOnly: showMineOnly,
          universityName: universityName,
          pageSize: pageSize,
          lastDocument: lastStudentDoc,
        );
        updateStudents(moreStudents);
        break;
      case 2:
        final moreUniversities = await fetchUniversities(
          pageSize: pageSize,
          lastDocument: lastUniversityDoc,
        );
        updateUniversities(moreUniversities);
        break;
    }
  }

  Future<void> fetchData({required bool showMineOnly, required String universityName, required int pageSize, required Function(List<Internship>) setInternships, required Function(List<Student>) setStudents, required Function(List<University>) setUniversities,}) async {
    final internships = await fetchInternships(
      showMineOnly: showMineOnly,
      filterByField: 'university',
      filterValues: [universityName],
      pageSize: pageSize,
    );
    final students = await fetchStudents(
      showMineOnly: showMineOnly,
      universityName: universityName,
      pageSize: pageSize,
    );
    final universities = await fetchUniversities(pageSize: pageSize);

    setInternships(internships);
    setStudents(students);
    setUniversities(universities);
  }
}
