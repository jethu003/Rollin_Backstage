import 'package:rollin_backstage/domain/entities/movie_entity.dart';

abstract class MovieRepository {
  Future<List<MovieEntity>> getNowPlayingMovies();
}
