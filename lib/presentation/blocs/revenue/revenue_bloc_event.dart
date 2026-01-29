// lib/features/revenue/presentation/bloc/revenue_event.dart
abstract class RevenueEvent {}

class LoadRevenue extends RevenueEvent {
  final String theatreId;
  LoadRevenue(this.theatreId);
}

class RefreshRevenue extends RevenueEvent {
  final String theatreId;
  RefreshRevenue(this.theatreId);
}
