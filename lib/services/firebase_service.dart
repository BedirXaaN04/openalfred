import 'dart:typed_data';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:camera/camera.dart';

/// Firebase işlemlerini yöneten servis sınıfı (Firestore üzerinden)
class FirebaseService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Fotoğraf karesini Firestore'a yükler (Base64 formatında)
  static Future<bool> uploadFrame({
    required XFile imageFile,
    required String roomName,
  }) async {
    try {
      final String safeRoomName = _sanitizeRoomName(roomName);
      
      // Görüntüyü oku ve Base64'e çevir
      final Uint8List bytes = await imageFile.readAsBytes();
      final String base64Image = base64Encode(bytes);

      debugPrint('📤 Firestore\'a yükleniyor (Base64): $safeRoomName');

      // Firestore üzerinde oda dokümanını güncelle
      await _firestore.collection('rooms').doc(safeRoomName).set({
        'last_frame': base64Image,
        'updated_at': FieldValue.serverTimestamp(),
        'room_name': roomName,
      }, SetOptions(merge: true));
      
      debugPrint('✅ Firestore yükleme başarılı: $safeRoomName');
      return true;
    } catch (e) {
      debugPrint('❌ Firestore yükleme hatası: $e');
      return false;
    }
  }

  /// Firestore'dan en son fotoğraf karesini indirir
  static Future<Uint8List?> getLatestFrame({
    required String roomName,
  }) async {
    try {
      final String safeRoomName = _sanitizeRoomName(roomName);
      
      final DocumentSnapshot doc = await _firestore.collection('rooms').doc(safeRoomName).get();
      
      if (doc.exists && doc.data() != null) {
        final Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        final String? base64Image = data['last_frame'];
        
        if (base64Image != null) {
          return base64Decode(base64Image);
        }
      }
      
      return null;
    } catch (e) {
      debugPrint('❌ Firestore indirme hatası: $e');
      return null;
    }
  }

  /// Oda adını güvenli formata dönüştürür
  static String _sanitizeRoomName(String roomName) {
    return roomName
        .toLowerCase()
        .trim()
        .replaceAll(RegExp(r'[^\w\s-]'), '')
        .replaceAll(RegExp(r'\s+'), '_');
  }

  /// Firebase bağlantı durumunu kontrol eder
  static Future<bool> checkConnection() async {
    try {
      await _firestore.collection('rooms').limit(1).get();
      return true;
    } catch (e) {
      return false;
    }
  }
}
