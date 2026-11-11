import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthRepository {
  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;

  AuthRepository({
    FirebaseAuth? firebaseAuth,
    FirebaseFirestore? firestore,
  })  : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  Stream<User?> get user => _firebaseAuth.authStateChanges();

  /// Create user in Firebase Auth and record DOB & Username in Firestore
  Future<UserCredential> registerWithEmailAndPassword({
    required String email,
    required String password,
    required String username,
    required DateTime dateOfBirth,
  }) async {
    // 1. Create Firebase Auth user
    final credential = await _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final user = credential.user;
    if (user != null) {
      // 2. Set Firebase Auth displayName to username
      await user.updateDisplayName(username);

      // 3. Save profile details in Firestore
      await _firestore.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'email': email.toLowerCase(),
        'username': username,
        'dateOfBirth': Timestamp.fromDate(dateOfBirth),
        'createdAt': FieldValue.serverTimestamp(),
      });

      // 4. Send email verification
      await user.sendEmailVerification();
    }

    return credential;
  }

  /// Log in with either Email or Username
  Future<UserCredential> logIn({
    required String emailOrUsername,
    required String password,
  }) async {
    String email = emailOrUsername.trim();

    // If username is provided instead of email, resolve email from Firestore
    if (!email.contains('@')) {
      final query = await _firestore
          .collection('users')
          .where('username', isEqualTo: email)
          .limit(1)
          .get();

      if (query.docs.isEmpty) {
        throw FirebaseAuthException(
          code: 'user-not-found',
          message: 'No user found with username: $emailOrUsername',
        );
      }
      email = query.docs.first.data()['email'] as String;
    }

    return await _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  /// Sends password reset email
  Future<void> sendPasswordReset(String email) async {
    await _firebaseAuth.sendPasswordResetEmail(email: email.trim());
  }

  /// Find username associated with an email
  Future<String?> getUsernameForEmail(String email) async {
    final query = await _firestore
        .collection('users')
        .where('email', isEqualTo: email.trim().toLowerCase())
        .limit(1)
        .get();

    if (query.docs.isNotEmpty) {
      return query.docs.first.data()['username'] as String?;
    }
    return null;
  }

  /// Resends email verification code/link
  Future<void> resendVerificationEmail() async {
    final user = _firebaseAuth.currentUser;
    if (user != null && !user.emailVerified) {
      await user.sendEmailVerification();
    }
  }

  Future<void> logOut() async {
    await _firebaseAuth.signOut();
  }
}