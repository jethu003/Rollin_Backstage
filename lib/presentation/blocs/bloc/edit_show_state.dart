part of 'edit_show_bloc.dart';

abstract class EditShowState extends Equatable {
  const EditShowState();

  @override
  List<Object> get props => [];
}

class EditShowInitial extends EditShowState {}

class EditShowLoading extends EditShowState {}

class EditShowLoaded extends EditShowState {
  final Show show;

  const EditShowLoaded({required this.show});

  @override
  List<Object> get props => [show];
}

class EditShowUpdated extends EditShowState {}

class EditShowError extends EditShowState {
  final String message;

  const EditShowError({required this.message});

  @override
  List<Object> get props => [message];
}
