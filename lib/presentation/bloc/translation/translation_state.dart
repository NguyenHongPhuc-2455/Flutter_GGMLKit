import 'package:equatable/equatable.dart';
import '../../../data/models/translation_history_item.dart';

abstract class TranslationState extends Equatable {
  const TranslationState();

  @override
  List<Object> get props => [];
}

class TranslationInitial extends TranslationState {}

class TranslationLoading extends TranslationState {}

class TranslationSuccess extends TranslationState {
  final String translatedText;

  const TranslationSuccess(this.translatedText);

  @override
  List<Object> get props => [translatedText];
}

class TranslationError extends TranslationState {
  final String message;

  const TranslationError(this.message);

  @override
  List<Object> get props => [message];
}

class TranslationHistoryLoaded extends TranslationState {
  final List<TranslationHistoryItem> history;

  const TranslationHistoryLoaded(this.history);

  @override
  List<Object> get props => [history];
}
