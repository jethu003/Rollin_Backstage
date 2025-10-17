import 'package:rollin_backstage/domain/repositories/theatre_repository.dart';

class RegisterTheatreUseCase {
  final ITheatreRepository repository;

  RegisterTheatreUseCase(this.repository);

  Future<String> call({
    required String name,
    required String email,
    required String password,
  }) async {
    return await repository.registerTheatre(
      name: name,
      email: email,
      password: password,
    );
  }
}
