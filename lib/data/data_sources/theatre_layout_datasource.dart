

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rollin_backstage/domain/entities/theatre_layout_entity.dart';

class FirestoreTheatreDatasource {
  final FirebaseFirestore firestore;

  FirestoreTheatreDatasource(this.firestore);

  Future<void> uploadLayout(TheatreLayoutEntity layout) async {
    final layoutMap = layout.seatGrid.asMap().map((tierIndex, tier) {
      return MapEntry(
        'tier_$tierIndex',
        tier.asMap().map((rowIndex, row) => MapEntry('row_$rowIndex', row)),
      );
    });

    final screenData = {
      'screenId': layout.screenName,
      'screenName': layout.screenName,
      'tiers': layout.tiers,
      'layout': layoutMap,
      'createdAt': DateTime.now(),
    };

    await firestore
        .collection('userprofile')
        .doc(layout.theatreId)
        .update({'screens': FieldValue.arrayUnion([screenData])});
  }
}
