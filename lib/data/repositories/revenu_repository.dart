// lib/features/revenue/data/repositories/revenue_repository_impl.dart
import 'package:rollin_backstage/data/data_sources/revenu_resource_datasource.dart';

import '../../domain/entities/booking_entity.dart';

import '../../domain/repositories/revenue_repository.dart';

class RevenueRepositoryImpl implements RevenueRepository {
  final RevenueRemoteDataSource remoteDataSource;
  RevenueRepositoryImpl({required this.remoteDataSource});

  @override
  Future<RevenueDashboard> getRevenueDashboard(String theatreId) async {
    final shows = await remoteDataSource.fetchShows(theatreId);

    int todayRevenue = 0;
    int weekRevenue = 0;
    int monthRevenue = 0;

    final Map<String, int> screenRevenue = {};
    final Map<String, int> dateRevenue = {};

    final List<BookingEntity> bookingRows = [];

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    for (var s in shows) {
      DateTime showDate;
      try {
        showDate = DateTime.parse(s.date);
      } catch (_) {
        showDate = today;
      }

      if (showDate.year == today.year &&
          showDate.month == today.month &&
          showDate.day == today.day) {
        todayRevenue += s.revenue;
      }
      if (showDate.isAfter(today.subtract(const Duration(days: 7)))) {
        weekRevenue += s.revenue;
      }
      if (showDate.year == today.year && showDate.month == today.month) {
        monthRevenue += s.revenue;
      }

      screenRevenue[s.screen] = (screenRevenue[s.screen] ?? 0) + s.revenue;

      final keyDate = "${showDate.year.toString().padLeft(4, '0')}-${showDate.month.toString().padLeft(2, '0')}-${showDate.day.toString().padLeft(2, '0')}";
      dateRevenue[keyDate] = (dateRevenue[keyDate] ?? 0) + s.revenue;

      bookingRows.add(BookingEntity(
        docId: s.docId,
        date: keyDate,
        time: s.time,
        movie: s.movie,
        screen: s.screen,
        seats: s.seats,
        revenue: s.revenue,
      ));
    }

    bookingRows.sort((a, b) => b.date.compareTo(a.date));

    return RevenueDashboard(
      todayRevenue: todayRevenue,
      weekRevenue: weekRevenue,
      monthRevenue: monthRevenue,
      screenRevenue: screenRevenue,
      dateRevenue: dateRevenue,
      bookingRows: bookingRows,
    );
  }
}
