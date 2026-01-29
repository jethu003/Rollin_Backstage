import 'package:equatable/equatable.dart';

abstract class TheatreLayoutEvent extends Equatable {
  const TheatreLayoutEvent();

  @override
  List<Object?> get props => [];
}

class InitializeLayout extends TheatreLayoutEvent {
  final List<Map<String, dynamic>> tiers;

  const InitializeLayout(this.tiers);

  @override
  List<Object?> get props => [tiers];
}

class ToggleSeat extends TheatreLayoutEvent {
  final int tierIndex;
  final int row;
  final int col;

  const ToggleSeat(this.tierIndex, this.row, this.col);

  @override
  List<Object?> get props => [tierIndex, row, col];
}

class UploadLayout extends TheatreLayoutEvent {
  final String screenName;
  final String theatreId;
  final List<Map<String, dynamic>> tiers;

  const UploadLayout(this.screenName, this.theatreId, this.tiers);

  @override
  List<Object?> get props => [screenName, theatreId, tiers];
}
