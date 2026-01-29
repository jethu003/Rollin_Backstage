import 'package:rollin_backstage/domain/entities/theatre_layout_entity.dart';

abstract class TheatreRepository {
  Future<void> uploadLayout(TheatreLayoutEntity layout);
}
