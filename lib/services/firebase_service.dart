import 'dart:typed_data';
import 'dart:developer' as developer;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:google_sign_in/google_sign_in.dart';

class FirebaseService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseStorage _storage = FirebaseStorage.instance;
  static final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;
  static final FirebaseDatabase _database = FirebaseDatabase.instance;
  static final GoogleSignIn _googleSignIn = GoogleSignIn();

  // Authentication methods
  static Future<UserCredential?> signInWithEmail(String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result;
    } catch (e) {
      developer.log('Sign in error: $e', name: 'FirebaseService');
      return null;
    }
  }

  static Future<UserCredential?> createUserWithEmail(String email, String password) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result;
    } catch (e) {
      developer.log('Create user error: $e', name: 'FirebaseService');
      return null;
    }
  }

  static Future<void> signOut() async {
    await _auth.signOut();
    await _googleSignIn.signOut();
  }

  static User? get currentUser => _auth.currentUser;

  // Phone Authentication
  static Future<void> sendOTP(String phoneNumber) async {
    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: (PhoneAuthCredential credential) async {
          await _auth.signInWithCredential(credential);
        },
        verificationFailed: (FirebaseAuthException e) {
          developer.log('Verification failed: $e', name: 'FirebaseService');
        },
        codeSent: (String verificationId, int? resendToken) {
          // Store verification ID for later use
          developer.log('Code sent to $phoneNumber', name: 'FirebaseService');
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          developer.log('Auto retrieval timeout', name: 'FirebaseService');
        },
      );
    } catch (e) {
      developer.log('Send OTP error: $e', name: 'FirebaseService');
      rethrow;
    }
  }

  static Future<UserCredential?> verifyOTP(String verificationId, String otp) async {
    try {
      PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: otp,
      );
      return await _auth.signInWithCredential(credential);
    } catch (e) {
      developer.log('Verify OTP error: $e', name: 'FirebaseService');
      return null;
    }
  }

  // Google Sign In
  static Future<UserCredential?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null;

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      return await _auth.signInWithCredential(credential);
    } catch (e) {
      developer.log('Google sign in error: $e', name: 'FirebaseService');
      return null;
    }
  }

  // Email OTP (using email link)
  static Future<void> sendEmailOTP(String email) async {
    try {
      await _auth.sendSignInLinkToEmail(
        email: email,
        actionCodeSettings: ActionCodeSettings(
          url: 'https://setupxshell-firebase.firebaseapp.com/__/auth/action',
          handleCodeInApp: true,
          iOSBundleId: 'com.example.setupxshell',
          androidPackageName: 'com.example.setupxshell',
          androidInstallApp: true,
          androidMinimumVersion: '21',
        ),
      );
    } catch (e) {
      developer.log('Send email OTP error: $e', name: 'FirebaseService');
      rethrow;
    }
  }

  // Email verification for new signups
  static Future<void> sendEmailVerification() async {
    try {
      User? user = _auth.currentUser;
      if (user != null && !user.emailVerified) {
        await user.sendEmailVerification();
      }
    } catch (e) {
      developer.log('Send email verification error: $e', name: 'FirebaseService');
      rethrow;
    }
  }

  // Check if email is verified
  static Future<bool> isEmailVerified() async {
    await _auth.currentUser?.reload();
    return _auth.currentUser?.emailVerified ?? false;
  }

  // Sign in with email link
  static Future<UserCredential?> signInWithEmailLink(String email, String link) async {
    try {
      if (_auth.isSignInWithEmailLink(link)) {
        return await _auth.signInWithEmailLink(email: email, emailLink: link);
      }
      return null;
    } catch (e) {
      developer.log('Sign in with email link error: $e', name: 'FirebaseService');
      return null;
    }
  }

  // Firestore methods
  static Future<void> addDocument(String collection, Map<String, dynamic> data) async {
    try {
      await _firestore.collection(collection).add(Map<String, Object?>.from(data));
    } catch (e) {
      developer.log('Add document error: $e', name: 'FirebaseService');
    }
  }

  static Future<QuerySnapshot> getDocuments(String collection) async {
    try {
      return await _firestore.collection(collection).get();
    } catch (e) {
      developer.log('Get documents error: $e', name: 'FirebaseService');
      rethrow;
    }
  }

  static Stream<QuerySnapshot> getDocumentsStream(String collection) {
    return _firestore.collection(collection).snapshots();
  }

  // Analytics methods
  static Future<void> logEvent(String name, Map<String, dynamic> parameters) async {
    final Map<String, Object> convertedParams = {};
    parameters.forEach((key, value) {
      if (value != null) {
        convertedParams[key] = value;
      }
    });
    await _analytics.logEvent(name: name, parameters: convertedParams);
  }

  static Future<void> setUserId(String userId) async {
    await _analytics.setUserId(id: userId);
  }

  // Storage methods
  static Future<String> uploadFile(String path, List<int> data) async {
    try {
      Reference ref = _storage.ref().child(path);
      UploadTask uploadTask = ref.putData(Uint8List.fromList(data));
      TaskSnapshot snapshot = await uploadTask;
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      developer.log('Upload file error: $e', name: 'FirebaseService');
      rethrow;
    }
  }

  // Realtime Database methods
  static Future<void> writeToRealtimeDatabase(String path, Map<String, dynamic> data) async {
    try {
      await _database.ref(path).set(Map<String, Object?>.from(data));
    } catch (e) {
      developer.log('Write to database error: $e', name: 'FirebaseService');
      rethrow;
    }
  }

  static Future<DataSnapshot> readFromRealtimeDatabase(String path) async {
    try {
      return await _database.ref(path).get();
    } catch (e) {
      developer.log('Read from database error: $e', name: 'FirebaseService');
      rethrow;
    }
  }

  static Stream<DatabaseEvent> listenToRealtimeDatabase(String path) {
    return _database.ref(path).onValue;
  }

  static Future<void> updateRealtimeDatabase(String path, Map<String, dynamic> data) async {
    try {
      await _database.ref(path).update(Map<String, Object?>.from(data));
    } catch (e) {
      developer.log('Update database error: $e', name: 'FirebaseService');
      rethrow;
    }
  }

  static Future<void> deleteFromRealtimeDatabase(String path) async {
    try {
      await _database.ref(path).remove();
    } catch (e) {
      developer.log('Delete from database error: $e', name: 'FirebaseService');
      rethrow;
    }
  }
}
