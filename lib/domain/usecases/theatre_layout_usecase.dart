



import 'package:rollin_backstage/domain/entities/theatre_layout_entity.dart';
import 'package:rollin_backstage/domain/repositories/theatre_layout_repository.dart';

class UploadLayoutUseCase {
  final TheatreRepository repository;

  UploadLayoutUseCase(this.repository);

  Future<void> call(TheatreLayoutEntity layout) {
    return repository.uploadLayout(layout);
  }
}
