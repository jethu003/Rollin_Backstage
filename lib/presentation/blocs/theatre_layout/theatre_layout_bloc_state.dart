import 'package:equatable/equatable.dart';

class TheatreLayoutState extends Equatable {
  final List<List<List<String>>> seatGrid;
  final bool isLoading;
  final bool isUploaded;
  final String? error;

  const TheatreLayoutState({
    required this.seatGrid,
    this.isLoading = false,
    this.isUploaded = false,
    this.error,
  });

  factory TheatreLayoutState.initial() => const TheatreLayoutState(seatGrid: []);

  TheatreLayoutState copyWith({
    List<List<List<String>>>? seatGrid,
    bool? isLoading,
    bool? isUploaded,
    String? error,
  }) {
    return TheatreLayoutState(
      seatGrid: seatGrid ?? this.seatGrid,
      isLoading: isLoading ?? this.isLoading,
      isUploaded: isUploaded ?? this.isUploaded,
      error: error,
    );
  }

  @override
  List<Object?> get props => [seatGrid, isLoading, isUploaded, error];
}
