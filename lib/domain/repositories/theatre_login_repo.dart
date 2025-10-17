import 'package:rollin_backstage/domain/entities/theatre_login_entity.dart';

abstract class TheatreRepository {
  Future<TheatreLoginEntity?> getTheatreByUid(String uid);
}
