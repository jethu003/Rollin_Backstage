

import 'package:rollin_backstage/domain/entities/complete_profile.dart';

abstract class UserProfileRepository {
  Future<void> submitProfile(UserProfileEntity profile);
}
