import 'package:equatable/equatable.dart';
import '../../../data/models/ocr_result.dart';

abstract class OCRState extends Equatable {
  const OCRState();

  @override
  List<Object> get props => [];
}

class OCRInitial extends OCRState {}

class OCRLoading extends OCRState {}

class OCRSuccess extends OCRState {
  final OCRResult result;

  const OCRSuccess(this.result);

  @override
  List<Object> get props => [result];
}

class OCRError extends OCRState {
  final String message;

  const OCRError(this.message);

  @override
  List<Object> get props => [message];
}
