
import 'package:rollin_backstage/domain/entities/booking_entity.dart';

abstract class RevenueRepository {
  Future<RevenueDashboard> getRevenueDashboard(String theatreId);
}
