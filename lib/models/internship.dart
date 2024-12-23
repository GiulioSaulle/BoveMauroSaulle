import 'package:cloud_firestore/cloud_firestore.dart';

class Internship {
  String id;
  String title;
  String description;
  String applicationDomain;
  List<String> tasks;
  DateTime startingDate;
  DateTime endingDate;
  DateTime cvCollectionDeadline;
  String status;
  String companyId;
  List<String> applications;


  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static const List<String> statuses = [
    'CVcollection',
    'Applied',
    'Interviewing',
    'Accepted',
    'Ongoing',
    'Completed',
    'Terminated',
    'Archived',
  ];

  Internship({
    required this.id,
    required this.title,
    required this.description,
    required this.applicationDomain,
    required this.tasks,
    required this.startingDate,
    required this.endingDate,
    required this.cvCollectionDeadline,
    required this.status,
    required this.companyId,
    required this.applications,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'applicationDomain': applicationDomain,
      'tasks': tasks,
      'startingDate': Timestamp.fromDate(startingDate),
      'endingDate': Timestamp.fromDate(endingDate),
      'cvCollectionDeadline': Timestamp.fromDate(cvCollectionDeadline),
      'status': status,
      'companyId': companyId,
      'applications': applications,
    };
  }

  // Creates an Internship object from a Firestore document snapshot
  factory Internship.fromDocument(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Internship(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      applicationDomain: data['applicationDomain'] ?? '',
      tasks: List<String>.from(data['tasks'] ?? []),
      startingDate: (data['startingDate'] as Timestamp).toDate(),
      endingDate: (data['endingDate'] as Timestamp).toDate(),
      cvCollectionDeadline: (data['cvCollectionDeadline'] as Timestamp).toDate(),
      status: data['status'] ?? 'CVcollection',
      companyId: data['companyId'] ?? '',
      applications: List<String>.from(data['applications'] ?? []),
    );
  }

  // Creates an internship and adds its ID to the company's Firestore document
  Future<void> create(String companyId) async {
    try {
      DocumentReference docRef = await _firestore.collection('internships').add(toMap());
      id = docRef.id;

      // Add the internship ID to the company's Firestore document
      await _firestore.collection('company').doc(companyId).update({
        'internshipIds': FieldValue.arrayUnion([id]),
      });
    } catch (e) {
      throw Exception("Error creating internship: $e");
    }
  }

  Future<void> update(Map<String, dynamic> updatedData) async {
    try {
      //update database
      await _firestore.collection('internships').doc(id).update(updatedData);

      //update local fields if present in updatedData
      if (updatedData.containsKey('title')) title = updatedData['title'];
      if (updatedData.containsKey('description')) description = updatedData['description'];
      if (updatedData.containsKey('applicationDomain')) applicationDomain = updatedData['applicationDomain'];
      if (updatedData.containsKey('tasks')) tasks = List<String>.from(updatedData['tasks']);
      if (updatedData.containsKey('startingDate')) {
        startingDate = (updatedData['startingDate'] as Timestamp).toDate();
      }
      if (updatedData.containsKey('endingDate')) {
        endingDate = (updatedData['endingDate'] as Timestamp).toDate();
      }
      if (updatedData.containsKey('cvCollectionDeadline')) {
        cvCollectionDeadline = (updatedData['cvCollectionDeadline'] as Timestamp).toDate();
      }
      if (updatedData.containsKey('status')) status = updatedData['status'];
      if (updatedData.containsKey('companyId')) companyId = updatedData['companyId'];
      if (updatedData.containsKey('applications')) {
        applications = List<String>.from(updatedData['applications']);
      }
    } catch (e) {
      throw Exception("Error updating internship: $e");
    }
  }

  // Retrieves a specific internship by ID
  static Future<Internship> getById(String id) async {
    try {
      DocumentSnapshot doc = await FirebaseFirestore.instance.collection('internships').doc(id).get();
      if (doc.exists) {
        return Internship.fromDocument(doc);
      } else {
        throw Exception("Internship with ID $id does not exist");
      }
    } catch (e) {
      throw Exception("Error fetching internship: $e");
    }
  }

  static Future<List<Internship>> getAll() async {
    try {
      QuerySnapshot snapshot = await FirebaseFirestore.instance.collection('internships').get();
      return snapshot.docs.map((doc) => Internship.fromDocument(doc)).toList();
    } catch (e) {
      throw Exception("Error fetching internships: $e");
    }
  }

  // Retrieves internships where the `tasks` field matches one or more tasks
  static Future<List<Internship>> getByTasks(List<String> tasks) async {
    try {
      Query query;
      if (tasks.length == 1) {
        query = FirebaseFirestore.instance
            .collection('internships')
            .where('tasks', arrayContains: tasks.first);
      } else {
        query = FirebaseFirestore.instance
            .collection('internships')
            .where('tasks', arrayContainsAny: tasks);
      }

      QuerySnapshot snapshot = await query.get();
      return snapshot.docs.map((doc) => Internship.fromDocument(doc)).toList();
    } catch (e) {
      throw Exception("Error fetching internships by tasks: $e");
    }
  }

  // Retrieves internships for a specific company
  static Future<List<Internship>> getByCompany(String companyId) async {
    try {
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('internships')
          .where('companyId', isEqualTo: companyId)
          .get();

      return snapshot.docs.map((doc) => Internship.fromDocument(doc)).toList();
    } catch (e) {
      throw Exception("Error fetching internships for company: $e");
    }
  }

  Future<void> addFeedback(String studentId, String note) async {
    try {
      print(studentId);

      await _firestore.collection('feedback').doc(studentId).update({
        'note': note});
      print('Feedback added successfully for student $studentId.');
    } catch (e) {
      throw Exception('Error adding feedback: $e');
    }
  }

}
