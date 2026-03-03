import 'package:flutter_bloc/flutter_bloc.dart';
import 'ocr_event.dart';
import 'ocr_state.dart';
import '../../../data/services/ocr_service.dart';

class OCRBloc extends Bloc<OCREvent, OCRState> {
  final OCRService ocrService;

  OCRBloc({required this.ocrService}) : super(OCRInitial()) {
    on<ScanDocument>(_onScanDocument);
    on<ResetOCR>(_onResetOCR);
  }

  Future<void> _onScanDocument(
    ScanDocument event,
    Emitter<OCRState> emit,
  ) async {
    emit(OCRLoading());

    try {
      // First try with enhancement
      var result = await ocrService.scanDocument(event.imageFile);

      // If no text found, try without enhancement
      if (result.text.isEmpty || result.wordCount == 0) {
        result = await ocrService.scanDocument(
          event.imageFile,
          enhanceImage: false,
        );
      }

      emit(OCRSuccess(result));
    } catch (e) {
      emit(OCRError(e.toString()));
    }
  }

  void _onResetOCR(ResetOCR event, Emitter<OCRState> emit) {
    emit(OCRInitial());
  }
}
