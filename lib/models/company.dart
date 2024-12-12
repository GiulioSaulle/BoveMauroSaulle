import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class Company {
  late String uid;
  late String name;
  late String email;
  late String webpage;
  List<String> internshipIds = []; // New field for internship IDs

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Company({
    required this.uid,
    required this.name,
    required this.email,
    required this.webpage,
    required this.internshipIds,
  });

  // Fetches and creates a Company instance from Firestore
  static Future<Company> createCompany() async {
    User? user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception("Company not authenticated");
    }

    String uid = user.uid;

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
        internshipIds: List<String>.from(data['internshipIds'] ?? []), // Fetch internship IDs
      );
    } catch (e) {
      throw Exception("Error fetching company data: $e");
    }
  }

  // Update Firestore with local data, by mapping it to the corresponding input
  Future<void> updateFirestore(Map<String, dynamic> updatedData) async {
    try {
      await _firestore.collection('company').doc(uid).update(updatedData);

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
    } catch (e) {
      throw Exception("Error updating company data: $e");
    }
  }

  // Add a new internship ID to the list and update Firestore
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

  // Remove an internship ID from the list and update Firestore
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

  // Clears all data locally
  void clearData() {
    name = '';
    email = '';
    webpage = '';
    internshipIds = [];
    print("Company data cleared");
  }
}
