abstract class UserProfileState {}

class UserProfileInitial extends UserProfileState {}

class UserProfileLoading extends UserProfileState {}

class UserProfileSuccess extends UserProfileState {}

class UserProfileFailure extends UserProfileState {
  final String error;
  UserProfileFailure(this.error);
}
