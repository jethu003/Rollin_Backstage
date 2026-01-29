// lib/data/data_sources/revenu_resource_datasource.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/booking_entity.dart';

abstract class RevenueRemoteDataSource {
  Future<List<BookingEntity>> fetchShows(String theatreId);
}

class RevenueRemoteDataSourceImpl implements RevenueRemoteDataSource {
  final FirebaseFirestore firestore;
  RevenueRemoteDataSourceImpl({required this.firestore});

  @override
  Future<List<BookingEntity>> fetchShows(String theatreId) async {
    final snapshot = await firestore
        .collection('shows')
        .where('theatreId', isEqualTo: theatreId)
        .get();

    final List<BookingEntity> bookings = [];

    final now = DateTime.now();
    // Convert each doc to BookingEntity, computing seats and revenue same as original page
    for (var doc in snapshot.docs) {
      final data = doc.data() as Map<String, dynamic>? ?? {};

      final bookedSeats = (data['bookedSeats'] as Map?)?.cast<String, dynamic>() ?? {};
      final tiers = (data['tiers'] as List?) ?? [];

      final int bookedCount = bookedSeats.values.where((v) => v == true).length;

      int price = 0;
      if (tiers.isNotEmpty) {
        try {
          price = (tiers[0]['price'] as num?)?.toInt() ?? 0;
        } catch (_) {}
      }

      final revenue = bookedCount * price;

      final dateStr = (data['date'] ?? '${now.year.toString().padLeft(4,'0')}-01-01') as String;
      final timeStr = (data['time'] ?? '') as String;
      final movieTitle = (data['movieTitle'] ?? 'Unknown') as String;
      final screenName = (data['screenName'] ?? 'Screen') as String;

      // Normalize date string to yyyy-MM-dd if possible
      String normalizedDate;
      try {
        final dt = DateTime.parse(dateStr);
        normalizedDate =
            "${dt.year.toString().padLeft(4,'0')}-${dt.month.toString().padLeft(2,'0')}-${dt.day.toString().padLeft(2,'0')}";
      } catch (_) {
        normalizedDate = dateStr;
      }

      bookings.add(BookingEntity(
        docId: doc.id,
        date: normalizedDate,
        time: timeStr,
        movie: movieTitle,
        screen: screenName,
        seats: bookedCount,
        revenue: revenue,
      ));
    }

    return bookings;
  }
}
