import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class Company {
  late String uid;
  late String name;
  late String email;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Company({
    required this.uid,
    required this.name,
    required this.email,
  });

  // Create a local instance of the company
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

      // Parse the Firestore data to create a Company object
      Map<String, dynamic> data = snapshot.data()!;
      return Company(
        uid: uid,
        name: data['name'] ?? 'Unknown',
        email: data['email'] ?? 'Unknown',
      );
    } catch (e) {
      throw Exception("Error fetching company data: $e");
    }
  }

  // Update Firestore with local data, by mapping it to the corresponding input
  // WARNING: this is field specific!
  // Example of usage: await company.updateFirestore({'email': 'newemail@example.com'});
  Future<void> updateFirestore(Map<String, dynamic> updatedData) async {
    try {
      await _firestore.collection('company').doc(uid).update(updatedData);

      // Update local instance fields if present in updatedData
      if (updatedData.containsKey('name')) {
        name = updatedData['name'];
      }
      if (updatedData.containsKey('email')) {
        email = updatedData['email'];
      }
    } catch (e) {
      throw Exception("Error updating company data: $e");
    }
  }

  // Method to clear company data locally
  void clearData() {
    name = '';
    email = '';
    print("Company data cleared");
  }
}
