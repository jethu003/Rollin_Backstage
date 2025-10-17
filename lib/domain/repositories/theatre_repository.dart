abstract class ITheatreRepository {
  Future<String> registerTheatre({
    required String name,
    required String email,
    required String password,
  });
}
