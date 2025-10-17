import 'package:rollin_backstage/domain/entities/theatre_login_entity.dart';


abstract class TheatreLoginState {}

class TheatreLoginInitial extends TheatreLoginState {}

class TheatreLoginLoading extends TheatreLoginState {}

class TheatreLoginApproved extends TheatreLoginState {
  final TheatreLoginEntity theatre;
  TheatreLoginApproved(this.theatre);
}

class TheatreLoginBlocked extends TheatreLoginState {}

class TheatreLoginPending extends TheatreLoginState {}

class TheatreLoginNotRegistered extends TheatreLoginState {}

class TheatreLoginError extends TheatreLoginState {
  final String message;
  TheatreLoginError(this.message);
}
