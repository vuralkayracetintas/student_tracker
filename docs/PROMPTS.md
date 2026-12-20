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
AGENTS.md, docs/AI_WORKFLOW.md, docs/STATUS.md, docs/DECISIONS.md, docs/ROADMAP.md, docs/PRODUCT.md, docs/ARCHITECTURE.md ve docs/DD-02-TEKNIK-PLAN.md dosyalarını oku. Yalnız kullanıcı DD-02 geliştirmesini başlattıysa ve DD-01 doğrulandıysa D01'i uygula. Plandaki önerileri ürün kararı sayma. D59'u ayrıca onaylanmadan ekleme.

docs/design/DESIGN.md ve docs/design/FIGMA.md içindeki D01 açık/koyu referanslarını incele. MCP kotası doluysa çerçeveleri tarayıcıda aç. Erişim yoksa teknik plandaki D01 ölçülerini ve tasarım rehberindeki renkleri kullanıp yaklaşık kalan ayrıntıları belirt. Konseptteki eski hitap ve menü yerine kişisel karşılama ve beş simgeli menüyü esas al. Görseli arka plan yapma. apps/mobile içinde feature-first Clean Architecture, DashboardBloc, ThemeCubit, sahte repository ve ortak tema ile öğretmenin gününü geliştir. Onaysız ek ekran, gerçek API veya auth ekleme.

Yükleniyor, dolu, boş, hata ve yeniden denemeyi BLoC ve widget testleriyle doğrula. İki temayı 390 × 844, dar ekran ve büyütülmüş yazıyla kontrol et. Analiz ve testleri çalıştır. Gerçek sonuçları kaydet. Bölüm 7 ve 8'i gerçek değişikliklere göre uyarlayıp iki bağımsız istem ver. Çalışmayan kontrolleri beklemede bırak. Stage, commit veya push yapma.
```

## 7 · Claude Code · DD-02 N1 fark incelemesi

```text
DD-02 D01 için yalnız N1 farkını bağımsız ve salt okunur incele. AGENTS.md, CLAUDE.md, docs/AI_WORKFLOW.md, docs/STATUS.md ve docs/DD-02-TEKNIK-PLAN.md ile başla. main / bcddc84 üzerindeki çalışma ağacında izlenmeyenleri de dahil et. STATUS'taki komutlarla incelenmiş 23 dosyanın değişmediğini ve ios/Runner/Info.plist dahil 24 dosyalı özetin 07bd57cd9d02109c1918925d360afaa6f662e5164d29c18435ebf44e3089e2fa olduğunu doğrula.

apps/mobile/ios/Runner/Info.plist içinde yalnız CFBundleLocalizations = [tr] eklendiğini, lib/l10n ve MaterialApp dilleriyle uyumu, paket kimliği ve diğer anahtarların korunduğunu denetle. N1 sonucunu ve varsa yeni bulguyu dosya, satır, önem ve kanıtıyla yaz. Sesli VoiceOver testini yapılmış sayma. N2 gelecekteki ikinci dil için izleniyor. D59 ve DD-03 kapsam dışında. Dosya düzenleme, paket kurma, Git yazımı veya otomatik düzeltme yapma.
```

## 8 · Antigravity · DD-02 iOS ve açık QA kontrolleri

```text
Claude Code N1 incelemesinden sonra DD-02 D01 için odaklı bağımsız QA yap. AGENTS.md, docs/AI_WORKFLOW.md, docs/STATUS.md ve docs/DD-02-TEKNIK-PLAN.md dosyalarını oku. main / bcddc84 üzerinde STATUS'taki 23 dosyalı özet ile apps/mobile/ios/Runner/Info.plist dahil 24 dosyalı özeti (07bd57cd9d02109c1918925d360afaa6f662e5164d29c18435ebf44e3089e2fa) karşılaştır. Sürüm farklıysa belirt. Kaynak, test, belge veya proje ayarı değiştirme. Paket kurma ve Git yazımı yapma. Yalnız dışlanan test ve derleme çıktıları üret.

apps/mobile içinde flutter build ios --simulator --debug --no-pub çalıştır. Derlenmiş build/ios/iphonesimulator/Runner.app/Info.plist içindeki CFBundleLocalizations listesini ve CFBundleIdentifier değerini plutil ile kontrol et. Beklenen [tr] ve com.example.studentTracker. İngilizce iOS simülatöründe flutter run --no-pub ile Türkçe gün, saat, dolu ekran ve açık/koyu temayı doğrula. Mümkünse --dart-define=DD_SCENARIO=retry ile gerçek çift dokunma ve tek yüklemeyle toparlanmayı sına.

D01 dolu ekranı docs/design/FIGMA.md içindeki canlı 3:9 ve 3:319 ile karşılaştır. Yetkili Brave erişimi varsa kullan. Fontlar, güvenli alan, kartlar, seçili ev ve beş simgeyi denetle. Erişilebiliyorsa iOS VoiceOver ve Android TalkBack ile günlük programın Türkçe ve tek birim olarak okunduğunu dinle. Semantik ağacı sesli doğrulama sayma. Önceki sonuçları tekrarlamadan yeni kanıtları ve ortam engellerini platform bazında raporla. D59 ve DD-03 kapsam dışında.
```

## 9 · Yeni oturumda devam

```text
AGENTS.md, docs/AI_WORKFLOW.md, docs/STATUS.md, docs/DECISIONS.md ve docs/ROADMAP.md içindeki ilgili görevle başla. Git durumunu ve izlenmeyen dosyaları kontrol et. Aktif görev, rolün, yazma sınırın, önceki doğrulamalar ve eksikleri özetle. Geçmiş devir belgelerindeki eski görev dağılımını kullanma. Durum kaydı ile çalışma ağacı çelişirse önce gerçek durumu bildir. Yalnızca istenen adımı yürüt. İnceleme ve QA sırasında yalnız raporla. Codex görev kaydını günceller. Sonraki adımı, aracı ve istemi belirt.
```
