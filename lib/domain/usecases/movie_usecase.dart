import 'package:rollin_backstage/domain/entities/movie_entity.dart';
import 'package:rollin_backstage/domain/repositories/movie_repository.dart';

class GetNowPlayingMovies {
  final MovieRepository repository;

  GetNowPlayingMovies(this.repository);

  Future<List<MovieEntity>> call() async {
    return await repository.getNowPlayingMovies();
  }
}
