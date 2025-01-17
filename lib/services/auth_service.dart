import 'package:firebase_auth/firebase_auth.dart';

//can be added signIn, signUp, signOut, ecc.
class AuthService {
//concrete implementation of FirebaseAuth.
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  //get current user
  Future<User?> getCurrentUser() async {
    return _firebaseAuth.currentUser;
  }

  //get current user id
  Future<String?> getCurrentUserId() async {
    return _firebaseAuth.currentUser?.uid;
  }

  Future<void> signOut() async {
    try {
      await _firebaseAuth.signOut();
      print("User successfully signed out.");
    } catch (e) {
      print("Error during sign-out: $e");
      //rethrow to handle errors in the calling code if needed.
      rethrow;
    }
  }

  //sign in with email and password
  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final UserCredential userCredential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      print("Sign-in successful for user: ${userCredential.user?.email}");
      return userCredential;
    } on FirebaseAuthException catch (e) {
      // Handle specific FirebaseAuthException codes
      switch (e.code) {
        case 'user-not-found':
          throw Exception("No user found with this email.");
        case 'wrong-password':
          throw Exception("Incorrect password.");
        case 'invalid-email':
          throw Exception("The email address is not valid.");
        default:
          throw Exception("Authentication error: ${e.message}");
      }
    } catch (e) {
      // Handle other exceptions
      print("Unexpected error during sign-in: $e");
      rethrow;
    }
  }
}
