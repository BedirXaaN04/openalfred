import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../services/firebase_service.dart';

class ViewerScreen extends StatefulWidget {
  final String roomName;
  final String password;

  const ViewerScreen({
    super.key,
    required this.roomName,
    required this.password,
  });

  @override
  State<ViewerScreen> createState() => _ViewerScreenState();
}

class _ViewerScreenState extends State<ViewerScreen> {
  Uint8List? _imageData;
  bool _isLoading = true;
  bool _isConnected = false;
  String _status = 'SİNYAL ARANIYOR...';
  DateTime? _lastUpdateTime;
  Timer? _refreshTimer;
  int _refreshCount = 0;
  static const int refreshIntervalSeconds = 2;

  @override
  void initState() {
    super.initState();
    _startWatching();
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  void _startWatching() {
    _fetchLatestFrame();
    _refreshTimer = Timer.periodic(
      const Duration(seconds: refreshIntervalSeconds),
      (_) => _fetchLatestFrame(),
    );
  }

  Future<void> _fetchLatestFrame() async {
    try {
      final Uint8List? imageData = await FirebaseService.getLatestFrame(
        roomName: widget.roomName,
      );

      if (imageData != null) {
        if (!mounted) return;
        setState(() {
          _imageData = imageData;
          _isLoading = false;
          _isConnected = true;
          _lastUpdateTime = DateTime.now();
          _refreshCount++;
          _status = 'SİNYAL OK';
        });
      } else {
        if (!mounted) return;
        setState(() {
          _isLoading = false;
          _isConnected = false;
          _status = 'VERİ YOK';
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _isConnected = false;
        _status = 'BAĞLANTI KAYBI';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Ana Görüntü Katmanı
          _buildImageLayer(),
          
          // İzleme HUD
          _buildMonitorHUD(),
          
          // Alt Bilgi Paneli
          _buildStatusOverlay(),
        ],
      ),
    );
  }

  Widget _buildImageLayer() {
    if (_imageData == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.videocam_off_outlined, color: Colors.white24, size: 64),
            const SizedBox(height: 16),
            Text(_status, style: const TextStyle(color: Colors.white54, fontFamily: 'Courier')),
          ],
        ),
      );
    }
    return InteractiveViewer(
      maxScale: 5.0,
      child: Center(
        child: Image.memory(
          _imageData!,
          fit: BoxFit.contain,
          gaplessPlayback: true,
        ),
      ),
    );
  }

  Widget _buildMonitorHUD() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildHUDChip('SRC: ${widget.roomName.toUpperCase()}', Icons.lan_outlined),
                _buildHUDChip('REF: ${_refreshCount}', Icons.sync_rounded),
              ],
            ),
            const Spacer(),
            if (_isConnected)
              Align(
                alignment: Alignment.bottomRight,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black38,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    _lastUpdateTime != null 
                        ? 'TS: ${_formatTime(_lastUpdateTime!)}' 
                        : '',
                    style: const TextStyle(color: Colors.greenAccent, fontSize: 10, fontFamily: 'Courier'),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHUDChip(String label, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: Colors.blueAccent),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(color: Colors.white, fontSize: 10, fontFamily: 'Courier', fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildStatusOverlay() {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        height: 60,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.7),
          border: const Border(top: BorderSide(color: Colors.white10)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back_rounded, color: Colors.white70),
              onPressed: () => Navigator.pop(context),
            ),
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _isConnected ? Colors.greenAccent : Colors.redAccent,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  _status,
                  style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            IconButton(
              icon: const Icon(Icons.refresh_rounded, color: Colors.blueAccent),
              onPressed: _fetchLatestFrame,
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}:${time.second.toString().padLeft(2, '0')}';
  }
}
