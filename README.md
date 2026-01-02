# OpenAlfred - Güvenlik Kamerası Uygulaması

Modern, ücretsiz ve kolay kullanımlı bir güvenlik kamerası çözümü.

## 🚀 Özellikler

- **📱 Kamera Modu**: Telefonunuzu güvenlik kamerası olarak kullanın
- **👁️ İzleyici Modu**: Uzaktan canlı görüntü izleyin
- **☁️ Firebase Entegrasyonu**: Görüntüler bulutta güvenle saklanır
- **🔒 Şifreli Erişim**: Oda adı ve şifre ile güvenli eşleştirme
- **🤖 AI Desteği (Yakında)**: Gemini ile insan algılama ve bildirim

## 📋 Kurulum

### 1. Bağımlılıkları Yükle
```bash
flutter pub get
```

### 2. Firebase Yapılandırması

1. [Firebase Console](https://console.firebase.google.com/) üzerinden yeni proje oluşturun
2. Android uygulaması ekleyin (paket adı: `com.openalfred.app`)
3. `google-services.json` dosyasını indirin
4. Dosyayı `android/app/` klasörüne kopyalayın

### 3. Firebase Storage Kuralları

Test aşaması için Storage kurallarını şu şekilde ayarlayın:
```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /{allPaths=**} {
      allow read, write: if true;
    }
  }
}
```

⚠️ **Uyarı**: Üretim ortamında bu kuralları güvenlik gereksinimlerinize göre güncelleyin!

### 4. Firebase Kodlarını Aktif Et

`lib/services/firebase_service.dart` dosyasındaki yorum satırlarını kaldırın:
- Firebase import satırlarını aktif edin
- `_storage` değişkenini aktif edin
- `uploadFrame` ve `getLatestFrame` metodlarındaki gerçek Firebase kodlarını aktif edin

`lib/main.dart` dosyasında:
- `Firebase.initializeApp()` satırını aktif edin

`android/app/build.gradle` dosyasında:
- `com.google.gms.google-services` plugin'ini aktif edin
- Firebase dependencies'leri aktif edin

### 5. Çalıştır
```bash
flutter run
```

## 📱 Kullanım

1. Uygulama açıldığında **Oda Adı** ve **Şifre** girin
2. Mod seçin:
   - **Kamera Olarak Kullan**: Fotoğraf çekmeye başlar
   - **İzleyici Olarak Kullan**: Canlı görüntüyü izler

## 🗂️ Proje Yapısı

```
openalfred/
├── lib/
│   ├── main.dart                 # Uygulama giriş noktası
│   ├── screens/
│   │   ├── login_screen.dart     # Giriş ekranı
│   │   ├── mode_selection_screen.dart  # Mod seçimi
│   │   ├── camera_screen.dart    # Kamera modu
│   │   └── viewer_screen.dart    # İzleyici modu
│   └── services/
│       └── firebase_service.dart # Firebase işlemleri
├── android/
│   └── app/
│       ├── src/main/
│       │   └── AndroidManifest.xml
│       ├── build.gradle
│       └── google-services.json  # (Firebase'den indirilecek)
└── pubspec.yaml
```

## 🔮 Gelecek Özellikler

- [ ] Gemini AI ile insan algılama
- [ ] Push bildirimleri
- [ ] Hareket algılama
- [ ] Video kayıt modu
- [ ] iOS desteği

## 📄 Lisans

Bu proje açık kaynaklıdır ve kişisel kullanım için ücretsizdir.

---

Made with ❤️ using Flutter & Firebase
