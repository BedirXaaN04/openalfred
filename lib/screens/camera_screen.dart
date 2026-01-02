import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:camera/camera.dart';
import '../services/firebase_service.dart';

class CameraScreen extends StatefulWidget {
  final String roomName;
  final String password;

  const CameraScreen({
    super.key,
    required this.roomName,
    required this.password,
  });

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> with WidgetsBindingObserver {
  CameraController? _cameraController;
  List<CameraDescription>? _cameras;
  bool _isInitialized = false;
  bool _isCapturing = false;
  bool _isFlashOn = false;
  int _selectedCameraIndex = 0;
  Timer? _captureTimer;
  int _capturedFrames = 0;
  String _status = 'SİSTEM HAZIRLANIYOR...';
  DateTime? _lastCaptureTime;
  static const int captureIntervalSeconds = 3;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _captureTimer?.cancel();
    _cameraController?.dispose();
    super.dispose();
  }

  Future<void> _initializeCamera() async {
    if (kIsWeb) {
      setState(() => _status = 'WEB MODU KISITLI');
      return;
    }
    try {
      _cameras = await availableCameras();
      if (_cameras == null || _cameras!.isEmpty) {
        setState(() => _status = 'DONANIM BULUNAMADI');
        return;
      }
      await _setupCameraController(_cameras![_selectedCameraIndex]);
    } catch (e) {
      setState(() => _status = 'HATA: $e');
    }
  }

  Future<void> _setupCameraController(CameraDescription camera) async {
    _cameraController = CameraController(
      camera,
      ResolutionPreset.medium,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );

    try {
      await _cameraController!.initialize();
      if (!mounted) return;
      setState(() {
        _isInitialized = true;
        _status = 'BAĞLANTI BEKLENİYOR';
      });
    } catch (e) {
      setState(() => _status = 'BAŞLATMA HATASI');
    }
  }

  void _toggleCapturing() {
    if (_isCapturing) {
      _captureTimer?.cancel();
      setState(() {
        _isCapturing = false;
        _status = 'OTURUM SONLANDIRILDI';
      });
    } else {
      setState(() {
        _isCapturing = true;
        _status = 'İLETİM AKTİF';
      });
      _captureAndUpload(); // İlk kare
      _captureTimer = Timer.periodic(
        const Duration(seconds: captureIntervalSeconds),
        (_) => _captureAndUpload(),
      );
    }
  }

  Future<void> _captureAndUpload() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) return;

    try {
      final XFile image = await _cameraController!.takePicture();
      setState(() {
        _capturedFrames++;
        _lastCaptureTime = DateTime.now();
      });

      await FirebaseService.uploadFrame(
        imageFile: image,
        roomName: widget.roomName,
      );
    } catch (e) {
      debugPrint('Capture Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Kamera Katmanı
          _buildCameraLayer(),
          
          // Teknik HUD (Heads-Up Display)
          _buildHUD(),
          
          // Kontrol Paneli
          _buildControlPanel(),
        ],
      ),
    );
  }

  Widget _buildCameraLayer() {
    if (kIsWeb) {
      return const Center(child: Text('WEB TERMINAL - MOBILE ONLY', style: TextStyle(color: Colors.white24)));
    }
    if (!_isInitialized || _cameraController == null) {
      return const Center(child: CircularProgressIndicator(strokeWidth: 2));
    }
    return SizedBox.expand(
      child: CameraPreview(_cameraController!),
    );
  }

  Widget _buildHUD() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TERMINAL: ${widget.roomName.toUpperCase()}',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14, letterSpacing: 1),
                    ),
                    Text(
                      _lastCaptureTime != null 
                        ? 'LAST_TX: ${_formatTime(_lastCaptureTime!)}' 
                        : 'WAITING FOR SOURCE...',
                      style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 10, fontFamily: 'Courier'),
                    ),
                  ],
                ),
                if (_isCapturing)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.8),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text('● LIVE', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
              ],
            ),
            const Spacer(),
            // Telemetri
            if (_isCapturing)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black45,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.white10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTelemetryRow('FRAMES_SENT', '$_capturedFrames'),
                    _buildTelemetryRow('INTERVAL', '${captureIntervalSeconds}s'),
                    _buildTelemetryRow('ENCRYPTION', 'AES-256'),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTelemetryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$label: ', style: const TextStyle(color: Colors.white54, fontSize: 10, fontFamily: 'Courier')),
          Text(value, style: const TextStyle(color: Colors.blueAccent, fontSize: 10, fontWeight: FontWeight.bold, fontFamily: 'Courier')),
        ],
      ),
    );
  }

  Widget _buildControlPanel() {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        height: 120,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.transparent, Colors.black.withOpacity(0.8)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildIconButton(Icons.arrow_back_rounded, () => Navigator.pop(context)),
            GestureDetector(
              onTap: _toggleCapturing,
              child: Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white24, width: 2),
                ),
                padding: const EdgeInsets.all(4),
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _isCapturing ? Colors.red : Colors.white,
                  ),
                  child: Icon(
                    _isCapturing ? Icons.stop_rounded : Icons.play_arrow_rounded,
                    color: _isCapturing ? Colors.white : Colors.black,
                    size: 32,
                  ),
                ),
              ),
            ),
            _buildIconButton(Icons.cameraswitch_outlined, () {
              if (!kIsWeb) {
                _selectedCameraIndex = (_selectedCameraIndex + 1) % _cameras!.length;
                _setupCameraController(_cameras![_selectedCameraIndex]);
              }
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildIconButton(IconData icon, VoidCallback onTap) {
    return IconButton(
      icon: Icon(icon, color: Colors.white70),
      onPressed: onTap,
    );
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}:${time.second.toString().padLeft(2, '0')}';
  }
}
