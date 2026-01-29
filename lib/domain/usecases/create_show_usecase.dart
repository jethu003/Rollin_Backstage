import 'package:cloud_firestore/cloud_firestore.dart';

class CreateShowUseCase {
  final FirebaseFirestore firestore;

  CreateShowUseCase(this.firestore);

  Future<Map<String, int>> execute({
    required String theatreId,
    required Map<String, dynamic> screen,
    required String movieDocId,
    required Map<String, List<String>> dateTimings,
  }) async {
    final showsCollection = firestore.collection('shows');
    final movieDoc = await firestore.collection('now_playing').doc(movieDocId).get();
    final movieData = movieDoc.data() ?? {};

    final layoutCopy = Map<String, dynamic>.from(screen['layout'] ?? {});
    final tiersCopy = List<Map<String, dynamic>>.from(
      (screen['tiers'] ?? []).map((t) => Map<String, dynamic>.from(t)),
    );

    final batch = firestore.batch();
    int createdCount = 0;
    int skippedCount = 0;

    for (final entry in dateTimings.entries) {
      final parts = entry.key.split('|');
      final storeDate = parts[0];
      final displayDate = parts[1];

      for (final time in entry.value) {
        final existing = await showsCollection
            .where('theatreId', isEqualTo: theatreId)
            .where('screenId', isEqualTo: screen['screenId'])
            .where('date', isEqualTo: storeDate)
            .where('time', isEqualTo: time)
            .limit(1)
            .get();

        if (existing.docs.isNotEmpty) {
          skippedCount++;
          continue;
        }

        final timingLayout = <String, dynamic>{};
        layoutCopy.forEach((key, val) {
          timingLayout[key] = Map<String, dynamic>.from(val as Map<String, dynamic>);
        });

        final showData = {
          'theatreId': theatreId,
          'screenId': screen['screenId'],
          'screenName': screen['screenName'],
          'tiers': tiersCopy,
          'movieDocId': movieDocId,
          'movieId': movieData['id'],
          'movieTitle': movieData['title'],
          'posterUrl': movieData['posterUrl'],
          'date': storeDate,
          'displayDate': displayDate,
          'time': time,
          'layout': timingLayout,
          'status': 'active',
          'createdAt': FieldValue.serverTimestamp(),
        };

        final newDocRef = showsCollection.doc();
        batch.set(newDocRef, showData);
        createdCount++;
      }
    }

    if (createdCount > 0) {
      await batch.commit();
    }

    return {'created': createdCount, 'skipped': skippedCount};
  }



    Future<void> updateShow({
    required String showId,
    required String theatreId,
    required Map<String, dynamic> screen,
    required String movieDocId,
    required Map<String, List<String>> dateTimings,
  }) async {
    final showsCollection = firestore.collection('shows');

    final movieDoc =
        await firestore.collection('now_playing').doc(movieDocId).get();
    final movieData = movieDoc.data() ?? {};

    // Edit = only ONE date & ONE time
    final entry = dateTimings.entries.first;
    final parts = entry.key.split('|');
    final storeDate = parts[0];
    final displayDate = parts[1];
    final time = entry.value.first;

    // Deep copy layout
    final timingLayout = <String, dynamic>{};
    final layoutCopy = Map<String, dynamic>.from(screen['layout'] ?? {});
    layoutCopy.forEach((key, val) {
      timingLayout[key] =
          Map<String, dynamic>.from(val as Map<String, dynamic>);
    });

    await showsCollection.doc(showId).update({
      'theatreId': theatreId,
      'screenId': screen['screenId'],
      'screenName': screen['screenName'],
      'tiers': screen['tiers'],

      'movieDocId': movieDocId,
      'movieId': movieData['id'],
      'movieTitle': movieData['title'],
      'posterUrl': movieData['posterUrl'],

      'date': storeDate,
      'displayDate': displayDate,
      'time': time,
      'layout': timingLayout,

      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}

// import 'package:cloud_firestore/cloud_firestore.dart';

// class CreateShowUseCase {
//   final FirebaseFirestore firestore;

//   CreateShowUseCase(this.firestore);

//   // ==========================================================================
//   // CREATE SHOWS (EXISTING LOGIC - UNCHANGED)
//   // ==========================================================================
//   Future<Map<String, int>> execute({
//     required String theatreId,
//     required Map<String, dynamic> screen,
//     required String movieDocId,
//     required Map<String, List<String>> dateTimings,
//   }) async {
//     final showsCollection = firestore.collection('shows');
//     final movieDoc =
//         await firestore.collection('now_playing').doc(movieDocId).get();
//     final movieData = movieDoc.data() ?? {};

//     final layoutCopy = Map<String, dynamic>.from(screen['layout'] ?? {});
//     final tiersCopy = List<Map<String, dynamic>>.from(
//       (screen['tiers'] ?? []).map((t) => Map<String, dynamic>.from(t)),
//     );

//     final batch = firestore.batch();
//     int createdCount = 0;
//     int skippedCount = 0;

//     for (final entry in dateTimings.entries) {
//       final parts = entry.key.split('|');
//       final storeDate = parts[0];
//       final displayDate = parts[1];

//       for (final time in entry.value) {
//         final existing = await showsCollection
//             .where('theatreId', isEqualTo: theatreId)
//             .where('screenId', isEqualTo: screen['screenId'])
//             .where('date', isEqualTo: storeDate)
//             .where('time', isEqualTo: time)
//             .limit(1)
//             .get();

//         if (existing.docs.isNotEmpty) {
//           skippedCount++;
//           continue;
//         }

//         // Deep copy layout for each timing
//         final timingLayout = <String, dynamic>{};
//         layoutCopy.forEach((key, val) {
//           timingLayout[key] =
//               Map<String, dynamic>.from(val as Map<String, dynamic>);
//         });

//         final showData = {
//           'theatreId': theatreId,
//           'screenId': screen['screenId'],
//           'screenName': screen['screenName'],
//           'tiers': tiersCopy,
//           'movieDocId': movieDocId,
//           'movieId': movieData['id'],
//           'movieTitle': movieData['title'],
//           'posterUrl': movieData['posterUrl'],
//           'date': storeDate,
//           'displayDate': displayDate,
//           'time': time,
//           'layout': timingLayout,
//           'status': 'active',
//           'createdAt': FieldValue.serverTimestamp(),
//         };

//         final newDocRef = showsCollection.doc();
//         batch.set(newDocRef, showData);
//         createdCount++;
//       }
//     }

//     if (createdCount > 0) {
//       await batch.commit();
//     }

//     return {'created': createdCount, 'skipped': skippedCount};
//   }

 
//   Future<void> updateShow({
//     required String showId,
//     required String theatreId,
//     required Map<String, dynamic> screen,
//     required String movieDocId,
//     required Map<String, List<String>> dateTimings,
//   }) async {
//     final showsCollection = firestore.collection('shows');

//     final movieDoc =
//         await firestore.collection('now_playing').doc(movieDocId).get();
//     final movieData = movieDoc.data() ?? {};

//     // Edit mode → single date & time only
//     final entry = dateTimings.entries.first;
//     final parts = entry.key.split('|');
//     final storeDate = parts[0];
//     final displayDate = parts[1];
//     final time = entry.value.first;

//     // Deep copy layout again
//     final timingLayout = <String, dynamic>{};
//     final layoutCopy = Map<String, dynamic>.from(screen['layout'] ?? {});
//     layoutCopy.forEach((key, val) {
//       timingLayout[key] =
//           Map<String, dynamic>.from(val as Map<String, dynamic>);
//     });

//     await showsCollection.doc(showId).update({
//       'theatreId': theatreId,
//       'screenId': screen['screenId'],
//       'screenName': screen['screenName'],
//       'tiers': screen['tiers'],

//       'movieDocId': movieDocId,
//       'movieId': movieData['id'],
//       'movieTitle': movieData['title'],
//       'posterUrl': movieData['posterUrl'],

//       'date': storeDate,
//       'displayDate': displayDate,
//       'time': time,
//       'layout': timingLayout,

//       'updatedAt': FieldValue.serverTimestamp(),
//     });
//   }
// }

