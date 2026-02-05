import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FirebaseService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Singleton instance
  static final FirebaseService _instance = FirebaseService._internal();

  factory FirebaseService() {
    return _instance;
  }

  FirebaseService._internal();

  /// Get current user
  User? get currentUser => _auth.currentUser;

  /// Stream of auth changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Sign in with email and password
  Future<User?> signIn(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return credential.user;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw 'An unexpected error occurred';
    }
  }

  /// Sign up with email and password
  /// Also creates a user document in Firestore with initial high score of 0
  Future<User?> signUp(String email, String password, String name) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      final user = credential.user;
      if (user != null) {
        // Create user document in Firestore
        await _firestore.collection('Players').doc(user.uid).set({
          'name': name,
          'email': email,
          'bestScore': 0,
          'createdAt': FieldValue.serverTimestamp(),
          'last_played': FieldValue.serverTimestamp(),
        });
      }
      
      return user;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw 'An unexpected error occurred';
    }
  }

  /// Sign out and clear local best score cache
  Future<void> signOut() async {
    // Clear local best score to prevent showing previous user's score
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('best_score');
    } catch (e) {
      // Handle error silently
    }
    await _auth.signOut();
  }

  /// Save best score to Firestore
  /// Only updates if the new score is higher than the stored one
  Future<void> saveBestScore(int score) async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      final userDoc = await _firestore.collection('Players').doc(user.uid).get();
      if (userDoc.exists) {
        final currentBest = userDoc.data()?['bestScore'] ?? 0;
        if (score > currentBest) {
          await _firestore.collection('Players').doc(user.uid).update({
            'bestScore': score,
            'last_played': FieldValue.serverTimestamp(),
          });
        }
      } else {
         // Create doc if it doesn't exist (legacy users or error cases)
         await _firestore.collection('Players').doc(user.uid).set({
           'email': user.email,
           'bestScore': score,
           'createdAt': FieldValue.serverTimestamp(),
           'last_played': FieldValue.serverTimestamp(),
         }, SetOptions(merge: true));
      }
    } catch (e) {
      print('Error saving score: $e');
      // Fail silently or handle as needed
    }
  }

  /// Get best score from Firestore
  Future<int> getBestScore() async {
    final user = _auth.currentUser;
    if (user == null) return 0;

    try {
      final userDoc = await _firestore.collection('Players').doc(user.uid).get();
      if (userDoc.exists) {
        return userDoc.data()?['bestScore'] ?? 0;
      }
    } catch (e) {
      print('Error getting score: $e');
    }
    return 0;
  }

  /// Stream of user document for real-time updates (score + timestamp)
  Stream<Map<String, dynamic>?> getPlayerStream() {
    final user = _auth.currentUser;
    if (user == null) return Stream.value(null);

    return _firestore
        .collection('Players')
        .doc(user.uid)
        .snapshots()
        .map((snapshot) {
          if (snapshot.exists) {
            return snapshot.data();
          }
          return null;
        });
  }

  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No user found for that email.';
      case 'wrong-password':
        return 'Wrong password provided for that user.';
      case 'email-already-in-use':
        return 'The account already exists for that email.';
      case 'invalid-email':
        return 'The email address is not valid.';
      case 'weak-password':
        return 'The password provided is too weak.';
      default:
        print('FirebaseAuth Error: ${e.code} - ${e.message}');
        return 'Auth Error (${e.code}): ${e.message}';
    }
  }
}
