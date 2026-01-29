class TheatreLayoutEntity {
  final String screenName;
  final String theatreId;
  final List<Map<String, dynamic>> tiers;
  final List<List<List<String>>> seatGrid;

  TheatreLayoutEntity({
    required this.screenName,
    required this.theatreId,
    required this.tiers,
    required this.seatGrid,
  });
}
