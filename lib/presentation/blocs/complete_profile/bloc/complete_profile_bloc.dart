import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rollin_backstage/domain/usecases/complete_profile_usecase.dart';
import 'package:rollin_backstage/presentation/blocs/complete_profile/bloc/complete_profile_event.dart';
import 'package:rollin_backstage/presentation/blocs/complete_profile/bloc/complete_profile_state.dart';


class UserProfileBloc extends Bloc<UserProfileEvent, UserProfileState> {
  final SubmitUserProfile submitProfileUseCase;

  UserProfileBloc(this.submitProfileUseCase) : super(UserProfileInitial()) {
    on<SubmitProfileEvent>((event, emit) async {
      emit(UserProfileLoading());
      try {
        await submitProfileUseCase(event.profile);
        emit(UserProfileSuccess());
      } catch (e) {
        emit(UserProfileFailure(e.toString()));
      }
    });
  }
}
