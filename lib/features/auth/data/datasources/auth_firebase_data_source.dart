import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/entities/app_user.dart';
import 'auth_remote_data_source.dart';

class AuthFirebaseDataSource implements AuthRemoteDataSource {
  AuthFirebaseDataSource(this._auth, this._firestore);

  static const String usersCollection = 'users';

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  @override
  Stream<AppUser?> watchAuthState() {
    return _auth.authStateChanges().asyncMap((User? user) async {
      if (user == null) return null;
      return _profile(user);
    });
  }

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    final UserCredential credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final User? user = credential.user;
    if (user == null) {
      throw StateError('missing user');
    }
    return _profile(user);
  }

  @override
  Future<AppUser> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final UserCredential credential = await _auth
        .createUserWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
    final User? user = credential.user;
    if (user == null) {
      throw StateError('missing user');
    }
    await user.updateDisplayName(name.trim());
    await _firestore.collection(usersCollection).doc(user.uid).set(
      <String, dynamic>{
        'name': name.trim(),
        'email': email.trim(),
        'role': AppRole.user.name,
        'createdAt': FieldValue.serverTimestamp(),
      },
    );
    return AppUser(
      uid: user.uid,
      email: email.trim(),
      name: name.trim(),
      role: AppRole.user,
    );
  }

  @override
  Future<AppUser> loadProfile() async {
    final User? user = _auth.currentUser;
    if (user == null) {
      throw StateError('missing user');
    }
    return _profile(user);
  }

  @override
  Future<void> signOut() => _auth.signOut();

  Future<AppUser> _profile(User user) async {
    try {
      final DocumentSnapshot<Map<String, dynamic>> doc = await _firestore
          .collection(usersCollection)
          .doc(user.uid)
          .get();
      final Map<String, dynamic>? data = doc.data();
      final String roleName = (data?['role'] as String?) ?? AppRole.user.name;

      return AppUser(
        uid: user.uid,
        email: user.email ?? '',
        name: (data?['name'] as String?) ?? user.displayName ?? '',
        role: roleName == AppRole.owner.name ? AppRole.owner : AppRole.user,
      );
    } catch (error) {
      return AppUser(
        uid: user.uid,
        email: user.email ?? '',
        name: user.displayName ?? '',
        role: AppRole.unknown,
      );
    }
  }
}
