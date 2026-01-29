
import 'package:rollin_backstage/domain/entities/booking_entity.dart';

import '../repositories/revenue_repository.dart';

class GetRevenueDashboard {
  final RevenueRepository repository;
  GetRevenueDashboard(this.repository);

  Future<RevenueDashboard> call(String theatreId) async {
    return await repository.getRevenueDashboard(theatreId);
  }
}
