import 'package:flutter_bloc/flutter_bloc.dart';
import 'pdf_event.dart';
import 'pdf_state.dart';
import '../../../data/services/pdf_manager.dart';
import '../../../data/services/pdf_service.dart';

class PDFBloc extends Bloc<PDFEvent, PDFState> {
  final PDFManager pdfManager;

  PDFBloc({required this.pdfManager}) : super(PDFInitial()) {
    on<CreatePDF>(_onCreatePDF);
    on<CreatePDFFromText>(_onCreatePDFFromText);
    on<LoadPDFList>(_onLoadPDFList);
    on<DeletePDF>(_onDeletePDF);
  }

  Future<void> _onCreatePDF(CreatePDF event, Emitter<PDFState> emit) async {
    emit(PDFCreating());

    try {
      final pdfPath = await pdfManager.createAndSavePDF(event.images);
      emit(PDFCreated(pdfPath));
    } catch (e) {
      emit(PDFError(e.toString()));
    }
  }

  Future<void> _onCreatePDFFromText(
    CreatePDFFromText event,
    Emitter<PDFState> emit,
  ) async {
    emit(PDFCreating());

    try {
      // Create PDF from text using PDFService
      final pdfService = PDFService();
      final pdfPath = await pdfService.createPDFFromText(
        event.text,
        event.fileName,
      );

      emit(PDFCreated(pdfPath));
    } catch (e) {
      emit(PDFError(e.toString()));
    }
  }

  Future<void> _onLoadPDFList(LoadPDFList event, Emitter<PDFState> emit) async {
    try {
      final pdfs = await pdfManager.getAllPDFMetadata();
      emit(PDFListLoaded(pdfs));
    } catch (e) {
      emit(PDFError(e.toString()));
    }
  }

  Future<void> _onDeletePDF(DeletePDF event, Emitter<PDFState> emit) async {
    try {
      await pdfManager.deletePDF(event.path);
      final pdfs = await pdfManager.getAllPDFMetadata();
      emit(PDFListLoaded(pdfs));
    } catch (e) {
      emit(PDFError(e.toString()));
    }
  }
}
