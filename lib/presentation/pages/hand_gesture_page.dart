import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import '../../data/services/hand_detection_service.dart';
import '../widgets/hand_gesture_painter.dart';
import 'dart:async';
import 'dart:io';

class HandGesturePage extends StatefulWidget {
  const HandGesturePage({super.key});

  @override
  State<HandGesturePage> createState() => _HandGesturePageState();
}

class _HandGesturePageState extends State<HandGesturePage> {
  CameraController? _cameraController;
  final HandDetectionService _handDetectionService = HandDetectionService();
  CameraImage? _currentImage;

  bool _isInitialized = false;
  bool _isDetecting = false;

  List<HandData> _detectedHands = [];
  String _currentGestureLabel = 'None';

  // FPS calculation
  int _frameCounter = 0;
  double _fps = 0.0;
  Timer? _fpsTimer;
  Timer? _detectionTimer;

  // Frame skipping for performance
  int _frameSkipCounter = 0;
  static const int _frameSkipInterval = 2; // Process every 2nd frame

  @override
  void initState() {
    super.initState();
    _initializeCamera();
    _startFpsTimer();
  }

  void _startFpsTimer() {
    _fpsTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _fps = _frameCounter.toDouble();
          _frameCounter = 0;
        });
      }
    });
  }

  @override
  void dispose() {
    _detectionTimer?.cancel();
    _fpsTimer?.cancel();
    _cameraController?.dispose();
    _handDetectionService.dispose();
    super.dispose();
  }

  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        if (mounted) _showError('No cameras found');
        return;
      }

      final camera = cameras.firstWhere(
        (cam) => cam.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      // Initialize service with sensor orientation
      await _handDetectionService.initialize(camera.sensorOrientation);

      _cameraController = CameraController(
        camera,
        ResolutionPreset
            .low, // Changed from medium to low for better performance
        enableAudio: false,
        imageFormatGroup: Platform.isAndroid
            ? ImageFormatGroup.yuv420
            : ImageFormatGroup.bgra8888,
      );

      await _cameraController!.initialize();
      await _cameraController!.startImageStream((image) {
        _currentImage = image;
      });

      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
        _startDetection();
      }
    } catch (e) {
      if (mounted) {
        _showError('Camera error: $e');
      }
    }
  }

  void _startDetection() {
    // 100ms ~ 10 FPS target (more realistic for hand detection)
    _detectionTimer =
        Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (_isInitialized && _currentImage != null) {
        _processFrame();
      }
    });
  }

  Future<void> _processFrame() async {
    if (_isDetecting || _currentImage == null) return;

    // Frame skipping for performance
    _frameSkipCounter++;
    if (_frameSkipCounter < _frameSkipInterval) {
      return;
    }
    _frameSkipCounter = 0;

    _isDetecting = true;

    // Copy reference
    final image = _currentImage!;

    try {
      final hands = await _handDetectionService.detectHands(image);
      _frameCounter++;

      String gestureLabel = 'None';
      if (hands.isNotEmpty) {
        final gesture =
            await _handDetectionService.recognizeGesture(hands.first);
        gestureLabel = gesture.toString().split('.').last;
        // Capitalize
        if (gestureLabel.isNotEmpty) {
          gestureLabel =
              gestureLabel[0].toUpperCase() + gestureLabel.substring(1);
        }
      }

      if (mounted) {
        setState(() {
          _detectedHands = hands;
          _currentGestureLabel = gestureLabel;
        });
      }
    } catch (e) {
      debugPrint('Processing error: $e');
    } finally {
      _isDetecting = false;
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized ||
        _cameraController == null ||
        !_cameraController!.value.isInitialized) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Camera Preview
          CameraPreview(_cameraController!),

          // Overlay Painter
          if (_currentImage != null)
            Positioned.fill(
              child: CustomPaint(
                painter: HandGesturePainter(
                  hands: _detectedHands,
                  imageSize: Size(_currentImage!.width.toDouble(),
                      _currentImage!.height.toDouble()),
                  gestureName: _currentGestureLabel,
                  fps: _fps,
                ),
              ),
            ),

          // Close button
          Positioned(
            top: 40,
            left: 20,
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white, size: 30),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),

          // Info Panel (Bottom) - Matching Python reference style
          Positioned(
            bottom: 20,
            left: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.white, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Hand Gesture Recognition Demo',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildInfoRow('✋ Open Palm', 'All fingers extended'),
                  _buildInfoRow('✊ Closed Fist', 'All fingers closed'),
                  _buildInfoRow('👉 Pointing', 'Index finger extended'),
                  const SizedBox(height: 8),
                  Text(
                    '💡 Using ML Kit Hand Detection (21 landmarks)',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.7),
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String gesture, String description) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              gesture,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              description,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.8),
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
