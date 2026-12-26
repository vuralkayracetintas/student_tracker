# Yayın derlemesi

[Karar 44](DECISIONS.md) ve [kabul](ROADMAP.md) uyarınca iOS ve Android yayın ayarları. Mağazaya yükleme bu belgenin kapsamında değildir.

| Alan | Değer |
|---|---|
| Kimlik | `com.vkcode.lessonbook`. Mağazaya ilk yüklemeden sonra değiştirilemez. |
| iOS ana ekran aracı | `com.vkcode.lessonbook.LessonWidgets` |
| iOS uygulama grubu | `group.com.vkcode.lessonbook` |
| Görünen ad | Ders Defteri, geçici |
| Sürüm | `apps/mobile/pubspec.yaml` içindeki `version`. Her yüklemede `+` sonrasındaki sayı artar. |

Kimlik değiştiği için eski geliştirme kurulumları ayrı uygulama olarak kalır. Test cihazından eskisini elle kaldır.

## Derleme

`apps/mobile` içinde çalıştır. `DD_API_URL` HTTPS olmalıdır. Verilmezse derleme uyarmaz, uygulama hiçbir sunucuya bağlanamaz. `--no-pub` kullanma, debug eklentileri Android yayın derlemesini bozar.

```sh
export DD_API_URL=https://api.example.test/api/v1
flutter build appbundle --release --dart-define=DD_API_URL="$DD_API_URL"
flutter build ios --release --no-codesign --dart-define=DD_API_URL="$DD_API_URL"
```

Android yayın derlemesinin denetim adımı Java 21 veya üstünü ister. `flutter doctor -v` Java 17 gösteriyorsa derleme `removeLast` hatasıyla durur. Yalnız o kabuk için Android Studio'nun Java'sını kullan:

```sh
export GRADLE_OPTS='-Dorg.gradle.java.home=/Applications/Android\ Studio.app/Contents/jbr/Contents/Home'
```

## Android imzası

Yayın derlemesi debug anahtarını hiç kullanmaz. `android/key.properties` yoksa çıktı imzasızdır, telefona kurulamaz ve mağaza kabul etmez. Dosya eksik doldurulmuşsa derleme durur. Dosya ve anahtar Git dışında tutulur.

Kalıcı yükleme anahtarı henüz oluşturulmadı. Zamanı gelince anahtarı depo dışında oluştur:

```sh
keytool -genkeypair -v -keystore ~/lessonbook-upload.jks -alias upload -keyalg RSA -keysize 2048 -validity 10000
```

`apps/mobile/android/key.properties` içeriği:

```properties
storeFile=/tam/yol/lessonbook-upload.jks
storePassword=…
keyAlias=upload
keyPassword=…
```

Anahtarı ve parolayı iki ayrı güvenli yerde yedekle. Kaybolursa Google Play'den yükleme anahtarının sıfırlanması istenir.

## iOS imzası

Derleme şimdilik `--no-codesign` ile alınır. İmzalı derleme, kimlikleri ve uygulama grubunu Apple geliştirici hesabına kaydedebilir. Bu yüzden ürün sahibinin onayı olmadan `--no-codesign` seçeneğini kaldırma.

## Mağazaya yüklemeden önce

- [ ] Uygulama simgesi. Şu an Flutter logosu. Ürün sahibi verecek.
- [ ] Kalıcı ad ve mağazada uygunluğu.
- [ ] Android yükleme anahtarı, Apple kaydı ve dağıtım imzası.
- [ ] Barındırma, HTTPS adresli API, panelin erişim sınırı ve gerçek e-posta teslimi.
- [ ] Gizlilik politikası, mağaza veri formları ve şifreleme beyanı. [Gizlilik dosyası](../apps/mobile/ios/Runner/PrivacyInfo.xcprivacy) yalnız `UserDefaults` kullanımını bildirir, toplanan verileri içermez.
