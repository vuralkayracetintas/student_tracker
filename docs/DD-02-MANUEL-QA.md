# DD-02 · D01 manuel doğrulama rehberi

**Hedef** · `main` / `9ddefef` · [Kabul ölçütleri](DD-02-TEKNIK-PLAN.md) · [Bağımsız raporlar](STATUS.md)

**21 Aralık 2026 · [Karar 16](DECISIONS.md)** · DD-02 için yalnız 1 ve 2 numaralı bölümler geçerli. 3A ve 3B adımlarını ve formdaki sesli test satırlarını tüm geliştirmeler bittikten sonraki [yayın öncesi son QA](ROADMAP.md) için sakla. O aşamada aşağıdaki DD-02 sürümü yerine güncel yayın adayını ve onun cihaz kurulumunu kullan.

| Kontrol | Gereken ortam | Saklanacak kanıt |
|---|---|---|
| 1 · Canlı Figma | Mac, tarayıcı, iPhone 17e simülatörü | İki tema için uygulama ve canlı Figma görüntüleri, ölçüler ve farklar |
| 2 · iOS yeniden deneme | Device Hub'da elle etkileşim veya fiziksel iPhone | Hata → iki hızlı dokunuş → yükleme → dolu ekran kaydı ve gözlem |
| 3A · VoiceOver | Fiziksel iPhone, ses çıkışı | İngilizce ve Türkçe cihaz dili için ayrı dinleme notları |
| 3B · TalkBack | Sesli Android emülatörü veya telefon | Cihaz dili, okunan ifade, telaffuz ve odak sayısı |

## Hazırlık · Mac Terminal, zsh

Projenin kökünde bir Terminal aç. Aşağıdaki komutları aynı sekmede sırayla çalıştır. Yeni sekme açarsan ilgili değişkenleri tekrar tanımla. Kanıtlar depo dışında, her çalışma için ayrı klasörde saklanır. Kişisel bildirimleri, hesap bilgilerini ve cihaz kimliklerini paylaşma.

```zsh
cd "$(git rev-parse --show-toplevel)/apps/mobile"
git status --short --branch
git rev-parse --short HEAD
git status --short -uall -- .
{ find lib test assets/fonts -type f; printf '%s\n' pubspec.yaml pubspec.lock l10n.yaml ios/Runner/Info.plist; } | LC_ALL=C sort | xargs shasum -a 256 | shasum -a 256
xcodebuild -version
flutter --version
QA_DIR="$(mktemp -d "$HOME/DD-02-QA.XXXXXX")"
echo "$QA_DIR"
```

Beklenen dal `main`, commit `9ddefef`. Mobil dizinin durum komutu boş dönmeli. Rehber veya STATUS değişiklikleri mobil özete girmez. 24 dosyanın beklenen SHA-256 değeri aşağıda. Uyuşmazlık varsa bu sürüm adına sonuç verme.

```text
07bd57cd9d02109c1918925d360afaa6f662e5164d29c18435ebf44e3089e2fa
```

Komutlar mevcut Flutter bağımlılıklarını ve debug derlemesini kullanır. `DD_SCENARIO` yalnız debug modunda etkilidir. Senaryo değişince yeni `flutter run` çalıştır. Kurulum veya imza engeli çıkarsa hata özetini kaydet. Kaynak, paket, imza veya uygulama kimliği değiştirme.

## 1 · Canlı Figma karşılaştırması

### 1.1 Hedefi aç

Bu Mac'te Xcode 27.3 ve iOS 27.0 yüklü. [Xcode 27'de simülatörün arayüzü Device Hub](https://docs.flutter.dev/platform-integration/ios/setup). Manuel kullanım için `idb`, `cliclick`, Chrome uzaktan hata ayıklama veya Figma MCP gerekmez. Kurulu iPhone 17e profilinin 1170 × 2532 piksel ekranı 3× ölçekte 390 × 844 mantıksal birim verir.

```zsh
xcrun simctl list devices available
SIM_ID="$(xcrun simctl list devices available | awk '/^-- /{ios=($0=="-- iOS 27.0 --")} ios && $1=="iPhone" && $2=="17e" {gsub(/[()]/,"",$3); print $3; exit}')"
echo "$SIM_ID"
```

Kimlik boşsa listeden doğru iPhone 17e satırını bulup `read -r SIM_ID` çalıştır ve kimliği parantezsiz yapıştır. Hedef yoksa farklı ölçüdeki ekranı 390 × 844 olarak kaydetme. Cihazın başlangıçta açık mı kapalı mı olduğunu not et.

```zsh
open -a DeviceHub
xcrun simctl bootstatus "$SIM_ID" -b
flutter devices
ORIGINAL_THEME="$(xcrun simctl ui "$SIM_ID" appearance)"
echo "$ORIGINAL_THEME"
xcrun simctl ui "$SIM_ID" content_size
```

Device Hub'da iPhone 17e penceresini seç. Açılmazsa `open "$(xcode-select -p)/../Applications/DeviceHub.app"` komutunu dene. Dikey ekran, standart ekran yakınlaştırma ve varsayılan yazı boyutu kullan. Farklı ayarları kaydet. Görüntü alınabiliyor ama pencereyle etkileşilemiyorsa görsel karşılaştırmayı sürdür, dokunmayı ayrıca değerlendir.

### 1.2 İki temayı ayrı kaydet

1. Tarayıcıda [açık 3:9](https://www.figma.com/design/HEhelYN42QVaBDyLn6AS5p?node-id=3-9) ve [koyu 3:319](https://www.figma.com/design/HEhelYN42QVaBDyLn6AS5p?node-id=3-319) çerçevelerini aç. İkisinde de D01'in dolu görünümünü ve 390 × 844 ölçüsünü kontrol et. Erişim yoksa yerel konsepti canlı referans sayma.
2. Aşağıdaki komutlarla uygulamayı aç. `--no-resident` ile komut bitince uygulama simülatörde açık kalır.

```zsh
xcrun simctl ui "$SIM_ID" appearance light
flutter run --debug --no-pub --no-resident -d "$SIM_ID" --dart-define=DD_SCENARIO=full
```

3. “Merhaba, Deniz”, 3 ders, 12 öğrenci, 18 haftalık ders ve 14.00 Elif Yılmaz göründüğünde ekranın başında kal. Tarih cihazın gününe göre değişir. Açık temayı kaydet ve koyu temaya geç.

```zsh
xcrun simctl io "$SIM_ID" screenshot "$QA_DIR/d01-acik.png"
xcrun simctl ui "$SIM_ID" appearance dark
```

4. Koyu tema göründüğünde ikinci görüntüyü al. Her iki dosyada da 1170 × 2532 beklenir. Orijinalleri sakla. Aşağıdaki komutlar karşılaştırma için ayrı 390 × 844 kopyalar üretir. Boyut farklıysa yeniden ölçekleyerek eşleşme iddia etme.

```zsh
xcrun simctl io "$SIM_ID" screenshot "$QA_DIR/d01-koyu.png"
sips -g pixelWidth -g pixelHeight "$QA_DIR"/d01-*.png
```

```zsh
for tema in acik koyu; do
  sips -Z 844 "$QA_DIR/d01-$tema.png" --out "$QA_DIR/karsilastirma-$tema.png"
done
open "$QA_DIR"
```

5. Figma'da her çerçeveyi ayrı aç. Aynı görüntüleme boyutunda yan yana incele. Mac'te ⇧⌘4 ile yalnız ilgili alanı kaydet. Görüntüleri kanıt klasörüne `figma-acik.png` ve `figma-koyu.png` olarak taşı. Tarayıcının yakınlaştırması farklıysa ölçüleri Figma panelinden kontrol et.

**Beklenen** · Her temada tarih etiketi, iki satırlı başlık, dalgalı program kartı ve kitap, iki özet kartı, sıradaki ders ve güvenli alanları karşılaştır. Menü sırası ev, kişiler, artı, takvim, cüzdan olmalı. Ev seçili, kapsül açık temada koyu, koyu temada açık olmalı. Yazılar kesilmemeli, son kart menü altında erişilemez kalmamalı.

**Kanıt** · Tema başına uygulama ve Figma görüntüsünü eşleştir. Kart genişlikleri için teknik plandaki 358, 350 ve menüdeki 350 birimi referans al. Her farkı bölge, beklenen, gözlenen ve etkisiyle yaz. Kitap ve çizgiler yaklaşık çizimlerdir. Sistem simgelerini ve değişken tarih içeriğini yerleşim farklarından ayır. Referans değişmişse kontrol tarihini ve yeni durumu belirt.

## 2 · iOS gerçek hızlı çift dokunma

1. **VoiceOver kapalı** olsun. Açıkken çift dokunma tek erişilebilirlik eylemini etkinleştirebilir. Simülatörde aşağıdaki komutu çalıştır. Fiziksel iPhone kullanıyorsan bölüm 3A'daki hazırlıktan sonra oradaki `full` değerini `retry` yap.

```zsh
flutter run --debug --no-pub --no-resident -d "$SIM_ID" --dart-define=DD_SCENARIO=retry
```

2. İlk yüklemeden sonra “Program yüklenemedi.” ve “Yeniden dene” görünmeli. İlk hata senaryonun beklenen parçası. Hata ekranı gelmeden dokunma. Simülatörde kaydı başlat.

```zsh
xcrun simctl io "$SIM_ID" recordVideo "$QA_DIR/ios-retry.mov"
```

3. Device Hub penceresini öne al. “Yeniden dene” üzerine fare veya izleme dörtgeniyle aynı noktaya hızla iki kez tıkla. Telefonda parmağınla iki kez dokun. Yükleme bitene kadar bekle. Simülatör kaydını Terminal'de Control+C ile durdur. Telefonda iOS ekran kaydını kullan.
4. İlk deneme kaçtıysa `flutter run` komutunu yeniden çalıştır. Kayda farklı dosya adı ver. Sahte veri kaynağı her yeni çalıştırmada yalnız ilk isteği hata ile sonuçlandırır.

**Beklenen** · Çift dokunuştan sonra tek görünür “Program yükleniyor…” geçişi ve dolu ekran. Beklerken düğme tekrar kullanılamamalı. Yaklaşık 450 ms süren yükleme kısa görünebilir. Tekrarlayan yükleme, ikinci hata veya çökme olmamalı.

**Kanıt** · Videoya ek olarak giriş yöntemini, iki dokunuşun yapıldığını, görülen yükleme sayısını ve son durumu yaz. Ekran kaydı dokunuşları göstermeyebilir. Görüntüden repository çağrı sayısını kesinleştirme. İstersen aşağıdaki BLoC testini **ayrı otomatik kanıt** olarak çalıştır. İlk hata dahil toplam iki çağrıyı sınar, manuel etkileşimin yerini tutmaz.

```zsh
flutter test --no-pub test/dashboard_bloc_test.dart --plain-name 'ignores concurrent requests'
```

## 3A · Yayın öncesi son QA · VoiceOver, fiziksel iPhone

[Apple sesli VoiceOver sınaması için fiziksel cihaz istiyor](https://developer.apple.com/documentation/accessibility/performing-accessibility-testing-for-your-app). Mac VoiceOver, simülatör ekran görüntüsü ve erişilebilirlik ağacı iPhone sesini kanıtlamaz. Telefon yoksa iki iOS satırını engellendi olarak bırak ve TalkBack'e geç.

1. Test iPhone'unu USB ile bağla, kilidini aç. Güven ilişkisi, geliştirici modu ve mevcut imzalama hazır olmalı. [Flutter cihaz hazırlığı](https://docs.flutter.dev/platform-integration/ios/setup) bölümüne bak. Mevcut yapılandırmayla çalışmıyorsa engeli kaydet.
2. İlk cihaz dilini ve VoiceOver ayarlarını not et. Ayarlar → Erişilebilirlik → Erişilebilirlik Kestirmesi içinde VoiceOver seçiliyse yan düğmeye üç basarak çıkabileceğini doğrula. Alternatif olarak Ayarlar'dan kapatmayı öğren. [VoiceOver hareketleri](https://support.apple.com/tr-tr/guide/iphone/iph3e2e415f/ios) açıkken tek dokunuş seçer, çift dokunuş etkinleştirir.
3. Ayarlar → Genel → Dil ve Bölge bölümünde cihazın birincil dilini önce İngilizce yap. Terminal'de fiziksel telefon kimliğini seç. `read` satırını ayrı çalıştır, kimliği yapıştırıp Enter'a bas.

```zsh
flutter devices
read -r IPHONE_ID
```

```zsh
flutter run --debug --no-pub -d "$IPHONE_ID" --dart-define=DD_SCENARIO=full
```

4. Dolu ekran açılınca Ayarlar → Erişilebilirlik → VoiceOver'ı aç ve uygulamaya dön. Sistem sesini duyabildiğini doğrula. Konuşma sesi ve varsa otomatik dil algılama ayarını not et. İlk denemede sesi elle Türkçeye zorlamadan dinle.
5. Tek parmakla sağa kaydırarak program kartına gel. Konuşmanın bitmesini bekle. Bir kez daha sağa kaydır. Başlık ve sayı ayrılıyor mu, tekrarlanıyor mu, “3” hangi dilde söyleniyor, yaz.
6. VoiceOver'ı kapat, Terminal'de `q` ile çalıştırmayı sonlandır. Settings → General → Language & Region üzerinden cihaz dilini Türkçe yap. Aynı `flutter run` komutunu ve dinlemeyi tekrarla. Dil değişiminden sonra telefon bağlantısı yenilenirse kimliği tekrar kontrol et.

**Beklenen** · Her iki cihaz dilinde de “Bugünkü program, üç ders” Türkçe, tek odakta ve bir kez okunur. Kısa bir duraklama iki ayrı odak anlamına gelmez. Sonraki kaydırma farklı öğeye geçer.

**Kanıt** · `en` ve `tr` için ayrı ayrı cihaz modeli, iOS sürümü, ses ayarı, duyulan ifade, telaffuz dili, odak ve tekrar sayısını yaz. İngilizce ses duyulursa N1-a gözlemi olarak bildir. Sebebini peşinen Xcode ayarlarına bağlama. Ses çıkışı yoksa engellendi olarak kaydet. Dinleme notu yeterli, kişisel ses kaydı paylaşma.

## 3B · Yayın öncesi son QA · Android TalkBack

1. Bu Mac'te Android SDK araçları kabuk yolunda bulunmadığından tam yolları kullan. Aşağıdaki emülatör zaten açıksa ikinci kez başlatma. **Ayrı bir Terminal sekmesinde** çalıştır ve açık bırak. Fiziksel Android telefonda bu adımı atla.

```zsh
"$HOME/Library/Android/sdk/emulator/emulator" -avd Medium_Phone_API_37.0
```

2. Ana sekmede Android ana ekranının gelmesini bekle. `adb` satırında durum `device` olmalı. `read` satırında görünen Android kimliğini gir. Örneğin `emulator-5554` olabilir.

```zsh
ADB="$HOME/Library/Android/sdk/platform-tools/adb"
"$ADB" devices -l
flutter devices
read -r ANDROID_ID
```

```zsh
"$ADB" -s "$ANDROID_ID" shell getprop ro.build.version.release
flutter run --debug --no-pub -d "$ANDROID_ID" --dart-define=DD_SCENARIO=full
```

3. Cihazın dilini not et. Önceki QA ile karşılaştırmak için mümkünse `en-US` kullan. Ayarlar → Erişilebilirlik → TalkBack bölümünde kapatma yolunu kontrol edip TalkBack'i aç. Öğretici varsa tamamla veya kapat. Önce sistem öğelerinden birini dinle. Servis yoksa veya ekran sessizse sesli fiziksel Android cihaz kullan ya da engeli kaydet.
4. D01'e dön. [Android erişilebilirlik testi](https://developer.android.com/guide/topics/ui/accessibility/testing) uyarınca sağa kısa kaydırmalarla ilerle. Emülatörde fareyi basılı tutup hızla sağa sürükle ve bırak. Program kartı okunduktan sonra bir kez daha sağa kaydır.

**Beklenen** · “Bugünkü program, üç ders” Türkçe, tek odakta ve tekrarsız duyulur. Sonraki hareket yeni öğeye geçer. **Kanıt** · Android sürümü, cihaz veya emülatör, sistem dili, ses motoru biliniyorsa adı, duyulan ifade, dil, odak ve tekrar sayısı. Ekrandaki konuşma metni tek başına ses kanıtı sağlamaz.

## Testi bitir ve sonuçları ilet

Aktif `flutter run` oturumunu `q` ile bitir. Yalnız test için değiştirdiğin ayarları, ekran okuyucuları ve cihaz dilini önceki durumlarına getir. Başlangıçta kapalı olup senin açtığın emülatörü kapat. Simülatör açıksa önce görünümü geri yükle. Yalnız sen açtıysan ardından `xcrun simctl shutdown "$SIM_ID"` çalıştır.

```zsh
case "$ORIGINAL_THEME" in
  light|dark) xcrun simctl ui "$SIM_ID" appearance "$ORIGINAL_THEME" ;;
esac
git status --short -uall -- .
```

Mobil dizinde yeni fark varsa silme veya geri alma. Sonuçla birlikte bildir.

### Manuel kayıt formu

Bu bloğu kopyalayıp doldur. Her satır için **Geçti / Bulgu var / Engellendi / Bekliyor** seç. Gerçekten çalıştırılan kontrolleri ve erişilemeyenleri ayır. Önceki Claude Code ve Antigravity sonuçlarını bu forma taşıma.

```text
DD-02 · Manuel kullanıcı doğrulaması · main / 9ddefef
Tarih, cihazlar, işletim sistemleri ve mobil SHA-256 eşleşmesi =
1A Açık 3:9 | durum, ölçü, farklar, görseller =
1B Koyu 3:319 | durum, ölçü, farklar, görseller =
2 iOS retry | durum, giriş yöntemi, yükleme sayısı, son ekran, video =
3A VoiceOver en | durum, ses ayarı, duyulan ifade, dil, odak/tekrar =
3A VoiceOver tr | durum, ses ayarı, duyulan ifade, dil, odak/tekrar =
3B TalkBack | durum, sistem dili, duyulan ifade, dil, odak/tekrar =
Engel veya tekrarlama adımları =
Varsa ayrıca çalıştırılan otomatik test =
```

**Sonraki adım · Codex için istem**

```text
DD-02 main / 9ddefef için eklediğim manuel formu ve kanıtları teknik planla
karşılaştır. Manuel kullanıcı sonuçlarını, varsa otomatik testi ve önceki
bağımsız raporları ayrı kaydet. Eksikleri ve kapanış önerini bildir.
Açık zorunlu kontrol veya eksik kapanış onayı varsa DONE verme.
Kod değiştirme, stage, commit veya push yapma. DD-03'e geçme.
```
