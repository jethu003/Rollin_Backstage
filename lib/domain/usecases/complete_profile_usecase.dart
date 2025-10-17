

import 'package:rollin_backstage/domain/entities/complete_profile.dart';
import 'package:rollin_backstage/domain/repositories/complete_profile_repository.dart';

class SubmitUserProfile {
  final UserProfileRepository repository;

  SubmitUserProfile(this.repository);

  Future<void> call(UserProfileEntity profile) {
    return repository.submitProfile(profile);
  }
}
