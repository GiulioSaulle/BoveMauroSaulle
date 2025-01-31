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
  DateTime creationDate;
  String status;
  String companyId;
  String companyName;
  List<String> applications;
  String employee;
  Map<String, dynamic>? terms;
  Map<String, dynamic>? benefits;
  String location;



  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static const List<String> statuses = [
    'CVcollection',
    'Interviewing',
    'Ongoing',
    'Completed',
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
    required this.creationDate,
    required this.status,
    required this.companyId,
    required this.companyName,
    required this.applications,
    required this.employee,
    this.terms,
    this.benefits,
    required this.location,
  });

  //Needed to save the internship to Firestore.
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'applicationDomain': applicationDomain,
      'tasks': tasks,
      'startingDate': Timestamp.fromDate(startingDate),
      'endingDate': Timestamp.fromDate(endingDate),
      'cvCollectionDeadline': Timestamp.fromDate(cvCollectionDeadline),
      'creationDate': Timestamp.fromDate(creationDate),
      'status': status,
      'companyId': companyId,
      'companyName': companyName,
      'applications': applications,
      'employee': employee,
      'terms': terms,
      'benefits': benefits,
      'location': location,
    };
  }

  //creates an Internship object from a Firestore document snapshot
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
      creationDate: (data['creationDate'] as Timestamp).toDate(),
      status: data['status'] ?? 'CVcollection',
      companyId: data['companyId'] ?? '',
      companyName: data['companyName'] ?? 'Unknown',
      applications: List<String>.from(data['applications'] ?? []),
      employee: data['employee'] ?? '',
      terms: data['terms'] ?? {
        'isPaid': false,
        'paymentAmount': 0.0,
        'providesMentorship': false,
        'providesTraining': false,
      },
      benefits: data['benefits'] ?? {
        'healthInsurance': false,
        'transportationAllowance': false,
        'remoteWorkOption': false,
        'gymMembership': false,
        'others': [],
      },
      location: data['location'] ?? '',
    );
  }

  //fetches and creates a Internship instance from Firestore
  //method to create a new internship
  Future<void> createInternship(String companyId) async {
    try {
      DocumentReference docRef = await _firestore.collection('internships').add(toMap());
      id = docRef.id;

      //add the internship ID to the company's Firestore document
      await _firestore.collection('company').doc(companyId).update({
        'internshipIds': FieldValue.arrayUnion([id]),
      });
    } catch (e) {
      throw Exception("Error creating internship: $e");
    }
  }

  Future<void> update(Map<String, dynamic> updatedData) async {
    try {
      print(updatedData);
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
      if (updatedData.containsKey('creationDate')) {
        creationDate = (updatedData['creationDate'] as Timestamp).toDate();
      }
      if (updatedData.containsKey('status')) status = updatedData['status'];
      if (updatedData.containsKey('companyId')) companyId = updatedData['companyId'];
      //this shouldn't be used
      //if (updatedData.containsKey('companyName')) companyName = updatedData['companyName'];
      //if (updatedData.containsKey('creationDate')) creationDate = updatedData['creationDate'];
      if (updatedData.containsKey('applications')) {
        applications = List<String>.from(updatedData['applications']);
      }
      if (updatedData.containsKey('employee')) employee = updatedData['employee'];
      if (updatedData.containsKey('location')) location = updatedData['location'];
    } catch (e) {
      throw Exception("Error updating internship: $e");
    }
  }

  //update internship status
  static Future<void> updateStatus(String internshipId, String newStatus) async {
    try {
      //check if the provided status is valid
      if (!statuses.contains(newStatus)) {
        throw Exception("Invalid status: $newStatus");
      }

      //update the status
      await FirebaseFirestore.instance
          .collection('internships')
          .doc(internshipId)
          .update({'status': newStatus});

      print("Internship status updated successfully to: $newStatus");
    } catch (e) {
      print("Error updating internship status: $e");
      throw Exception("Failed to update internship status");
    }
  }


  //used by students who wants to apply to the internship
  Future<void> apply(String studentId) async {
    try {
      //fetch document from Firestore
      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection('internships')
          .doc(id)
          .get();

      if (!doc.exists) {
        throw Exception("Internship document not found.");
      }

      //applications array
      List<String> applications = List<String>.from(doc['applications'] ?? []);

      //add caller to the array (if not already present)
      if (!applications.contains(studentId)) {
        applications.add(studentId);

        //update firestore with new array
        await FirebaseFirestore.instance
            .collection('internships')
            .doc(id)
            .update({'applications': applications});

        //update local object
        //for consistency
        this.applications = applications;

        //print check
        print('Student $studentId applied successfully.');
      } else { //this else branch reppresents an error because once student applies
        // the button apply should disappear for that internship from his GUI.
        print('Student $studentId has already applied.');
      }
    } catch (e) {
      throw Exception("Error applying student to internship: $e");
    }
  }

  //used by students who wants to retire from the internship
  Future<void> retire(String studentId) async {
    try {
      //fetch document from Firestore
      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection('internships')
          .doc(id)
          .get();

      if (!doc.exists) {
        throw Exception("Internship document not found.");
      }

      //applications array
      List<String> applications = List<String>.from(doc['applications'] ?? []);

      //remove caller from array (if present)
      if (applications.contains(studentId)) {
        applications.remove(studentId);

        //update firestore with new array
        await FirebaseFirestore.instance
            .collection('internships')
            .doc(id)
            .update({'applications': applications});

        //update local object
        //for consistency
        this.applications = applications;

        //print check
        print('Student $studentId retired successfully.');
      } else {
        print('Student $studentId is not in the applications list.');
      }
    } catch (e) {
      throw Exception("Error retiring student from internship: $e");
    }
  }


  //update terms on block.This can be done by company iff the internship is in CV collection state
  Future<void> updateTerms(Map<String, dynamic> newTerms) async {
    try {
      await _firestore.collection('internships').doc(id).update({'terms': newTerms});
      terms = newTerms;
    } catch (e) {
      throw Exception("Error updating terms: $e");
    }
  }

  //update benefits on block.
  Future<void> updateBenefits(Map<String, dynamic> newBenefits) async {
    try {
      await _firestore.collection('internships').doc(id).update({'benefits': newBenefits});
      benefits = newBenefits;
    } catch (e) {
      throw Exception("Error updating benefits: $e");
    }
  }

  //retrieves a specific internship by ID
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

  //retrieves title of internship by ID
  static Future<String> getTitleById(String id) async {
    try {
      DocumentSnapshot<Map<String, dynamic>> doc = await FirebaseFirestore.instance
          .collection('internships')
          .doc(id)
          .get();

      if (doc.exists) {
        return doc.data()?['title'] ?? 'No Title';
      } else {
        throw Exception("Internship with ID $id does not exist");
      }
    } catch (e) {
      throw Exception("Error fetching internship title: $e");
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

  //retrieves internships where the `tasks` field matches one or more tasks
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

  //retrieves internships for a specific company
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

  //get terms by block
  Future<Map<String, dynamic>> getTerms() async {
    try {
      DocumentSnapshot doc = await _firestore.collection('internships').doc(id).get();
      return (doc['terms'] as Map<String, dynamic>) ?? {};
    } catch (e) {
      throw Exception("Error fetching terms: $e");
    }
  }

  //get benefits by block
  Future<Map<String, dynamic>> getBenefits() async {
    try {
      DocumentSnapshot doc = await _firestore.collection('internships').doc(id).get();
      return (doc['benefits'] as Map<String, dynamic>) ?? {};
    } catch (e) {
      throw Exception("Error fetching benefits: $e");
    }
  }

  //add a new interaction to the 'interactions' collection. This collections
  //in Firebase is used for example to keep track of the hiring.
  static Future<void> addInteraction({
    required String studentId,
    required String internshipId,
    required String action,
  }) async {
    try {
      await FirebaseFirestore.instance
          .collection('interactions')
          .doc(internshipId)
          .set({
        'studentId': studentId,
        'internshipId': internshipId,
        'action': action,
        'timestamp': Timestamp.now(),
      });
    } catch (e) {
      throw Exception('Error adding interaction: $e');
    }
  }


  Future<void> rejectApplicant(String applicantId, String internshipId) async {
    try {
      await FirebaseFirestore.instance.collection('internships').doc(internshipId).update({
        'applications': FieldValue.arrayRemove([applicantId]),
      });
    } catch (e) {
        print('Error rejecting applicant: $e');
    }
  }

  void hireApplicant(String studentId, String internshipName, String internshipId) async {
    try {
      //check if there is already a hireable request,
      //if so, delete that message
      if(await checkIfAnyoneIsHired(studentId, internshipId)){
        //delete the application message of other students
        for (String otherStudentId in applications) {
          //DON't skip the currently hiring student, we will delete old messages
          //query and delete documents for each student in the applications list
          QuerySnapshot querySnapshot = await FirebaseFirestore.instance
              .collection('messages')
              .doc(otherStudentId)
              .collection('application')
              .where('title', isEqualTo: 'Internship Acceptation')
              .where('sender', isEqualTo: companyName)
              .where('internshipId', isEqualTo: internshipId)
              .where('companyId', isEqualTo: companyId)
              .get();

          for (QueryDocumentSnapshot doc in querySnapshot.docs) {
            await doc.reference.delete();
          }
        }

        //add interaction hired
        await addInteraction(
            studentId: studentId,
            internshipId: internshipId,
            action: 'hired');
      }

      // Construct the notification message
      final message = {
        'title': 'Internship Acceptation',
        'message': 'Congratulations! You have been accepted for the internship $internshipName.',
        'timestamp': Timestamp.now(),
        'sender': companyName,
        'isRead': false,
        'internshipId' : internshipId,
        'companyId' : companyId,
      };

      // Save the notification in the student's Firestore messages collection
      await FirebaseFirestore.instance
          .collection('messages')
          .doc(studentId)
          .collection('application')
          .add(message);

    } catch (e) {
      print('Error sending notification: $e');
    }
  }

  //check if a student is hired for this internship
  static Future<bool> checkIfHired(String studentId, String internshipId) async {
    try {
      //fetch doc
      DocumentSnapshot<Map<String, dynamic>> documentSnapshot =
      await FirebaseFirestore.instance
          .collection('interactions')
          .doc(internshipId)
          .get();

      //check document, if is hired
      if (documentSnapshot.exists) {
        final data = documentSnapshot.data();
        if (data != null && data['studentId'] == studentId && data['action'] == 'hired') {
          return true;
        }
      }
      //no hired found
      print('No students have been hired for internship ID: $internshipId');
      return false;

    } catch (e) {
      print('Error checking for hired student: $e');
      return false;
    }
  }

  //check if there is a student hired for this internship
  static Future<bool> checkIfAnyoneIsHired(String studentId, String internshipId) async {
    try {
      //fetch doc
      DocumentSnapshot<Map<String, dynamic>> documentSnapshot =
      await FirebaseFirestore.instance
          .collection('interactions')
          .doc(internshipId)
          .get();

      //check document, if there is someone hired
      //with a different studentId
      if (documentSnapshot.exists) {
        final data = documentSnapshot.data();
        if (data != null && data['studentId'] != studentId && data['action'] == 'hired') {
          return true;
        }
      }
      //no hired found
      print('No students have been hired for internship ID: $internshipId');
      return false;

    } catch (e) {
      print('Error checking for hired student: $e');
      return false;
    }
  }

    //fetches applicants for the internship instance
  static Future<List<Map<String, String>>> fetchApplicants(String id) async {
    try {
      //retrieve the internship document from Firestore
      DocumentSnapshot<Map<String, dynamic>> internshipDoc = await FirebaseFirestore.instance
          .collection('internships')
          .doc(id)
          .get();

      if (internshipDoc.exists) {
        List<dynamic> applications = internshipDoc['applications'] ?? [];
        List<Map<String, String>> applicants = [];
        print(applications);

        //fetch each applicant's details
        for (String studentId in applications) {
          DocumentSnapshot<Map<String, dynamic>> studentDoc = await FirebaseFirestore.instance
              .collection('student')
              .doc(studentId)
              .get();

          if (studentDoc.exists) {
            Map<String, dynamic> studentData = studentDoc.data()!;
            applicants.add({
              'id': studentId,
              'name': studentData['name'] ?? 'Unknown',
              'surname': studentData['surname'] ?? 'Unknown',
            });
          }
        }
        return applicants;
      } else {
        throw Exception('Internship document not found.');
      }
    } catch (e) {
      throw Exception('Error fetching applicants: $e');
    }
  }

  //check correct status of internship
  static Future<DocumentSnapshot?> checkStatus(String internshipId) async {
    try {
      DocumentSnapshot internshipDoc = await FirebaseFirestore.instance
          .collection('internships')
          .doc(internshipId)
          .get();

      if (internshipDoc.exists) {
        //return the document snapshot if it exists
        return internshipDoc;
      } else {
        print("Internship with ID $internshipId does not exist.");
        //else return null
        return null;
      }
    } catch (e) {
      throw Exception("Failed to check application status");
    }
  }

  //deletes the internship from Firestore
  static Future<void> delete(String companyId, String id) async {
    try {
      //remove the internship from the company's internships list
      await FirebaseFirestore.instance.collection('company').doc(companyId).update({
        'internshipIds': FieldValue.arrayRemove([id]),
      });

      //delete the internship document
      await FirebaseFirestore.instance.collection('internships').doc(id).delete();

      //add if needed other places that needs to be deleted

      print('Internship deleted successfully.');
    } catch (e) {
      throw Exception('Error deleting internship: $e');
    }
  }
}
