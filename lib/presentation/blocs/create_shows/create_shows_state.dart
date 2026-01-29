import 'package:equatable/equatable.dart';

class CreateShowState extends Equatable {
  final bool loading;
  final Map<String, List<String>> dateTimings;
  final String? selectedMovieDocId;
  final Map<String, dynamic>? selectedMovieData;
  final String? message;
  final bool success;

  const CreateShowState({
    this.loading = false,
    this.dateTimings = const {},
    this.selectedMovieDocId,
    this.selectedMovieData,
    this.message,
    this.success = false,
  });

  CreateShowState copyWith({
    bool? loading,
    Map<String, List<String>>? dateTimings,
    String? selectedMovieDocId,
    Map<String, dynamic>? selectedMovieData,
    String? message,
    bool? success,
  }) {
    return CreateShowState(
      loading: loading ?? this.loading,
      dateTimings: dateTimings ?? this.dateTimings,
      selectedMovieDocId: selectedMovieDocId ?? this.selectedMovieDocId,
      selectedMovieData: selectedMovieData ?? this.selectedMovieData,
      message: message,
      success: success ?? false,
    );
  }

  @override
  List<Object?> get props =>
      [loading, dateTimings, selectedMovieDocId, selectedMovieData, message, success];
}
