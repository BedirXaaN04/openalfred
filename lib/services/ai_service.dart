import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

/// Google AI Studio (Gemini) entegrasyonu için servis sınıfı
class AiService {
  // TODO: Google AI Studio'dan aldığınız API anahtarını buraya ekleyin
  static const String _apiKey = 'AIzaSyAuhd3DOTHdrMx8YOEjS0hU1Ax5tMOju68';
  
  // Gemini Pro Vision modeli - Görüntü analizi için
  static final GenerativeModel _model = GenerativeModel(
    model: 'gemini-1.5-flash',
    apiKey: _apiKey,
  );

  /// Görüntüde bir insan olup olmadığını analiz eder
  /// 
  /// [imageBytes] - Analiz edilecek resmin byte verisi
  /// 
  /// İnsan bulunursa true, bulunmazsa veya hata oluşursa false döner
  static Future<bool> detectHuman(Uint8List imageBytes) async {
    try {
      debugPrint('🤖 AI: Görüntü analiz ediliyor...');

      final content = [
        Content.multi([
          DataPart('image/jpeg', imageBytes),
          TextPart('Bu görüntüde bir insan figürü var mı? Sadece "EVET" veya "HAYIR" cevabı ver.'),
        ])
      ];

      final response = await _model.generateContent(content);
      final text = response.text?.toUpperCase() ?? '';

      debugPrint('🤖 AI Cevabı: $text');

      if (text.contains('EVET')) {
        debugPrint('🚨 UYARI: İnsan figürü tespit edildi!');
        return true;
      }

      return false; 
    } catch (e) {
      debugPrint('❌ AI Analiz hatası: $e');
      return false;
    }
  }

  /// Görüntü hakkında kısa bir özet/açıklama alır
  static Future<String> getImageDescription(Uint8List imageBytes) async {
    try {
      final content = [
        Content.multi([
          DataPart('image/jpeg', imageBytes),
          TextPart('Bu görüntüde ne görüyorsun? Tek bir kısa cümle ile özetle.'),
        ])
      ];

      final response = await _model.generateContent(content);
      return response.text ?? 'Açıklama alınamadı.';
    } catch (e) {
      return 'Hata: $e';
    }
  }
}
