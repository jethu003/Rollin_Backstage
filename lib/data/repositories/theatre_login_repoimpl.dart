import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/theatre_login_entity.dart';
import '../../domain/repositories/theatre_login_repo.dart';

class TheatreLoginRepositoryImpl implements TheatreRepository {
  final FirebaseFirestore firestore;

  TheatreLoginRepositoryImpl(this.firestore);

  @override
  Future<TheatreLoginEntity?> getTheatreByUid(String uid) async {
    final doc = await firestore.collection('userprofile').doc(uid).get();
    if (!doc.exists) return null;

    final data = doc.data()!;
    return TheatreLoginEntity(
      id: data['id'],
      name: data['name'],
      email: data['email'],
      status: data['status'],
    );
  }
}
