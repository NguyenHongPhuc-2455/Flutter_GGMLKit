import 'dart:io';
import 'package:equatable/equatable.dart';

abstract class PDFEvent extends Equatable {
  const PDFEvent();

  @override
  List<Object> get props => [];
}

class CreatePDF extends PDFEvent {
  final List<File> images;

  const CreatePDF(this.images);

  @override
  List<Object> get props => [images];
}

class CreatePDFFromText extends PDFEvent {
  final String text;
  final String fileName;

  const CreatePDFFromText({
    required this.text,
    required this.fileName,
  });

  @override
  List<Object> get props => [text, fileName];
}

class LoadPDFList extends PDFEvent {}

class DeletePDF extends PDFEvent {
  final String path;

  const DeletePDF(this.path);

  @override
  List<Object> get props => [path];
}
