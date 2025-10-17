import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rollin_backstage/domain/entities/movie_entity.dart';
import 'package:rollin_backstage/domain/repositories/movie_repository.dart';


class MovieRepositoryImpl implements MovieRepository {
  final FirebaseFirestore firestore;

  MovieRepositoryImpl(this.firestore);

  @override
  Future<List<MovieEntity>> getNowPlayingMovies() async {
    try {
      final snapshot = await firestore.collection('now_playing').get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        return MovieEntity(
          id: doc.id,
          title: data['title'] ?? '',
          posterUrl: data['posterUrl'] ?? '',
          language: data['language'] ?? '',
          genres: List<String>.from(data['genres'] ?? []),
        );
      }).toList();
    } catch (e) {
      throw Exception("Failed to fetch movies: $e");
    }
  }
}
