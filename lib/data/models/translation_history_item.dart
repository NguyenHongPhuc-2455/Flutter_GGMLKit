class TranslationHistoryItem {
  final String originalText;
  final String translatedText;
  final String fromLang;
  final String toLang;
  final DateTime timestamp;

  TranslationHistoryItem({
    required this.originalText,
    required this.translatedText,
    required this.fromLang,
    required this.toLang,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
    'originalText': originalText,
    'translatedText': translatedText,
    'fromLang': fromLang,
    'toLang': toLang,
    'timestamp': timestamp.toIso8601String(),
  };

  factory TranslationHistoryItem.fromJson(Map<String, dynamic> json) {
    return TranslationHistoryItem(
      originalText: json['originalText'],
      translatedText: json['translatedText'],
      fromLang: json['fromLang'],
      toLang: json['toLang'],
      timestamp: DateTime.parse(json['timestamp']),
    );
  }
}
