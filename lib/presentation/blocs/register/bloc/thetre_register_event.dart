abstract class TheatreRegisterEvent {}

class RegisterButtonClicked extends TheatreRegisterEvent {
  final String name;
  final String email;
  final String password;

  RegisterButtonClicked({
    required this.name,
    required this.email,
    required this.password,
  });
}
