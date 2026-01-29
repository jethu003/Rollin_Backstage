part of 'edit_show_bloc.dart';

abstract class EditShowEvent extends Equatable {
  const EditShowEvent();

  @override
  List<Object> get props => [];
}

class LoadShow extends EditShowEvent {
  final String showId;

  const LoadShow(this.showId);

  @override
  List<Object> get props => [showId];
}

class UpdateShow extends EditShowEvent {
  final Show show;

  const UpdateShow(this.show);

  @override
  List<Object> get props => [show];
}
