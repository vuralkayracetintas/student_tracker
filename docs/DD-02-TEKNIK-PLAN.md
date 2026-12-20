# DD-02 · Öğretmenin günü

**20 Aralık 2026 · Teknik plan ve tasarım incelemesi**
Başlangıç `main` / `bcddc84`. DD-01 tamamlandı. D01 uygulandı. [Gerçek sonuçlar ve bağımsız kontroller](STATUS.md) iş devri kaydında.

## Teslim sınırı

Öğretmen uygulamayı açtığında bugünkü ders sayısını, öğrenci sayısını, haftalık ders sayısını ve sıradaki dersi tek ekranda görür. Veriler alınamadığında aynı ekranda yeniden deneyebilir.

- **Kesin kapsam** · D01, açık ve koyu tema, ortak tema değerleri, `DashboardBloc`, `ThemeCubit`, sahte repository, yükleniyor/dolu/boş/hata ve yeniden deneme. [Yol haritası](ROADMAP.md) ve [mimari](ARCHITECTURE.md) geçerli.
- **Kapsam dışında** · Gerçek API bağlantısı, kimlik doğrulama, backend, admin, kalıcı veri ve diğer ekranların geliştirilmesi. D23 → D24 → D26 ilerideki ders akışıdır. D59 Görünüm hâlâ öneri.
- **Öneri** · Aşağıdaki bileşen isimleri, örnek durumlar ve test ölçüleri uygulama planıdır. Yeni ürün kararı oluşturmaz.

## Tasarım incelemesi

20 Aralık 2026'da Codex, [D01 açık · 3:9](https://www.figma.com/design/HEhelYN42QVaBDyLn6AS5p?node-id=3-9) ve [D01 koyu · 3:319](https://www.figma.com/design/HEhelYN42QVaBDyLn6AS5p?node-id=3-319) çerçevelerini Brave üzerinden Figma'da açtı. İkisi de “Öğretmenin günü” ekranının **390 × 844 boyutundaki dolu durumunu** gösteriyor. [Ekran dizini](design/FIGMA.md) ve [ekran verisi](design/screens.json) bu iki hedefle eşleşiyor. Paylaşılan `4:3429` bağlantısı “Mürekkep” katmanını seçiyor.

[İlk konseptin](design/konsept.png) sol ekranıyla karşılaştırınca karşılama, alt menü ve ders satırında farklar var. [Kullanıcının tercihi](DECISIONS.md) doğrultusunda aşağıda güncel Figma düzeni esas alındı. Yükleniyor, boş ve hata durumlarının davranışları kapsamda. Bu iki çerçeve o durumların görünümünü tanımlamıyor. Flutter ile görsel karşılaştırma uygulama sonrasında yapılacak.

### D01 bileşenleri ve yerleşim

| Bölge | İki temada gözlenen düzen | Flutter için öneri |
|---|---|---|
| Üst alan | “Merhaba, Deniz”, çizgi vurguları, pembe noktalı zil, iki satırlı “Bugün neler var?” ve sağda eğimli sarı tarih etiketi | `DashboardHeader` öğretmenin görünen adını ve günü sunum verisinden alır. Uzun ad ve tarihte metin sarılır, gerekirse etiket alta geçer. |
| Bugünkü program | Dalgalı lavanta zemin, solda başlık ve altı çizili “3 ders”, sağda kitap yığını | `TodaySummaryCard` sayıyı ve “ders” ifadesini birlikte okutur. Dar alanda çizim metni örtmez. |
| Özetler | Solda sarı “Öğrenciler” ve kişi simgesi, sağda nane “Haftalık ders” ve takvim simgesi. Kartların köşeleri asimetrik. | İki `SummaryCard` sığmadığında alt alta geçer. |
| Sıradaki ders | Altı çizili başlık ve kıvrık ok. Kartta solda lavanta şerit, üstte saat ve ad, altta “Matematik · Türev”, sağda daire içinde ok. | `NextLessonCard` ders adını ve konuyu ayrı alanlardan alır. Uzun kişi veya grup adını sarar. |
| Alt menü | Soldan sağa ev, kişiler, artı, takvim, cüzdan. Ev seçili. Açık temada koyu kapsül, koyu temada açık kapsül. Seçili öğenin zemini kapsülle zıt renkte. | `SafeArea` içinde menüye yer ayır. Son kart kaydırılabilsin. Simgelerden yeni rota veya işlev türetme. |

### Figma ölçüleri

Açık temanın Design panelinden okunan referanslar aşağıda. Koyu temada da program, sıradaki ders ve menü ölçüleri aynı. Konumlar çerçevenin sol üstüne göre verildi. Flutter'da bu koordinatları sabitleme. Ekran genişliği, sistem boşlukları ve yazı ölçeğine göre yerleşimi uyarlayıp iki temada aynı bileşen ağacını kullan.

| Katman | X, Y | Genişlik × yükseklik | Ayrıntı |
|---|---|---|---|
| Tarih etiketi | 257, ≈130 | 110 × 42 | Köşe yarıçapı 11, Figma dönüş açısı 8°, sağ kenar yukarıda |
| Bugünkü program | 16, 245 | 358 × 185 | Özetlerden her iki yana 4 px taşan organik zemin |
| Özetler | 20, 444 | 350 × 128 | Koyu temada kart başına 169 × 128, arada 12 px |
| Sıradaki ders kartı | 20, 646 | 350 × 81 | Köşe yarıçapı 21, kenarlık 1 px |
| Alt menü | 20, 752 | 350 × 62 | Köşe yarıçapı 31 |

Boyut / satır yüksekliği Figma'da piksel cinsindendir. Karşılama DM Sans Bold 19/24, ana başlık Fraunces Black 48/52, günlük sayı Fraunces Black 62/64 ve “Sıradaki ders” başlığı Fraunces Black 26/27. Karşılamada harf aralığı −%1,6, bu üç Fraunces metninde −%4. Koyu temada öğrenci kartı etiketi 15/19, sayı 51/53, ders saat ve ad satırı 23/24, alt satır 14/18.

[DM Sans](https://github.com/google/fonts/tree/main/ofl/dmsans) ve [Fraunces](https://github.com/google/fonts/tree/main/ofl/fraunces) değişken yazı tipleri SIL OFL 1.1 metinleriyle birlikte [mobil uygulamaya](../apps/mobile/assets/fonts/) eklendi. Kitap, dalgalı zemin ve çizgiler [CustomPainter ile yeniden çizildi](../apps/mobile/lib/features/dashboard/presentation/dashboard_art.dart). Bunlar özgün Figma dışa aktarımlarına yaklaşık karşılık gelir. Dar alanda veya büyük yazıda dekoratif kitap gizlenebilir. Telefon çerçevesini, sistem simgelerini veya ekran görüntüsünü arayüze gömme. Dekoratif çizimleri ekran okuyucudan gizle, anlamlı simgelere Türkçe etiket ver. Durumları metinle de bildir. Hareket azaltma tercihini koru.

### İki tema için renk kontrolü

[Rehberdeki](design/DESIGN.md) düz renk çiftlerinin bağıl parlaklığından hesaplanan yaklaşık kontrastlar aşağıda. Bunlar ekran üzerinde ölçülmüş sonuçlar değildir.

| Kullanım | Açık | Koyu | Uygulama etkisi |
|---|---:|---:|---|
| Ana yazı / zemin | 15,47∶1 | 16,09∶1 | Karşılama ve başlık |
| İkincil yazı / zemin | 6,01∶1 | 10,28∶1 | Açıklamalar |
| Kart yazısı / lavanta | 10,43∶1 | 7,86∶1 | Renkli kartlarda iki temada da koyu yazı |
| Menü yazısı / menü | 15,06∶1 | 15,10∶1 | Koyu temada açık menü ve koyu ikonlar |
| Vurgu / zemin | 2,64∶1 | 8,79∶1 | Açık temada vurguyu süslemede kullan. Tek başına küçük metin veya durum göstergesi yapma. |

## Uygulama sırası

Planlama başlangıcında [main.dart](../apps/mobile/lib/main.dart) ve [widget testi](../apps/mobile/test/widget_test.dart) sayaç örneğine aitti. [pubspec.yaml](../apps/mobile/pubspec.yaml) mevcut `material_ui` ve `cupertino_icons` yanında artık `flutter_bloc` kullanıyor. Mevcut Flutter projesi, SDK, platformlar ve kimlikler korunacak.

1. **Uygulama kökü ve tema** · `apps/mobile/lib/main.dart` ile `app/` altında bağımlılıkları bir kez oluştur. `flutter_bloc` geliştirme başladığında eklenir. `bloc_test` yalnız ihtiyaç varsa değerlendirilir. Önce mevcut `material_ui` ile tema ve widget türlerinin uyumunu kontrol et. `design_system/` ortak `ThemeData` ve gerektiğinde kart renkleri için `ThemeExtension` sağlar. `ThemeCubit` yalnız tema tercihini yönetir. Tema değişince repository ve `DashboardBloc` yeniden oluşturulmaz.
2. **Veri sınırı** · `features/dashboard/domain/` içindeki `DashboardRepository` seçilen gün için `DashboardSummary` döndürür. Önerilen alanlar öğretmenin görünen adı, gün, bugünkü ders sayısı, öğrenci sayısı, haftalık ders sayısı ve isteğe bağlı sıradaki dersin başlangıç saati, katılımcı etiketi, ders adı ve konusu. Domain katmanı Flutter, BLoC ve görsel stillere bağımlı olmaz.
3. **Sahte veri** · `features/dashboard/data/` altında `FakeDashboardRepository` sentetik sonuçlar sağlar. Tarih ve yanıt sırası testten verilebilir. Saat, öğrenci adı ve sayılar widget içine sabitlenmez. Öğretmenin günü için gerçek öğrenci verisi, API anahtarı veya çalışan sunucu gerekmez.
4. **Durum ve görünüm** · `features/dashboard/presentation/` altında `DashboardBloc`, D01 sayfası ve yalnız bu sayfaya özgü bileşenleri oluştur. İlk isteği sayfa açılışında bir kez gönder. `build` içinde istek başlatma. `Loading` sırasında tekrarlanan istekleri yok say. Başarısız istekten sonra aynı gün için yeniden dene. Hata metninde ham istisna gösterme.
5. **Doğrulama** · Sayaç testini uygulama kökünden D01'e ulaşan bir başlangıç testiyle değiştir. BLoC, tema ve yerleşim testlerini ekle. Önce Codex yerel kontrolleri, sonra Claude Code incelemesi ve Antigravity doğrulaması yapılır.

### İlk inceleme sonrası D01 uygulama notları

- `apps/mobile/lib/l10n/app_tr.arb` Türkçe arayüz metinlerinin kaynağıdır. `apps/mobile/` içinde `flutter gen-l10n` ile Dart dosyalarını üret. Uygulama ve Material dili Türkçedir. Tarih `MMMMd`, saat Figma örneğindeki gibi `HH.mm` biçimindedir. Günlük program başlığı ve sayı tek erişilebilirlik etiketidir.
- Codex, tamamlanmayan sahte istek için 15 saniyelik bekleme sınırı uyguladı. Sekiz saniyelik yavaş senaryo çalışmaya devam eder. Repository hatası veya zaman aşımı aynı gün için yeniden denemeye izin verir. Geç yanıt görünümü değiştirmez. Bu sınır gelecekteki API için sözleşme oluşturmaz. Alttaki işin iptali gerçek veri katmanında ayrıca ele alınmalı.
- Widget matrisi “dersler bitti” senaryosuyla 30 kombinasyona genişletildi. Referans ölçülerini koruyan iki test ayrıca çalışır. İlk ve düzeltilmiş sürüm kanıtları [iş devrinde](STATUS.md) ayrı kayıtlıdır.

### Önerilen durum sözleşmesi

| Senaryo | Beklenen görünüm ve geçiş |
|---|---|
| İlk istek | `Loading`. Veri gelmeden sıfır değerler veya hata gösterilmez. |
| Dolu gün | `Loaded`. Günlük, öğrenci ve haftalık özet ile sıradaki ders gösterilir. |
| Boş gün | `Empty`. “Bugün planlanmış ders yok.” Öğrenci ve haftalık değerler varsa korunur. |
| Dersler bitti | `Loaded`. Bugünkü sayı korunur. Sıradaki ders yoksa “Bugün başka ders yok.” gösterilir. |
| Hata ve toparlanma | `Failure → Loading → Loaded` veya `Empty`. “Yeniden dene” bekleme sırasında devre dışıdır. Art arda dokunma ikinci bir eşzamanlı istek üretmez. |

## Kabul ve test planı

[Karar 16](DECISIONS.md) uyarınca DD-02'de erişilebilirlik etiketleri ve tek odak davranışı otomatik testlerle kontrol edilir. VoiceOver ve TalkBack ile dinleme, tüm geliştirmeler tamamlandıktan sonra [yayın öncesi son QA](ROADMAP.md) kapsamında yapılır.

| Kontrol | Beklenen kanıt |
|---|---|
| BLoC | Kontrol edilebilir sahte yanıtla üç sonuç, hata sonrası başarı ve ikinci hata doğrulanır. İlk hatadan sonraki çift dokunmada ilk çağrı dahil toplam iki repository çağrısı yapılır. |
| Tema | Açık ↔ koyu geçişi yüklemede ve dolu ekranda seçili günü, veriyi ve istek sayısını korur. D59 olmadan testte `ThemeCubit` üzerinden veya sistem temasıyla tetiklenebilir. |
| Widget | Dört ana durum × iki tema × üç ölçüm profili = 24 temel kombinasyon. Önerilen profiller 390 × 844, 320 × 568 ve 390 × 844’te %200 yazı. Taşma, kırpılma ve kapalı kalan kontroller olmamalı. Uzun öğretmen ve katılımcı adları, uzun tarih, üç basamaklı sayı ve sıradaki dersin yokluğu ayrıca sınanır. |
| Etkileşim | Gerçek düğmeye dokunarak hatadan başarıya geç. Bekleme sırasındaki tekrar dokunuşları, kaydırmayı, seçili menü öğesini ve ekran okuyucu etiketlerini kontrol et. |
| Bağımsız QA | Dolu ekranı iki Figma çerçevesiyle karşılaştır. Beş simgenin sırasını, seçili evi ve koyu temadaki açık menüyü kontrol et. iOS ve Android sonuçlarını ayrı kaydet. Dolu, boş ve ilk çağrıda hata veren sahte senaryoları nasıl açacağını teslimde belgele. Gerekirse yalnız geliştirme derlemesinde senaryo seçimi önerilir. Ulaşılamayan kontrol beklemede kalır. |

Geliştirme sırasında `apps/mobile/` içinde `flutter pub get`, `flutter analyze`, `flutter test`, `flutter devices` ve erişilebilen hedefte `flutter run` çalıştırılır. Sonuçlar [STATUS](STATUS.md) içinde kaydedilir. [İstemler](PROMPTS.md) bölüm 6 uygulamayı, bölüm 7 ve 8 bağımsız kontrolleri kapsar. Geliştirme sonrası komut ve sonuçları iş devri kaydından doğrula.

## Açık kararlar

- Bugünkü ve haftalık sayılara hangi ders durumlarının gireceği, hafta sınırı, öğrenci sayısının kapsamı ve sıradaki dersin gün dışına taşıp taşmayacağı ürün kararı bekliyor. Sahte veri doğrudan özet döndürür. DD-02 içinde kalıcı hesaplama kuralı kurulmaz.
- Tema tercihinin kalıcı saklanması, kullanıcıya sunulacağı yer ve D59'un teslimi açık. Test edilebilir açık/koyu görünüm için ayrı ayar ekranı gerekmiyor.
- Bildirim, menü ve ders kartı hedefleri onaylanana kadar yeni akış ekleme. Etkin olmayan öğeleri çalışıyormuş gibi sunma.
- Özgün varlıklar edinilene kadar yaklaşık kalan çizimleri veya yazı stillerini açıkça raporla. Yükleniyor, boş ve hata görünümlerini işlev ve erişilebilirlik açısından doğrula. Ayrı referans olmadan bu durumlar için Figma eşleşmesi iddia etme.
