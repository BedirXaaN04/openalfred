# �️ OpenAlfred Profesyonel Kurulum Rehberi

Bu rehber, projenizi tam donanımlı bir güvenlik sistemine dönüştürmek için ihtiyacınız olan manuel adımları içerir.

## 1. Android Studio Kurulumu (GEREKLİ)
Kodları APK'ya dönüştürmek ve profesyonel mobil geliştirme yapmak için Android Studio şarttır.

👉 **İndirme Linki:** [Android Studio (Resmi Site)](https://developer.android.com/studio)

**Kurulum Adımları:**
1. Dosyayı indirin ve varsayılan ayarlarla kurun.
2. Android Studio'yu açın ve **"Welcome"** ekranında **More Actions** -> **SDK Manager**'a gidin.
3. **SDK Tools** sekmesinde **"Android SDK Command-line Tools (latest)"** seçeneğini işaretleyip **Apply** diyerek yükleyin.
4. Bu işlem bittikten sonra APK oluşturmak için terminalden `flutter build apk --release` komutunu kullanabilirsiniz.

---

## 2. FirebaseManuel Yapılandırma

### Adım 1: Proje ve Android Kaydı
1. [Firebase Console](https://console.firebase.google.com/)'a gidin ve `OpenAlfred` adlı projenizi oluşturun.
2. Android simgesine tıklayarak uygulamayı kaydedin. 
   - **Paket Adı:** `com.openalfred.app`
3. `google-services.json` dosyasını indirin ve şu konuma yerleştirin:
   `openalfred/android/app/google-services.json`

### Adım 2: Storage Ayarları
1. **Storage** sekmesine gidin ve aktif edin.
2. **Rules (Kurallar)** kısmına şu kodu yapıştırın (Herkesin test edebilmesi için):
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

### Adım 3: Kod Aktivasyonu (Kritik!)
Firebase kurulduktan sonra şu dosyalardaki yorum satırlarını (`//`) kaldırın:
- `lib/main.dart` -> `await Firebase.initializeApp();`
- `pubspec.yaml` -> Firebase paketlerinin başındaki `#` işaretlerini kaldırın.
- `android/app/build.gradle` -> En alttaki `apply plugin: 'com.google.gms.google-services'` satırını aktif edin.

---

## 🌟 Profesyonel Özellikler Notları
Uygulamamız şu an şunları destekliyor:
- **Yapay Zeka (Gemini):** Görüntüde insan tespit eder.
- **Düşük Gecikme:** 3 saniyede bir kare transferi.
- **Enerji Tasarrufu:** Arka plan batarya optimizasyonu hazır.
- **İki Yönlü Bildirim:** (Firebase Cloud Messaging ile yapılandırılabilir).
