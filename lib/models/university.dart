import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class University {
  late String uid;
  late String name;
  late String email;
  late String webpage;
  late String location; // GeoPoint type => latitude and longitude

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  University({
    required this.uid,
    required this.name,
    required this.email,
    required this.webpage,
    required this.location,
  });

  //creates a University object from a Firestore document snapshot
  factory University.fromDocument(DocumentSnapshot<Map<String, dynamic>> doc) {
    Map<String, dynamic> data = doc.data()!;
    return University(
      uid: doc.id, // Use the document ID as UID
      name: data['name'] ?? 'Unknown',
      email: data['email'] ?? 'Unknown',
      webpage: data['webpage'] ?? 'Unknown',
      location: data['location'] ?? GeoPoint(0, 0),
    );
  }

  // Create a local instance of university
  static Future<University> createUniversity() async {
    User? user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception("University not authenticated");
    }

    String uid = user.uid;

    try {
      DocumentSnapshot<Map<String, dynamic>> snapshot =
      await FirebaseFirestore.instance.collection('university').doc(uid).get();

      if (!snapshot.exists) {
        throw Exception("University document does not exist!");
      }

      // Parse the Firestore data to create a University object
      Map<String, dynamic> data = snapshot.data()!;
      return University(
        uid: uid,
        name: data['name'] ?? 'Unknown',
        email: data['email'] ?? 'Unknown',
        webpage: data['webpage'] ?? 'Unknown',
        location: data['location'] ?? 'Unknown',
      );
    } catch (e) {
      throw Exception("Error fetching university data: $e");
    }
  }

  // Update Firestore with local data
  // WARNING: this is field specific!
  // Example of usage: await university.updateFirestore({'webpage': 'newwebpage.com'});
  Future<void> updateFirestore(Map<String, dynamic> updatedData) async {
    try {
      await _firestore.collection('university').doc(uid).update(updatedData);

      // Update local instance fields if present in updatedData
      if (updatedData.containsKey('name')) {
        name = updatedData['name'];
      }
      if (updatedData.containsKey('email')) {
        email = updatedData['email'];
      }
      if (updatedData.containsKey('webpage')) {
        webpage = updatedData['webpage'];
      }
      if (updatedData.containsKey('location')) {
        location = updatedData['location'];
      }
    } catch (e) {
      throw Exception("Error updating university data: $e");
    }
  }

  // Method to clear university data locally
  void clearData() {
    name = '';
    email = '';
    webpage = '';
    location = ''; // Reset location to default
    print("University data cleared");
  }
}
