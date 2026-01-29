// lib/features/revenue/data/models/booking_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/booking_entity.dart';

class BookingModel extends BookingEntity {
  BookingModel({
    required super.docId,
    required super.date,
    required super.time,
    required super.movie,
    required super.screen,
    required super.seats,
    required super.revenue,
  });

  factory BookingModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};

    final bookedSeats = (data['bookedSeats'] as Map?)?.cast<String, dynamic>() ?? {};
    final tiers = (data['tiers'] as List?) ?? [];

    final bookedCount = bookedSeats.values.where((v) => v == true).length;

    int price = 0;
    if (tiers.isNotEmpty) {
      try {
        price = (tiers[0]['price'] as num?)?.toInt() ?? 0;
      } catch (_) {}
    }

    final revenue = bookedCount * price;
    final dateStr = (data['date'] ?? '1970-01-01') as String;
    final timeStr = (data['time'] ?? '') as String;
    final movieTitle = (data['movieTitle'] ?? 'Unknown') as String;
    final screenName = (data['screenName'] ?? 'Screen') as String;

    return BookingModel(
      docId: doc.id,
      date: dateStr,
      time: timeStr,
      movie: movieTitle,
      screen: screenName,
      seats: bookedCount,
      revenue: revenue,
    );
  }
}
