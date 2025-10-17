

import 'package:rollin_backstage/domain/entities/movie_entity.dart';

abstract class MovieState {}

class MovieInitial extends MovieState {}

class MovieLoading extends MovieState {}

class MovieSuccess extends MovieState {
  final List<MovieEntity> movies;
  MovieSuccess(this.movies);
}

class MovieFailure extends MovieState {
  final String message;
  MovieFailure(this.message);
}
