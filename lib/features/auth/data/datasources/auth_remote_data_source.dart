import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/entities/app_user.dart';
import '../models/app_user_model.dart';

class AuthRemoteDataSource {
  AuthRemoteDataSource({
    required FirebaseAuth firebaseAuth,
    required FirebaseFirestore firestore,
  })  : _firebaseAuth = firebaseAuth,
        _firestore = firestore;

  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;

  Stream<AppUserModel?> authStateChanges() {
    final controller = StreamController<AppUserModel?>();
    StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? profileSubscription;

    final authSubscription = _firebaseAuth.authStateChanges().listen((firebaseUser) {
      profileSubscription?.cancel();

      if (firebaseUser == null) {
        controller.add(null);
        return;
      }

      profileSubscription = _firestore
          .collection('users')
          .doc(firebaseUser.uid)
          .snapshots()
          .listen((doc) {
        if (!doc.exists || doc.data() == null) {
          controller.add(
            AppUserModel(uid: firebaseUser.uid, email: firebaseUser.email ?? '', role: UserRole.student),
          );
          return;
        }

        controller.add(AppUserModel.fromMap(doc.id, doc.data()!));
      });
    });

    controller.onCancel = () async {
      await profileSubscription?.cancel();
      await authSubscription.cancel();
    };

    return controller.stream;
  }

  Future<void> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    await _firebaseAuth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> signOut() async {
    await _firebaseAuth.signOut();
  }
}
