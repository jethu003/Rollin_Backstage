import 'package:rollin_backstage/domain/entities/complete_profile.dart';

abstract class UserProfileEvent {}

class SubmitProfileEvent extends UserProfileEvent {
  final UserProfileEntity profile;

  SubmitProfileEvent(this.profile);
}
