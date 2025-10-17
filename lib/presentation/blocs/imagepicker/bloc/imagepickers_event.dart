part of 'imagepickers_bloc.dart';

abstract class ImagePickerEvent {}


class AddImageEvent extends ImagePickerEvent {
  final File image;
  AddImageEvent(this.image);
}

class RemoveImageEvent extends ImagePickerEvent {
  final int index;
  RemoveImageEvent(this.index);
}