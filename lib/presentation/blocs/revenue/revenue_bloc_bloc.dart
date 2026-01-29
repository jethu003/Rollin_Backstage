
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rollin_backstage/domain/usecases/get_revenue.dart';
import 'package:rollin_backstage/presentation/blocs/revenue/revenue_bloc_event.dart';
import 'package:rollin_backstage/presentation/blocs/revenue/revenue_bloc_state.dart';


class RevenueBloc extends Bloc<RevenueEvent, RevenueState> {
  final GetRevenueDashboard getRevenueDashboard;

  RevenueBloc({required this.getRevenueDashboard}) : super(RevenueInitial()) {
    on<LoadRevenue>(_onLoad);
    on<RefreshRevenue>(_onLoad);
  }

  Future<void> _onLoad(RevenueEvent event, Emitter<RevenueState> emit) async {
    final theatreId = (event as dynamic).theatreId as String;
    emit(RevenueLoading());
    try {
      final dashboard = await getRevenueDashboard(theatreId);
      emit(RevenueLoaded(dashboard));
    } catch (e) {
      emit(RevenueError(e.toString()));
    }
  }
}
