import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/repositories/theatre_repository.dart';

class TheatreRepositoryImpl implements ITheatreRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  TheatreRepositoryImpl(FirebaseFirestore instance);

  @override
  Future<String> registerTheatre({
    required String name,
    required String email,
    required String password,
  }) async {
    // 1. Create user in Firebase Auth
    final userCred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final uid = userCred.user!.uid;

    // 2. Save basic theatre info in Firestore (approved = false initially)
    await _firestore.collection("theatres").doc(uid).set({
      "name": name,
      "email": email,
      "approved": false,
      "createdAt": FieldValue.serverTimestamp(),
    });

    return uid; // return uid to use in CompleteProfile screen
  }
}
