import 'package:equatable/equatable.dart';
import '../../../data/models/pdf_metadata.dart';

abstract class PDFState extends Equatable {
  const PDFState();

  @override
  List<Object> get props => [];
}

class PDFInitial extends PDFState {}

class PDFCreating extends PDFState {}

class PDFCreated extends PDFState {
  final String pdfPath;

  const PDFCreated(this.pdfPath);

  @override
  List<Object> get props => [pdfPath];
}

class PDFListLoaded extends PDFState {
  final List<PDFMetadata> pdfs;

  const PDFListLoaded(this.pdfs);

  @override
  List<Object> get props => [pdfs];
}

class PDFError extends PDFState {
  final String message;

  const PDFError(this.message);

  @override
  List<Object> get props => [message];
}
