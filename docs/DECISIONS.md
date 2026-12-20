# Karar kaydı

Bu kayıt yürürlükteki kararları, geçmişi ve açık seçimleri ayırır. Uygulama durumunu [STATUS](STATUS.md), teslim sınırlarını [ROADMAP](ROADMAP.md) gösterir. Seçilen teknolojiler ilgili görev açıldığında kurulur.

## Karar geçmişi

| No | Durum | Karar |
|---|---|---|
| 01 | Kesin | Flutter ve BLoC/Cubit. Riverpod önerisi iptal edildi. |
| 02 | Kesin | Özel NestJS API. PostgreSQL temel veri modeli. İleride admin paneli. |
| 03 | Kesin | Öğretmen, öğrenci ve veli. Grup ve kişi bazlı takip. |
| 04 | Kesin | Müfredat editörü yok. Ders bazında işlenen konu kaydı var. |
| 05 | Kesin | Ders ücreti uygulama içinden tahsil edilmeyecek. Ürün aboneliği ayrı. |
| 06 | Tasarım | Tek giriş, bağlı roller, iki tema. Ders Defteri geçici ad. |
| 07 | Tarihsel | İlk öneri tek repo, Next.js, Prisma, OpenAPI ve özellik bazlı modüler yapıydı. 09–11 ile kesinleşti. |
| 08 | Açık | Finans verisinin yerel/sunucu sınırı, devamsızlık, kimlik sağlayıcısı, yayın kimlikleri, abonelik fiyatı. |
| 09 | Kesin · 2026-12-20 | 07 güncellendi. Kullanıcı kararıyla mevcut Flutter projesini koruyarak mobil, API ve yönetimi tek depoda ayırıyoruz. `apps/mobile` Flutter, `apps/backend` NestJS, `apps/admin` Next.js. DD-00 yerleşimi, DD-01 ve DD-10 kapsamlarını etkiler. |
| 10 | Kesin · 2026-12-20 | 01 ve 07 kapsamındaki mobil seçimler kesinleşti. Mobilde Flutter + BLoC/Cubit, feature-first Clean Architecture. DD-02 ile sunum, domain ve veri sorumluluklarını özellik içinde ayır. |
| 11 | Kesin · 2026-12-20 | 02 ve 07 kapsamındaki sunucu seçimleri kesinleşti. Özel TypeScript NestJS modüler monoliti, PostgreSQL, Prisma, REST ve OpenAPI. DD-01 yalnız iskelet ve sağlık kontrolü, kimlik ve veri modeli DD-03 kapsamındadır. Firebase veya Supabase veri katmanı eklenmez. |
| 12 | Kesin · 2026-12-20 | 03–06 için erişim sınırı. Rol seçimi yetki vermez. Öğrenci kaydı hesaptan bağımsızdır. Özel notlar ve dosyalar aynı erişim sınırını izler. Yönetim paneline öğretmenlerin özel finans kayıtları varsayılan olarak kapalıdır. DD-03–DD-10. |
| 13 | Kesin · 2026-12-20 | D08 çakışması giderildi. DD-03 yalnız yönlendirme, davet oluşturma ve kullanma DD-05. Diğer yeni ekran atamaları ve alt görevler yol haritasında öneri olarak izlenir. |
| 14 | Tarihsel · 2026-12-20 | Önceki görev dağılımı karar 15 ile yürürlükten kalktı. Tek yazar ve depo üzerinden iş devri korundu. |
| 15 | Kesin · 2026-12-20 | Kullanıcı, ana geliştirme ile bağımsız incelemeyi ayırmak için DD-01 ve sonraki tüm görevlerde [AI iş akışını](AI_WORKFLOW.md) seçti. Codex mimari, geliştirme, otomatik testler, düzeltme, belgeler ve görev yönetiminden sorumludur. Claude Code bağımsız kod incelemesi yapar, ardından Antigravity bağımsız QA yürütür. Basit işlerde gereksiz adımlar atlanabilir. Kritik işlerde bağımsız inceleme ve doğrulama zorunludur. Commit kullanıcı onayı gerektirir. |
| 16 | Kesin · 2026-12-21 | Kullanıcı, ekranları ve akışları birlikte değerlendirmek için VoiceOver ve TalkBack ile sesli doğrulamayı tüm geliştirmeler bittikten sonraki [yayın öncesi son QA aşamasına](ROADMAP.md) erteledi. Dinleme DD-02 kapanış koşullarından çıkarıldı. Geliştirme sırasında semantik etiketler ve otomatik testler korunur. Karar 15 kapsamındaki bağımsız inceleme düzeni devam eder. |
| 17 | Kesin · 2026-12-21 | Otonom geliştirme ve oturum yönetimi. Kullanıcı, tekrarlanan istemleri ve gereksiz bağlam kullanımını azaltmak için Codex'in onaylı işi tek akışta yürütmesini seçti. Codex kendisine geri gönderilecek istem üretmez. Gerektiğinde Claude Code ve Antigravity için ayrı istemler verir. Yeni oturum [STATUS](STATUS.md) ve Git durumundan ilerler. Ürün kararları, önemli mimari değişiklikler, yeni görevler ve Git yazma işlemleri kullanıcı onayına bağlıdır. Karar 15'in rol ve bağımsız kontrol kuralları korunur. |

10–13, [devir kaydındaki](../DD-DEVIR.md) kullanıcı kararlarını eski önerilerden ayırır. Güncel iş paylaşımını 15 belirler. Teknoloji kararları değişmedi. [DD-00 incelemesi](DD-00-TEKNIK-INCELEME.md) tarihsel kanıttır. Oradaki araç ve dizin önerileri kendiliğinden yürürlüğe girmez.

## DD-01 · Uygulama kaydı

`apps/backend/` içinde önceki bir paket yöneticisi veya kilit dosyası yoktu. Bu nedenle önerilen npm ve `package-lock.json` kullanıldı. Seçim yalnızca backend için geçerlidir. [Kurulum ve test adımları](../BASLA.md).

## DD-02 · Tasarım referansı · 20 Aralık 2026

Figma MCP kotası nedeniyle ilk plan [yerel konseptin](design/konsept.png) sol ekranı ve [tasarım rehberi](design/DESIGN.md) ile hazırlandı. Ardından kullanıcı tarayıcıdan güncel tasarımı inceleyerek planı doğrulamayı seçti. [Teknik plan](DD-02-TEKNIK-PLAN.md) D01 dolu görünümü için açık ve koyu Figma çerçevelerini esas alır. Örnek veriler ve simgeler yeni ürün kararı oluşturmaz. D59 veya uygulama geliştirmesi için ayrıca talimat gerekir.

## Öneriler

- Bağımsız öğretmene bir çalışma alanı, aynı öğrenciye öğretmen başına ayrı profil ve ileride kurum desteği. [Mimari taslak](ARCHITECTURE.md) içindeki ilişkiler, indeksler ve kısıtlar nihai şema değildir.
- Docker Compose, otomatik OpenAPI istemci üretimi, ek mobil paketler, servis adayları ve [alt görev dağılımı](ROADMAP.md) ihtiyaç halinde değerlendirilecek.

## Açık kararlar · 08'in ayrıntıları

| Ne zaman | Ürün sahibiyle netleştirilecek konular |
|---|---|
| DD-03 modeli öncesi | Kimlik sağlayıcısı, alan sahipliği ve paylaşımı, çoklu üyelik, ek roller, hesap eşleştirme ve yönetici istisnaları. |
| Gerçek veri öncesi | Hesap silme, arşivleme ve geri yükleme, dosya ve çocuk verisi saklama, erişim ve veri minimizasyonu. Karar alınana kadar gerçek veri kullanma. |
| DD-06 öncesi | İptal, telafi, devamsızlıkta hak düşümü, duraklatmada süre, ders düzeltme ve paket hareketi. Öğretmenin giderleri, ödemeler, veliye gösterilen durum, cihaz/sunucu paylaşımı ve eşitleme sınırı. DD-09 bu kararı uygular. |
| İlgili entegrasyondan önce | Kalıcı ürün adı ve mağaza kimlikleri, yayın imzası, abonelik fiyatları, dağıtım ve bulut, bildirim, analitik, nesne depolama ve abonelik servisleri. Her biri ayrı karardır. |

Karar değişince tarih, gerekçe, etkilenen görev ve önceki karar numarasını ekle. İlgili ürün ve mimari metnini aynı değişiklikte güncelle.
