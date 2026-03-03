import 'dart:io';
import 'package:equatable/equatable.dart';

abstract class OCREvent extends Equatable {
  const OCREvent();

  @override
  List<Object> get props => [];
}

class ScanDocument extends OCREvent {
  final File imageFile;

  const ScanDocument(this.imageFile);

  @override
  List<Object> get props => [imageFile];
}

class ResetOCR extends OCREvent {}
