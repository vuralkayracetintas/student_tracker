# Harici araçlara devir ve görev örnekleri

[Karar 17](DECISIONS.md) uyarınca Codex [aktif görevi](STATUS.md) ve [iş akışını](AI_WORKFLOW.md) esas alır. Aynı oturumda veya yeni bir oturumda Codex'e metin kopyalamak gerekmez. 1–4 ve 6–8 numaralı bölümler tamamlanan görevlerin örnekleridir. Eski sürüm bilgilerini veya görevleri otomatik kullanma. 5 ve 9 Codex'in kendi çalışma adımlarıdır. DD-03'te 10 ve 11 ilk sürüm içindir. 12 ve 13 ilk düzeltmeleri kapsar. 14 ve 15, D06 başarı mesajı düzenlemesinden önce tamamlanan N1–N3 kontrolüne aittir. Güncel sürüm [durum kaydındadır](STATUS.md).

Yalnız bağımsız kontrol gerektiğinde ilgili araca özel, doğrudan kopyalanabilir istem hazırla. Gerçek dalı, başlangıç commit'ini, güncel farkı, yeni dosyaları, kabul ölçütlerini, riskleri, komutları ve yazma sınırını belirt. İki araç da gerekiyorsa önce Claude Code, ardından Antigravity için ayrı istemler ver. Kritik görevlerde her iki gerçek sonuç da zorunludur. İstem hazırlamak çalıştırma kanıtı sağlamaz.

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

Değişen risklere göre yeniden inceleme ve QA kapsamını belirle. Yalnız tekrar kontrolü gereken araç için güncel istem ver. Kritik düzeltmeleri bağımsız doğrulama olmadan kapatma. docs/STATUS.md içine gerçek sonuçları, kalan riskleri, engelleri ve sonraki adımı kaydet. Zorunlu kontroller eksikken DONE verme. Kullanıcı onayı olmadan stage veya commit yapma. Push yapma. Sonraki göreve kendiliğinden geçme.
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

D01 dolu ekranı docs/design/FIGMA.md içindeki canlı 3:9 ve 3:319 ile karşılaştır. Yetkili Brave erişimi varsa kullan. Fontlar, güvenli alan, kartlar, seçili ev ve beş simgeyi denetle. Karar 16 gereği VoiceOver ve TalkBack ile dinlemeyi yayın öncesi son QA aşamasına bırak. Semantik ağacı sesli doğrulama sayma. Önceki sonuçları tekrarlamadan yeni kanıtları ve ortam engellerini platform bazında raporla. D59 ve DD-03 kapsam dışında.
```

## 9 · Yeni oturumda devam

Önce STATUS başındaki görev, sürüm, yetki sınırı ve sıradaki adımı kontrol et. Git durumuyla eşleştir. Aynı kapsamda doğrulanmış işleri yineleme. Gerçek bir belirsizlik varsa yalnız eksik bilgiyi sor. Onaylı iş yoksa bir sonraki adımı kısaca öner.

## 10 · Claude Code · DD-03 bağımsız inceleme

```text
DD-03 için AGENTS.md, docs/AI_WORKFLOW.md, docs/STATUS.md, docs/DECISIONS.md (18–23), docs/ROADMAP.md ve docs/DD-03-TEKNIK-PLAN.md dosyalarını incele. Dal main, başlangıç 1da9521. git status --short --branch -uall ile git diff ve git diff --cached çıktısını karşılaştır. Yeni ve izlenmeyen dosyaları dahil et. apps altında 22 backend, 29 mobil dosya için beklenen SHA-256 4e59a91611ddcd7f1c0ec2f214d7f7e0f4f75bb3dd2913083733e168a9cde975. Kök dizinde şu komutla doğrula.

{ git diff --name-only 1da9521 -- apps; git ls-files --others --exclude-standard -- apps; } | LC_ALL=C sort -u | xargs shasum -a 256 | shasum -a 256

Sürüm farklıysa sonuçları bu sürüme atfetme. Uygulama, test, yapılandırma ve belge dosyalarını değiştirme. Paket kurma, otomatik düzeltme, stage, commit, push veya DD-04 çalışması yapma. Yalnız sentetik veri kullan. Parola, kod, oturum anahtarı veya kişisel yol raporlama.

Bağımsız kıdemli incelemeci olarak salt okunur çalış. Derleme veya test çalıştırma. apps/backend/prisma, src/auth, create-app, test ve bağımlılık değişikliklerini incele. Tek kullanımlık kodlar, hesap varlığı sızıntısı, Argon2id, hız sınırı, oturum özetleri, 30 günlük hareketsizlik, şifre yenileme ile bütün oturumların iptali ve eşzamanlı girişleri değerlendir. Rol ve alan seçiminde üyelik, öğretmen sahipliği, başka kullanıcıya erişim, iptal edilen üyelik, alan oluşturma yarışı ve transaction geri alma ile OpenAPI uyumunu kontrol et.

apps/mobile/lib/app, features/auth, features/account, dashboard, design_system, l10n, test ve integration_test değişikliklerini incele. Secure storage, eski istek ve rota temizliği, çevrimdışı çıkış, çoklu rol ve aynı rolde alan değişimi, D01 regresyonu, D08'in salt yönlendirme sınırı ve D09'dan çıkışa odaklan. DD-03 kapsamı dışında kalan gerçek e-posta sağlayıcısını, öğrenci kayıtlarını ve davet kullanımını ayrı belirt. Her bulguya önem, dosya ve satır, koşul, beklenen ve gözlenen davranış, etki ve regresyon testi ekle. Kanıt ile olasılığı ayır. Bulgusuzsa test boşluklarını belirt.
```

## 11 · Antigravity · DD-03 bağımsız doğrulama

```text
DD-03 için AGENTS.md, docs/AI_WORKFLOW.md, docs/STATUS.md, docs/DECISIONS.md (18–23), docs/ROADMAP.md ve docs/DD-03-TEKNIK-PLAN.md dosyalarını incele. Dal main, başlangıç 1da9521. git status --short --branch -uall ile git diff ve git diff --cached çıktısını karşılaştır. Yeni ve izlenmeyen dosyaları dahil et. apps altında 22 backend, 29 mobil dosya için beklenen SHA-256 4e59a91611ddcd7f1c0ec2f214d7f7e0f4f75bb3dd2913083733e168a9cde975. Kök dizinde şu komutla doğrula.

{ git diff --name-only 1da9521 -- apps; git ls-files --others --exclude-standard -- apps; } | LC_ALL=C sort -u | xargs shasum -a 256 | shasum -a 256

Sürüm farklıysa sonuçları bu sürüme atfetme. Uygulama, test, yapılandırma ve belge dosyalarını değiştirme. Paket kurma, otomatik düzeltme, stage, commit, push veya DD-04 çalışması yapma. Yalnız sentetik veri kullan. Parola, kod, oturum anahtarı veya kişisel yol raporlama.

Claude Code incelemesinden sonra aynı sürümde bağımsız QA yap. BASLA.md içindeki DD-03 adımlarını kullan. Sadece sana ait benzersiz Compose proje adı, boş port, geçici yerel dd_test veritabanı ve özel test posta dizini kullan. Mevcut veritabanına veya çalışan hizmetlere dokunma. Yalnız dışlanan derleme ve geçici test çıktıları üret. apps/backend içinde npm run db:deploy komutunu iki kez, npm run db:status, npm run typecheck, npm run build, npm test, npm run test:e2e ve npm run --silent openapi çalıştır. PostgreSQL testlerinin atlanmadığını doğrula. Gerçek HTTP ile health, kayıt, kod doğrulama, tekrar kullanım reddi, giriş, alan oluşturma, yetkisiz rol ve üyelik, cihaz çıkışı ve şifre yenileme sonrası oturum iptalini kontrol et.

apps/mobile içinde flutter analyze --no-pub ve flutter test --no-pub -r expanded çalıştır. BASLA.md içindeki sentetik cihaz hesabını her hedef için ayrı oluştur. integration_test/session_test.dart dosyasını iOS simülatöründe ve Android emülatöründe gerçek yerel API ile çalıştır. iOS paketinde Base.lproj/Main.storyboardc ve LaunchScreen.storyboardc varlığını ayrıca kontrol et. Uygulamayı tamamen kapatıp açarak oturumun geri gelmesini, çıkıştan sonra geri gelmemesini doğrula. Uygulama ağacını yeniden kurma ile süreç yeniden başlatmayı ayrı raporla.

D05, D06, D07, D08 yönlendirmesi ve D09'u docs/design/FIGMA.md üzerinden açık ve koyu temada karşılaştır. 390×844, 320×568, %200 metin, açık klavye, geri hareketi, doğrulama hataları, bağlantı kaybı ve çift dokunma kontrolü yap. Öğretmen D01 profil simgesi ve örnek program etiketi, öğrenci ve veli geçici D09, rol/alan değişimi ve D08'de kayıt üretilmemesi kurallarını dikkate al. İş kuralı nedeniyle Figma'dan ayrılan noktaları belirt. Sesli erişilebilirlik karar 16 uyarınca yayın öncesinde. Komut, ortam, beklenen ve gözlenen sonucu yaz. Çalışmayan veya atlanan her kontrolü ortam engelinden ve uygulama hatasından ayır. Yalnız kendi test süreçlerini kapat.
```

## 12 · Claude Code · DD-03 düzeltmelerini yeniden incele

```text
Yalnız DD-03 düzeltmelerini incele. AGENTS.md, docs/AI_WORKFLOW.md, docs/STATUS.md başındaki iki sürüm kaydı, docs/DECISIONS.md (18–23 ve inceleme notu), docs/ROADMAP.md ve docs/DD-03-TEKNIK-PLAN.md esas alınır. Dal main, başlangıç 1da9521. git status --short --branch -uall, git diff ve git diff --cached ile kontrol et. İzlenmeyen dosyaları dahil et. 22 backend ve 29 mobil dosya için SHA-256 f3415418bdcd65e2911cccd090209d06dd41dfae6dea95d1e6a331afab6e42fd olmalı.

{ git diff --name-only 1da9521 -- apps; git ls-files --others --exclude-standard -- apps; } | LC_ALL=C sort -u | xargs shasum -a 256 | shasum -a 256

Özeti başta ve sonda doğrula. Farklı sürüme sonuç atfetme. Önceki bağımsız sonuçlar yalnız önceki sürüme aittir. Kaynak, test, belge, ayar, bağımlılık veya kilit dosyası değiştirme. Paket kurulumu, otomatik düzeltme, stage, commit, push ve DD-04 yok. Kişisel yol, e-posta, kod, parola ya da anahtar raporlama.

Bağımsız, salt okunur inceleme yap. Derleme ve test çalıştırma. İki sürüm aynı commit üzerine yazıldı. Önceki farkın Git'te saklandığını varsayma. STATUS içindeki ilk bulguları güncel kod ve kabul ölçütleriyle karşılaştır.

M1 için doğrulama kodu ile aynı kayıt şifresinin eşleşmesini, kardeş kodların iptalini, yarış koşullarını, mobilde tekrar girişi ve OpenAPI sözleşmesini incele. M2 için 202 öncesi ve sonrasındaki işleri, gecikmeli teslimi, hataları, kayıt temizliğini ve süreç kapanmasını kontrol et. M3 için IP, normalize adres, kod ve Argon2 sınırlarını, varsayılan güvensiz proxy başlıklarını ve açık adres listesini değerlendir. Çoklu sunucu ve gerçek posta sağlayıcısı sınırlarını ayrıca belirt.

L1–L5 için güvenli depolama okuma ve silme hataları, bağımsız sunucu iptali, çevrimdışı dönüş, 401/403/409, bilinmeyen roller, sahiplik denetimi ve log gizliliğini kontrol et. L6 için saklama politikasının açık kaldığını dikkate al. Eklenen testlerin her bulguyu gerçekten sınayıp sınamadığını belirt. Her bulguya kapandı, açık veya kısmen giderildi sonucunu, kanıtı, önem düzeyini ve önerilen testi ekle. Yeni bulgulara dosya ve satır ver. Çalıştırmadığın kontrolleri geçti sayma.
```

## 13 · Antigravity · DD-03 düzeltmeleri için regresyon QA

```text
Yalnız DD-03 düzeltmelerini incele. AGENTS.md, docs/AI_WORKFLOW.md, docs/STATUS.md başındaki iki sürüm kaydı, docs/DECISIONS.md (18–23 ve inceleme notu), docs/ROADMAP.md ve docs/DD-03-TEKNIK-PLAN.md esas alınır. Dal main, başlangıç 1da9521. git status --short --branch -uall, git diff ve git diff --cached ile kontrol et. İzlenmeyen dosyaları dahil et. 22 backend ve 29 mobil dosya için SHA-256 f3415418bdcd65e2911cccd090209d06dd41dfae6dea95d1e6a331afab6e42fd olmalı.

{ git diff --name-only 1da9521 -- apps; git ls-files --others --exclude-standard -- apps; } | LC_ALL=C sort -u | xargs shasum -a 256 | shasum -a 256

Özeti başta ve sonda doğrula. Farklı sürüme sonuç atfetme. Önceki bağımsız sonuçlar yalnız önceki sürüme aittir. Kaynak, test, belge, ayar, bağımlılık veya kilit dosyası değiştirme. Paket kurulumu, otomatik düzeltme, stage, commit, push ve DD-04 yok. Kişisel yol, e-posta, kod, parola ya da anahtar raporlama.

Claude Code tekrar incelemesinden sonra aynı sürümde bağımsız QA yap. BASLA.md üzerinden yalnız sana ait benzersiz Compose projesi, boş yerel portlar, geçici dd_test PostgreSQL, özel geçici posta dizini ve sentetik hesaplar kullan. Mevcut hizmetleri değiştirme. Yalnız dışlanan derleme ve geçici test çıktıları üret. Yalnız kendi kaynaklarını kapat.

apps/backend içinde npm run db:deploy, npm run db:status, npm run typecheck, npm run build, npm test, npm run test:e2e ve npm run --silent openapi çalıştır. PostgreSQL testlerinin atlanmadığını kontrol et. Yerel API'de aynı sentetik adrese iki farklı kayıt isteği gönder. Her 202 sonrasında ilgili iletinin oluşmasını bekle. /auth/verify-email için şifresiz ve yanlış eşleşmede 400, hesap oluşmaması, doğru çiftte 204, diğer kodun tekrarında 400 ve yalnız doğru parolayla giriş bekle. Şifre yenileme sonrası oturum iptalini doğrula. Gecikmeli posta, süreç içi sınırlar, farklı adres ve güvenilen proxy testlerini incele. Gerçek sağlayıcı ve dağıtım doğrulanmış sayılmaz.

apps/mobile içinde flutter analyze --no-pub ve flutter test --no-pub -r expanded çalıştır. D06'da doğrudan kod girişi, boş ve maskelenmiş kayıt şifresi, yanlış çift, tekrar deneme ve şifre yenilemeyi iki temada, klavye açıkken ve 320×568 %200 metinde doğrula. D01 ve D07'den arka plana geçip çevrimdışı dönmeyi, iptal edilen oturumu, çıkışı ve yeniden açılışı sına. Depolama hatası ve bilinmeyen rol testlerini cihaz kanıtından ayır. Her hedefte farklı sentetik hesapla integration_test/session_test.dart çalıştır. Android ve iOS'ta süreç tamamen sonlandırıldığında oturumun çıkış öncesi ve sonrası durumunu ayrıca raporla. Önceki iOS süreç ve canlı Figma D05–D09 açık/koyu engellerini tekrar kontrol et. Karar 16 geçerli. Her sonuç için komut, ortam, beklenen ve gözlenen davranışı belirt. Engelleri ve yapılmayanları ayrı listele.
```

## 14 · Claude Code · DD-03 N1–N3 fark incelemesi

```text
DD-03, main / 1da9521. AGENTS.md, docs/AI_WORKFLOW.md, docs/STATUS.md başındaki son iki sürüm, docs/DD-03-TEKNIK-PLAN.md ve docs/DECISIONS.md (18–23 ve uygulama notları) geçerli. git status --short --branch -uall, git diff ve git diff --cached ile kontrol et. 24 backend ve 29 mobil dosya için beklenen SHA-256 eb70c81a8f7f369325d13be86cad02797119c7329f0b5ad159b7c20a98d3193f. Başta ve sonda kökten doğrula.

{ git diff --name-only 1da9521 -- apps; git ls-files --others --exclude-standard -- apps; } | LC_ALL=C sort -u | xargs shasum -a 256 | shasum -a 256

Sürüm eşleşmezse sonuçları bu sürüme atfetme. Kaynak, yapılandırma, belge, bağımlılık ve test dosyalarını değiştirme. Paket kurma, otomatik düzeltme, stage, commit, push veya DD-04 yok. Yalnız sentetik veri kullan. Kişisel yol, adres, kod, parola ve anahtar raporlama.

Salt okunur incele. Test veya derleme çalıştırma. Önceki f3415418 sürümü aynı Git tabanındaydı. STATUS'taki bulgu ve dosya listesiyle karşılaştır. Yalnız N1–N3 ve doğrudan etkilerini incele.

N1 için apps/backend/src/auth/password-work.ts ve auth.service.ts içinde dört işlem, 32 bekleyen, iki saniyelik süre, FIFO, hata sonrası yuva bırakma, zaman aşımında geç çalışmama ve 429 mesajını kontrol et. N2 için main.ts sinyalleri, auth.service.ts kapanışta kabulü durdurma ve üç saniye sınırı, mailbox.ts iptal sinyali ve veritabanı kapanış sırasını incele. N3 için auth_page.dart içindeki adım özelindeki mesajı, Failure.code eşlemesini, OpenAPI açıklamasını ve yanlış şifreyle tekrar deneme testini karşılaştır. Yeni backend ve mobil testlerinin kapsamını değerlendir. Her bulguya sonuç, kanıt, önem ve varsa kabul engeli ekle. Kalıcı teslim, dağıtım, L4 ve L6 takibini yeni hata olarak tekrarlama.
```

## 15 · Antigravity · DD-03 N1–N3 regresyonu

```text
DD-03, main / 1da9521. AGENTS.md, docs/AI_WORKFLOW.md, docs/STATUS.md başındaki son iki sürüm, docs/DD-03-TEKNIK-PLAN.md ve docs/DECISIONS.md (18–23 ve uygulama notları) geçerli. git status --short --branch -uall, git diff ve git diff --cached ile kontrol et. 24 backend ve 29 mobil dosya için beklenen SHA-256 eb70c81a8f7f369325d13be86cad02797119c7329f0b5ad159b7c20a98d3193f. Başta ve sonda kökten doğrula.

{ git diff --name-only 1da9521 -- apps; git ls-files --others --exclude-standard -- apps; } | LC_ALL=C sort -u | xargs shasum -a 256 | shasum -a 256

Sürüm eşleşmezse sonuçları bu sürüme atfetme. Kaynak, yapılandırma, belge, bağımlılık ve test dosyalarını değiştirme. Paket kurma, otomatik düzeltme, stage, commit, push veya DD-04 yok. Yalnız sentetik veri kullan. Kişisel yol, adres, kod, parola ve anahtar raporlama.

Claude Code fark incelemesinden sonra yalnız etkilenen davranışları ve açık kontrolleri doğrula. BASLA.md ile sana ait geçici Compose projesi, boş portlar, izole dd_test PostgreSQL ve özel posta dizini kullan. Yalnız dışlanan derleme ve geçici test çıktıları üret. Yalnız kendi süreçlerini kapat.

apps/backend içinde npm run db:deploy, npm run db:status, npm run typecheck, npm run build, npm run --silent openapi, npm test ve npm run test:e2e çalıştır. PostgreSQL testleri atlanmasın. Beş eşzamanlı yerel geçerli giriş, dört yuva ve 32 bekleyen sınırı, zaman aşımı, dolu posta kapasitesi, varsayılan proxy ve bekleyen teslimle app.close() sonuçlarını kaydet. Varsa kendi test sunucunda SIGINT ve SIGTERM sonuçlarını ayrıca bildir. Otomatik test ve gerçek sinyal kanıtlarını ayır.

apps/mobile içinde flutter analyze --no-pub ve flutter test --no-pub -r expanded çalıştır. D06'da yanlış kayıt şifresiyle kod ve şifreyi birlikte belirten mesajı, doğru çiftle tekrar denemeyi ve 429 metnini kontrol et. Depolama okuma ve silme birlikte başarısız olduğunda yeniden açılış testinin sınırını belirt. Yeni hesapla iOS ve Android integration_test/session_test.dart çalıştır. Önceki açık iOS süreç sonlandırma ve canlı Figma D05–D09 iki tema kontrollerini erişim varsa doğrula. Yoksa engeli açık yaz. Uygulama ağacını yenilemeyi işletim sistemi sürecini sonlandırmadan ayrı raporla. Karar 16 geçerli. Sonucu komut, kanıt, beklenen ve gözlenen davranışla yaz.
```
