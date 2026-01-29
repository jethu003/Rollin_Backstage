
class BookingEntity {
  final String docId;
  final String date; 
  final String time;
  final String movie;
  final String screen;
  final int seats;
  final int revenue;

  BookingEntity({
    required this.docId,
    required this.date,
    required this.time,
    required this.movie,
    required this.screen,
    required this.seats,
    required this.revenue,
  });
}

class RevenueDashboard {
  final int todayRevenue;
  final int weekRevenue;
  final int monthRevenue;
  final Map<String, int> screenRevenue;
  final Map<String, int> dateRevenue;
  final List<BookingEntity> bookingRows;

  RevenueDashboard({
    required this.todayRevenue,
    required this.weekRevenue,
    required this.monthRevenue,
    required this.screenRevenue,
    required this.dateRevenue,
    required this.bookingRows,
  });
}
