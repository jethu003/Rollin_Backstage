import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rollin_backstage/presentation/blocs/theatre_layout/theatre_layout_bloc_event.dart';
import 'package:rollin_backstage/presentation/blocs/theatre_layout/theatre_layout_bloc_state.dart';


class TheatreLayoutBloc extends Bloc<TheatreLayoutEvent, TheatreLayoutState> {
  TheatreLayoutBloc() : super(TheatreLayoutState.initial()) {
    on<InitializeLayout>(_onInitializeLayout);
    on<ToggleSeat>(_onToggleSeat);
    on<UploadLayout>(_onUploadLayout);
  }

  void _onInitializeLayout(
    InitializeLayout event,
    Emitter<TheatreLayoutState> emit,
  ) {
    final tiers = event.tiers;
    final grid = tiers.map((tier) {
      final rows = (tier['rows'] as num).toInt();
      final cols = (tier['cols'] as num).toInt();
      return List.generate(rows, (_) => List.generate(cols, (_) => 'empty'));
    }).toList();

    emit(state.copyWith(seatGrid: grid));
  }

  void _onToggleSeat(
    ToggleSeat event,
    Emitter<TheatreLayoutState> emit,
  ) {
    final grid = state.seatGrid.map((tier) => tier.map((row) => [...row]).toList()).toList();
    final cur = grid[event.tierIndex][event.row][event.col];
    grid[event.tierIndex][event.row][event.col] = (cur == 'empty')
        ? 'seat'
        : (cur == 'seat')
            ? 'disabled'
            : 'empty';
    emit(state.copyWith(seatGrid: grid));
  }

  Future<void> _onUploadLayout(
    UploadLayout event,
    Emitter<TheatreLayoutState> emit,
  ) async {
    try {
      emit(state.copyWith(isLoading: true));

      final layoutMap = state.seatGrid.asMap().map((tierIndex, tier) {
        return MapEntry(
          'tier_$tierIndex',
          tier.asMap().map((rowIndex, row) => MapEntry('row_$rowIndex', row)),
        );
      });

      final screenData = {
        'screenId': event.screenName,
        'screenName': event.screenName,
        'tiers': event.tiers,
        'layout': layoutMap,
        'createdAt': DateTime.now(),
      };

      await FirebaseFirestore.instance
          .collection('userprofile')
          .doc(event.theatreId)
          .update({'screens': FieldValue.arrayUnion([screenData])});

      emit(state.copyWith(isLoading: false, isUploaded: true));
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: e.toString()));
    }
  }
}
