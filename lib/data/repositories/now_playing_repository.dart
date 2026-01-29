import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rollin_backstage/data/models/movie_model.dart';

class MovieRepositoryImpl {
  final FirebaseFirestore firestore;

  MovieRepositoryImpl(this.firestore);

  Stream<List<MovieModel>> getTheatreMovies(String theatreId) {
    final today = DateTime.now();

    return firestore
        .collection('shows')
        .where('theatreId', isEqualTo: theatreId)
        .snapshots()
        .map((snapshot) {
          final List<MovieModel> movies = [];

          for (var doc in snapshot.docs) {
            final data = doc.data();

            final showDate = DateTime.tryParse(data['date'] ?? '');
            if (showDate == null) continue;

            if (showDate.isBefore(
              DateTime(today.year, today.month, today.day),
            )) {
              continue; // skip old shows
            }

            movies.add(
              MovieModel(
                showId: doc.id,
                movieId: data['movieId'],
                title: data['movieTitle'],
                posterUrl: data['posterUrl'],
                time: data['time'],
                screenName: data['screenName'],
                date: data['displayDate'],
              ),
            );
          }

          // remove duplicates by movieId
          final unique = {
            for (var m in movies) m.movieId: m,
          };

          return unique.values.toList();
        });
  }

  Future<void> deleteShow(String showId) async {
    await firestore.collection('shows').doc(showId).delete();
  }
}
