abstract class TheatreLoginEvent {}

class LoginWithEmail extends TheatreLoginEvent {
  final String email;
  final String password;

  LoginWithEmail(this.email, this.password);
}
