import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import '../../domain/models/models.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    FirebaseAuth.instance,
    FirebaseFirestore.instance,
    GoogleSignIn(),
  );
});

final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
});

final currentUserProvider = FutureProvider<UserModel?>((ref) async {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) async {
      if (user == null) return null;
      return ref.read(authRepositoryProvider).getCurrentUser();
    },
    loading: () => null,
    error: (_, __) => null,
  );
});

class AuthRepository {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final GoogleSignIn _googleSignIn;

  AuthRepository(this._auth, this._firestore, this._googleSignIn);

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentFirebaseUser => _auth.currentUser;

  String? get currentUserId => _auth.currentUser?.uid;

  CollectionReference<Map<String, dynamic>> get _usersCollection =>
      _firestore.collection('users');

  Future<UserModel?> getCurrentUser() async {
    final uid = currentUserId;
    if (uid == null) return null;

    final doc = await _usersCollection.doc(uid).get();
    if (!doc.exists) return null;

    return UserModel.fromFirestore(doc);
  }

  Future<UserCredential> signInWithGoogle() async {
    final googleUser = await _googleSignIn.signIn();
    if (googleUser == null) {
      throw Exception('Google sign-in was cancelled');
    }

    final googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    final userCredential = await _auth.signInWithCredential(credential);
    await _createOrUpdateUser(userCredential);

    return userCredential;
  }

  Future<UserCredential> signInWithApple() async {
    final appleCredential = await SignInWithApple.getAppleIDCredential(
      scopes: [
        AppleIDAuthorizationScopes.email,
        AppleIDAuthorizationScopes.fullName,
      ],
    );

    final oauthCredential = OAuthProvider('apple.com').credential(
      idToken: appleCredential.identityToken,
      accessToken: appleCredential.authorizationCode,
    );

    final userCredential = await _auth.signInWithCredential(oauthCredential);

    // Apple only provides name on first sign-in
    String? displayName;
    if (appleCredential.givenName != null) {
      displayName =
          '${appleCredential.givenName} ${appleCredential.familyName ?? ''}'.trim();
    }

    await _createOrUpdateUser(userCredential, displayName: displayName);

    return userCredential;
  }

  Future<UserCredential> signInWithEmail(String email, String password) async {
    final userCredential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return userCredential;
  }

  Future<UserCredential> signUpWithEmail(
    String email,
    String password, {
    String? displayName,
  }) async {
    final userCredential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    if (displayName != null) {
      await userCredential.user?.updateDisplayName(displayName);
    }

    await _createOrUpdateUser(userCredential, displayName: displayName);

    return userCredential;
  }

  Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }

  Future<void> deleteAccount() async {
    final uid = currentUserId;
    if (uid == null) return;

    // Delete user data from Firestore
    final batch = _firestore.batch();

    // Delete subcollections
    final collections = [
      'habits',
      'habitLogs',
      'tasks',
      'workouts',
      'workoutSessions',
      'kpis',
      'journal',
      'mood',
    ];

    for (final collection in collections) {
      final docs = await _usersCollection.doc(uid).collection(collection).get();
      for (final doc in docs.docs) {
        batch.delete(doc.reference);
      }
    }

    // Delete user document
    batch.delete(_usersCollection.doc(uid));

    await batch.commit();

    // Delete entitlement
    await _firestore.collection('entitlements').doc(uid).delete();

    // Delete auth account
    await _auth.currentUser?.delete();
  }

  Future<void> _createOrUpdateUser(
    UserCredential credential, {
    String? displayName,
  }) async {
    final user = credential.user;
    if (user == null) return;

    final doc = await _usersCollection.doc(user.uid).get();

    if (!doc.exists) {
      // Create new user
      final newUser = UserModel(
        id: user.uid,
        email: user.email ?? '',
        displayName: displayName ?? user.displayName,
        photoUrl: user.photoURL,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await _usersCollection.doc(user.uid).set(newUser.toFirestore());

      // Create default entitlement (free tier)
      await _firestore.collection('entitlements').doc(user.uid).set({
        'tier': 'free',
        'status': 'active',
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } else {
      // Update existing user
      await _usersCollection.doc(user.uid).update({
        'updatedAt': FieldValue.serverTimestamp(),
        if (displayName != null) 'displayName': displayName,
      });
    }
  }

  Future<void> updateUser(UserModel user) async {
    await _usersCollection.doc(user.id).update({
      ...user.toFirestore(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> completeOnboarding({
    required List<String> goals,
    String? northStar,
    int? weeklyTargetHours,
  }) async {
    final uid = currentUserId;
    if (uid == null) return;

    await _usersCollection.doc(uid).update({
      'goals': goals,
      'northStar': northStar,
      'weeklyTargetHours': weeklyTargetHours ?? 5,
      'onboardingCompleted': true,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateSettings(UserSettings settings) async {
    final uid = currentUserId;
    if (uid == null) return;

    await _usersCollection.doc(uid).collection('settings').doc('preferences').set(
          settings.toJson(),
        );
  }

  Future<UserSettings?> getSettings() async {
    final uid = currentUserId;
    if (uid == null) return null;

    final doc = await _usersCollection
        .doc(uid)
        .collection('settings')
        .doc('preferences')
        .get();

    if (!doc.exists) return const UserSettings();
    return UserSettings.fromJson(doc.data()!);
  }
}
