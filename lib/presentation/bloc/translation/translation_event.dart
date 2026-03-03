import 'package:equatable/equatable.dart';

abstract class TranslationEvent extends Equatable {
  const TranslationEvent();

  @override
  List<Object> get props => [];
}

class TranslateText extends TranslationEvent {
  final String text;
  final String fromLang;
  final String toLang;

  const TranslateText({
    required this.text,
    required this.fromLang,
    required this.toLang,
  });

  @override
  List<Object> get props => [text, fromLang, toLang];
}

class LoadTranslationHistory extends TranslationEvent {}

class ClearTranslationHistory extends TranslationEvent {}
