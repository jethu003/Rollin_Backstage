import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

abstract class CreateShowEvent extends Equatable {
  const CreateShowEvent();
  @override
  List<Object?> get props => [];
}

class SelectMovieEvent extends CreateShowEvent {
  final String movieId;
  final Map<String, dynamic> movieData;

  const SelectMovieEvent(this.movieId, this.movieData);
}

class AddDateEvent extends CreateShowEvent {
  final DateTime date;
  const AddDateEvent(this.date);
}

class AddTimeEvent extends CreateShowEvent {
  final String dateKey;
  final TimeOfDay time;
  const AddTimeEvent(this.dateKey, this.time);
}

class RemoveDateEvent extends CreateShowEvent {
  final String dateKey;
  const RemoveDateEvent(this.dateKey);
}

class RemoveTimeEvent extends CreateShowEvent {
  final String dateKey;
  final String time;
  const RemoveTimeEvent(this.dateKey, this.time);
}

class SubmitShowEvent extends CreateShowEvent {
  final String theatreId;
  final Map<String, dynamic> screen;

  const SubmitShowEvent(this.theatreId, this.screen);
}
