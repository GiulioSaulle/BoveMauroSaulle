import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:swe2/models/internship.dart';
import 'package:swe2/models/student.dart';
import 'package:swe2/models/university.dart';
import 'package:swe2/models/company.dart';

//from where the fetch is done for homepage
//with relative ordering and adjustments
class FetchLogic {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  //fetch of internships
  //filterByField specify which field they must be ordered by
  Future<List<Internship>> fetchInternships({required bool showMineOnly, required List<String> filterValues}) async {
    try {
      Query<Map<String, dynamic>> query = FirebaseFirestore.instance.collection('internships');

      //filter only the ones that are corresponding to filterValues
      if (showMineOnly) {
        if (filterValues.isNotEmpty) {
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

  //fetch of companies
  Future<List<Company>> fetchCompanies({required bool showMineOnly, required String? filterByField, required List<String> filterValues, String? ordering}) async {
    try {
      Query<Map<String, dynamic>> query = FirebaseFirestore.instance.collection('company');

      if (showMineOnly) {
        if (filterByField != []) {
          query = query.where(FieldPath.documentId, whereIn: filterValues);
        } else {
          return [];
        }
      }

      //sort by name the companies
      query = query.orderBy('name');
      QuerySnapshot<Map<String, dynamic>> snapshot = await query.get();
      return snapshot.docs.map((doc) => Company.fromDocument(doc)).toList();
    } catch (e) {

      print('Error fetching companies: $e');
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

  Future<List<University>> fetchUniversities({String? ordering} ) async {
    try {
      Query<Map<String, dynamic>> query = _firestore.collection('university').orderBy('name');

      QuerySnapshot<Map<String, dynamic>> snapshot = await query.get();

      return snapshot.docs.map((doc) => University.fromDocument(doc)).toList();
    } catch (e) {
      print('Error fetching universities: $e');
      return [];
    }
  }
}
