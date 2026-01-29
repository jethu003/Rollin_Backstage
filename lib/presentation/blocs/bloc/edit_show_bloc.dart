import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:rollin_backstage/data/models/show_model.dart';
import 'package:rollin_backstage/data/repositories/editshow_repository.dart';

part 'edit_show_event.dart';
part 'edit_show_state.dart';

class EditShowBloc extends Bloc<EditShowEvent, EditShowState> {
  final ShowRepository repository;

  EditShowBloc({required this.repository}) : super(EditShowInitial()) {
    on<LoadShow>((event, emit) async {
      emit(EditShowLoading());
      try {
        final show = await repository.getShow(event.showId);
        emit(EditShowLoaded(show: show));
      } catch (e) {
        emit(EditShowError(message: e.toString()));
      }
    });

    on<UpdateShow>((event, emit) async {
      if (state is EditShowLoaded) {
        emit(EditShowLoading());
        try {
          await repository.updateShow(event.show);
          emit(EditShowUpdated());
        } catch (e) {
          emit(EditShowError(message: e.toString()));
        }
      }
    });
  }
}
