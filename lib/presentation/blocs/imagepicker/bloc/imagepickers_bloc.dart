import 'dart:io';

import 'package:bloc/bloc.dart';

part 'imagepickers_event.dart';
part 'imagepickers_state.dart';

class ImagePickerBloc extends Bloc<ImagePickerEvent, ImagePickerState> {
  ImagePickerBloc() : super(const ImagePickerState()) {
    on<AddImageEvent>((event, emit) {
      if (state.images.length < 3) {
        final updated = List<File>.from(state.images)..add(event.image);
        emit(ImagePickerState(images: updated));
      }
    });

    on<RemoveImageEvent>((event, emit) {
      final updated = List<File>.from(state.images)..removeAt(event.index);
      emit(ImagePickerState(images: updated));
    });
  }
}
