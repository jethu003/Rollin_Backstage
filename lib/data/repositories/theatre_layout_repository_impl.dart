

import 'package:rollin_backstage/data/data_sources/theatre_layout_datasource.dart';
import 'package:rollin_backstage/domain/entities/theatre_layout_entity.dart';
import 'package:rollin_backstage/domain/repositories/theatre_layout_repository.dart';

class TheatreRepositoryImpl implements TheatreRepository {
  final FirestoreTheatreDatasource datasource;

  TheatreRepositoryImpl(this.datasource);

  @override
  Future<void> uploadLayout(TheatreLayoutEntity layout) {
    return datasource.uploadLayout(layout);
  }
}
