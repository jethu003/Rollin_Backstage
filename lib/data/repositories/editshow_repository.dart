import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rollin_backstage/data/models/show_model.dart';


class ShowRepository {
  final FirebaseFirestore _firestore;

  ShowRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  Future<Show> getShow(String showId) async {
    final doc = await _firestore.collection('shows').doc(showId).get();
    return Show.fromMap(doc.id, doc.data()!);
  }

  Future<void> updateShow(Show show) async {
    await _firestore.collection('shows').doc(show.id).update(show.toMap());
  }
}
