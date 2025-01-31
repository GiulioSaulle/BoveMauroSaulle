import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class Company {
  late String uid;
  late String name;
  late String email;
  late String webpage;
  List<String> internshipIds = [];
  late String location;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Company({
    required this.uid,
    required this.name,
    required this.email,
    required this.webpage,
    required this.internshipIds,
    required this.location,

  });

  //creates a Company object from a Firestore document snapshot
  factory Company.fromDocument(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Company(
      uid: doc.id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      webpage: data['webpage'] ?? '',
      internshipIds: List<String>.from(data['internshipIds'] ?? []),
      location: (data['location']) ?? '',
    );
  }

  //fetches and creates a Company instance from Firestore
  //method to create a new company
  static Future<String?> createCompany({
    required String name,
    required String email,
    required String password,
    String? webpage,
    String? location,
  }) async {
    final FirebaseAuth auth = FirebaseAuth.instance;
    final FirebaseFirestore firestore = FirebaseFirestore.instance;

    try {
      //create user with Firebase Authentication
      UserCredential userCredential = await auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      User? user = userCredential.user;
      if (user == null) {
        throw Exception("User creation failed");
      }

      //save company details in Firestore
      await firestore.collection('company').doc(user.uid).set({
        'uid': user.uid,
        'name': name,
        'email': email,
        'webpage': webpage ?? 'Unknown',
        'internshipIds': [],
        'location': location ?? 'Unknown',
      });

      //no error
      return null;
    } on FirebaseAuthException catch (e) {
      //auth error
      return e.message ?? "Authentication error occurred.";
    } catch (e) {
      //generic error
      return "An unexpected error occurred: $e";
    }
  }

  //update Firestore with local data, by mapping it to the corresponding input
  Future<void> updateFirestore(Map<String, dynamic> updatedData) async {
    try {
      await _firestore.collection('company').doc(uid).update(updatedData);

      // if the following extra field are inserted we need to insert it into th db
      if (updatedData.containsKey('name')) {
        name = updatedData['name'];
      }
      if (updatedData.containsKey('email')) {
        email = updatedData['email'];
      }
      if (updatedData.containsKey('webpage')) {
        webpage = updatedData['webpage'];
      }
      if (updatedData.containsKey('internshipIds')) {
        internshipIds = List<String>.from(updatedData['internshipIds']);
      }
      if (updatedData.containsKey('location')) {
        location = updatedData['location'];
      }
    } catch (e) {
      throw Exception("Error updating company data: $e");
    }
  }

  //fetches and creates a Company instance corresponding to the user id passed as param
  static Future<Company> fetchCompany(String uid) async {
    try {
      DocumentSnapshot<Map<String, dynamic>> snapshot =
          await FirebaseFirestore.instance.collection('company').doc(uid).get();

      if (!snapshot.exists) {
        throw Exception("Company document does not exist!");
      }

      Map<String, dynamic> data = snapshot.data()!;
      return Company(
        uid: uid,
        name: data['name'] ?? 'Unknown',
        email: data['email'] ?? 'Unknown',
        webpage: data['webpage'] ?? 'Unknown',
        internshipIds: List<String>.from(data['internshipIds'] ?? []),
        location: data['location'] ?? 'Unknown',
      );
    } catch (e) {
      throw Exception("Error fetching company data: $e");
    }
  }

  //fetches a company by a specific field and its value.
  //if multiple company exists with the same attribute specified the first one gets picked
  static Future<Company> getCompanyByField(
      String fieldName, dynamic value) async {
    // dyamic is used to handle the fact the type of the attribute can change
    // depending on which attribute we are searching for.
    try {
      //query Firestore collection 'company' by field
      QuerySnapshot<Map<String, dynamic>> querySnapshot =
          await FirebaseFirestore.instance
              .collection('company')
              .where(fieldName, isEqualTo: value)
              .limit(1)
              .get();

      //check if any documents match the query
      if (querySnapshot.docs.isEmpty) {
        throw Exception("No company found with $fieldName equal to $value");
      }

      //get the FIRST document and map it to a Company object
      DocumentSnapshot<Map<String, dynamic>> doc = querySnapshot.docs.first;
      Map<String, dynamic> data = doc.data()!;
      return Company(
        uid: doc.id,
        name: data['name'] ?? 'Unknown',
        email: data['email'] ?? 'Unknown',
        webpage: data['webpage'] ?? 'Unknown',
        internshipIds: List<String>.from(data['internshipIds'] ?? []),
        location: data['location'] ?? 'Unknown',
      );
    } catch (e) {
      throw Exception("Error fetching company by field: $e");
    }
  }

  //add a new internship ID to the list and update Firestore
  Future<void> addInternshipId(String internshipId) async {
    try {
      internshipIds.add(internshipId);
      await _firestore.collection('company').doc(uid).update({
        'internshipIds': FieldValue.arrayUnion([internshipId]),
      });
    } catch (e) {
      throw Exception("Error adding internship ID: $e");
    }
  }

  //remove an internship ID from the list and update Firestore
  Future<void> removeInternshipId(String internshipId) async {
    try {
      internshipIds.remove(internshipId);
      await _firestore.collection('company').doc(uid).update({
        'internshipIds': FieldValue.arrayRemove([internshipId]),
      });
    } catch (e) {
      throw Exception("Error removing internship ID: $e");
    }
  }

  //used to fetch the notification that are not yet read
  Stream<QuerySnapshot> getUnreadMessagesStream(String companyId) {
    return FirebaseFirestore.instance
        .collection('messages')
        .doc(companyId)
        .collection('application')
        .where('isRead', isEqualTo: false)
        .snapshots();
  }

  //fetch the notification from db
  Stream<QuerySnapshot> getMessagesStream(String companyId) {
    return _firestore
        .collection('messages')
        .doc(companyId)
        .collection('application')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  //mark as read a message (update the field on db)
  Future<void> markMessageAsRead(String messageId) async {
    try {
      await _firestore
          .collection('messages')
          .doc(uid)
          .collection('application')
          .doc(messageId)
          .update({'isRead': true});
      print("Message $messageId marked as read.");
    } catch (e) {
      throw Exception("Could not mark message as read.");
    }
  }

  //clears all data locally
  void clearData() {
    name = '';
    email = '';
    webpage = '';
    internshipIds = [];
    print("Company data cleared");
  }
}
