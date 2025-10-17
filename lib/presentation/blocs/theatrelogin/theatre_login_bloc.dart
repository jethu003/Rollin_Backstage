
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rollin_backstage/domain/repositories/theatre_login_repo.dart';
import 'theatre_login_event.dart';
import 'theatre_login_state.dart';

class TheatreLoginBloc extends Bloc<TheatreLoginEvent, TheatreLoginState> {
  final TheatreRepository repository;

  TheatreLoginBloc(this.repository) : super(TheatreLoginInitial()) {
    on<LoginWithEmail>(_onLoginWithEmail);
  }

  Future<void> _onLoginWithEmail(
      LoginWithEmail event, Emitter<TheatreLoginState> emit) async {
    emit(TheatreLoginLoading());

    try {
      final userCredential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(
              email: event.email, password: event.password);

      final uid = userCredential.user?.uid;
      if (uid == null) {
        emit(TheatreLoginError("Failed to get user UID"));
        return;
      }

      final theatre = await repository.getTheatreByUid(uid);


      if (theatre == null) {
  await FirebaseAuth.instance.signOut();
  emit(TheatreLoginNotRegistered());
} else if (theatre.status == 'approved') {
  emit(TheatreLoginApproved(theatre));
} else if (theatre.status == 'blocked') {
  await FirebaseAuth.instance.signOut();
  emit(TheatreLoginBlocked());
} else if (theatre.status == 'pending') {
  await FirebaseAuth.instance.signOut();
  emit(TheatreLoginPending());
} else {
  await FirebaseAuth.instance.signOut();
  emit(TheatreLoginError("Unknown status"));
}


    

      // if (theatre == null) {
        
      //   emit(TheatreLoginNotRegistered());
      // } else if (theatre.status == 'approved') {
      //   emit(TheatreLoginApproved(theatre));
      // } else if (theatre.status == 'blocked') {
      //   emit(TheatreLoginBlocked());
      // } else if (theatre.status == 'pending') {
      //   emit(TheatreLoginPending());
      // } else {
      //   emit(TheatreLoginError("Unknown status"));
      // }
    }
    
     catch (e) {
      emit(TheatreLoginError(e.toString()));
    }
  }
}
