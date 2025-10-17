import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rollin_backstage/domain/usecases/movie_usecase.dart';
import 'package:rollin_backstage/presentation/blocs/movie_bloc/movie_event.dart';
import 'package:rollin_backstage/presentation/blocs/movie_bloc/movie_state.dart';

class MovieBloc extends Bloc<MovieEvent, MovieState> {
  final GetNowPlayingMovies getNowPlayingMovies;

  MovieBloc(this.getNowPlayingMovies) : super(MovieInitial()) {
    on<FetchNowPlayingMovies>((event, emit) async {
      emit(MovieLoading());
      try {
        final movies = await getNowPlayingMovies();
        emit(MovieSuccess(movies));
      } catch (e) {
        emit(MovieFailure(e.toString()));
      }
    });
  }
}
