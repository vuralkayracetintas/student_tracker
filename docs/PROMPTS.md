# Kopyalanabilir görev istemleri

[AI iş akışını](AI_WORKFLOW.md) ve [aktif görevi](STATUS.md) esas al. Her blok ayrı bir araç ve aşama içindir. Yalnız kullanıcının başlattığı görevi yürüt. Aşağıdaki istemler çalıştırma kanıtı değildir.

Codex her geliştirme tesliminde inceleme ve QA istemlerini gerçek dal, başlangıç commit'i, değişen ve yeni dosyalar, kabul ölçütleri, riskler, çalıştırılan komutlar ve kalan eksiklerle somutlaştırır. İki metni de doğrudan kopyalanabilir biçimde sunar. Önce Claude Code, ardından Antigravity kullanılır. Basit görevlerde gereksiz adımlar isteğe bağlı işaretlenir. Kritik görevlerde ikisinin de gerçek sonuçları gerekir.

## 1 · Codex · DD-00 (envanteri tekrarlamak için)

```text
AGENTS.md, docs/STATUS.md, docs/DECISIONS.md, docs/PRODUCT.md, docs/ARCHITECTURE.md ve docs/ROADMAP.md dosyalarını oku. Yalnızca DD-00 görevini yap. Hiçbir dosyaya yazma ve paket kurma. Repo kökünü, mevcut uygulamaları, Git durumunu, Flutter/Dart ve Node sürümlerini, paket yöneticisini ve mevcut testleri kontrol et. Bu projede kesinleşen kararları, eksik bağımlılıkları ve DD-01 için mevcut dosyaları ezmeyecek bir planı çıkar. Mevcut Flutter uygulaması varsa yeniden oluşturma.
```

## 2 · Codex · DD-01 geliştirme

```text
AGENTS.md, docs/AI_WORKFLOW.md, docs/STATUS.md, docs/DECISIONS.md, docs/PRODUCT.md, docs/ARCHITECTURE.md ve docs/ROADMAP.md içindeki DD-01 kapsamını oku. Yalnız DD-01'i planla ve uygula. Dalı, başlangıç commit'ini, mevcut farkları ve izlenmeyen dosyaları kontrol et. Başkasının çalışmasını koru.

apps/mobile projesini yeniden oluşturma. Importları, SDK değerlerini ve kimlikleri koru. Gerekirse başlangıç testini güncelle. Dışlanan geçici çıktılara izin veren yerel ortamda flutter analyze, flutter test ve flutter devices çalıştır. Erişilebilir iOS simülatörü veya Android cihazında açılışı doğrula. Cihaz yoksa beklemede bırak.

apps/backend içeriğini incele. Yalnız yer tutucu varsa iç içe Git oluşturmadan TypeScript NestJS kur. Kod varsa koruyarak devam et. Başka karar veya kilit yoksa npm ve package-lock.json önerilir. Uygulamada ve e2e testinde aynı önek yapılandırmasını kullan. GET /api/v1/health HTTP 200 ve tam {"status":"ok"} döndürsün. Birim ve e2e testlerini yaz. Build, unit, e2e ve gerçekten başlattığın yerel sunucuya HTTP isteğiyle doğrula. Yalnız kendi sürecini kapat.

PostgreSQL, Prisma, auth, ödeme, bulut, ürün arayüzü veya Next.js ekleme. İki uygulamanın komutlarını, değişen dosyaları, paket yöneticisini, platformu, gerçek sonuçları ve engelleri belgele. Claude Code ve Antigravity için bölüm 3 ve 4'ü bu teslimin gerçek değişikliklerine göre düzenleyip ayrı ayrı sun. docs/STATUS.md içinde bağımsız kontrolleri sonuç gelene kadar beklemede tut. DD-02'ye geçme. Stage, commit veya push yapma.
```

## 3 · Claude Code · DD-01 düzeltmelerinin bağımsız incelemesi

```text
DD-01 için yalnızca düzeltmeleri ve etkilerini salt okunur incele. AGENTS.md, CLAUDE.md ve docs/{AI_WORKFLOW,STATUS,DECISIONS,ROADMAP,ARCHITECTURE}.md dosyalarını oku. Dosya yazma, kurulum, test, derleme, otomatik düzeltme veya Git yazımı yapma.

main dalı, başlangıç d687527. git status --short --branch, git diff, git diff --cached ve git ls-files --others --exclude-standard ile kontrol et. apps/backend içindeki 12 dosya henüz izlenmiyor. docs/STATUS.md güncel teslim komutuyla SHA-256 9539b52d7b3078383929226762782e60e1a27585ba7933e62808f87985d69e95 değerini doğrula. Uyuşmazlığı belirt, başka sürümün sonuçlarını taşıma.

İlk incelemeden sonra package.json, tsconfig.json, src/main.ts, src/create-app.ts, src/health/health.controller.ts ve test/health.e2e-spec.ts değişti. tsconfig.build.json, src/port.ts ve test/port.spec.ts eklendi. BASLA.md, docs/ROADMAP.md, docs/STATUS.md ve docs/PROMPTS.md güncellendi. DD-02, veritabanı, auth, ödeme, bulut ve admin kapsam dışı.

M1 ve L1–L6 kararlarını mevcut kodla karşılaştır. Tip kontrolü üç test dosyasını kapsıyor mu? Derleme yalnız src içeriğini dist/main.js girişiyle üretiyor mu? Node 22/24 test keşfi, PORT doğrulaması, yalnız 127.0.0.1 üzerinde dinleme, açılış hataları ve Express başlık ayarlarını incele. Ortak createApp ile GET /api/v1/health HTTP 200 ve tam {"status":"ok"} dönmeli. Cache-Control no-store olmalı ve X-Powered-By bulunmamalı. GET /health, POST /api/v1/health ve GET /api/v2/health için 404 kapsamını kontrol et.

Sürümü, kapanan ve açık kalan bulguları, yeni riskleri ve test boşluklarını Türkçe raporla. Her bulguda önem, dosya ve satır, tetikleyici koşul, kanıt, beklenen ve gerçek davranış, etki ve önerilen testi ver. Varsayımları ayır. Düzeltmeyi Codex'e bırak.
```

## 4 · Antigravity · DD-01 düzeltmelerinin bağımsız QA kontrolü

```text
Claude Code incelemesinden sonra aynı DD-01 düzeltmelerini bağımsız doğrula. AGENTS.md ve docs/{AI_WORKFLOW,STATUS,DECISIONS,ROADMAP,ARCHITECTURE}.md dosyalarını oku. Kaynak, ayar, belge, test, bağımlılık ve kilit dosyalarını değiştirme. Kurulum, otomatik düzeltme veya Git yazımı yapma. Yalnız dışlanan derleme, önbellek ve geçici test çıktıları üret.

main dalı, başlangıç d687527. git status --short --branch, git diff, git diff --cached ve git ls-files --others --exclude-standard ile kontrol et. apps/backend içindeki 12 dosya henüz izlenmiyor. docs/STATUS.md güncel teslim komutuyla SHA-256 9539b52d7b3078383929226762782e60e1a27585ba7933e62808f87985d69e95 değerini doğrula. Uyuşmazlığı belirt, başka sürümün sonuçlarını taşıma.

İlk incelemeden sonra package.json, tsconfig.json, src/main.ts, src/create-app.ts, src/health/health.controller.ts ve test/health.e2e-spec.ts değişti. tsconfig.build.json, src/port.ts ve test/port.spec.ts eklendi. BASLA.md, docs/ROADMAP.md, docs/STATUS.md ve docs/PROMPTS.md güncellendi. DD-02, veritabanı, auth, ödeme, bulut ve admin kapsam dışı.

apps/backend içinde node -v, npm run typecheck, npm run build, npm test ve npm run test:e2e çalıştır. Mevcut Node sürümünü kullan. Birim 3/3 ve e2e 4/4 bekle. node_modules/.bin/tsc --listFilesOnly ile üç test dosyasını kontrol et. PORT='' node dist/main.js ve PORT=abc node dist/main.js için dinlemeden açıklayıcı hata ve çıkış kodu 1 bekle. Beklenmeyen açılışta yalnız kendi sürecini durdur.

PORT=3000 npm start çalıştır. Port doluysa boş bir port seç ve adresleri güncelle. Başka terminalde şu istekleri çalıştır.
curl -i http://127.0.0.1:3000/api/v1/health
curl -i http://127.0.0.1:3000/health
curl -i -X POST http://127.0.0.1:3000/api/v1/health
curl -i http://127.0.0.1:3000/api/v2/health
İlk yanıtta 200, application/json, yalnız {"status":"ok"}, Cache-Control no-store ve X-Powered-By başlığının bulunmamasını doğrula. Diğer üçü 404 olmalı. Hesap veya özel veri gerekmez. Yalnız başlattığın süreçleri kapat.

Mobil değişmedi. Dokunma erişimi varsa apps/mobile içinde flutter devices ve flutter run --no-pub ile iPhone 17 (iOS 27.0) simülatöründe veya erişilebilir iOS/Android hedefinde + düğmesine gerçekten dokunarak 0 → 1 geçişini doğrula. Erişim yoksa ortam engelini ayrı tut. Widget testini gerçek dokunma olarak sayma.

Sürümü, platformu, komutları, beklenen ve gözlenen sonuçları, varsa engeli ve tekrar adımlarını Türkçe raporla. Çalışma ağacını tekrar kontrol et, düzeltmeyi Codex'e bırak.
```

## 5 · Codex · Bulgular, düzeltmeler ve kapanış

```text
AGENTS.md, docs/AI_WORKFLOW.md, docs/STATUS.md ve docs/ROADMAP.md üzerinden aktif görevi ve incelenen sürümü doğrula. Claude Code ve Antigravity'nin yalnızca gerçekten alınmış raporlarını ayrı değerlendir. Eksik zorunlu sonuçları beklemede bırak. Her bulguyu kod ve kabul ölçütleriyle karşılaştır. Doğrulanan hataları kapsam içinde düzelt, reddettiğin bulguları gerekçelendir. Uygun regresyon testini ekle, başarısız senaryoyu ve etkilenen testleri tekrar çalıştır.

Değişen risklere göre yeniden inceleme ve QA kapsamını belirle. Yeni geliştirme teslimi varsa her iki araca özel güncel istemleri ver. Kritik düzeltmeleri bağımsız doğrulama olmadan kapatma. docs/STATUS.md içine gerçek sonuçları, kalan riskleri, engelleri ve sonraki adımı kaydet. Zorunlu kontroller eksikken DONE verme. Kullanıcı onayı olmadan stage veya commit yapma. Push yapma. Sonraki göreve kendiliğinden geçme.
```

## 6 · Codex · DD-02 geliştirme

```text
AGENTS.md, docs/AI_WORKFLOW.md, docs/STATUS.md, docs/DECISIONS.md, docs/ROADMAP.md, docs/PRODUCT.md ve docs/ARCHITECTURE.md dosyalarını oku. Yalnız kullanıcı DD-02'yi başlattıysa ve DD-01 doğrulandıysa DD-02'nin onaylı kapsamını planla ve uygula.

docs/design/DESIGN.md ve docs/design/FIGMA.md içindeki D01 açık/koyu referanslarını incele. Figma erişimi yoksa docs/design/konsept.png görselinin sol ekranı ve renk tablosu üzerinden yaklaşık çalıştığını belirt. Görseli arka plan yapma. apps/mobile içinde feature-first Clean Architecture, DashboardBloc, ThemeCubit, sahte repository ve ortak tema ile öğretmenin gününü geliştir. Onaysız ek ekran, gerçek API veya auth ekleme.

Yükleniyor, dolu, boş, hata ve yeniden denemeyi BLoC ve widget testleriyle doğrula. İki temayı 390 × 844, dar ekran ve büyütülmüş yazıyla kontrol et. Analiz ve testleri çalıştır. Gerçek sonuçları kaydet. Bölüm 7 ve 8'i gerçek değişikliklere göre uyarlayıp iki bağımsız istem ver. Çalışmayan kontrolleri beklemede bırak. Stage, commit veya push yapma.
```

## 7 · Claude Code · DD-02 bağımsız kod incelemesi

```text
AGENTS.md, CLAUDE.md, docs/AI_WORKFLOW.md, docs/STATUS.md, docs/ROADMAP.md, docs/ARCHITECTURE.md ve docs/design/DESIGN.md üzerinden DD-02 değişikliklerini incele. Başlangıç commit'i, çalışma ağacı ve izlenmeyen dosyaları kapsa. Kaynak, test veya belge değiştirme. Paket kurma, otomatik düzeltme veya Git yazımı yapma.

apps/mobile altında DashboardBloc ve ThemeCubit sorumluluklarını, sahte repository sınırını, domain bağımsızlığını, tema değerlerini ve widget içindeki iş kurallarını denetle. Yükleniyor, dolu, boş, hata, art arda yeniden deneme ve tema değişimi sırasında durum kaybı risklerini incele. Gereksiz yeniden çizim, bağımlılık, gerçek veri kullanımı, test boşlukları ve kapsam dışı özellikleri değerlendir. Her bulguyu önem, dosya/satır, kanıt, etki ve test önerisiyle bildir. Görsel doğrulamayı yapılmış sayma.
```

## 8 · Antigravity · DD-02 bağımsız QA

```text
Claude Code incelemesi sonrasında aynı DD-02 değişikliklerini AGENTS.md, docs/AI_WORKFLOW.md, docs/STATUS.md, docs/ROADMAP.md ve docs/design/DESIGN.md ile karşılaştır. Kaynak, test, belge, bağımlılık veya ayar değiştirme. Yalnız dışlanan geçici test ve derleme çıktıları üret. Paket kurma ve Git yazımı yapma.

apps/mobile içinde flutter analyze --no-pub ve flutter test --no-pub çalıştır. D01'in yükleniyor, dolu, boş ve hata durumlarını, hata sonrası yeniden denemeyi ve tema geçişini erişilebilir senaryolarla doğrula. İki temada 390 × 844, dar ekran ve büyütülmüş metinle taşma, okunabilirlik, kaydırma, menü ve çalışma zamanı hatalarını kontrol et. docs/design/FIGMA.md içindeki D01 açık/koyu ekranlarıyla görsel karşılaştırma yap. Erişim yoksa canlı karşılaştırmayı engellendi olarak bildir. Konsept görseliyle yapılan kontrolü ayrı yaz.

Platform, ekran ölçüsü, tema, senaryo, komut, beklenen ve gözlenen sonuç ile tekrar adımlarını raporla. Erişilemeyen durumları geçti sayma. Düzeltmeleri Codex'e bırak.
```

## 9 · Yeni oturumda devam

```text
AGENTS.md, docs/AI_WORKFLOW.md, docs/STATUS.md, docs/DECISIONS.md ve docs/ROADMAP.md içindeki ilgili görevle başla. Git durumunu ve izlenmeyen dosyaları kontrol et. Aktif görev, rolün, yazma sınırın, önceki doğrulamalar ve eksikleri özetle. Geçmiş devir belgelerindeki eski görev dağılımını kullanma. Durum kaydı ile çalışma ağacı çelişirse önce gerçek durumu bildir. Yalnızca istenen adımı yürüt. İnceleme ve QA sırasında yalnız raporla. Codex görev kaydını günceller. Sonraki adımı, aracı ve istemi belirt.
```
