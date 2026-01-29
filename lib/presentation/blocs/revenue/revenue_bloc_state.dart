

import 'package:rollin_backstage/domain/entities/booking_entity.dart';

abstract class RevenueState {}

class RevenueInitial extends RevenueState {}

class RevenueLoading extends RevenueState {}

class RevenueLoaded extends RevenueState {
  final RevenueDashboard dashboard;
  RevenueLoaded(this.dashboard);
}

class RevenueError extends RevenueState {
  final String message;
  RevenueError(this.message);
}
