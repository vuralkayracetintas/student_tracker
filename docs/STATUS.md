# İş devri

- **DD-02 · DONE · 21 Aralık 2026** · Kullanıcı mevcut doğrulama sonuçlarını kabul etti ve D01 “Öğretmenin günü” tesliminin kapatılmasını onayladı. D59 kapsam dışı kaldı. DD-03 başlamadı.
- **Geçerli düzen** · [Karar 15 ve 17](DECISIONS.md) ile [AI iş akışı](AI_WORKFLOW.md) geçerli. Codex onaylı işi yürütür. Claude Code bağımsız inceleme, Antigravity bağımsız QA yapar. Önceki sohbeti veya bir Codex istemini yeniden göndermek gerekmez.
- **Sıradaki adım** · Kullanıcı onayıyla DD-03 teknik planlamasına geçilebilir. Kodlama veya Git işlemi için onay verilmedi.

## Karar 17 · Otonom geliştirme ve oturum yönetimi · 21 Aralık 2026

DD-02 kapanış belgeleri `8942f65` ve `c60a9be` ile yayımlandı. Bu düzenlemenin başlangıcı `main` / `c60a9be`. Kullanıcı çalışma düzenini onayladı. Aynı oturumda kısa yanıtlar yeterli. Yeni oturumda bu özeti ve Git durumunu doğrula. Yalnız gereken harici inceleme veya QA için istem hazırla.

**Kapsam ve kontrol** · `AGENTS.md`, `CLAUDE.md`, `BASLA.md` ve `docs/` altında `AI_WORKFLOW.md`, `DECISIONS.md`, `PROMPTS.md`, `DD-02-MANUEL-QA.md`, `STATUS.md`. Basit belge değişikliği kapsamında talimat tutarlılığı, yerel bağlantılar ve Git farkı kontrol edildi. Uygulama davranışı değişmediği için uygulama testleri, bağımsız kod incelemesi ve cihaz QA tekrarlanmadı.

## DD-02 · Kapanış kaydı · 21 Aralık 2026

**Kabul edilen sürüm** · `main` üzerinde `bcddc84..9ddefef`. Kapanışta [teknik plan](DD-02-TEKNIK-PLAN.md) kapsamındaki 24 mobil dosyanın SHA-256 özeti yeniden hesaplandı ve incelenen sürümle eşleşti (`07bd57cd9d02109c1918925d360afaa6f662e5164d29c18435ebf44e3089e2fa`). Uygulama kodu değişmedi. Bu turda yalnız belge ve sürüm kontrolleri yapıldı.

| Kaynak | Kapanışa esas alınan kanıt |
|---|---|
| Codex | Önceki Flutter analizi temiz, 47/47 test geçti. Eş zamanlı istekleri kapsayan üç BLoC testi ayrıca tekrarlandı ve geçti. Canlı Figma karşılaştırmasında iki temada küçük çizim ve boşluk farkları görüldü. |
| Claude Code | N1 iOS dil bildirimi incelemesi kapandı. Yeni kabul engeli bildirilmedi. |
| Antigravity | Önceki regresyon ve iOS paket kontrolleri aşağıda kayıtlı. Son ortam kontrolünde canlı Figma, iOS çift dokunma ve sesli dinleme engellendi. Bu üç kontrol bağımsız QA başarısı sayılmadı. |
| Kullanıcı | Açık ve koyu görünümü, iOS yeniden deneme gözlemlerini ve mevcut kanıtları bu teslim için yeterli kabul etti. Çift tıklama videosu yok. İstek sayısı BLoC testinde doğrulandı. |

Aşağıdaki tarihli ara kayıtlarda yer alan bekleme ve ortam engelleri ilgili değerlendirme anını gösterir.

## DD-02 · Sesli erişilebilirlik kararı · 21 Aralık 2026

Kullanıcı [karar 16](DECISIONS.md) ile fiziksel iPhone VoiceOver (`en`, `tr`) ve Android TalkBack dinlemelerini tüm geliştirmeler bittikten sonraki [yayın öncesi son QA listesine](ROADMAP.md) taşıdı. Bu kontroller çalıştırılmadı ve DD-02 kapanışını bekletmiyor. N1-a için yanlış dilde okuma olasılığı o aşamada değerlendirilecek. Bu karar önceki bağımsız QA sonuçlarını değiştirmez.

## DD-02 · Manuel doğrulama sonuçları · 21 Aralık 2026

**Kullanıcı · Açık tema** · Paylaşılan dolu ekran görüntüsünde kullanıcı ana sayfayı tasarıma benzer buldu. Zil, alt menü ve ders kartı için yönlendirme D01 kapsamında yok. Tepki alınmaması mevcut planla uyumlu.

**Kullanıcı · Koyu tema** · Kullanıcı iPhone 17e'de gösterilen koyu ana sayfa görünümünü onayladı. Sesli erişilebilirlik kontrolleri henüz yapılmadı.

**Codex · iOS test hazırlığı** · `main` / `9ddefef` üzerinde mevcut iPhone 17 oturumu korunarak iPhone 17e (iOS 27.0) simülatöründe `flutter run --debug --no-pub --no-resident -d "$SIM_ID" --dart-define=DD_SCENARIO=retry` çalıştırıldı. Ekran görüntüsünde “Program yüklenemedi.” ve “Yeniden dene” görüldü.

**Kullanıcı · iOS yeniden deneme** · İlk denemede tek tıklamayla ana sayfa açıldı. Hızlı çift tıklama için hazırlanan ikinci denemede kullanıcı ekranın tek seferde sorunsuz açıldığını bildirdi. Video alınmadı. Codex sonraki görüntüde hata ekranını gördü. Geçiş ve istek sayısı bu görüntüden doğrulanamıyor.

**Codex · Otomatik test** · `apps/mobile` içinde `flutter test --no-pub test/dashboard_bloc_test.dart --plain-name 'ignores concurrent requests' --reporter expanded` 3/3 geçti. Başarı, boş sonuç ve tekrar hata durumlarında ilk çağrı dahil iki çağrı beklentisi karşılandı. Bu sonuç BLoC düzeyindedir.

**Codex · Görsel karşılaştırma** · Aynı 24 dosyalı mobil özet doğrulandı. iPhone 17e'de `DD_SCENARIO=full` ile 1170 × 2532 görüntüler 390 × 844 ölçüsünde incelendi. Açık [3:9](https://www.figma.com/design/HEhelYN42QVaBDyLn6AS5p?node-id=3-9) Figma eklentisinden, koyu [3:319](https://www.figma.com/design/HEhelYN42QVaBDyLn6AS5p?node-id=3-319) eklenti kotası sonrası Brave üzerinden açıldı. İki temada da kart sırası, özetler, beş simge, seçili ev ve menü kontrastı referansla uyumlu. Kesilme veya örtüşme görülmedi. Kitap, alt çizgiler ve bazı simgelerin şekilleri farklı. Kartlar yaklaşık 3 birim aşağıda, alt menü yaklaşık 4 birim yukarıda. Tarih güncel güne bağlı. Bu karşılaştırma Antigravity sonucu veya kullanıcı kabulü olarak sayılmadı.

## DD-02 · Manuel kullanıcı doğrulaması · 20 Aralık 2026

**Yöntem onayı** · Kullanıcı `main` / `9ddefef` için [manuel doğrulamayı](DD-02-MANUEL-QA.md) seçti. O aşamada iki tema, iOS yeniden deneme, VoiceOver ve TalkBack için ayrı gözlemler ile açık kapanış onayı bekleniyordu.

**Codex · Rehber hazırlığı** · Mobil SHA-256 yeniden doğrulandı. Xcode 27.3, Device Hub, iPhone 17e simülatör profili (390 × 844) ve Android `Medium_Phone_API_37.0` hedefi bulundu. Bu Mac'te simülatör arayüzü Device Hub üzerinden açılabilir. Cihaz başlatılmadı, görsel, dokunma veya sesli kontrol yapılmadı. Rehberdeki zsh bloklarının sözdizimi kontrol edildi.

## DD-02 · Push sonrası durum · 20 Aralık 2026

**Codex** · Başlangıç `bcddc84`. Onaylanan dört commit (`9ae2c76`, `61afdda`, `afc793d`, `9ddefef`) GitHub'a gönderildi. Bu kontrolde `git rev-parse HEAD origin/main` ile `main` ve yerel `origin/main` aynı `9ddefef` sürümünde doğrulandı. Kayıt öncesinde çalışma ağacı ve indeks temizdi. `git diff --name-only bcddc84..HEAD -- apps/mobile` ile aşağıdaki 24 dosyalı kapsam birebir eşleşti. Yeniden hesaplanan SHA-256 `07bd57cd9d02109c1918925d360afaa6f662e5164d29c18435ebf44e3089e2fa`. Bu turda Flutter testleri veya cihaz kontrolleri tekrarlanmadı.

**Antigravity · 9ddefef** · Kullanıcının ilettiği son ortam kontrolünde üç senaryo da **engellendi**. Yeni bir uygulama hatası veya başarı sonucu bildirilmedi.

- Canlı Figma `3:9` ve `3:319` için Chrome DevToolsActivePort, Brave otomasyon bağlantısı ve Figma MCP yoktu.
- iOS `DD_SCENARIO=retry` gerçek hızlı çift dokunması için Simulator.app, idb ve cliclick yoktu.
- VoiceOver (`en` ve `tr`) ve TalkBack dinlemesi için grafik arayüz ve ses çıkışı yoktu. N1-a hâlâ doğrulanmamış bir olasılık.

**İlk değerlendirme** · Antigravity'nin erişimi olan bir ortamda üç kontrolü tamamlaması veya kullanıcının manuel doğrulama yapması önerildi. Kullanıcı sonrasında manuel yolu seçti. Manuel kanıtlar bağımsız QA raporu olarak kaydedilmez. Bu kayıt için stage, commit veya push yapılmadı.

## DD-02 · Commit öncesi inceleme · 24 dosya · 20 Aralık 2026

**Sürüm doğrulaması** · `main`, HEAD ve yerel `origin/main` aynı `bcddc84` commit'inde. Git indeksinde değişiklik yok. Codex, izlenmeyen dosyalar dahil iki kapsamı da yeniden hesapladı. İlk komut önceki 23 dosyayı, ikincisi `ios/Runner/Info.plist` dahil güncel teslimi doğrular. Çalışma dizini `apps/mobile/`.

| Kapsam | SHA-256 |
|---|---|
| 23 dosya · İncelenen içerik değişmedi | `064dadccc7c514aeb55379cf3df6cb034bd2a3691c547db928ecf2a2488c8ef2` |
| 24 dosya · N1 dahil | `07bd57cd9d02109c1918925d360afaa6f662e5164d29c18435ebf44e3089e2fa` |

```sh
{ find lib test assets/fonts -type f; printf '%s\n' pubspec.yaml pubspec.lock l10n.yaml; } | LC_ALL=C sort | xargs shasum -a 256 | shasum -a 256
{ find lib test assets/fonts -type f; printf '%s\n' pubspec.yaml pubspec.lock l10n.yaml ios/Runner/Info.plist; } | LC_ALL=C sort | xargs shasum -a 256 | shasum -a 256
```

### Claude Code · N1 fark incelemesi

Kullanıcının ilettiği salt okunur rapor iki özeti de doğruladı. **N1 kapandı.** Kaynak plist geçerli. Yalnız `CFBundleLocalizations = ["tr"]` eklendi. Bildirim Flutter'daki desteklenen dil ve seçili yerel ayarla uyumlu. Paket kimlikleri korundu. Yeni kabul engeli veya regresyon bildirilmedi. Claude Code derleme, analiz, Flutter testleri, sesli VoiceOver veya canlı Figma kontrolü yapmadı.

**N1-a · Low** · Xcode geliştirme bölgesi `en`, bilinen bölgeler `en` ve `Base`. Codex bu ayarları ve derlenmiş paketteki `CFBundleDevelopmentRegion = en` değerini doğruladı. VoiceOver'ın yanlış dil seçtiğine dair sesli kanıt yok. Görünür Türkçe metin ses dilini kanıtlamıyor. Bu nedenle proje ayarları ve semantik metinler korunuyor. Sorun tekrarlanırsa bölge ayarları ve semantik dil bilgisi incelenecek. N2 kapsamında ikinci dil eklenirse iOS dil listesi de güncellenecek.

### Antigravity · N1 paket ve cihaz doğrulaması

Kullanıcının 24 dosyalı sürüm için ilettiği bağımsız QA özeti alındı. Özette ayrıca hesaplanmış bir SHA-256 çıktısı yok.

- `flutter build ios --simulator --debug --no-pub` geçti. Kaynak ve derlenmiş plist için `plutil -lint` sonucu `OK`. Derlenmiş pakette `CFBundleLocalizations = ["tr"]` ve `CFBundleIdentifier = com.example.studentTracker` doğrulandı.
- iPhone 17, iOS 27.0, `AppleLanguages = (en)` simülatöründe dolu ekran Türkçe açıldı. “20 Aralık” ve “14.00” görüldü. Açık ve koyu temada çalışma zamanı hatası bildirilmedi. Bu raporda yeni bir Flutter analiz veya 47 test çalıştırması bildirilmedi.

### Açık kontroller ve kapanış kararı

| Kontrol | Antigravity ortam engeli | Beklenen kanıt |
|---|---|---|
| Bağımsız canlı Figma karşılaştırması | Chrome DevToolsActivePort eksik, Brave otomasyon bağlantısı yok | Dolu ekranı 390 × 844'te açık `3:9` ve koyu `3:319` ile karşılaştır. Kartları, yazıları, güvenli alanı ve beş simgeli menüyü iki tema için ayrı raporla. |
| iOS yeniden deneme | Simulator.app ve idb eksik | `DD_SCENARIO=retry` ile gerçek hızlı çift dokunuşun tek yüklemeyle dolu ekrana döndüğünü doğrula. |
| Sesli erişilebilirlik | Grafik arayüz ve ses çıkışı kullanılamadı | “Bugünkü program 3 ders” ifadesini iOS VoiceOver ile cihaz dili `en` ve `tr` iken ayrı ayrı, Android TalkBack ile de dinle. Okuma dilini ve tek seferde okunup okunmadığını kaydet. |

Bu engeller uygulama hatası olarak sınıflandırılmadı. [Teknik plandaki](DD-02-TEKNIK-PLAN.md) bağımsız görsel karşılaştırma eksik olduğu için bu aşamada DD-02 açık tutuldu. Diğer iki kontrol de beklemedeydi. Codex kapanışı ertelemeyi ve kullanıcı onayıyla ara commit almayı önerdi. Ara commit onayı eksik kontrolleri kapatmıyor, DD-03 veya push yetkisi vermiyordu.

**Codex · Bu değerlendirme** · `git status -sb -uall`, `git rev-parse HEAD origin/main`, indeks ve platform farkları, iki dosya özeti ve her iki plist kontrol edildi. HEAD'e göre iOS, macOS ve Android altında tek fark `ios/Runner/Info.plist` içindeki dil listesi. Mevcut derleme çıktısındaki dil listesi ve kimlik QA ile eşleşti. Bu tur yalnız `docs/STATUS.md` güncellendi. Uygulama değişmedi, derleme ve Flutter testleri yeniden çalıştırılmadı.

## DD-02 · Önceki 23 dosyalı sürüm ve N1 uygulama kaydı · 20 Aralık 2026

### Claude Code · 23 dosyalı sürüm

Ekli bağımsız tekrar incelemesi aynı 23 dosyalı özeti doğruladı. Salt okunur incelemede yeni kabul engeli, regresyon veya Critical, High, Medium bulgu yok. Claude Code analiz, test veya kod üretimi çalıştırmadı. Codex bulguları kod ve [D01 kabul ölçütleriyle](DD-02-TEKNIK-PLAN.md) karşılaştırdı.

| Bulgu | Codex değerlendirmesi |
|---|---|
| M1, M2, L3, L4 | Flutter Türkçe yerel ayarı, hatadan dönüş ve 15 saniye sınırı, tek program etiketi ve test kapsamı doğrulandı. Kapalı. Zaman aşımı alttaki işi iptal etmez. Gerçek API öncesi ele alınacak. |
| L1, L2, L6 | Pasif simgelerin görünümü ve bildirim noktasının anlamı ürün kararı bekliyor. Gün açılışta sabitleniyor. Debug dışında da sentetik dolu veri kullanılıyor. Gerçek veri entegrasyonundan önce son iki sınır yeniden değerlendirilecek. |
| L5, L7 | Optik boyut canlı Figma ile karşılaştırılamadı. Uzun tarihin sınırları, dar ekran ve büyük yazı geçti. Sabit güvenli alan paylarının çentiksiz cihazdaki görünümü ayrıca doğrulanmadı. |
| N1 · Low | Kaynak ve önceki iOS derlemesi Türkçe dil listesini içermiyordu. Aşağıdaki paket düzeltmesi yapıldı. Önceki paket için yanlış VoiceOver dili kanıtlanmadı. |
| N2 · Low | Türkçe tek dilde mevcut ders sayısı ve ortak öğrenci etiketi doğru. İkinci dil öncesi ICU çoğul biçimi, bağlama özel anahtarlar ve CI üretim kontrolü değerlendirilecek. Bu turda ARB ve CI değiştirilmedi. |

### Antigravity · 23 dosyalı sürüm

Kullanıcının bu sürüm için aktardığı bağımsız regresyon özeti değerlendirildi. Özette ayrıca hesaplanmış bir SHA-256 çıktısı yok. 19 dosyalı ilk sürümün sonuçları bu değerlendirmeye eklenmedi.

- `flutter analyze --no-pub` temiz. `flutter test --no-pub --reporter expanded` 47/47 geçti. Türkçe, StateError, zaman aşımı, geç yanıt, kapanış, birleşik etiket, pasif öğeler, debug dışı senaryo, font manifesti ve 5 × 2 × 3 matris dahil.
- İngilizce sistemde (iOS `en`, Android `en-US`) Türkçe arayüz, “20 Aralık” ve “14.00” doğrulandı. Android UI Automator çıktısında “Bugünkü program” ve “3 ders” aynı düğümde. Pasif Türkçe öğelerde `clickable=false` ve `enabled=false` görüldü.
- iPhone 17, iOS 27.0 · `slow` yüklemesinde açık → koyu geçişi isteği korudu. `empty` iki temada özetleri, `finished` iki temada 3 ders sayısını korudu.
- Android Medium Phone API 37 · Dolu görünüm iki temada, `retry` gerçek hızlı çift dokunuşla tek yüklemede toparlanma, `finished`, koyu temada %200 yazı ve 320 × 568 geçti. Açılış sonrası PID 2467 için 0 kare atlama ve 0 Flutter hatası bildirildi. QA, debug soğuk açılışındaki kare atlamalarını ve System UI uyarısını emülatörün yazılımsal çizimine bağladı. Fiziksel cihaz performansı ölçülmedi.

**Ortam engelleri** · Canlı Figma `3:9` ve `3:319` karşılaştırması Chrome DevToolsActivePort eksikliği nedeniyle yapılamadı. Ses kapalı, grafik arayüzsüz ortamda TalkBack ve VoiceOver dinlenemedi. iOS simülatöründe Simulator.app ve idb eksikliği nedeniyle gerçek dokunma denenemedi. Bunlar açık kontrollerdir. Semantik ağaç sesli okumayı, Android dokunuşu iOS etkileşimini doğrulamaz.

### Codex · N1 düzeltmesi ve kontroller

- `apps/mobile/ios/Runner/Info.plist` içine `CFBundleLocalizations` dizisi ve tek değer olarak `tr` eklendi. Kaynak plist, HEAD ile anahtar bazında karşılaştırıldı. Diğer değerler aynı. Bu turdaki belgeler `docs/STATUS.md` ve `docs/PROMPTS.md`.
- `flutter gen-l10n` sonrası kaynak özeti değişmedi. `flutter analyze --no-pub` temiz. `flutter test --no-pub --reporter expanded` 47/47 geçti.
- `flutter build ios --simulator --debug --no-pub` başarılı. Kaynak ve derlenmiş plist için `plutil -lint` geçti. `build/ios/iphonesimulator/Runner.app/Info.plist` içinde `CFBundleLocalizations` değeri `["tr"]`, `CFBundleIdentifier` değeri `com.example.studentTracker`.
- `flutter run --no-pub --no-resident` ve `flutter screenshot` ile sistem dili `en` olan iPhone 17 simülatöründe dolu ekran, Türkçe arayüz, “20 Aralık” ve “14.00” doğrulandı. Test için başlatılan simülatör kapatıldı. Sesli doğrulama yapılmadı.
- Bu bölümdeki bağımsız raporlar 23 dosyayla sınırlı. N1 sonrası gelen fark incelemesi ve iOS QA sonucu yukarıdaki 24 dosyalı teslimde ayrı kaydedildi.

## DD-02 · 19 dosyalı ilk sürümden 23 dosyaya geçiş · 20 Aralık 2026

### İlk sürümde alınan raporlar

Codex düzeltmeden önce `main`, HEAD ve yerel `origin/main` için `bcddc84`, boş Git indeksi ve 19 dosyalı SHA-256 `bddcf14c86a801570287782d03168a078d7c1798271904f223e08ede9d3ccf76` değerini doğruladı. Claude Code raporunda aynı özet açıkça var. Kullanıcının bu sürüm için aktardığı Antigravity özetinde bağımsız bir hash çıktısı bulunmuyor. Aşağıdaki iki rapor düzeltmelerden önceki çalışmaya aittir.

**Claude Code** · Kullanıcının eklediği salt okunur inceleme alındı. Critical ve High yok, 2 Medium ve 7 Low bulgu var. Claude Code bu incelemede analiz ve test çalıştırmadı. Aşağıdaki kararlar Codex değerlendirmesidir.

| Bulgu | Karar ve kanıt |
|---|---|
| M1 · Türkçe yerel ayar | Doğrulandı. Cihaz dili İngilizceyken uygulama `en` döndürdü. Uygulama dili, Material metinleri ve D01 içerikleri Türkçe kaynaklara bağlandı. SDK `flutter_localizations` ve `intl` 0.20.3 kilitte zaten geçişli bağımlılıktı. İkisi doğrudan tanımlandı, yeni paket sürümü indirilmedi. `İptal`, `8 Şubat`, `14.00` ve `09.05` sınandı. Ekran okuyucu sesi cihazda doğrulanmadı. |
| M2 · Hata ve bekleme | Doğrulandı. `StateError` ve yanıtsız istek yüklemede kalıyordu. Repository sınırında hatalar yakalanıyor, `DashboardFailure` ve BLoC hata bildirimi üretiliyor. Codex, 8 saniyelik yavaş senaryonun üzerinde 15 saniyelik geçici bir sınır seçti. Zaman aşımı alttaki işi iptal etmez. Eski yanıt tekrar denemenin sonucunu değiştirmiyor. Gerçek API için süre ve iptal politikası açık. |
| L1 · Etkin görünüm | Zil, pembe nokta, ok ve menü Figma'da var. Yeni işlev veya ürün kararı eklenmedi. Pasif semantik ve dokununca rota açılmadığı sınandı. Görsel olarak pasifliği belirtme ve bildirim noktasının anlamı ürün kararı bekliyor. |
| L2 ve L6 · Gün ve sahte veri | Açılış günü sabit. Debug dışı seçim de sentetik dolu veri. Gerçek veriye geçmeden gün değişimi ve üretim bağlantısı ele alınmalı. Bu teslimde API yok. |
| L3 · Günlük program | Tek erişilebilirlik etiketi testi önce başarısız oldu. `MergeSemantics` sonrasında “Bugünkü program” ve “3 ders” aynı düğümde doğrulandı. |
| L4 · Test boşlukları | `finished` iki tema ve üç profile eklendi. Hata, geç yanıt, kapanış, kullanıcı çift dokunuşunda toplam iki çağrı, font manifesti ve debug dışı senaryo seçimi sınandı. Kesin Figma ölçüleri yalnız referans boyutundaki regresyon testlerinde korundu. |
| L5 ve L7 · Optik boyut ve güvenli alan | Kanıtlanmış bir taşma yok. Stil ve boşluklar korundu. 320 × 568 ve %200 metinde uzun “30 Ağustos” etiketinin dönüş sonrası sınırları test edildi. Diğer cihazlarda görsel doğrulama ve optik eşleşme açık. |

**Antigravity** · Kullanıcının aktardığı bağımsız QA özeti alındı. `flutter analyze --no-pub` temiz, `flutter test --no-pub` 33/33 geçti.

- iPhone 17, iOS 27.0 · Dolu ve `finished` iki temada, `slow` yükleme sırasında açık → koyu değişimiyle geçti. Çalışma zamanı hatası raporlanmadı. Simulator.app ve idb olmadığı için simülatörde gerçek dokunma engellendi.
- Android Medium Phone API 37 · Dolu ve `empty` iki temada geçti. Özetler korundu. `retry` hızlı çift dokunmayla tek yüklemede düzeldi. `finished`, %200 metin ve kaydırma ile 320 × 568 dar ekran kontrolleri geçti.
- Antigravity 31–115 kare atlamasını yazılımsal çizim kullanan emülatörde debug soğuk açılışına, SurfaceView öncesine bağladı. Açılış sonrası kaydırma ve tema değişiminde uygulama sürecinde 0 kare atlama ve 0 Flutter hatası bildirdi. System UI uyarısını sistem sürecine ayırdı. Gerçek cihaz performansı ölçülmedi.
- Chrome DevToolsActivePort eksikliği nedeniyle `3:9` ve `3:319` canlı karşılaştırması engellendi. Teknik plan, DESIGN.md ve konsept üzerinden düzen, renkler ve beş simge kontrol edildi. Bağımsız canlı Figma kontrolü açık.

### Codex düzeltmeleri ve yeniden doğrulama

- Önceki çalışmayı koruyarak `apps/mobile/` içinde `lib/main.dart`, `lib/app/app.dart`, `pubspec.yaml`, `pubspec.lock`, `lib/features/dashboard/presentation/dashboard_{bloc,cards,header,page}.dart` ve `test/{dashboard_bloc_test,widget_test}.dart` değiştirildi. `l10n.yaml`, `lib/l10n/app_tr.arb` ve üretilen `lib/l10n/app_localizations{,_tr}.dart` eklendi. Belgeler `docs/DD-02-TEKNIK-PLAN.md`, `docs/PROMPTS.md` ve `docs/STATUS.md`.
- Düzeltme öncesi 5 hedefli testte 4 hata yeniden üretildi, BLoC kapanışı geçti. Düzeltme sonrası aynı 5 test geçti. Ek manifest testindeki karşılaştırma düzeltildi. Genişletilen hedefli grup 7/7 geçti.
- `flutter pub get --offline`, `flutter gen-l10n`, `dart format --output=none --set-exit-if-changed lib test` (15 dosya) ve `flutter analyze --no-pub` geçti. `flutter test --no-pub --reporter expanded` **47/47 geçti**. 7 BLoC testi, 38 widget testi ve 2 senaryo seçimi/manifest kontrolü.
- Dört geçici yerel görüntü karşılaştırmasında 390 × 844 ve 320 × 568 iki temada metin satırlarında piksel farkı görüldü. Referans kart konumları değişmedi. Figma MCP tekrar denemesi Starter kotasına takıldı. Yerel görüntüler bağımsız Figma kontrolü yerine geçmez.
- `flutter devices`, `flutter run --no-pub` ve `flutter screenshot` ile iPhone 17 iOS 27.0 açık tema dolu ekranı doğrulandı. Android API 37'de `--dart-define=DD_SCENARIO=retry` çalıştırıldı. İlk kurulumda paket servisi henüz hazır değildi. Servis açılınca yükleme geçti, System UI uyarısı görüldü. Emülatör yeniden başlatıldıktan sonra Türkçe hata metni ve yeniden deneme düğmesi engelsiz görüntülendi. Debug açılışlarında 37 ve 108 kare atlama uyarısı kaydedildi. Güncel sürümde çift dokunma widget testinde doğrulandı.
- Bu aşamada istenen 23 dosyalı sürümün bağımsız sonuçları yukarıda ayrı kaydedildi.

## DD-02 · İlk D01 geliştirme kaydı · 20 Aralık 2026

**Sürüm ve kapsam** · Standart risk. İlk ürün ekranı, tema ve yeniden deneme davranışı değişti. Dal `main`, başlangıç `bcddc84`. Çalışma ağacında planlamadan kalan `docs/DECISIONS.md`, `docs/ROADMAP.md`, `docs/PROMPTS.md`, `docs/STATUS.md`, `docs/design/FIGMA.md` ve izlenmeyen `docs/DD-02-TEKNIK-PLAN.md` korundu. Geliştirme sırasında teknik plan, yol haritası, istemler ve bu kayıt güncellendi.

**İlk sürümün mobil değişiklikleri** · `apps/mobile/` içinde 19 dosya. SHA-256 `bddcf14c86a801570287782d03168a078d7c1798271904f223e08ede9d3ccf76`. Belgeler ve derleme çıktıları bu özete dahil değil. Bu komut ilk sürüm içindir. Güncel doğrulama için yukarıdaki 23 dosyalı komutu kullan.

```sh
{ find lib test assets/fonts -type f; printf '%s\n' pubspec.yaml pubspec.lock; } | LC_ALL=C sort | xargs shasum -a 256 | shasum -a 256
```

- `pubspec.yaml`, `pubspec.lock`, `lib/main.dart`, `lib/app/{app,theme_cubit}.dart`, `lib/design_system/theme.dart` ve `assets/fonts/{DMSans,Fraunces}.ttf` ile iki OFL lisansı. Mevcut `material_ui` korundu. Doğrudan yeni paket `flutter_bloc` (kilitli 9.1.4). Sistem teması varsayılan, tema tercihi kalıcı değil.
- `lib/features/dashboard/` içinde `domain/dashboard.dart`, `data/fake_dashboard_repository.dart` ve `presentation/dashboard_{bloc,page,header,cards,art}.dart`. Gün açılışta cihazdan alınır. Saat, ders ve sayılar sentetik örnektir. Gece yarısı yenileme veya durumlara göre ders hesabı yapılmaz. Bildirim, ders kartı ve menü yeni rota açmaz. Backend, yönetim paneli, API ve kimlik doğrulama değişmedi.
- `test/dashboard_bloc_test.dart` ve `test/widget_test.dart`. Testler sahte istekleri ve yerel fontları kullanır.

### Codex doğrulaması

| Kontrol | Sonuç |
|---|---|
| Flutter 3.50.3 / Dart 3.14.3 | `flutter pub get` geçti. `dart format --output=none --set-exit-if-changed lib test` 13 dosyada temiz. `flutter analyze` sorun bildirmedi. |
| `flutter test` | **33/33 geçti**. 5 BLoC, 28 widget testi. İlk istek, aynı gün için tekrar, eşzamanlı istek engeli, tekrar hata ve boş sonuca dönüş dahil. 4 durum × 2 tema × 3 profil (390 × 844, 320 × 568, 390 × 844 %200). Ek olarak iki yerleşim testi, temada durum koruma ve 320 × 568 %200 uzun metin testi. |
| Tasarım | Tarayıcıda incelenen [iki D01 çerçevesi](design/FIGMA.md) ile dolu görünüm karşılaştırıldı. İlk çizimde tarih alta inince programın Y konumu 332 oldu. Yazı tipinin optik boyutu ve başlık boşlukları düzeltildi. İki temada da 390 × 844 için program, özetler ve ders kartı sırasıyla Y 245, 444 ve 646 konumlarında. Seçili ev ve simge sırası kontrol edildi. Çizim ve simgeler yaklaşık. İki fontta Türkçe karakterlerin varlığı doğrulandı. |
| iPhone 17 · iOS 27.0 | `flutter devices`, `flutter run --no-pub`, sıcak yeniden başlatma ve `flutter screenshot` ile dolu ekran incelendi. Simülatörde açık ve koyu görünüm doğrulandı. Görünüm açık temaya geri alındı. |
| Android 17 · API 37 | `flutter run --no-pub` ile debug derlemesi, kurulum ve açılış başarılı. İlk denemede emülatör “System UI isn't responding” uyarısı gösterdi. Kayıtlı durum yüklenmeden yeniden başlatıldığında açık temada dolu ekran engelsiz görüntülendi. İlk ve ikinci açılışta sırasıyla 80 ve 68 kare atlama uyarısı görüldü. Uygulama kaynaklı performans sorunu olup olmadığı kesinleşmedi. |

**İlk teslim anındaki durum** · Codex Android koyu temayı cihazda ayrıca denemedi. Yeniden deneme ve büyük metin kontrolleri widget testlerinde yapıldı. Cihazda dokunma, ekran okuyucu, soğuk açılış performansı ve bağımsız görsel doğrulama bekliyor. Boş, yükleniyor ve hata için ayrı Figma referansları doğrulanmadı. Sonradan alınan ilk iki rapor ve güncel açık kontroller yukarıda kayıtlıdır.

### Debug senaryoları

`apps/mobile/` içinde `flutter devices` ile hedefi seç. Birden fazla cihaz varsa komuta `-d` ile cihaz kimliğini ekle. Her senaryoyu ayrı başlat. Tema için cihaz görünümünü değiştir.

```sh
flutter run --no-pub
flutter run --no-pub --dart-define=DD_SCENARIO=slow
flutter run --no-pub --dart-define=DD_SCENARIO=empty
flutter run --no-pub --dart-define=DD_SCENARIO=retry
flutter run --no-pub --dart-define=DD_SCENARIO=finished
```

Varsayılan dolu ekran. `slow` sekiz saniye sonra yüklenir. `empty` günlük dersi gizler, öğrenci ve hafta özetlerini korur. `retry` ilk istekte hata verir, “Yeniden dene” ile dolu ekrana döner. `finished` günlük sayıyı korur ve başka ders olmadığını belirtir.

## DD-02 · Teknik plan ve tasarım incelemesi · 20 Aralık 2026

- Başlangıç `main` / `bcddc84`. `git status -sb -uall` temizdi. `git rev-parse HEAD origin/main` iki yerel referansın eşleştiğini gösterdi.
- Codex mevcut Flutter sayaç örneğini, testini ve bağımlılıklarını inceledi. D01'in iki bağlantısı `design/FIGMA.md` ve `design/screens.json` arasında eşleşti. Figma MCP kotası hem `3:9` hem `3:319` için tasarım bağlamını ve görüntü almayı engelledi. İlk plan için `design/konsept.png` sol ekranı ve `design/DESIGN.md` renkleri kullanıldı.
- `docs/DD-02-TEKNIK-PLAN.md` eklendi. `docs/ROADMAP.md`, `docs/PROMPTS.md`, `docs/DECISIONS.md` ve `docs/STATUS.md` güncellendi. Kullanıcı ilk aşamada yerel referanslarla ilerlemeyi seçti. D59, sayaçların ürün kuralları ve tercihlerin kalıcılığı açık. Kod, paket ve Figma dosyası değişmedi.
- İlk planın belge kontrolleri geçti. `git diff --check` temiz. Python ile 18 Markdown dosyasındaki 129 yerel bağlantı, güncellenen tablolar ve iki D01 bağlantısının tutarlılığı doğrulandı. `git diff --exit-code -- apps .gitignore` ve `git diff --cached --exit-code` fark göstermedi.
- Kullanıcının sonraki yönlendirmesiyle Codex, Brave üzerinden Figma'da `3:9` ve `3:319` çerçevelerini açtı. İkisi de 390 × 844 ve dolu durumda. Teknik plana kişisel karşılama, ders ve konu satırı, beş simgeli menü ve ölçüler aktarıldı. `docs/design/FIGMA.md`, karar kaydı, istemler ve iş devri güncellendi. MCP kotası sürüyor. Ayrı çizimler ve yazı tipi dosyaları edinilmedi.
- Tarayıcı incelemesinden sonra Python ile 18 Markdown dosyasında 128 yerel bağlantı, değişen belgelerin tabloları, D01 adresleri ve kart genişlikleri doğrulandı. `git diff --check` temiz. Uygulamalarda, `.gitignore` dosyasında ve Git indeksinde fark yok.
- Bu tur yalnız planlama ve belge çalışması. Flutter testleri, Claude Code ve Antigravity çalıştırılmadı. Geliştirme teslimi standart risk düzeyinde ve iki bağımsız kontrol gerektiriyor. Geliştirme sonrasında yalnız dolu durumu bu iki Figma çerçevesiyle karşılaştır. Diğer durumların görsel referansı bu incelemede doğrulanmadı.

## DD-01 · Uygulama iskeletleri · DONE

Standart görev. Mevcut Flutter uygulamasının açılışı ve yeni HTTP sözleşmesi bağımsız kontrol gerektiriyor. DD-02, ürün arayüzü, PostgreSQL, Prisma, kimlik doğrulama, ödeme, bulut ve Next.js kapsam dışında kaldı.

| Sıra | Sorumlu | Durum |
|---|---|---|
| 1–3 | Codex | Plan, uygulama ve yerel kontroller tamamlandı. |
| 4 | Claude Code | Güncel sürüm incelendi. Critical, High ve Medium bulgu kalmadı. Üç yeni Low öneri var. |
| 5 | Antigravity | Güncel backend regresyonu geçti. Mobilde gerçek dokunma ortam engeli nedeniyle doğrulanamadı. |
| 6–8 | Codex | İki güncel rapor ayrı değerlendirildi. Koşullu HTTP davranışı sınandı. Kapsam içinde kod düzeltmesi gerekmedi. |
| 9 | Codex | Kullanıcı onayıyla `03b75a1`, `fc1206d` ve `bcddc84` oluşturuldu. Ayrı push talimatından sonra uzak `main` ile yerel `HEAD` eşleşti. |

### Güncel teslim · 20 Aralık 2026

Dal `main`, başlangıç `d687527`. Codex, çalışma ağacındaki 12 backend dosyasının toplamını doğruladı. Claude Code raporundaki değerle eşleşiyor. Kullanıcının bu sürüm için ilettiği Antigravity özeti ayrıca bir sağlama toplamı çıktısı içermiyor.

- `apps/backend/` içinde değişen dosyalar `package.json`, `tsconfig.json`, `src/main.ts`, `src/create-app.ts`, `src/health/health.controller.ts` ve `test/health.e2e-spec.ts`. Yeni dosyalar `tsconfig.build.json`, `src/port.ts` ve `test/port.spec.ts`. Bağımlılıklar, kilit dosyası, mobil ve admin aynı kaldı.
- Belge değişiklikleri `BASLA.md`, `docs/ROADMAP.md`, `docs/PROMPTS.md` ve `docs/STATUS.md`. Önceki çalışma ağacı korundu.
- **Güncel backend SHA-256** · `9539b52d7b3078383929226762782e60e1a27585ba7933e62808f87985d69e95`. `bcddc84` ile kaydedilen 12 dosyayı `apps/backend/` içinde şu sırayla doğrula.

```sh
shasum -a 256 package.json package-lock.json tsconfig.json tsconfig.build.json src/app.module.ts src/create-app.ts src/main.ts src/port.ts src/health/health.controller.ts test/health.spec.ts test/health.e2e-spec.ts test/port.spec.ts | shasum -a 256
```

### Güncel bağımsız raporlar · 12 dosyalı sürüm

**Claude Code** · Salt okunur tekrar incelemesinde kabul engeli bulunmadı. L1 ve L5 kapandı. M1, L2, L4 ve L6 kısmen kapandı. M1'in kalan riski düşük. L3 ertelendi. N1–N3 yeni düşük önemde bulgular. Claude Code derleme, test, koşullu HTTP denemesi veya `npm audit` çalıştırmadı.

**Antigravity** · Kullanıcının ilettiği regresyon raporunda aşağıdaki sonuçlar yer alıyor.

| Senaryo | Sonuç |
|---|---|
| Node 22.23.4 | `npm run typecheck` ve `npm run build` geçti. `tsc --listFilesOnly` üç test dosyasını içerdi. Derleme yalnız uygulamayı üretti, `dist/test` yok. `npm test` 3/3 ve `npm run test:e2e` 4/4 geçti. |
| Başlangıç | `node dist/main.js` ile `PORT` boşken veya `abc`, `0`, `65536` iken süreç dinlemeden açıklayıcı hata ve çıkış kodu 1 verdi. |
| Gerçek HTTP | `PORT=3000 npm start` sonrası `GET /api/v1/health` HTTP 200, `application/json`, tam `{"status":"ok"}` ve `Cache-Control: no-store` döndürdü. `X-Powered-By` yoktu. `GET /health`, `POST /api/v1/health` ve `GET /api/v2/health` HTTP 404 döndürdü. |
| Mobil | iPhone 17 simülatöründe + düğmesine gerçekten dokunarak 0 → 1 geçişi doğrulanamadı. Antigravity ortamında Simulator.app ve idb/cliclick bulunamadı. Bu bir ortam engeli. Güncel raporda yeni bir mobil test başarısı bildirilmedi. |

### Codex · Kapanış kontrolleri ve kararlar

- `git status -sb -uall` ile tek Git kökündeki izlenmeyen backend dosyaları kontrol edildi. Mobil ve admin farkı yok. [ROADMAP](ROADMAP.md) DD-01 madde 2 ve 6 için değişmeyen mobil uygulamanın iPhone 17 (iOS 27.0) açılışı ilk teslimde doğrulandı. Bu kanıt ilk teslim kaydında tutuluyor. Gerçek dokunma ek kontroldür ve uygun ortamda tekrarlanabilir. Widget testi bu kontrolün yerine sayılmadı.
- Codex, Node 22.23.4 ile `npm run typecheck`, `npm run build`, `npm test` (3/3), `npm run test:e2e` (4/4) ve `node_modules/.bin/tsc --listFilesOnly` kontrollerini tekrarladı. Üç test dosyası tip kontrolünde, `dist/test` yok. Derlenmiş girişte dört geçersiz portun her biri çıkış kodu 1 verdi. `127.0.0.1:31017` üzerinde Antigravity'nin bildirdiği dört HTTP sonucu tekrar doğrulandı. Başlatılan süreçler kapatıldı.
- **L4 düzeltme notu** · İlk yanıttaki gerçek ETag, Node `http` ile `If-None-Match` olarak tekrar gönderildiğinde gövdesiz 304 alındı. `*` ile de 304, farklı etiketle 200 ve tam JSON alındı. Önceki `fetch` denemesi tekrarlanırken istemcinin eşleşen etikete ek olarak `Cache-Control: no-cache` gönderdiği gözlendi. Bu bileşimde Express 200 döndürdü. Önceki 200 sonucu tüm koşullu isteklere genellenemez.
- **L4 kararı** · [RFC 9110 §13.1.2](https://www.rfc-editor.org/rfc/rfc9110.html#section-13.1.2) uyarınca mevcut kaynağa eşleşen `If-None-Match` ile yapılan GET için 304 beklenir. DD-01'in koşulsuz GET kontrolü 200 ve tam JSON ile geçti. ETag'i genel olarak kapatmak `*` durumunu da çözmez. HTTP davranışı korunarak [yerel doğrulama adımı](../BASLA.md) netleştirildi.

| Kayıt | Güncel değerlendirme ve takip |
|---|---|
| M1 | Testler tip kontrolüne dahil. Node 24 kaydı Codex'e ait. Antigravity yalnız Node 22 bildirdi. Sürüm değişiminde yükleyici uyumunu kontrol et. Yeni sürüm kısıtı konmadı. |
| L1 ve L5 | Port ve test keşfi doğrulandı. Node 22'de `x.e2e.spec.ts` yalnız birim kalıbına giriyor. E2E için `x.e2e-spec.ts` adlandırması BASLA'ya eklendi. |
| L2, L3 ve L6 | Yerel adres DD-01 için yeterli. Dış erişim gerekirse `HOST` seçeneğini, kalıcı bağlantılar öncesinde SIGTERM ile kapanışı değerlendir. Eski derleme dosyaları ve TypeScript yükseltmesinde modül çözümlemesi takip edilecek. |
| N1 · Low | `src/main.ts` hata mesajını kaydediyor, yığın izini aktarmıyor. Geçersiz portta beklenen davranış doğrulandı. Beklenmeyen başlangıç hatalarının tanı bilgilerini geliştirme önerisi açık. |
| N2 · Low | `src/create-app.ts` Express'e özgü ve statik tipi olmayan bir çağrı kullanıyor. Başlığın kalktığı test edildi. `@types/express` kurulu değil. Adaptör tiplerini iyileştirme önerisi için yeni bağımlılık eklenmedi. |
| N3 · Low | Derlenmiş girişin çıkış kodu ve hata çıktısı bu turda alt süreçle sınandı. Bu kontrol kalıcı test paketinde yok. İleride otomatikleştirme önerisi açık. |

Bu kapanışta yalnız `docs/STATUS.md` ve `BASLA.md` güncellendi. Backend ve test içeriği incelenen sürümle aynı. Yeni geliştirme teslimi yok. Önceki belge değişiklikleri ile izlenmeyen dosyaları commit öncesinde ayrı listele. Kullanıcı onayı olmadan stage veya commit yapma. Push ve yeni görev ayrıca talimat gerektirir.

### Tarihsel raporlar · İlk dokuz dosyalı sürüm

**Claude Code** · Kullanıcının ilettiği 20 Aralık tarihli salt okunur rapor `main` ve `d687527` üzerindeki ilk dokuz dosyanın aşağıdaki toplamını doğruladı. Codex de değişikliklerden önce aynı sonucu aldı. Mobil kimlikler, ortak `createApp` öneki, JSON sözleşmesi, test sunucusunun kapanması ve npm kilidi incelendi. Claude Code derleme, test veya `npm audit` çalıştırmadı.

**Antigravity** · Kullanıcının ilettiği QA özeti ilk teslim içindir. Özette ayrıca üretilmiş bir SHA-256 çıktısı yok.

| Alan | Bildirilen sonuç |
|---|---|
| Flutter | `flutter analyze --no-pub` temiz, `flutter test --no-pub` 1/1 geçti. `flutter run --no-pub` ile iPhone 17 (iOS 27.0) simülatöründe derleme ve açılış geçti. 0 ve + düğmesi görüldü. Açılışta çalışma zamanı hatası gözlenmedi. |
| Gerçek dokunma | Antigravity ortamında Simulator.app ve idb/cliclick bulunamadığından + düğmesine dokunarak 0 → 1 geçişi sınanamadı. Ortam engeli sürüyor. Widget testi bu senaryodan ayrı. ROADMAP cihazda açılışı şart koşuyor, ek dokunma kontrolü açık tutuluyor. |
| Backend | `npm run typecheck`, `npm run build`, `npm test` (1/1), `npm run test:e2e` (2/2) geçti. `PORT=3000 npm start` sonrası gerçek `GET /api/v1/health` HTTP 200 ve tam `{"status":"ok"}`, `GET /health` HTTP 404 döndürdü. |

### Codex · İlk inceleme sonrası bulgu kararları

| Bulgu | Karar ve gerekçe |
|---|---|
| M1 · Testlerin tip kontrolü | `tsc --listFilesOnly` ilk sürümde testleri listelemedi. Tip kontrolüne `test/` eklendi ve uygulama derlemesi ayrıldı. Node 22 ve 24 üzerinde yükleyici çakışması gözlenmedi. Mevcut `ts-node/register` korundu. Yeni test paketi, Node sürüm kısıtı veya deneysel bayrak eklenmedi. Farklı Node sürümlerinde uyumluluk ayrıca sınanmalı. |
| L1 · PORT | Boş değerin rastgele port açtığı ve `abc` değerinin socket hatası ürettiği doğrulandı. Artık yalnız tanımsızsa 3000 kullanılıyor. Geçersiz değer dinlemeden önce reddediliyor. Başarılı açılışta adres, hatada açıklama yazılıyor. |
| L2 · Adres | ROADMAP örneği `127.0.0.1` olarak düzeltildi. DD-01 yalnız yerel çalıştığı için `HOST` eklenmedi. Dış erişim gerektiğinde ayrıca değerlendirilecek. |
| L3 · Kapanış | E2E testinde `app.close()` mevcut. Uygulama henüz kalıcı bir bağlantı açmıyor. Prisma öncesinde sinyalle kapanışı ve kaynak temizliğini sınama önerisi açık. |
| L4 · Başlıklar | İlk yanıtta Express başlığı ve ETag görüldü. Yeni test `no-store` eksikliğini yakaladı. Sağlık yanıtına `Cache-Control: no-store` eklendi ve Express imzası kapatıldı. İlk `fetch` denemesinde 200 alındı. Farklı istemci başlıklarıyla elde edilen sonuçlar yukarıdaki L4 düzeltme notunda. |
| L5 · Testler | Testler ad kalıbıyla bulunuyor. Yanlış yöntem ve sürüm için 404 testleri eklendi. Birim testi dönüş değerini, e2e testleri gerçek HTTP yönlendirmesini sınar. Aynı yönlendirmeyi dekoratör ayrıntılarına bağlayan test eklenmedi. |
| L6 · Derleme | Temiz kopyada yalnız uygulama derlendi. `npm start` son derlemeyi çalıştırır. Silinen kaynakların eski çıktıları kalabilir. Otomatik silme, `.gitkeep` kaldırma, lint, formatlama ve derleyici geçişi bu düzeltmeye eklenmedi. TypeScript yükseltmesinde modül çözümlemesini gözden geçir. OpenAPI mimari kararı geçerli, kurulum DD-01 dışında. |

### Codex · Düzeltme sonrası tekrar testleri

- Node 22.23.4 ile `npm run typecheck`, `npm run build`, `npm test` (3/3) ve `npm run test:e2e` (4/4) geçti. `tsc --listFilesOnly` üç test dosyasını da içeriyor. Başlık testi düzeltmeden önce başarısızdı, sonrasında geçti.
- Geçici temiz kopyada Node 24.24.0 ile `npm ci --offline --ignore-scripts --no-fund --no-audit` ve aynı dört komut geçti. Birim 3/3, e2e 4/4. `dist/main.js` oluştu, `dist/test` oluşmadı.
- Derlenmiş girişte boş `PORT`, `abc`, `0` ve `65536` dinleme öncesinde açıklamayla çıkış kodu 1 verdi. `PORT=3000 npm start` sonrasında gerçek `GET /api/v1/health` HTTP 200, yalnız `{"status":"ok"}`, `application/json` ve `Cache-Control: no-store` döndürdü. `X-Powered-By` yoktu. `GET /health`, `POST /api/v1/health` ve `GET /api/v2/health` HTTP 404 döndürdü. Başlatılan sunucu durduruldu.
- Mobil kod değişmediğinden düzeltme turunda Flutter testleri tekrarlanmadı. Ardından alınan bağımsız regresyon sonuçları yukarıda güncel sürümle birlikte kayıtlı.

### İlk teslim · Düzeltme öncesi değişiklikler

- Tek Git kökü, `main` dalı, başlangıç `d687527` (`initial`). Başlangıçta stage alanı boştu. Önceki 11 izlenen belge değişikliği, izlenmeyen `DD-DEVIR.md` ve `docs/AI_WORKFLOW.md` korundu.
- `apps/mobile/` değişmedi. Mevcut sayaç testi yeterliydi. Platformlar, kimlikler, SDK ayarları, importlar ve bağımlılık dosyaları korundu. `apps/admin/` değişmedi.
- `apps/backend/` içinde yalnız `.gitkeep` vardı. Dosya korundu. npm ve `package-lock.json` kullanıldı. Dokuz yeni dosya henüz izlenmiyor. `package.json`, `package-lock.json`, `tsconfig.json`, `src/app.module.ts`, `src/create-app.ts`, `src/main.ts`, `src/health/health.controller.ts`, `test/health.spec.ts` ve `test/health.e2e-spec.ts`.
- Bu aşamada `BASLA.md`, `README.md`, `docs/ARCHITECTURE.md`, `docs/DECISIONS.md`, `docs/PROMPTS.md`, `docs/ROADMAP.md` ve `docs/STATUS.md` güncellendi.

İlk dokuz dosyanın düzeltme öncesi sağlama toplamı `163cc6b62e0313db8c029b3cb33f7534d92e005285ced72e61283ecd69e59fd1`. Aşağıdaki komut ilk raporların kapsamını gösterir. Güncel teslim için yukarıdaki 12 dosyalı komutu kullan.

```sh
shasum -a 256 package.json package-lock.json tsconfig.json src/app.module.ts src/create-app.ts src/main.ts src/health/health.controller.ts test/health.spec.ts test/health.e2e-spec.ts | shasum -a 256
```

### Codex · İlk teslimin yerel doğrulaması

| Dizin | Komut veya kontrol | Sonuç |
|---|---|---|
| `apps/mobile/` | `flutter analyze`, `flutter test` | Analiz temiz. Widget testi 1/1 geçti, sayaç 0 → 1 geçişini doğruladı. |
| `apps/mobile/` | `flutter devices`, `xcrun simctl list devices available`, `flutter run -d <cihaz> --no-pub` | İlk taramada açık simülatör yoktu. iPhone 17 (iOS 27.0) simülatörü başlatıldı. Xcode debug derlemesi geçti. Flutter Demo Home Page, 0 ve + düğmesi görüldü. Simülatörde dokunma sınanmadı. Uygulama ve başlatılan simülatör kapatıldı. |
| `apps/backend/` | `npm install --ignore-scripts --no-fund`, `npm ls --depth=0` | Node.js 22.23.4, npm 10.9.9, NestJS 11.2.14 ve TypeScript 5.9.3. Kurulumda npm 0 bilinen açık bildirdi. |
| `apps/backend/` | `npm run typecheck`, `npm run build`, `npm test`, `npm run test:e2e` | Tip kontrolü ve derleme geçti. Birim 1/1, e2e 2/2 geçti. Uygulama ve test aynı `createApp` fonksiyonunu kullanıyor. |
| `apps/backend/` | `PORT=3000 npm start`, `curl -i` ile `127.0.0.1:3000` üzerinde iki GET isteği | `/api/v1/health` HTTP 200, `application/json` ve tam `{"status":"ok"}` döndürdü. `/health` HTTP 404 döndürdü. Yalnız başlatılan sunucu durduruldu. |
| Geçici backend kopyası | `npm ci --offline --ignore-scripts --no-fund --no-audit` | Önbellekten temiz kurulum geçti. Tip kontrolü, derleme, birim ve e2e testleri tekrar geçti. |

İlk npm kurulumunda ağ erişimi (`ENOTFOUND`), ilk e2e denemesinde yerel port açma (`EPERM`) ortam tarafından engellendi. Gerekli izinle tekrar çalıştırıldığında ikisi de geçti. Cihaz keşfindeki kablosuz bağlantı uyarısı (`-27`) simülatörü etkilemedi. Fiziksel cihaz ve Android açılışı sınanmadı.

## Önceki teslim · AI iş akışı değişikliği · 20 Aralık 2026

- Başlangıç `main` dalı, `d687527` (`initial`). Önceki aktarımın dokuz belgede izlenen değişiklikleri ve izlenmeyen `DD-DEVIR.md` dosyası korundu.
- `docs/AI_WORKFLOW.md` eklendi. `AGENTS.md`, `CLAUDE.md`, `BASLA.md`, `README.md`, `docs/DECISIONS.md`, `docs/PROMPTS.md`, `docs/ROADMAP.md` ve `docs/STATUS.md` güncellendi. `@AGENTS.md` içe aktarımı korundu. Teknoloji kararları ve uygulama kapsamı değişmedi.
- Belge kontrolleri → `git diff --check`, yerel Markdown bağlantıları, rol ve istem sırası, karar 15, ekran eşleştirmeleri ve kaynak dosyası sınırı kontrol edildi. Stage, commit veya push yapılmadı.
- Yalnızca dokümantasyon değişti. Uygulama testleri, Claude Code incelemesi ve Antigravity doğrulaması bu görevde çalıştırılmadı.

## Önceki teslim · DD-00 sonrası belge aktarımı

- **Başlangıç Git durumu** → Tek kök `student_tracker/`. Dal `main`, başlangıç commit'i `d687527` (`initial`), 1 commit, 148 izlenen dosya. Yerel `origin/main` kaydına göre 0 ileride ve 0 geride. Başlarken izlenen dosyalarda fark yoktu. Kullanıcının `DD-DEVIR.md` dosyası izlenmiyordu ve olduğu gibi bırakıldı. Bu görevde stage, commit veya push yapılmadı. Başka çalışma alanına geçerken commit dışındaki belgelerin de orada olduğunu kontrol et.

### Aktarım sırasındaki doğrulama

- Değişen belgeler `AGENTS.md`, `BASLA.md`, `docs/DECISIONS.md`, `docs/PRODUCT.md`, `docs/ARCHITECTURE.md`, `docs/design/DESIGN.md`, `docs/ROADMAP.md`, `docs/PROMPTS.md` ve `docs/STATUS.md`. `CLAUDE.md` içindeki `@AGENTS.md` korundu. Kod, bağımlılıklar ve ignore kuralları değişmedi.
- Mimari kararlar 09–11'de, erişim ve D08 kararları 12–13'te kaydedildi. O dönemin görev dağılımı (14) artık yürürlükte değil. D08 yönlendirmesi DD-03, gerçek davet DD-05. DD-08A ayrımı, D56'nın DD-09'a devri, yeni ekran atamaları ve DD-10 alt görevleri öneridir. Açık ürün kararları için 08'in ayrıntılarına bak.
- `git status --short --branch`, `git log -1 --oneline`, `git ls-files`, `git diff` ve `git diff --cached` ile başlangıç durumu kontrol edildi. `git diff --check` geçti. 16 Markdown dosyasındaki 79 yerel bağlantının tamamı geçerli. Node ile `screens.json`, `FIGMA.md`, devir ve yol haritası karşılaştırıldı. 82 benzersiz kod ve ad eşleşiyor. 164 benzersiz açık/koyu tema bağlantısı iki yerel kaynakta aynı. D01 canlı okuması Figma MCP kotasına takıldı. Canlı hedefler doğrulanmadı.
- Bu görevde uygulama komutları çalıştırılmadı. Mobil örnek ve tek widget testi mevcut. `apps/backend/` ve `apps/admin/` yalnızca `.gitkeep` içeriyor. Backend, admin, ürün ekranları ve veri tabanı başlamadı.

## DD-00 sonrası uygulama incelemesi · tarihsel kanıt

DD-00'dan sonraki salt okunur incelemede Flutter analizi ve ek Dart analizi geçti. Widget testi `native_assets.json` yazılamadığı için test gövdesine giremedi. ADB geçici log yazamadığından cihaz keşfi tamamlanamadı. Bunlar uygulama hatası kanıtı veya Flutter/JDK değiştirme gerekçesi oluşturmaz. JDK 17, Docker CLI ve Desktop görüldü. Docker Engine ve yerel PostgreSQL doğrulanmadı. Gerçek cihaz açılışı ve platform derlemeleri sınanmadı.

## DD-00 envanteri · 20 Aralık 2026

İlk envanter ve monorepo düzenlemesi Codex tarafından tamamlandı. Başlangıçta depo yoktu. `git init` yalnız kökte çalıştırıldı. [İnceleme raporundaki](DD-00-TEKNIK-INCELEME.md) 0 commit, 147 izlenmeyen dosya ve uzak depo bulunmaması bilgileri ilk commit öncesine aittir.

| Alan | Bulgular |
|---|---|
| Kök | `./` (depo kökü) |
| Mobil | `apps/mobile/` içinde Flutter 3.50.3 stable, Dart 3.14.3 ve Pub. Paket `student_tracker` 1.0.0+1. Android, iOS, web, macOS, Linux ve Windows hedefleri mevcut. |
| Uygulama | `apps/mobile/lib/main.dart` sayaç örneği. Tek Flutter testi `apps/mobile/test/widget_test.dart`. Mevcut `material_ui` ve `cupertino_icons` korundu. BLoC/Cubit kararı kesin, `flutter_bloc` henüz eklenmedi. |
| Kimlikler | Android ve Linux `com.example.student_tracker`, iOS ve macOS `com.example.studentTracker`. Mevcut değerler korundu. Yayın kimlikleri açık. |
| Sunucu ve yönetim | `apps/backend/` ve `apps/admin/` yalnızca `.gitkeep` içeriyor. NestJS + TypeScript + PostgreSQL ve Next.js kararı kesin. Kurulum, API, veri tabanı ve testler henüz yok. |
| Araçlar | Git 2.54.0, Node.js 22.23.4, npm 10.9.9. pnpm ve Yarn PATH üzerinde bulunamadı. Node projesi veya kilit dosyası olmadığından proje için paket yöneticisi henüz seçilmedi. |
| Tasarım | `docs/design/` içindeki konsept ve rehber incelendi. `screens.json` ve `FIGMA.md` içinde 82 ekran ve 164 açık/koyu bağlantısı eşleşti. İlk envanter sırasında canlı Figma erişimi sınanmamıştı. |

### DD-00 monorepo düzenlemesi

Kullanıcı, DD-00 envanteriyle birlikte aşağıdaki düzenlemeleri de istedi.

- Mevcut Flutter projesi, platformlar, IDE ayarları, mobil `.gitignore` ve README ile birlikte `apps/mobile/` altına taşındı. Kaynak kod, test, uygulama kimlikleri, `pubspec.yaml` ve `pubspec.lock` değişmedi.
- `AGENTS.md`, `CLAUDE.md`, `BASLA.md` ve `docs/` köke taşındı. `AGENTS.md`, `BASLA.md`, `docs/ARCHITECTURE.md`, `docs/DECISIONS.md`, `docs/PROMPTS.md`, `docs/ROADMAP.md` ve bu kayıt güncellendi.
- Köke `README.md` ve ortak `.gitignore`, iki boş uygulama dizinine `.gitkeep` eklendi. Yeni bağımlılık veya ürün özelliği eklenmedi.

### DD-00 ilk doğrulaması

| Komut | Sonuç |
|---|---|
| `git rev-parse --show-toplevel`, `git status --short --branch` | DD-00 sırasında tek kök, `main`, henüz commit yoktu. |
| `git check-ignore -v` | Mobil derleme ve önbellek, Node bağımlılıkları, NestJS ve Next.js çıktıları ve yerel ortam dosyaları dışlanıyor. |
| `flutter pub get` | Başarılı. Kilit dosyası aynı. Dört paket için sürüm kısıtları dışında daha yeni sürüm bildirildi. |
| `flutter analyze` | Başarılı, sorun bulunmadı. |
| `flutter test` | 1/1 geçti. Sayaç testi 0 → 1 geçişini doğruladı. |

Flutter komutları `apps/mobile/` içinde çalıştırıldı. İlk geçişte eski yolu tutan iOS ve macOS yerel Xcode ayarları Flutter ile yenilendi. Üç komut yeniden geçti. Taşıma öncesi 182 dosyanın tamamı yeni konumlarında bulundu. İçerik karşılaştırmasında mobil tarafta yalnızca üretilen önbellek ve yerel ortam dosyaları değişti.

Cihazda açılış ve platform derlemeleri sınanmadı. Backend ve admin kurulmadığı için bu uygulamalarda analiz, derleme, test veya sağlık kontrolü çalıştırılmadı. Açık ürün kararları [08 numaralı kayıtta](DECISIONS.md).
