import 'package:flutter/material.dart';

/// Bildirim işlemlerini yöneten servis sınıfı (FCM için hazır)
class NotificationService {
  /// Bir olay tespit edildiğinde bildirim gönderir
  static Future<void> sendAlert({
    required String title,
    required String body,
    String? roomName,
  }) async {
    debugPrint('🔔 BİLDİRİM: $title - $body');
    
    // TODO: Firebase Cloud Messaging (FCM) entegrasyonu sonrası 
    // buraya gerçek bildirim gönderme kodu eklenecek
  }

  /// Uygulama içi uyarı mesajı gösterir
  static void showSnackBar(BuildContext context, String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }
}
