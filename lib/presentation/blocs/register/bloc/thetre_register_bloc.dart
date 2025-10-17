import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rollin_backstage/domain/usecases/register_theatre.dart';
import 'package:rollin_backstage/presentation/blocs/register/bloc/thetre_register_event.dart';
import 'package:rollin_backstage/presentation/blocs/register/bloc/thetre_register_state.dart';


class TheatreRegisterBloc extends Bloc<TheatreRegisterEvent, TheatreRegisterState> {
  final RegisterTheatreUseCase registerUseCase;

  TheatreRegisterBloc({required this.registerUseCase}) : super(TheatreRegisterInitial()) {
    on<RegisterButtonClicked>(_onRegisterButtonClicked);
  }

  Future<void> _onRegisterButtonClicked(
    RegisterButtonClicked event,
    Emitter<TheatreRegisterState> emit,
  ) async {
    emit(TheatreRegisterLoading());
    try {
      final uid = await registerUseCase(
        name: event.name,
        email: event.email,
        password: event.password,
      );
      emit(TheatreRegisterSuccess(uid: uid, email: event.email));
    } catch (e) {
      emit(TheatreRegisterFailure(e.toString()));
    }
  }
}
