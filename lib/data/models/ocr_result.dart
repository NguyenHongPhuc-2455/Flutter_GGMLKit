import 'package:flutter/material.dart';

class OCRResult {
  final String text;
  final double confidence;
  final List<TextBlock> blocks;
  final String language;
  final int wordCount;

  OCRResult({
    required this.text,
    required this.confidence,
    required this.blocks,
    this.language = 'en',
    this.wordCount = 0,
  });
}

class TextBlock {
  final String text;
  final Rect boundingBox;

  TextBlock({required this.text, required this.boundingBox});
}
