import 'package:flutter_bloc/flutter_bloc.dart';
import 'translation_event.dart';
import 'translation_state.dart';
import '../../../data/services/translation_service.dart';
import '../../../data/services/translation_history_service.dart';
import '../../../data/models/translation_history_item.dart';

class TranslationBloc extends Bloc<TranslationEvent, TranslationState> {
  final TranslationService translationService;
  final TranslationHistoryService historyService;

  TranslationBloc({
    required this.translationService,
    required this.historyService,
  }) : super(TranslationInitial()) {
    on<TranslateText>(_onTranslateText);
    on<LoadTranslationHistory>(_onLoadHistory);
    on<ClearTranslationHistory>(_onClearHistory);
  }

  Future<void> _onTranslateText(
    TranslateText event,
    Emitter<TranslationState> emit,
  ) async {
    emit(TranslationLoading());

    try {
      final translated = await translationService.translate(
        text: event.text,
        from: event.fromLang,
        to: event.toLang,
      );

      // Save to history
      await historyService.saveTranslation(
        TranslationHistoryItem(
          originalText: event.text,
          translatedText: translated,
          fromLang: event.fromLang,
          toLang: event.toLang,
          timestamp: DateTime.now(),
        ),
      );

      emit(TranslationSuccess(translated));
    } catch (e) {
      emit(TranslationError(e.toString()));
    }
  }

  Future<void> _onLoadHistory(
    LoadTranslationHistory event,
    Emitter<TranslationState> emit,
  ) async {
    try {
      final history = await historyService.getHistory();
      emit(TranslationHistoryLoaded(history));
    } catch (e) {
      emit(TranslationError(e.toString()));
    }
  }

  Future<void> _onClearHistory(
    ClearTranslationHistory event,
    Emitter<TranslationState> emit,
  ) async {
    try {
      await historyService.clearHistory();
      emit(const TranslationHistoryLoaded([]));
    } catch (e) {
      emit(TranslationError(e.toString()));
    }
  }
}
