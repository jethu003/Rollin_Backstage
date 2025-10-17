class MovieEntity {
  final String id;
  final String title;
  final String posterUrl;
  final String language;
  final List<String> genres;

  const MovieEntity({
    required this.id,
    required this.title,
    required this.posterUrl,
    required this.language,
    required this.genres,
  });
}
