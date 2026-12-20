# Ders Defteri · VS Code proje devri

20 Aralık 2026 • student_tracker • DD-00 sonrası

Bu dosya tek seferlik devir kaydıdır. Depodaki son kullanıcı kararları ve doğrulanmış güncel durum önceliklidir. Birleştirmeden sonra bu kaydı tarihsel referans olarak tut. Her yeni oturumda AGENTS.md, docs/STATUS.md, docs/DECISIONS.md ve ilgili görev belgesiyle başla. Önceki sohbet erişimi gerekmez.

## İlk görev · Bağlamı birleştir

1. Git kökünü, dalı, son commit'i, izlenmeyen dosyaları ve mevcut değişiklikleri kontrol et. AGENTS.md, CLAUDE.md, BASLA.md, README.md, docs altındaki ürün, kararlar, mimari, yol haritası, durum, istem ve tasarım dosyalarını oku. DD-00-TEKNIK-INCELEME.md varsa raporu tarihsel kanıt olarak kullan. Yoksa aşağıdaki özet yeterlidir. Görev talimatı olarak eski promptları çalıştırma.
2. Mevcut kullanıcı metnini koruyarak kesin kararları docs/DECISIONS.md içinde takip edilebilir bir kayda dönüştür. docs/ARCHITECTURE.md ve AGENTS.md ile tutarlı hale getir. CLAUDE.md içindeki @AGENTS.md içe aktarımını koru. Başlangıç komutları mevcut Flutter uygulamasını yeniden yaratmamalı. Eski yönergelerde çelişki varsa düzelt.
3. Ekran haritasını docs/ROADMAP.md ile karşılaştır. D08 için DD-03 sadece yönlendirme, gerçek davet DD-05. Güncel yerel screens.json ve FIGMA.md ile kodları, isimleri ve her iki tema bağlantısını karşılaştır. Mevcut görev sahipliğini sessizce değiştirme. Açıkta kalan ekranları önerilen alt görevlere ekle. Her alt görev için ölçülebilir kabul kriteri yaz. Belgeleri gereksiz yere çoğaltma.
4. docs/STATUS.md içindeki kişisel makine yollarını göreli hale getir. Son doğrulamayı, başlatılmamış işleri ve bir sonraki görevi kaydet. Gerçek repo DD-01'i geçmişse durumu geriye alma. Henüz yapılmamış test veya geliştirmeyi tamamlandı sayma.
5. Bu ilk görevde sadece belgeleri düzenle. Yeni uygulama oluşturma, kodu veya .gitignore dosyalarını değiştirme, bağımlılık kurma, stage, commit ya da push yapma. İzlenmeyen dosyaları incelemeye dahil et. Yerel Markdown bağlantılarını, 82 benzersiz ekran kodunu ve 164 tema URL'sini kontrol et. Canlı hedefleri açamadıysan belirt. Sonuçta değişen belgeleri, kalan çelişkileri, gerçek Git durumunu ve DD-01 için tek bir uygulanabilir sonraki adımı Türkçe raporla. Kullanıcıya sır veya kişisel yol gösterme.

## DD-00 anlık görüntüsü

Tek Git kökü student_tracker. Mevcut Flutter projesi apps/mobile altında ve platform dosyaları korundu. apps/backend ile apps/admin yalnız .gitkeep içeriyordu. Rapor anında main dalında 0 commit, 147 izlenmeyen dosya, uzak depo yok. Bu sayıları yeniden kontrol et. İlk yerel commit öncesi içerik ve gizli dosya incelemesi önerildi. Sadece sahibinin talimatıyla commit al.

Flutter analizi temiz. İlk çalıştırmada sayaç testi 1/1 başarılı. Son salt okunur denemede native_assets.json yazılamadığı için test gövdesi çalışmadı. ADB geçici log yazamadı. Gerçek cihaz açılışı ve platform derlemeleri doğrulanmadı. Bu bulgular tek başına Flutter veya JDK değiştirmeyi gerektirmez. Node ve npm vardı. Docker Engine ve PostgreSQL henüz doğrulanmamıştı. Figma MCP kota engeli canlı görsel karşılaştırmayı sınırladı.

## Kesin teknik yön

- Tek repo. Flutter uygulaması apps/mobile, özel TypeScript NestJS API apps/backend, ileride Next.js yönetimi apps/admin. Mevcut uygulamayı taşıma veya yeniden oluşturma.
- Mobilde feature-first Clean Architecture, BLoC/Cubit. Riverpod ekleme. Karmaşık akışlarda BLoC, sade tercihlerde Cubit. Widget içinde ağ isteği ve kritik iş kuralı çalıştırma.
- Backend modüler monolit. PostgreSQL, Prisma, REST ve OpenAPI. Bu teknolojilerin seçilmiş olması ilk teslimde hepsinin kurulacağı anlamına gelmez.
- İlk sürüm kişisel öğretmen alanlarıyla başlayabilir. Kurum desteği bir genişleme olasılığıdır. Firebase veya Supabase'i veri katmanı olarak kendiliğinden ekleme. Bildirim, analitik, nesne depolama, abonelik ve kimlik servisleri ayrı kararlardır.
- Türkçe iletişim, İngilizce kod tanımlayıcıları. Proje adı student_tracker. Ders Defteri geçici ürün adı. Kalıcı mağaza kimlikleri, yayın imzası ve fiyatlar belirlenmedi.

## Ürün sınırları

- Ortak giriş, bağlı roller arasında seçim. Kişi hem veli hem öğretmen olabilir. Rol seçimi yeni yetki vermez. Öğretmen, hesap açmamış bir öğrenciye ders planlayabilir. Öğrenci ve veli ayrı davetlerle eşleşir. Öğrenci farklı öğretmenlerden ders alabilir, veli birden fazla çocuğu izleyebilir.
- Öğretmen bireysel ve grup derslerini planlar. Öğrenci talep açar. Öğretmen onaylarsa ders kesinleşir, farklı saat önerirse öğrenci kabul eder. Müsaitlik, tatiller, ders arası, tekrar ve çakışma önemli. Bir seride tek ders, bu ve sonraki dersler veya tüm seri düzenlenebilir. Geçmişte tamamlanan kayıtlar korunur.
- Ders başlatma, duraklatma, süre, önceki not ve ödev, katılım, işlenen konu, sonraki hedef, ödev ve değerlendirme. Öğretmenin kendi müfredatını oluşturacağı editör kapsam dışı. Hedef tanımsızken hayalî ilerleme yüzdesi gösterme.
- Derste ortak içerik olabilir. Yoklama, not, ücret, paket hakkı ve ödev teslimi kişi bazlıdır. Özel not varsayılan olarak öğretmene aittir. Gerekirse öğrenciye, veliye veya ikisine paylaşılır. Dosya erişimi de aynı sınırı izler.
- Ödev atama, teslim, düzeltme, kontrol, doğru/yanlış/boş, soru görseli ve kaynaklar. Öğrencide ödeve bağlı Pomodoro, yanlış defteri, deneme, hedef ve kişisel rozetler. Bireysel çalışma süresi ile akademik başarı ayrı göstergelerdir. Velide katılım, bağlı çocuk, paylaşılan ödev ve ilerleme, haftalık rapor ve ödeme durumu.
- Öğrenciden uygulama içinde özel ders ücreti alınmaz. Öğretmen dışarıda aldığı ödemeyi kaydeder. Gerçekleşen ders bedeli, tahsilat, kısmi bakiye ve gider ayrıdır. Paket, saat, ders başı, hafta, ay, deneme ve öğrenciye özel ücretler desteklenebilir. Platform aboneliği ayrı modüldür.
- İleriki kapsamda bildirim, mesajlar, şablonlar, arşiv, takvim, çevrim dışı taslaklar, widget, dışa aktarma, sesli not ve yapay zekâ taslakları yer alır. Öğretmen onaylamadan otomatik değerlendirme paylaşılmaz. Admin panelinde platform aboneliği ve işletim verileri önceliklidir. Öğretmenlerin özel finans kayıtları varsayılan olarak kapalıdır.

## Sonraki geliştirme görevi · DD-01

Bu bölümü kullanıcı DD-01'i başlattığında uygula.

- Kaynakları koru. Uygulama testleri için dışlanan derleme, önbellek ve geçici dosyaların üretilmesine izin veren yerel ortam kullan. Tam salt okunur incelemede yazılamayan kontrolleri başarısız uygulama testi diye yorumlama.
- apps/mobile içinde flutter analyze, flutter test ve flutter devices çalıştır. Erişilebilir bir iOS simülatöründe veya Android cihazında uygulamayı aç. Platformu ve sonucu kaydet. Cihaz yoksa açılış kontrolünü bekliyor olarak bırak. Mevcut importları, SDK değerlerini ve kimlikleri gerekçesiz değiştirme.
- apps/backend boşsa NestJS TypeScript iskeleti kur. Mevcut kod varsa inceleyip devam et. İç içe Git deposu oluşturma. Başka bir karar yoksa npm ve package-lock.json önerilir. Sağlık yolu GET /api/v1/health, HTTP 200 ve tam JSON gövdesi `{"status":"ok"}`. Uygulama ve e2e testinde aynı prefix yapılandırmasını kullan.
- Backend build, unit, e2e ve gerçekten başlatılmış yerel sunucuya HTTP isteği ile doğrula. Yalnızca kendi başlattığın süreci kapat. Gerçek komutları, sonuçları ve çalışmayan kontrolleri kaydet. Bu görevde PostgreSQL, Prisma, kimlik doğrulama, ödeme, ürün arayüzü veya Next.js kurulumu yok.
- Çalışan uygulamalar, testler ve eksik kontroller doğrulanana kadar görevi DONE sayma. DD-02'ye kendiliğinden geçme.

## Mimari çalışma notları

### Flutter · DD-02

Önce D01. DashboardBloc, ThemeCubit, sahte repository, yükleniyor/dolu/boş/hata ve yeniden dene. Akış sunum → gerektiğinde use case → repository arayüzü. Veri katmanı arayüzü uygular. Yerleşim lib/app, lib/core, lib/design_system ve lib/features/dashboard/{data,domain,presentation}. Boş soyutlamalar veya toplu paket kurulumu yapma.

İki tema, Fraunces Black başlıklar, DM Sans metinler, pastel organik kartlar, el çizimi vurgular ve kapsül menü. Ana referans docs/design/DESIGN.md ve FIGMA.md. 390 × 844, dar ekran ve büyütülmüş yazıyla test et. Renkleri merkezi tut. Figma erişimi yoksa konsept.png ilk kompozisyonu anlatır. Bu görseli ekran yerine kullanma, yaklaşık sonuçları belirt. BLoC ve widget testlerinde başarısızlıktan yeniden denemeyi de doğrula.

### PostgreSQL ve erişim · DD-03 öncesi karar taslağı

Kullanıcı hesabını öğretmenin tuttuğu öğrenci kaydından ayır. Aşağıdaki model öneridir. Yetki, alan ve kimlik kararlarını netleştirdikten sonra Prisma şemasına dönüştür.

```mermaid
erDiagram
  USER ||--o{ MEMBERSHIP : has
  WORKSPACE ||--o{ MEMBERSHIP : contains
  MEMBERSHIP ||--o{ MEMBERSHIP_ROLE : holds
  WORKSPACE ||--o{ STUDENT : owns
  STUDENT ||--o| STUDENT_ACCOUNT : linked
  USER ||--o{ STUDENT_ACCOUNT : uses
  USER ||--o{ GUARDIAN_LINK : guards
  STUDENT ||--o{ GUARDIAN_LINK : permits
  WORKSPACE ||--o{ LESSON : owns
  LESSON ||--o{ LESSON_PARTICIPANT : has
  STUDENT ||--o{ LESSON_PARTICIPANT : attends
  LESSON_PARTICIPANT ||--o{ STUDENT_NOTE : has
  LESSON ||--o{ HOMEWORK : assigns
  HOMEWORK ||--o{ HOMEWORK_RECIPIENT : reaches
  STUDENT ||--o{ HOMEWORK_RECIPIENT : receives
```

- Aday kısıtlar → membership(workspace_id,user_id), membership_role(membership_id,role), lesson_participant(workspace_id,lesson_id,student_id) benzersiz. Katılımı aynı alandaki ders ve öğrenciye bileşik yabancı anahtarlarla bağla. Takvim için (workspace_id,starts_at), öğrenci geçmişi için (workspace_id,student_id,lesson_id) indekslerini sorgularla değerlendir.
- Öneri → her bağımsız öğretmene ayrı çalışma alanı, aynı öğrencinin her öğretmende ayrı profili. İstemciden gelen rol ve alan kimliği tek başına yeterli olmaz. Veli bağlantısı iptalinde erişimi kes. Diğer öğretmen, başka veli, özel not ve grup arkadaşının ücretine erişememe testlerini ekle.
- Açık konular → kimlik sağlayıcısı, çalışma alanı paylaşımı, admin istisnaları, hesap silme, dosya ve çocuk verisi saklama. Gerçek veri kullanmadan önce karar kaydı oluştur. Geliştirme ve testte sentetik veri kullan.

### Backend · DD-03–DD-09

- Önce kimlik ve erişim, ardından hesapsız öğrenci oluşturma, listeleme ve tekrar açma. OpenAPI sözleşmesinde hata kodları, sayfalama ve yetkiler tanımlanmalı. İkinci öğretmen ilk öğretmenin öğrencisine erişememeli.
- Ders planlandı → sürüyor → tamamlandı. Erteleme ve iptal ayrı sonuçlar. Zamanı geçmiş ve sonucu girilmemiş dersler işlem bekler. Ders başına bir katılımcının devamsızlığı grubu iptal etmez.
- DD-06 öncesinde iptal, telafi, devamsızlıkta hak düşümü, ders düzeltme ve finans verisinin yerel/sunucu sınırını karara bağla. Özellikle öğretmenin kişisel giderleriyle veliye gösterilecek durumun ayrımını netleştir. Tüm finans verisini varsayılan olarak buluta taşıma.
- Sunucuya ait ders tamamlama sonuçlarını tek transaction ve tekrar istek korumasıyla yönet. Aynı veya farklı işlem anahtarlarıyla gelen eşzamanlı iki isteğin paket hakkını bir kez düşmesini test et. Bildirimleri başarılı işlemden sonra üret. Saat dilimi ve para hassasiyeti için ayrı testler yaz.

## Çalışma düzeni

Önerilen paylaşım → Codex planlama ve inceleme, Claude Code uygulama, Antigravity doğrulama. Tek araçla da aynı görevler yürütülebilir. Aynı değişikliğin tek yazarı olsun. Görev sonunda belgeye dal, başlangıç commit'i varsa kimliği, değişen dosyalar, yapılan testler ve kalan ilk adımı yaz. İleride verilen kararları docs/DECISIONS.md içinde güncelle. Harici sohbet onayı bekleme. Ürün sahibinin seçmesi gereken gerçek kararları doğrudan geliştirme ortamında sor.

## Ekran sahipliği önerisi

Her kodun bir birincil teslimi var. D08'in rol ekranından erişimi DD-03, davet kullanımı DD-05. DD-10 alt görevleri kapsamı yönetmek için öneridir. Bunlar tamamlanmış geliştirmeler değildir.

| Görev | Ekranlar | Asgari kabul |
|---|---|---|
| DD-02 | D01 Öğretmenin günü, D59 Görünüm | D01 iki temada ve dört veri durumunda taşmadan açılır. |
| DD-03 | D05 Hoş geldin, D06 Giriş yap, D07 Rol seçimi, D09 Hesabım | Yalnız bağlı roller seçilir. |
| DD-04 | D02 Öğrenci profili, D11 Öğrencilerim, D12 Yeni öğrenci, D65 Öğrenci arşivi | Hesapsız öğrenci eklenir, listelenir ve arşivlenir. |
| DD-05 | D08 Davetle katıl, D13 Davetler | Süresi geçen veya kullanılmış davet reddedilir. |
| DD-06 | D17 Takvim, D18 Yeni ders, D19 Ders tekrarı, D20 Müsait saatler, D21 Ders talepleri, D22 Saat önerisi gönder, D23 Ders detayı, D24 Aktif ders, D25 Yeni not, D26 Ders sonu, D27 Konu takibi, D28 Ders özeti, D66 Ders durumu, D67 Not görünürlüğü, D82 Gün sonu | Ders bir kez tamamlanır. Özel not öğretmenle kalır. |
| DD-07 | D14 Gruplarım, D15 Yeni grup, D16 Yoklama, D29 Ödev takibi, D30 Ödev ata, D31 Ödev kontrolü, D32 Kütüphane, D33 Şablonlar, D34 Öğrenci dosyası | Grup katılımı ve ödev teslimleri kişi bazında ayrılır. |
| DD-08 | D03 Öğrencinin günü, D04 Veli özeti, D41 Derslerim, D42 Ders talebi, D43 Saat önerisini onayla, D44 Ödevlerim, D45 Ödev teslimi, D47 Gelişimim, D53 Çocuklarım, D54 Ders geçmişi, D55 Ödev durumu, D57 Haftalık rapor, D58 Gelişim raporu, D71 Konularım, D72 Ders ayrıntısı, D73 Talep gönderildi, D74 Çalışma planı, D79 İkinci çocuk | Bağlı öğrenci ve veli yalnız kendi kapsamlarını görür. |
| DD-08A | D46 Odaklan, D48 Yanlış defteri, D49 Soru ekle, D50 Denemelerim, D51 Yeni deneme, D52 Rozetler, D75 Odak süresi, D76 Odak oturumu | Çalışma oturumu bir kez kaydedilir. Yanlış soru ve netler kişiye aittir. |
| DD-09 | D35 Gelir ve gider, D36 Ödeme takibi, D37 Tahsilat kaydı, D38 Gider ekle, D39 Ders paketi, D40 Raporlar, D56 Ödemeler, D68 Paket hareketleri, D69 Ücretlendirme | Kısmi ödeme doğru bakiye verir. Veli gider göremez. |
| DD-10A | D60 Bildirimler, D64 Hatırlatmalar | Doğru alıcıya kendi tercihine göre hatırlatma gider. |
| DD-10B | D10 Üyelik | Uygulama üyeliği ders tahsilatından ayrı kalır. |
| DD-10C | D70 Öğretmen gelişim raporu, D78 Rapor hazır, D80 Veli PDF özeti | Rapor içeriği alıcı yetkisine göre ayrılır. |
| DD-10H | D61 Mesajlar, D62 Sohbet | Sohbet yalnız katılımcılarına açılır. |
| DD-10I | D63 Bağlantılar, D81 Ana ekran araçları | Takvim ve widget gizlilik tercihine uyar. |
| DD-10J | D77 Akıllı özet | Onaylanmamış özet paylaşılmaz. |

DD-10D yönetim paneli, DD-10E yayın, DD-10F operasyon ve DD-10G regresyon ayrı işlerdir. Mevcut 82 mobil tasarımda bu işler için ayrı ekran kodu yoktur.
