import 'dart:ui';

/// Handedness enum (Left or Right hand)
enum Handedness {
  left,
  right,
  unknown,
}

/// Hand data model
class HandData {
  final double confidence;
  final List<Landmark> landmarks;
  final Rect boundingBox;
  final Handedness handedness;

  HandData({
    required this.confidence,
    required this.landmarks,
    required this.boundingBox,
    this.handedness = Handedness.unknown,
  });
}

/// Landmark model (hand keypoint)
class Landmark {
  final double x;
  final double y;
  final double z;

  Landmark({
    required this.x,
    required this.y,
    required this.z,
  });
}

// Custom Rect class removed. Using dart:ui Rect instead.

/// Gesture types
enum GestureType {
  none,
  openPalm,
  closedFist,
  thumbsUp,
  thumbsDown,
  peace,
  pointing,
  swipeLeft,
  swipeRight,
  pinch,
  zoom,
}
