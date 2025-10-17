abstract class TheatreRegisterState {}

class TheatreRegisterInitial extends TheatreRegisterState {}
class TheatreRegisterLoading extends TheatreRegisterState {}
class TheatreRegisterSuccess extends TheatreRegisterState {
  final String uid;
  final String email;

  TheatreRegisterSuccess({required this.uid, required this.email});
}
class TheatreRegisterFailure extends TheatreRegisterState {
  final String message;

  TheatreRegisterFailure(this.message);
}
