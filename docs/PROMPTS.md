# Harici araçlara devir ve görev örnekleri

[Karar 17 ve 27](DECISIONS.md) uyarınca Codex [aktif görevi](STATUS.md) ve [iş akışını](AI_WORKFLOW.md) esas alır. Aynı oturumda veya yeni bir oturumda Codex'e metin kopyalamak gerekmez. 1–4 ve 6–8 numaralı bölümler tamamlanan görevlerin örnekleridir. Eski sürüm bilgilerini veya görevleri otomatik kullanma. 5 ve 9 Codex'in kendi çalışma adımlarıdır. DD-03'te 10 ve 11 ilk sürüm içindir. 12 ve 13 ilk düzeltmeleri kapsar. 14 ve 15, D06 başarı mesajı düzenlemesinden önce tamamlanan N1–N3 kontrolüne aittir. Güncel sürüm [durum kaydındadır](STATUS.md).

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

## 9 · Yeni sohbet ve görev devri

Her ana görev aynı projede yeni bir Codex sohbetinde başlar. “DD-06’ya başlayalım” gibi kısa bir mesaj yeterlidir. Yarıda kalan görev için “DD-06’ya devam edelim” denebilir. [Devir adımlarını](AI_WORKFLOW.md) uygula. [STATUS başındaki özeti](STATUS.md) Git ile karşılaştır. Aynı sürümde doğrulanmış işleri yineleme. Gerçek bir belirsizlik varsa yalnız eksik bilgiyi sor. Onaylı iş yoksa bir sonraki adımı kısaca öner.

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

## 16 · Claude Code · DD-04 bağımsız kod incelemesi

```text
Bağımsız kıdemli inceleyici olarak tamamen salt okunur çalış. CLAUDE.md'yi oku. Test veya derleme çalıştırma.
AGENTS.md, docs/AI_WORKFLOW.md, docs/STATUS.md, docs/ROADMAP.md, docs/DECISIONS.md karar 24 ve docs/DD-04-TEKNIK-PLAN.md üzerinden yalnız DD-04'ü kontrol et. Dal main, başlangıç 0780529. Git durumunu ve izlenmeyen dosyaları kontrol et. Başta ve sonda repo kökünden 34 uygulama dosyasının (12 backend, 22 mobil) SHA-256 değerini doğrula. Beklenen 0d1087703cdc69910cef3141550236e93794324eca3793ca222aa301b5decaa0

{ git diff --name-only 0780529 -- apps; git ls-files --others --exclude-standard -- apps; } | LC_ALL=C sort -u | xargs shasum -a 256 | shasum -a 256

Sürüm farklıysa dur ve farkı raporla. Kaynak, test, belge, yapılandırma, bağımlılık veya kilit dosyası değiştirme. Paket kurma, otomatik düzeltme, stage, commit, push ve DD-05 çalışması yapma. Yalnız sentetik veriler kullan. Raporlarda sır veya kişisel veri paylaşma.

Git farkına ek olarak izlenmeyen migration, src/students, backend öğrenci testleri, teacher_navigation.dart, features/students ve mobil test yardımcılarını incele. Mevcut oturum doğrulamasını izle. Öğrenci hesabı olmadan kayıt, öğretmenler arası ayrım, etkin alan sahipliği, rol değişimi, başka alandaki kimlikle 404, liste ve arama sızıntısı, eşzamanlı kayıt ve istek tekrarı, Türkçe arama, sayfalama ve OpenAPI uyumunu değerlendir.

Flutter'da D01 → D11 → D12 → D02 ve geri dönüşü, ayrı hesapta veri kalmamasını, geç yanıtları, 401/403 sonrası oturumu, form doğrulamasını, ağ hatası ve çift dokunmayı kontrol et. D65, davet ve ders günlüğü kapsam dışı. Testlerin neyi gerçekten kanıtladığını değerlendir.

Kabul engellerini önce ver. Her bulguya önem, dosya ve satır, tetikleyici, beklenen ve gerçek davranış, etki ve önerilen testi ekle. Olası riskleri doğrulanmış hatalardan ayır. Bulgu yoksa kalan test boşluklarını yaz. Çalıştırmadığın kontrolü geçmiş sayma.
```

## 16B · Claude Code · DD-04 düzeltmelerinin fark incelemesi

```text
CLAUDE.md, AGENTS.md, docs/AI_WORKFLOW.md, docs/STATUS.md, docs/DECISIONS.md karar 24–25 ve docs/DD-04-TEKNIK-PLAN.md üzerinden yalnız DD-04 düzeltmelerini bağımsız incele. Tam salt okunur çalış. Test, derleme, paket kurulumu, dosya değişikliği, stage, commit, push veya DD-05 çalışması yapma.

Dal main, HEAD 0780529. İlk inceleme 34 dosyaydı. Şimdi 35 uygulama dosyası (13 backend, 22 mobil) var. İzlenmeyen dosyalar dahil özeti başta ve sonda doğrula. Beklenen 31ccd6a69278fae31484f296ce6bc1a36994fe24485c3b004b5daa34d0a8203e

{ git diff --name-only 0780529 -- apps; git ls-files --others --exclude-standard -- apps; } | LC_ALL=C sort -u | xargs shasum -a 256 | shasum -a 256

Sürüm farklıysa dur ve farkı raporla. Önceki çalışma ağacı commit edilmedi. Git farkı tüm DD-04'ü içerir. STATUS'taki değişiklik listesiyle ilk raporundaki O1 ve D1–D4'e odaklan. contracts.ts ve 202612210003_dd04_search içindeki dönüşümler aynı mı, özgün adlar ve alan ayrımı korunuyor mu? Özel karakterlerin olumlu ve olumsuz testlerini, etkin olmayan kullanıcıyı, OpenAPI 400 ve doğrulama kodlarını kontrol et.

Mobilde 401 sonrası geçici okuma hatası ve yeni oturumun korunması, iki okuma başarısızsa silmeme tercihi, 401/403 bildirimi, eşzamanlı resume, ağ hatası sonrası taslak, geç arama yanıtı ve iki kayıtla cihaz testini değerlendir. Her bulguya kapandı, açık veya gerekçeli risk sonucu ver. Yeni sorunlar için dosya, satır, etki, önem ve önerilen testi yaz. Çalıştırılmamış testleri geçti sayma. Sır veya kişisel veri paylaşma.
```

## 17 · Antigravity · DD-04 bağımsız QA

```text
Claude Code bölüm 16B incelemesinden sonra aynı sürümde bağımsız QA yap.
AGENTS.md, docs/AI_WORKFLOW.md, docs/STATUS.md, docs/ROADMAP.md, docs/DECISIONS.md karar 24–25 ve docs/DD-04-TEKNIK-PLAN.md üzerinden yalnız DD-04'ü kontrol et. Dal main, başlangıç 0780529. Git durumunu ve izlenmeyen dosyaları kontrol et. Başta ve sonda repo kökünden 35 uygulama dosyasının (13 backend, 22 mobil) SHA-256 değerini doğrula. Beklenen 31ccd6a69278fae31484f296ce6bc1a36994fe24485c3b004b5daa34d0a8203e

{ git diff --name-only 0780529 -- apps; git ls-files --others --exclude-standard -- apps; } | LC_ALL=C sort -u | xargs shasum -a 256 | shasum -a 256

Sürüm farklıysa dur ve farkı raporla. Kaynak, test, belge, yapılandırma, bağımlılık veya kilit dosyası değiştirme. Paket kurma, otomatik düzeltme, stage, commit, push ve DD-05 çalışması yapma. Yalnız sentetik veriler kullan. Raporlarda sır veya kişisel veri paylaşma.

Yalnız dışlanan test ve derleme çıktıları ile sana ait geçici ortamı kullan. BASLA.md'deki DD-03 ve DD-04 rehberini izle. Dolu portları ve çalışan sunucuları kullanma. Benzersiz Compose proje adı, boş portlar, yerel geçici dd_test ve özel posta dizini kullan. Paylaşılan veritabanına bağlanma veya sıfırlama yapma. Yalnız kendi oluşturduğun servisleri kapat ve geçici kimlik bilgilerini temizle.

apps/backend içinde Node 22 ile npm run db:generate, npm run db:deploy, npm run db:status, npm run typecheck, npm run build, npm run --silent openapi, npm test, npm run test:e2e çalıştır. PostgreSQL testlerinin atlanmadığını doğrula. İki öğretmenle liste, arama ve profil ayrımını, yabancı UUID için 404'ü, aynı isimli ayrı kayıtları, istek tekrarını, zorunlu alanları, sayfalama ve yetki kaybını kontrol et.

Üç migration'ı doğrula. Karar 25 kapsamında ilgin → Ilgın, sule → Şule ve Sule, IPEK → İpek, Türkçe NFD, %, _ ve ters eğik çizgi aramalarını denetle. Özgün adlar ve kimlikler ayrı kalmalı. Etkin olmayan kullanıcı her üç uçta 401 almalı.

apps/mobile içinde flutter analyze --no-pub ve flutter test --no-pub -r expanded çalıştır. Her hedef için ayrı sentetik hesap ve boş test cihazı kullan. iOS ve Android'de integration_test/session_test.dart çalıştır. Kayıt ve oturum geri yükleme sonrasında Türkçe arama, profil, geri dönüş ve çıkışı doğrula. Mümkünse uygulama sürecini gerçekten yeniden başlatmayı ayrıca raporla.

İki sentetik kayıttan isik aramasıyla yalnız Örnek Işık kalmalı, Deneme Güneş görünmemeli. Ağ hatasında formun korunduğunu, 401'de oturum sonu, 403'te erişim uyarısını ve öğrenci verisinin ekrandan kalkmasını kontrol et. Depo okuma ve geç yanıt kontrollerinin widget/birim kanıtını cihaz kanıtından ayrı belirt.

Normal 403 ile uygulama ön plana dönerken oturum kontrolü sürerken alınan 403'ü ayrı değerlendir. İkinci durumda uyarının hem bekleme ekranında hem geçici bildirimde görünmesi bilinen bir sorun. Uygun ortam varsa kaç bildirim görüldüğünü ve geç yanıtın formu veya öğrenci verisini geri getirip getirmediğini kaydet. Eşzamanlı durumu üretemezsen bunu açıkça belirt.

D11, D12, D02'yi docs/design/FIGMA.md açık ve koyu bağlantılarıyla karşılaştır. docs/design/DESIGN.md uyarlamalarını gözet. Boş liste, sonuçsuz arama, hata ve tekrar, hızlı çift dokunma, 320 × 568, %200 yazı, klavye, kaydırma ve çalışma zamanı hatalarını kontrol et. D01 sayıları örnek, gerçek liste alt menünün ikinci simgesindedir. D65 ve davet kapsam dışı.

Komut, ortam, hedef, test sayıları, atlananlar, beklenen ve gözlenen sonuç ile tekrar adımlarını yaz. Ortam engellerini hatalardan ayır. Çalışmayan kontrole geçti deme. Son Git durumunu raporla.
```

## 18 · Claude Code · DD-04 bildirim farkı için isteğe bağlı inceleme

```text
DD-04 · AGENTS.md, docs/AI_WORKFLOW.md ve docs/STATUS.md başındaki QA kaydını oku. main / 0780529 üzerinde başta ve sonda izlenmeyenler dahil 35 uygulama dosyasının özetini doğrula. Beklenen 52aa8b95197ba6cf2369d23c9ee8cad5745a861a70614fbda9dc4c55d2f7103f

{ git diff --name-only 0780529 -- apps; git ls-files --others --exclude-standard -- apps; } | LC_ALL=C sort -u | xargs shasum -a 256 | shasum -a 256

Özet farklıysa dur ve farkı bildir. Önceki 31ccd6a6 sürümünden bu yana yalnız apps/mobile/lib/features/students/presentation/students_page.dart ve apps/mobile/test/students_test.dart değişti. Çalışma ağacında önceki DD-04 dosyaları da var. Dosya düzenleme, paket kurma, stage, commit, push veya DD-05 çalışması yapma. Gerçek veri veya sır kullanma.

CLAUDE.md'yi oku. Tam salt okunur çalış. Test veya derleme çalıştırma. Yalnız 403 sırasında eşzamanlı oturum kontrolü varsa ikinci bildirimin atlandığını, normal 403 ve 401 yollarının korunduğunu, öğrenci erişiminin geri açılmadığını ve yeni widget testinin bu durumu ayırt ettiğini incele. Dosya ve satırla bulguları, etkisini ve test boşluklarını yaz. Önceki bağımsız testleri bu sürüme atfetme.
```

## 19 · Antigravity · DD-04 bildirim ve açık kontroller için isteğe bağlı QA

```text
DD-04 · AGENTS.md, docs/AI_WORKFLOW.md ve docs/STATUS.md başındaki QA kaydını oku. main / 0780529 üzerinde başta ve sonda izlenmeyenler dahil 35 uygulama dosyasının özetini doğrula. Beklenen 52aa8b95197ba6cf2369d23c9ee8cad5745a861a70614fbda9dc4c55d2f7103f

{ git diff --name-only 0780529 -- apps; git ls-files --others --exclude-standard -- apps; } | LC_ALL=C sort -u | xargs shasum -a 256 | shasum -a 256

Özet farklıysa dur ve farkı bildir. Önceki 31ccd6a6 sürümünden bu yana yalnız apps/mobile/lib/features/students/presentation/students_page.dart ve apps/mobile/test/students_test.dart değişti. Çalışma ağacında önceki DD-04 dosyaları da var. Dosya düzenleme, paket kurma, stage, commit, push veya DD-05 çalışması yapma. Gerçek veri veya sır kullanma.

Bağımsız fark turu istenirse bölüm 18 incelemesinin ardından çalış. Yalnız dışlanan geçici test ve derleme çıktıları üret. apps/mobile içinde flutter analyze --no-pub ve flutter test --no-pub -r expanded test/students_test.dart çalıştır. “403 during resume” testinde bekleme ekranındaki uyarı tek kalmalı. Normal 403'te bildirim görünmeli, 401'de oturum sonu bildirilmeli ve geç yanıt formu geri açmamalı.

Ortam izin veriyorsa BASLA.md ile yalnız kendine ait izole geçici servisleri, boş test simülatörünü ve sentetik hesabı kullan. iOS'ta giriş ve öğrenci ekleme sonrasında uygulama sürecini sonlandırıp yeniden başlat. Yeni süreçte oturumu ve kayıtları doğrula. Uygulama ağacının yeniden kurulumunu ayrı raporla. D11, D12 ve D02'yi docs/design/FIGMA.md üzerinden canlı açık/koyu referanslarla karşılaştır. docs/design/DESIGN.md uyarlamalarını gözet. Cihazda eşzamanlı 403 üretilirse bildirim sayısını kaydet. Test, canlı cihaz ve görsel kanıtı ayır. Ortam engellerine geçti deme. Kendi geçici kaynaklarını kapat.
```

## 20 · Claude Code · DD-05 ilk bağımsız kod incelemesi (tamamlandı)

```text
Yalnız DD-05'i bağımsız ve salt okunur incele. AGENTS.md, CLAUDE.md, docs/AI_WORKFLOW.md, docs/STATUS.md başı, docs/DD-05-TEKNIK-PLAN.md, docs/DECISIONS.md karar 20–24 ve 26 ile ROADMAP kabul ölçütlerini oku. Karar 26 onaylandı. Kod üretimi ek ortam ayarına bağlı olmamalı. main / 24a0bff tabanındaki izlenmeyenler dahil 46 uygulama dosyasını doğrula. Beklenen SHA-256 43e22bae4b9615363424b49d60b43dfa097e0427a1c4f85ce45483273b74731a.
{ git diff --name-only 24a0bff -- apps; git ls-files --others --exclude-standard -- apps; } | LC_ALL=C sort -u | xargs shasum -a 256 | shasum -a 256
Özet farklıysa hangi sürüme baktığını bildir. Git diff ile yeni dosyaları birlikte incele. Prisma migration, InvitationsModule, öğretmen sahipliği, POST girdi sınırı, kod saklama ve günlükler, önizleme gizliliği, eşzamanlı kabul, iptal ve yenileme yarışları, eski iptal ekranı, son bağlantı kaldırma, aktif üyelik, /me çocuk filtreleri ve OpenAPI'yi karşılaştır. Öğrenci veya veli üzerinden öğretmen yetkisi alınamamalı. Flutter D02/D13, D05/D06/D07/D08, D09, Cubit ömrü, oturuma dönüş, hata ve çevrimdışı davranış ile testlerin eksiklerini incele. Her bulgu için önem, dosya ve satır, tekrar koşulu, etki ve önerilen testi yaz. Gerçek test koşusu ile koddan çıkarımı ayır. Uygulama, test, belge, paket veya Git değişikliği yapma. Kod, parola, oturum ve kişisel veri paylaşma. DD-06'ya geçme.
```

## 20B · Claude Code · DD-05 düzeltmelerinin bağımsız fark incelemesi (tamamlandı)

```text
Yalnız DD-05 düzeltmelerini salt okunur incele. AGENTS.md, CLAUDE.md, docs/AI_WORKFLOW.md, docs/STATUS.md başı, docs/DD-05-TEKNIK-PLAN.md ve karar 26'yı kullan. Bölüm 20 raporun 43e22bae… sürümüne ait. Şimdiki main / 24a0bff tabanında izlenmeyenler dahil 46 uygulama dosyasını doğrula. Beklenen SHA-256 4c26779dc000034e6b712c4d19449a60079652693b17dded4ddc74067fa458d9.
{ git diff --name-only 24a0bff -- apps; git ls-files --others --exclude-standard -- apps; } | LC_ALL=C sort -u | xargs shasum -a 256 | shasum -a 256
Önceki sürüm commit edilmedi. STATUS'taki 13 dosyayı ve ilk rapordaki davranışları temel al. D1 için D08 önizleme ile kabul hatasını ayırıyor mu, sunucu kabul etmiş veya etmemişken yanıt kaybolursa yeniden kabul göndermeden güncel D07/D09'a dönülebiliyor mu? Oturuma dönüş yarışı, eski roller ve D09 bağlantı gizliliğini incele. D2 için D13 403'te D11 ile tek uyarı, 401 ve alan kaybında taslak temizliği, eski iptal isteğinde 404 ve geri davranışına bak. D3 için FOR NO KEY UPDATE kilidinin davet yazmalarını sıraya soktuğunu, yabancı anahtar uyumunu, kabul ve yeniden üretme yarışını, pasif hesapları ve testlerin yeterliliğini denetle. Önceki üç bulguyu tek tek değerlendir, yeni bulguları önem, dosya, satır ve tekrar koşuluyla bildir. Kod okumasıyla gerçek koşuları ayır. Dosya, paket veya Git değişikliği yapma. Sır ve kişisel veri paylaşma. DD-06'ya geçme.
```

## 20C · Claude Code · DD-05 son sürümde Y1 ve geri dönüş (rapor alındı)

```text
DD-05 için yalnız 20B sonrasındaki dokuz dosyayı bağımsız, salt okunur incele. AGENTS.md, CLAUDE.md, docs/AI_WORKFLOW.md, docs/STATUS.md başı ve docs/DD-05-TEKNIK-PLAN.md geçerli. main / 24a0bff, izlenmeyenler dahil 46 uygulama dosyası. Başta ve sonda SHA-256 6eeee2d0544852062a35c180bee453e13fed2f47f12e6a4a66afcf65055c6cc3 olmalı.
{ git diff --name-only 24a0bff -- apps; git ls-files --others --exclude-standard -- apps; } | LC_ALL=C sort -u | xargs shasum -a 256 | shasum -a 256
Özet farklıysa dur ve farkı bildir. Önceki 4c26779d sürümü commit edilmedi. STATUS içindeki Y1 fark listesini kullan. Kabulde 5xx ve kopma, önizlemenin tekrar denenebilmesi, 401/404, mevcut rolü başarı saymama, geri düğmesi ve sistem geri hareketiyle yeniden kabul göndermeden güncel hesabın okunması, işlem sırasında geri ve oturumsuz D08 davranışını incele. İki sabit sıra testinin eşzamanlı testi koruduğunu kontrol et. Antigravity bölüm 21 sonuçları bu sürüme ait. Kendin çalıştırmış sayma. Y1 ve geri dönüş notu kapandı mı, kabul engeli var mı, varsa dosya, satır, önem ve tekrar koşuluyla bildir. Kaynak, belge, test, paket ve Git değişikliği, derleme, test koşusu veya DD-06 çalışması yapma. Sır ve kişisel veri paylaşma.
```

## 21 · Antigravity · DD-05 bağımsız QA (rapor alındı)

```text
Yalnız DD-05 için bağımsız QA yap. Claude Code bölüm 20B raporu 4c26779d… sürümüne aittir. Y1 ve geri dönüş düzeltmelerini içeren güncel sürümü test et. AGENTS.md, docs/AI_WORKFLOW.md, docs/STATUS.md başı, docs/DD-05-TEKNIK-PLAN.md, docs/ROADMAP.md, docs/design/DESIGN.md ve BASLA.md'yi oku. main / 24a0bff tabanındaki 46 uygulama dosyasının SHA-256 değeri 6eeee2d0544852062a35c180bee453e13fed2f47f12e6a4a66afcf65055c6cc3. Başta ve derlemeler bittikten sonra tekrar hesapla. Eşleşmezse dur ve farkı raporla.
{ git diff --name-only 24a0bff -- apps; git ls-files --others --exclude-standard -- apps; } | LC_ALL=C sort -u | xargs shasum -a 256 | shasum -a 256
Yalnız izole, benzersiz Compose projesi, boş port, geçici dd_test ve sentetik hesaplar kullan. docs/DECISIONS.md karar 26 ve BASLA.md içindeki yerel test adımlarını kullan. Ek davet ayarı olmadan 24 saatlik kodu, tek öğrenci ve birden fazla veli sınırını, aynı kayıtta iki rolün reddini ve sürenin kabul edilmiş bağlantıyı etkilemediğini doğrula. Mevcut kullanıcı cihazını ve veritabanını kullanma. Backend typecheck, build, OpenAPI, migration, npm test ve npm run test:e2e çalıştır. Atlanan kontrolü geçti sayma. Davet kilidi tutulurken ayrı bağlantıdan öğrenci ekleme testini, kod yenileme ve kabul yarışını ve iki sabit işlem sırasını, pasif hesabı ve hız sınırını özellikle doğrula. Gerçek HTTP üzerinden yanlış hesap, öğretmen rolü isteme, başka alan, eski/iptal edilmiş/süresi dolmuş kod, aynı anda iki kabul, aynı alanda farklı roller, birden fazla çocuk, bekleyen davet kabul edildikten sonra eski iptal isteği, son bağlantı ve ikinci cihaz erişimi senaryolarını dene. Raporuna kod, parola, token ya da fixture içeriğini koyma.
apps/mobile içinde flutter analyze --no-pub ve flutter test --no-pub -r expanded çalıştır. BASLA.md'deki DD-05 cihaz testiyle öğrenci ve veli rollerini ayrı hesaplarda dene. D13'ten oluşturma, kopyalama, iptal, yenileme, D08 doğrulama ve açık onay, D09 yalnız doğru öğrenci, D07 çoklu seçim, bağlantı kaldırma, uygulamaya dönüş ve çevrimdışı davranışı kontrol et. Android'de bağlantı kaldırıldıktan sonra eski kodun reddedildiğini ve uyarının göründüğünü ayrıca doğrula. D13 401 sonrası taslağın temizlenmesini, 403 tek uyarıyı, 404 sonrası yenilemeyi ve formda sistem geri hareketini kontrol et. D08 için önizleme 5xx sonrası kod tekrar kontrol edilebilmeli. Kabul yanıtı kaybolduğunda veya 500/502/504 döndüğünde kod alanı kapanmalı. Yenileme, ekrandan geri ve sistem geri işlemleri yeni bir kabul göndermeden güncel hesabı okumalı. Kabul gerçekleştiğinde yalnız bağlı kayıtlar, gerçekleşmediğinde yalnız eski yetkiler görünmeli. Normal önizlemeden geri dönmek kabul göndermemeli. test/invitation_api_test.dart ve test/invitations_test.dart sonuçlarını ayrıca değerlendir. Mümkünse yalnız izole yerel API üzerinde kabulden sonra 504 yanıtını canlandır. Otomatik test, simülatör, gerçek ağ kesintisi ve çalıştırılamayan kontrolleri açıkça ayır. iOS ve Android'de iki tema, 320×568, %200 yazı ve klavyeyi dene. Figma D08 4:1284/4:1696 ve D13 4:2043/4:2436 ile karşılaştır. Belgelenmiş gizlilik uyarlamalarını dikkate al. Çalıştırılanları, ortam engellerini ve hataları ayrı yaz. Sadece kendi geçici kaynaklarını temizle. Kaynak, test, belge, paket ve Git değişikliği yapma. DD-06'ya geçme.
```

## 22 · Claude Code · DD-06 bağımsız kod incelemesi

```text
Ders Defteri DD-06 için yalnız bağımsız, salt okunur kod incelemesi yap. Dosya yazma, test, kurulum, otomatik düzeltme, derleme, Git yazımı ve harici servis çağrısı yapma. AGENTS.md, CLAUDE.md, docs/STATUS.md başındaki DD-06 kaydı, docs/DD-06-TEKNIK-PLAN.md, karar 28 ve ilgili ROADMAP, PRODUCT, ARCHITECTURE, DESIGN ve AI_WORKFLOW bölümlerini kullan.

Başlangıç main / 97366dc. git status --short --branch -uall, git diff, git diff --cached ve git ls-files --others --exclude-standard ile doğrula. STATUS'taki uygulama dosyası sayısı ve SHA-256 özetini yeniden hesapla. Mevcut altı belge değişikliğinin görevden önce başladığını dikkate al. İzlenmeyen DD-06 migration, src/lessons, test/lessons*, Flutter features/lessons ve lessons_test.dart dahil tüm uygulama farkını incele.

D17–D28, D01 ve D09 bağlantıları, öğretmen alanı, öğrenci ve veli bağı, iptal sonrası erişim, özel not ve doğrudan ek erişimi, geçmiş dersler, tekrarlı planlama, saat dilimi ve çakışma, talepte öneri ve onay, sayaç, telafi, devamsızlık, aynı ve farklı işlem anahtarlarıyla eş zamanlı tamamlama, ücret hassasiyeti, paket iadesi ve gerekçeli düzeltme öncelikli. Prisma kısıtları, DTO ve OpenAPI uyumu, mobil katmanlar ve hata sonrası tekrarları değerlendir. Grup, tam öğrenci/veli ana ekranları ve finans yönetimi DD-07–09 kapsamında.

Türkçe raporda sürümü, incelenen ve eksik alanları, önem sırasıyla dosya ve satır, tetikleyici, beklenen ve gerçek sonuç, etki ve önerilen testi belirt. Bulguyu varsayımdan ayır. Düzeltme yapma. Antigravity aşamasını açık bırak.
```

## 22A · Claude Code · DD-06 düzeltmelerini yeniden incele

```text
DD-06 için yalnız salt okunur bağımsız kod incelemesi yap. Dosya yazma, test, derleme, kurulum, otomatik düzeltme, Git yazımı ve harici servis çağrısı yapma. AGENTS.md, CLAUDE.md, docs/STATUS.md başındaki DD-06 kaydı, Karar 28 ve ekleri, DD-06-TEKNIK-PLAN.md ve AI_WORKFLOW.md ilgili bölümlerini kullan.

Taban main / 97366dc. git status --short --branch -uall, git diff, git diff --cached ve git ls-files --others --exclude-standard ile doğrula. STATUS'taki komutla uygulama dosyalarının SHA-256 özetini yeniden hesapla. Önceki bölüm 22 raporu 61cdd422…84c3 içindi. Yeni ve izlenen dosyaları güncel sürüm üzerinden değerlendir. O1–O3 ve D1–D6 etiketleri yalnız bölüm 22 raporuna ait.

O1 için D01'de 401, yetkisi değişen ve değişmeyen hesapta 403, tekrar döngüsü ve geç yanıtı incele. O2 için gece yarısı, oturum yenileme, seçilmiş takvim günü, aktif sayaç, bekleyen yazma, taslak ve galeri dönüşü. O3 için D01 → + → geri → + ve kayıt → takvim → +. D1 için paket düzeltme mesajı ve işlemin geri alınması. D2 için ders sonundaki ücret türü. D5 için bitişte 00.00 seçimi, 1440 okuma ve tekrar kaydetme.

D3 ve D6 karar 28 ekine göre uygulandı. undoStart ve noteVisibility eylemlerinde öğretmen sahipliği, alan, ders/not eşleşmesi, geriye alma onayı, sayaç ve notların korunması, finans veya yoklama üretilmemesi, tekrar ve eş zamanlılık, not ve ek erişiminin kesilmesi, yeni alıcıya yeniden paylaşma ve doğrudan ek isteğini denetle. D4 için kullanıcı mevcut akışın korunmasını istedi. Sözleşme, OpenAPI, Flutter, e2e ve cihaz testlerini kaynak üzerinden incele. Sürümü, kapanan ve açık kalan bulguları önem, konum, tetikleyici, etki ve önerilen testle Türkçe bildir. Varsayımı kanıttan ayır. Antigravity doğrulamasını açık bırak.
```

## 22B · Claude Code · DD-06 öne dönüş ve bekleyen işlemler

```text
DD-06 için yalnız 22A sonrası değişen beş dosyayı salt okunur incele. Önceki tam incelemeyi tekrarlama. Komutla test, derleme, kurulum, otomatik düzeltme, Git yazımı veya dosya değişikliği yapma. AGENTS.md, CLAUDE.md, docs/STATUS.md üstündeki 22A kaydı ve teknik plandaki “Bölüm 22A sonrası öne dönüş” yeterlidir. main / 97366dc, çalışma ağacı, staging ve STATUS'taki SHA-256 özetini doğrula. İzlenmeyen dosyaları da oku.

apps/mobile/lib/app/app.dart, lib/features/lessons/presentation/{lesson_bloc,lesson_page}.dart, test/lessons_test.dart ve apps/backend/test/lessons.e2e-spec.ts kapsamda. Y3 için yenileme sırasında onaylanan not paylaşımı, paylaşımı geri alma ve başlatmayı geri alma işlemlerinde kayıp, çift gönderim, eski sürüm ve erişim kaybını denetle. Y1 için çevrim dışı dönüş, eski içeriğin gizlenmesi ve yeniden deneme. Y2 için form, bekleyen yazma, elle seçilen gün ve gece yarısı. Y4 için öğrenci taslağı, kayıp yanıt anahtarı, aynı ve değişen hesap/rol, öğrenci veya veli not ve eklerinin yeniden doğrulanması. Yeni iki eş zamanlılık testini de değerlendir.

Kısa Türkçe raporda sürümü, Y1–Y4 durumunu, yalnız doğrulanmış açık riskleri önem, dosya, satır ve tekrar adımıyla belirt. Test çalıştırma. Antigravity QA açık kalır.
```

## 22C · Claude Code · DD-06 çevrim dışı dönüş ve ek erişimi

```text
DD-06 için yalnız 22B sonrası B1–B3 düzeltmelerini salt okunur incele. AGENTS.md, CLAUDE.md ve docs/STATUS.md başındaki 22B kaydını kullan. main / 97366dc tabanını, çalışma ağacını ve STATUS'taki uygulama özetini doğrula. Önceki 23ead4c4…3624 sürümüne ait tam incelemeyi tekrarlama. Test, derleme, dosya değişikliği, Git yazımı ve harici servis çağrısı yok.

Yalnız apps/mobile içindeki lib/app/app.dart, lib/features/lessons/presentation/{lesson_page,lesson_bloc,schedule}.dart ve test/lessons_test.dart kapsamda. İzlenmeyen dosyaları da oku. B1 için üç rolde oturum beklerken gösterge, çevrim dışı dönüşte görünür hata, çıkış, yeniden deneme ve form taslağı. B2 için gece yarısı haftalık istek başarısızken elle seçilen gün. B3 için ek isteği sürerken öğrenci veya velinin geri dönüşünde yetki yenilemesi ve eski başarı ya da hata yanıtının göz ardı edilmesi. Önceki Y3 bekleyen onay ve Y4 talep anahtarı korunuyor mu kontrol et.

Kısa Türkçe rapor ver. Sürümü, B1–B3 durumunu, varsa kabulü etkileyen somut hatanın dosya, satır ve tetikleyicisini yaz. Varsayımları ayır. Antigravity QA açık kalsın.
```

## 23 · Antigravity · DD-06 bağımsız QA

```text
DD-06 için yalnız Claude Code tarafından incelenmiş güncel sürümde bağımsız QA yap. AGENTS.md, docs/STATUS.md DD-06 kaydı, karar 28, docs/DD-06-TEKNIK-PLAN.md, BASLA.md ve AI_WORKFLOW.md ilgili bölümlerini oku. main / 97366dc tabanını, git status --short --branch -uall, git diff, git diff --cached ve izlenmeyen dosyaları kontrol et. STATUS'taki sayı ve SHA-256 ile eşleşmiyorsa farklı sürümdeki sonuçları taşıma. Prisma şeması ve yeni migration, NestJS ders modülü, davet iptali, REST, OpenAPI, Flutter ders özelliği, oturum ve takvim bağlantıları, yerelleştirme, eklentiler ve testler kapsamda. Kaynak, belge, konfigürasyon, bağımlılık ve kilit yazma. Kurulum, otomatik düzeltme, Git yazımı ve gerçek veri yok. Yalnız dışlanan geçici ve derleme çıktıları üret.

apps/backend içinde npm run typecheck, npm run build, npm test, npm run --silent openapi çalıştır. BASLA.md ile ayrı geçici PostgreSQL 17 kullan, yalnız kendi izole veritabanına npm run db:deploy, npm run db:status ve DD_TEST_DATABASE_URL tanımlıyken npm run test:e2e uygula. Atlanan testleri ayır. apps/mobile içinde flutter analyze --no-pub ve flutter test --no-pub çalıştır. Geçici iOS ve Android cihazlarında sentetik öğretmen ve alıcıyla BASLA.md davet akışına --dart-define=DD_TEST_LESSONS=true ekle. Ayrı verilerle öğrenci ve veli seçeneklerini dene. Yalnız kendi test kaynaklarını kapat.

22C'nin incelediği sürüm 6b04a675…a668. Aşağıdaki riskleri öncelikli olarak cihazda dene. Her biri için platformu, beklenen ve gözlenen sonucu, tekrar adımlarını ve varsa engeli ayrı belirt. Kaynak okumasını çalıştırılmış test sayma.

- C2 · Veli ders detayını elle yenilerken yanıtı geciktir. Uygulamayı arka plana al. Öğretmen not ve ek paylaşımını geri çeksin. İlk istek sürerken veli geri dönsün, ilk istek bağlantı hatasıyla bitsin. Eski not ve ek gizlenmeli. Ağ döndüğünde doğrudan ek isteği reddedilmeli. Ekranda kalan eski veri ile sunucudan yeni erişimi ayrı raporla.
- C1 · Android'de dolu not veya ders sonu formundan çevrim dışı dön. Hata ekranında sistem geri tuşuna bas, bağlantıyı açıp yeniden dene. Taslak korunmalı.
- C3 · Takvimde tarih seçici açıkken arka plana geç. Dönüşte haftalık yanıt gelmeden farklı bir tarih seç. Yenileme bitince seçilen gün ilk seferde korunmalı.

D01, D09, D17–D28 akışlarında iki tema, 390 × 844, dar ekran ve büyük yazı, klavye, tarih ve saat seçimi, bağlantı hatası ve geri dönüşleri incele. Müsaitlik, tekrar, çakışma, talep ve öneri kabulü, başlat/duraklat/devam/bitir, geçmişte bekleyenler, iptal, telafi, ücretsiz devamsızlık ve öğretmen istisnası, ücret ve paket düzeltmesi, aynı ve farklı anahtarla yarışan talepleri doğrula. Bağlı öğrenci dersini görmeli. Özel not ve eki öğretmen dışına çıkmamalı. İkinci çocuk bağlantısı sürerken ilk bağlantının kaldırılması erişimi kesmeli. Öğrenci saat önerisini değiştirmeye kalktığında 403, ardından kabulde yalnız öğretmenin saati beklenir. Başka bir aktif ders sırasında geçmişte bekleyeni doğrudan sonuçlandır. 24 saati aşan sayacın net süre istemesini ve paket hatası mesajını dene. Seri iptali başka geçmiş kayıtları değiştirmemeli. “Bu ve sonrası” ile taşınan dersler ayrı seri olmalı. Eski ve yeni seriyi sırayla düzenleyip diğerindeki gün ve saatin korunduğunu doğrula. D27 geçmişinde son düzeltilmiş konu görünüp özel bilgiler gizli kalmalı. Bölüm 22C sonrası B1–B3 için üç rolde çevrim dışı takvim ve ders detayı, taslakla yeniden deneme, program yükleme hatasından sonra elle gün seçimi ve paylaşımı geri alınan ekin gecikmiş yanıtını dene. Y1–Y4 için öne dönüşte bağlantı kaybı ve yeniden deneme, formdan yeni güne dönüş, yenileme anında not paylaşımını geri alma, öğrenci taslağı ve işlem anahtarını doğrula. D01 401 ve 403, yeni güne dönüş, aktif sayaç, not taslağı, art arda “+”, gün sonu 1440, ücret türü ve paket düzeltmesini dene. Yanlış başlatmayı onayla geri al, katılım ve ücret oluşmadığını doğrula. Notu ve ekini geri alıp başka alıcıya tekrar paylaş. Eski alıcı ek bağlantısını açamamalı. D25 galeri seçimini ayrıca kontrol et. Figma kotası sürerse docs/design/FIGMA.md D18 bağlantısından iki temayı tarayıcıda incele. Sürüm, komut, platform, gerçek sonuçlar, açık riskler, yeniden üretim adımları ve ortam engellerini Türkçe raporla. Düzeltme yapma.
```

## 24 · Claude Code · DD-07 bağımsız kod incelemesi

```text
Ders Defteri DD-07 için yalnız bağımsız, salt okunur kod incelemesi yap. Dosya yazma, test veya derleme çalıştırma, kurulum, otomatik düzeltme, Git yazımı ve harici servis çağrısı yapma. AGENTS.md, CLAUDE.md, docs/STATUS.md başındaki DD-07 kaydı, docs/DD-07-TEKNIK-PLAN.md, karar 28–29 ve ilgili ROADMAP, PRODUCT, ARCHITECTURE, DESIGN ve AI_WORKFLOW bölümlerini kullan.

Başlangıç main / ff6792887fa30df039d72dac2d81b46e6533f446. git status --short --branch -uall, git diff, git diff --cached ve git ls-files --others --exclude-standard ile doğrula. STATUS'taki uygulama dosyası sayısını ve SHA-256 özetini yeniden hesapla. Prisma şeması ve yeni 202612230001_dd07 migration, NestJS classroom ve lessons, komut kaydı, OpenAPI ve testler, Flutter classroom, lessons, students, oturum ve uygulama bağlantıları, Türkçe metinler, widget ve entegrasyon testleri dahil izlenmeyenleri de incele.

Öncelik D14–D16 ve D29–D34. Grup sürümü değişse de önceki katılımcılar ve alıcılar korunuyor mu? Ortak saat, öğrenci bazında ücret ve paket, özel not ve ek, telafi, devamsızlık, gerekçeli düzeltme ve elden teslim geçmişi doğru kişiye mi yansıyor? Eksik veya yinelenen yoklama, eşzamanlı yazma, tekrar anahtarı, paket yetersizliği, ders sonu ödevi ve transaction geri alımını incele. Başka alan, öğrenci ve veliyle erişimi, doğrudan görseli ve özel kaydın ödeve taşınmasını denetle. Sorgu maliyetini, mobil BLoC akışını, bağlantı kesilmesini ve yanlış kişiye veri gösterme riskini değerlendir. Öğrenci teslim ekranı, finans yönetimi ve dış depolama kapsam dışı.

Türkçe raporda sürümü, kapsam ve boşlukları, her bulgu için önem, dosya, satır, tetikleyici, beklenen ve gerçek sonuç, etki ve önerilen testi belirt. Varsayımı kanıttan ayır. Düzeltme yapma. Antigravity aşamasını açık bırak.
```

## 25 · Antigravity · DD-07 bağımsız QA

```text
Yalnız Claude Code incelemesinden geçmiş DD-07 sürümünde bağımsız QA yap. AGENTS.md, docs/STATUS.md başındaki DD-07 kaydı, docs/DD-07-TEKNIK-PLAN.md, karar 28–29, BASLA.md ve ilgili AI_WORKFLOW bölümlerini kullan. main / ff6792887fa30df039d72dac2d81b46e6533f446 tabanını, git status --short --branch -uall, git diff, git diff --cached ve izlenmeyen dosyaları doğrula. STATUS'taki sayı ve SHA-256 ile eşleşmeyen sonuçları taşıma. Prisma şeması ve migration, classroom ve lessons modülleri, OpenAPI, Flutter classroom, takvim, öğrenci, oturum, Türkçe metinler ve testler kapsamda. Kaynak, belge, ayar, kilit ve bağımlılık yazma. Kurulum, otomatik düzeltme, Git yazımı ve gerçek veri yok. Yalnız dışlanan geçici ve derleme çıktıları üret.

apps/backend içinde npm run typecheck, npm run build, npm test ve npm run --silent openapi çalıştır. BASLA.md ile geçici PostgreSQL 17'de npm run db:deploy ve npm run db:status, DD_TEST_DATABASE_URL tanımlıyken npm run test:e2e çalıştır. apps/mobile içinde flutter analyze --no-pub ve flutter test --no-pub çalıştır. Geçici iOS ve Android cihazlarında her koşuda ayrı sentetik öğretmenle BASLA.md DD-07 cihaz kontrolünü --dart-define=DD_TEST_CLASSROOM=true ile uygula. Yalnız kendi test kaynaklarını kapat.

D14–D16 ve D29–D34'ü açık/koyu, 390 × 844 ve 320 × 568 büyük yazıda dene. İki öğrenciyle ortak ders, bir devamsız, farklı ücret ve paket, kişi bazında düzeltme, elden teslim, düzeltme isteği, tekrar teslim ve diğerinin değişmeyen kaydını doğrula. Üyelik değişikliği, çakışan yazmalar, bağlantı kaybından dönüş, özel dosya ve görsel erişimi, başka öğretmen ve bağlı hesap reddi, kaynak ve şablonun yeniden kullanımını incele. Canlı Figma karşılaştırması, cihaz ve ortam engellerini ayrı raporla. DD-08 öğrenci teslimi, DD-09 finans yönetimi ve dış depolama kapsam dışı. Türkçe raporda sürüm, komutlar, test sayıları, gözlenen ve beklenen sonuçlar, bulgular ve boşluklar yer alsın.
```

## 26 · Antigravity · DD-07 bağımsız inceleme ve QA

Bölüm 25'in yerine geçer. Claude Code kalan bulguları düzeltip STATUS'a yeni sürümü yazdıktan sonra kullan.

```text
Ders Defteri DD-07 için bağımsız QA & Automation Engineer olarak çalış. AGENTS.md, docs/ACTIVE_TASK.md, docs/HANDOFF.md, docs/STATUS.md başındaki DD-07 kaydı, docs/DD-07-TEKNIK-PLAN.md, karar 28–31, BASLA.md ve ilgili AI_WORKFLOW bölümlerini oku.

main / ff6792887fa30df039d72dac2d81b46e6533f446 tabanını, çalışma ağacını, uygulama dosyası sayısını ve SHA-256 özetini STATUS'taki güncel sürümle karşılaştır. Eşleşmezse dur ve bildir. Kaynak, test, belge, ayar, kilit veya bağımlılık dosyasını değiştirme. Kurulum, otomatik düzeltme, stage, commit, push ve gerçek veri yok. Yalnız dışlanan geçici ve derleme çıktıları üret, yalnız kendi başlattığın süreçleri kapat.

Rol ayrımı: Codex'in ilk uygulamasında bağımsız QA yap. 94f0a57d… sonrasında Claude Code'un yazdığı farkı önce bağımsız incele, sonra test et. İki sonucu ayrı yaz. 88473893… ile 94f0a57d… arasındaki M1–M3, L1–L4 ve L6 düzeltmelerini sen yazdın. Bunlarda aldığın sonucu bağımsız kontrol sayma, "geliştirici regresyonu" olarak ayır.

1. apps/backend: npm run typecheck, npm run build, npm test, npm run --silent openapi. BASLA.md ile izole PostgreSQL 17 üzerinde npm run db:deploy, npm run db:status ve npm run test:e2e.
2. apps/mobile: flutter analyze --no-pub ve flutter test --no-pub.
3. iOS ve Android: her koşuda yeni sentetik öğretmen ve geçici cihazla BASLA.md DD-07 cihaz kontrolü (--dart-define=DD_TEST_CLASSROOM=true). Aynı dizinde cihaz koşularını sırayla çalıştır.
4. Claude Code farkının beklenen davranışları:
   - M1: ödev kaydının yanıtı kaybolur, geri dönüşteki yenileme de çevrim dışı kalır. Bağlantı gelince liste yenilenmeden yeni ödev atanamaz. Aynı ödev iki kez oluşmaz.
   - M2: paketi biten öğrencide yoklama reddedilir. Ders detayında ücret değiştirilip yoklamaya dönülünce taslak durur.
   - L2 ve L3: başka cihazda değişen grup veya katılımcı sürümünden sonra form taslağı korunur ve güncel sürümle kaydedilebilir.
   - L4: ücret türü ile tutar kuralı OpenAPI'de açıklanır.
   - N1: tamamlanmış yoklamayı ikinci cihaz gönderince paket hatası değil çakışma görünür.
   - N2: express bağımlılığı paket dosyasında açıkça yer alır ve kilit dosyası tutarlıdır.
5. Genel QA: iki öğrencide farklı katılım, ücret, elden teslim, düzeltme isteği, tekrar teslim ve gerekçeli düzeltme. Üyelik değişince eski ders ve ödevler korunur. Başka öğretmen, öğrenci ve veli ders, ödev, özel dosya ve görsele izinsiz erişemez. İki cihazdan eşzamanlı yoklama ve teslim, çevrim dışı dönüş, Android geri tuşu ve gerçek galeri seçimi.
6. Görsel: D14–D16 ve D29–D34, açık ve koyu tema, 390 × 844 ve 320 × 568 büyük yazı. Canlı Figma ile karşılaştır, erişim yoksa engel olarak yaz.

DD-08 öğrenci teslimi, DD-09 finans yönetimi, M4 sayfalama ve L5 ortak ödev işlevi kapsam dışı. Türkçe raporda sürüm, komutlar, test sayıları, beklenen ve gözlenen sonuçlar, Critical/High/Medium/Low bulgular, ortam engelleri ve denenmeyenler yer alsın. İnceleme, bağımsız QA ve geliştirici regresyonunu üç ayrı başlıkta ver.
```

## 27 · Antigravity · DD-08 bağımsız inceleme ve QA

```text
Ders Defteri DD-08 için bağımsız QA & Automation Engineer olarak çalış. AGENTS.md, docs/ACTIVE_TASK.md, docs/HANDOFF.md, docs/STATUS.md başındaki DD-08 kaydı, docs/DD-08-TEKNIK-PLAN.md, karar 26, 28, 29, 31 ve 32, BASLA.md ve ilgili AI_WORKFLOW bölümlerini oku.

main / 968e33aff579a1e2680d00ff731c1f8f29a37439 tabanını, izlenmeyenler dahil 45 uygulama dosyasını ve STATUS'taki SHA-256 özetini (583e1401af2824954082b8314dad699c9b02e8501f65a2cf07f597734a660b3f) doğrula. Eşleşmezse dur ve bildir. Kaynak, test, belge, ayar, kilit veya bağımlılık dosyasını değiştirme. Kurulum, otomatik düzeltme, stage, commit, push ve gerçek veri yok. Yalnız dışlanan geçici çıktıları üret, yalnız kendi başlattığın süreçleri kapat. Kodun tamamını Claude Code yazdı.

AŞAMA 1 · Kod incelemesi (önce bitir, ayrı raporla)
- Erişim: apps/backend/src/learning, lessons/command.ts, classroom/work.ts. Bağlı olmayan çocuk, kaldırılmış bağlantı, başka alan, aynı hesabın farklı rolü ve veli yazması reddediliyor mu? İşlem anahtarı tekrarında erişim yeniden denetleniyor mu?
- Gizlilik: ücret, özel not, değerlendirme, sonraki hedef, grup bilgisi ve grup arkadaşı yanıtlarda var mı? Çalışma planı öğretmene, veliye veya kayda sonradan bağlanan hesaba açılıyor mu? Teslim notu ve görseli veliye kapalı mı?
- Migration 202612230002_dd08: mevcut veriyle güvenli mi, kısıtlar doğru mu?
- Mobil: çocuk değişiminde geç gelen yanıt, kaybolan yazma yanıtı, 403 döngüsü, ders ekranından geri dönüş, uygulamaya dönüşte taslak. Rapor hesapları ve hafta sınırı.

AŞAMA 2 · QA
1. apps/backend: npm run typecheck, npm run build, npm test, npm run --silent openapi. İzole PostgreSQL 17 üzerinde npm run db:deploy, npm run db:status, npm run test:e2e.
2. apps/mobile: flutter analyze --no-pub, flutter test --no-pub.
3. iOS ve Android: her koşuda yeni sentetik hesaplar ve geçici cihazla BASLA.md davet testi, --dart-define=DD_TEST_LESSONS=true. Veli ve --dart-define=DD_STUDENT_INVITE=true ile öğrenci koşularını sırayla yap. DD-07 regresyonu için ayrı koşuda DD_TEST_CLASSROOM=true.
4. Elle senaryolar:
   - Öğretmen ödev atar, öğrenci galeriden görsel ve notla teslim eder, öğretmen görüp düzeltme ister, öğrenci yeniden teslim eder. Önceki deneme korunur. Veli durumu ve geri bildirimi görür, teslim notunu görmez.
   - Öğrenci ders talep eder, "Talep gönderildi" görünür. Öğretmenin saat önerisi yalnız öğrenci onayından sonra programa girer.
   - İki çocuklu veli çocuk değiştirir. Yavaş bağlantıda önceki çocuğun verisi görünmez. Bağlantı kaldırılınca o çocuk kaybolur, diğeri kalır.
   - Öğrenci ve öğretmen aynı ödevi iki cihazdan aynı anda teslim eder. Tek deneme kaydedilir.
   - Çevrim dışı teslimde taslak korunur. Android geri tuşu her ekranda doğru yere döner.
5. Görsel: D03, D04, D41–D45, D47, D53–D55, D57, D58, D71–D74, D79. Açık ve koyu tema, 390 × 844 ve 320 × 568 büyük yazı. Canlı Figma ile karşılaştır, erişim yoksa engel olarak yaz.

DD-08A (odak, yanlış defteri, denemeler, rozetler), D56 ve DD-09, harici depolama ve geçmiş sayfalaması kapsam dışı. Türkçe raporda sürüm, komutlar, test sayıları, beklenen ve gözlenen sonuçlar, dosya ve satırıyla Critical/High/Medium/Low bulgular, ortam engelleri ve denenmeyenler yer alsın. İnceleme ve QA'yı iki ayrı başlıkta ver.
```

## 28 · Antigravity · DD-08 düzeltme incelemesi

```text
Ders Defteri DD-08'de raporladığın M1 ve L1 düzeltmelerini bağımsız incele. AGENTS.md, docs/STATUS.md içindeki "DD-08 · Bağımsız kontrol ve düzeltmeler" kaydı ve docs/DD-08-TEKNIK-PLAN.md dosyalarını oku.

main / 968e33aff579a1e2680d00ff731c1f8f29a37439 tabanını, 45 uygulama dosyasını ve 88e66daec0fa76f3b93a30492736c42c1052aee19f10a4f3ce3e6fc4d6b53423 SHA-256 özetini doğrula. Eşleşmezse dur ve bildir. Hiçbir proje dosyasını değiştirme. Kurulum, otomatik düzeltme, stage, commit, push ve gerçek veri yok. Yalnız kendi başlattığın süreçleri kapat.

Önceki rapordan sonra yalnız apps/mobile içinde lib/features/learning/presentation/learning_bloc.dart, learning_page.dart ve test/learning_test.dart değişti.

1. M1: Teslim veya plan formu açıkken ya da kayıt yanıt beklerken uygulamaya dönüşte taslak ve işlem anahtarı korunuyor mu? Ertelenen yenileme formdan çıkınca yapılıyor mu? Diğer ekranlarda dönüş yenilemesi sürüyor mu? Kaldırılmış bağlantının verisi ertelemeyle gereğinden uzun kalıyor mu?
2. L1: Yanıtı kaybolan plan maddesi aynı içerikle eski anahtarı kullanıyor mu? Düzenlenince önce plan yenilenip uyarı gösteriliyor, taslak korunuyor mu? Öğrenci kaydı değişince ve kontrol okuması başarısız olunca davranış doğru mu?
3. apps/mobile: flutter analyze --no-pub ve flutter test --no-pub.
4. Mümkünse geçici iOS ve Android cihazda elle: galeriden görsel seçip ödev teslim et, çalışma planına madde ekle, taslak açıkken uygulamayı arka plana alıp dön, Android geri tuşunu dene. Yapılamazsa engel olarak yaz.

Türkçe raporda sürüm, komutlar, test sayıları, dosya ve satırıyla Critical/High/Medium/Low bulgular, ortam engelleri ve denenmeyenler yer alsın. İnceleme ve QA'yı iki ayrı başlıkta ver.
```

## 29 · Antigravity · DD-08A inceleme ve QA

```text
Ders Defteri DD-08A değişikliğini bağımsız incele ve doğrula. AGENTS.md, docs/STATUS.md başındaki özet, docs/DD-08A-TEKNIK-PLAN.md ve docs/DECISIONS.md içindeki karar 33'ü oku. Kodun tamamını Claude Code yazdı.

main / 9b11815 tabanını, izlenmeyenler dahil 28 uygulama dosyasını ve 5e05dd57a190779991c4d1760fba0e21825461765e2b11f342da832da0be663c SHA-256 özetini doğrula. Komut: git status --short -uall apps | awk '{print $2}' | LC_ALL=C sort | xargs shasum -a 256 | shasum -a 256. Eşleşmezse dur ve bildir. Kaynak, test, belge, ayar, kilit veya bağımlılık dosyasını değiştirme. Kurulum, otomatik düzeltme, stage, commit, push ve gerçek veri yok. Yalnız dışlanan geçici çıktıları üret, yalnız kendi başlattığın süreçleri ve kapsayıcıları kapat. Başka kapsayıcılara ve açık simülatöre dokunma. Bitince özeti yeniden hesapla.

AŞAMA 1 · Kod incelemesi (önce bitir, ayrı raporla)
- Erişim ve gizlilik: apps/backend/src/learning/practice*.ts, learning.service.ts, lessons/command.ts. Öğretmen, veli, başka alan, kaldırılmış bağlantı ve aynı kayda sonradan bağlanan hesap odak, yanlış, deneme veya görsele ulaşabiliyor mu? İşlem anahtarı tekrarında erişim yeniden denetleniyor mu?
- Süre: tekrar gönderilen veya eşzamanlı başlatma ve bitirme tek kayıt mı veriyor? Duraklatma, planlanan süre sınırı, 1 dakika altı ve 5 saniyelik pay doğru mu?
- Migration 202612240001_dd08a: mevcut veriyle güvenli mi, kısıtlar doğru mu?
- Mobil: features/learning. Sayaç, bitişin bir kez gönderilmesi, kaybolan yanıt, taslak koruma, öğrenci kaydı değişimi, net, günlük süre, seri ve rozet hesapları.

AŞAMA 2 · QA
1. apps/backend: npm run typecheck, npm run build, npm test. BASLA.md adımlarıyla kendi izole PostgreSQL 17 kapsayıcında (55482 portu) npm run db:deploy, npm run db:status, npm run test:e2e.
2. apps/mobile: flutter analyze --no-pub, flutter test --no-pub.
3. Mümkünse yeni ve geçici bir iOS simülatöründe BASLA.md davet testi: --dart-define=DD_TEST_LESSONS=true ile veli, ayrıca --dart-define=DD_STUDENT_INVITE=true ile öğrenci. Yapılamazsa engel olarak yaz.
4. Mümkünse elle: ödevden oturum başlat, arka plana al, dön, duraklat, erken bitir. Soru ve deneme ekle. Velide hiçbiri görünmemeli.

Türkçe raporda sürüm, komutlar, test sayıları, dosya ve satırıyla Critical/High/Medium/Low bulgular, ortam engelleri ve denenmeyenler yer alsın. Çalıştırmadığın kontrolü geçti yazma. İnceleme ve QA'yı iki ayrı başlıkta ver.
```

## 30 · Antigravity · DD-08A düzeltme incelemesi

```text
Raporladığın M1, L1 ve L2 bulgularının düzeltmelerini bağımsız incele. docs/STATUS.md içindeki "DD-08A · Bağımsız kontrol ve düzeltmeler" kaydını oku.

Taban aynı (main / 9b11815), 28 dosya, yeni SHA-256 özeti 5fd1d1e832573ce7b0400c26f2132d960bcc148cc27e4a4df053dc9f85fe0ad2. Aynı komutla doğrula, eşleşmezse dur. Önceki sınırlar geçerli: hiçbir proje dosyasını değiştirme, kurulum, stage, commit ve push yok, yalnız kendi başlattığın süreçleri kapat.

Önceki sürümden sonra yalnız şunlar değişti: apps/backend/src/learning/practice.ts, practice.service.ts, test/learning.e2e-spec.ts; apps/mobile lib/features/learning/presentation içinde learning_bloc.dart, learning_page.dart, practice.dart ve test/learning_test.dart.

1. M1: Yanıtı kaybolan soru veya deneme düzenlenince kayıtlı liste taslağın üstünde görünüyor ve taslak korunuyor mu? Farklı türde kayıp kayıt gereksiz uyarı doğuruyor mu?
2. L1: 5 saniyelik pay yalnız bitirmede mi? Veritabanı kısıtlarıyla uyumlu mu?
3. L2: Öğrenci kaydı değişince mola ve seçilen ödev temizleniyor, aynı kayıtta kalınca korunuyor mu?
4. apps/backend: npm run typecheck, npm test, kendi izole PostgreSQL 17 kapsayıcında (55482) npm run db:deploy ve npm run test:e2e. apps/mobile: flutter analyze --no-pub, flutter test --no-pub. Bağımsız olanları aynı anda çalıştır.

Kısa Türkçe rapor ver: sürüm, her bulgu için kapandı veya açık, varsa yeni bulgular dosya ve satırıyla, gerçek test sayıları, denenmeyenler. Çalıştırmadığın kontrolü geçti yazma.
```

## 31 · Antigravity · DD-09 inceleme ve QA

```text
Ders Defteri DD-09 değişikliğini bağımsız incele ve doğrula. AGENTS.md, docs/STATUS.md başındaki özet, docs/DD-09-TEKNIK-PLAN.md ve docs/DECISIONS.md içindeki karar 28 ve 35'i oku. Kodun tamamını Claude Code yazdı.

main / 15eae53 tabanını, izlenmeyenler dahil 38 uygulama dosyasını ve 567da4882557b917958de43393fd03774f329234d299f0583da1a84d2560ca53 SHA-256 özetini doğrula. Komut: git status --short -uall apps | awk '{print $2}' | LC_ALL=C sort | xargs shasum -a 256 | shasum -a 256. Eşleşmezse dur ve bildir. Kaynak, test, belge, ayar, kilit veya bağımlılık dosyasını değiştirme. Kurulum, otomatik düzeltme, stage, commit, push ve gerçek veri yok. Yalnız dışlanan geçici çıktıları üret, yalnız kendi başlattığın süreçleri ve kapsayıcıları kapat. Başka kapsayıcılara ve açık simülatöre dokunma. Bitince özeti yeniden hesapla.

AŞAMA 1 · Kod incelemesi (önce bitir, ayrı raporla)
- Erişim ve gizlilik: apps/backend/src/finance. Öğrenci, başka alanın öğretmeni, bağlı olmayan veya bağlantısı kaldırılmış veli bakiye ya da harekete ulaşabiliyor mu? Veli yanıtında tahsilat notu, ücretlendirme veya iptal edilen kayıt sızıyor mu? İşlem anahtarı tekrarında erişim yeniden denetleniyor mu?
- Para: statement.ts içinde bakiye, en eski borçtan düşme, 7 günlük gecikme sınırı, peşin ödeme, aylık toplamlar, saat dilimi ve ders düzeltmesi. Paket dersi iki kez borç oluyor mu?
- Paket: iptal, tükenen hak ve eşzamanlı ders tamamlama ile paket iptali eksi ders hakkı üretebilir mi?
- Migration 202612240002_dd09: mevcut veriyle güvenli mi, kısıtlar doğru mu?
- Mobil: features/finance. Kaybolan yanıtta çift tahsilat, taslak koruma, tutar okuma, giderin sunucuya gitmemesi, okunamayan giderin üzerine yazılmaması. lessons/presentation içindeki ücret alanı kuruştan liraya çevrildi: gönderilen değer hâlâ kuruş mu? session_cubit.dart ve teacher_navigation.dart değişikliği eski gezinmeyi bozuyor mu?

AŞAMA 2 · QA
1. apps/backend: npm run typecheck, npm run build, npm test. BASLA.md adımlarıyla kendi izole PostgreSQL 17 kapsayıcında (55482 portu) npm run db:deploy, npm run db:status, npm run test:e2e.
2. apps/mobile: flutter analyze --no-pub, flutter test --no-pub. Bağımsız olanları aynı anda çalıştır.
3. Mümkünse yeni ve geçici bir iOS simülatöründe BASLA.md davet testi: --dart-define=DD_TEST_LESSONS=true ile veli, ayrıca --dart-define=DD_STUDENT_INVITE=true ile öğrenci. Yapılamazsa engel olarak yaz.
4. Mümkünse elle: paket sat, kısmi tahsilat yaz, iptal et, gider ekle, uygulamayı kapatıp aç ve giderin durduğunu gör. Velide Ödemeler görünmeli, not ve gider görünmemeli. Öğrencide ödeme bilgisi olmamalı.

Türkçe raporda sürüm, komutlar, test sayıları, dosya ve satırıyla Critical/High/Medium/Low bulgular, ortam engelleri ve denenmeyenler yer alsın. Çalıştırmadığın kontrolü geçti yazma. İnceleme ve QA'yı iki ayrı başlıkta ver.
```

## 32 · Antigravity · DD-09 düzeltme ve Figma incelemesi

```text
Raporladığın M1, M2, L1, L2 ve L3 bulgularının düzeltmelerini ve sonradan eklenen bölümleri bağımsız incele. docs/STATUS.md içindeki "DD-09 · Bağımsız kontrol, düzeltmeler ve Figma" kaydını ve docs/DD-09-TEKNIK-PLAN.md dosyasını oku. Kodu Claude Code yazdı.

Taban aynı (main / 15eae53), 40 dosya, yeni SHA-256 özeti bcecf74db2459b9166166a3ce610d7a086f306b34e4a203cb1b61f0b24a5f5d0. Aynı komutla doğrula, eşleşmezse dur. Önceki sınırlar geçerli: hiçbir proje dosyasını değiştirme, kurulum, stage, commit ve push yok, yalnız kendi başlattığın süreçleri kapat.

Önceki sürümden sonra değişenler: apps/backend/src/finance (contracts, finance.service, openapi, statement), schema.prisma ve 202612240002_dd09 (yayımlanmadığı için aynı dosyada), auth.spec.ts, finance.e2e-spec.ts; apps/mobile lib/features/finance, design_system/account_widgets.dart, learning_page.dart (veli menüsü ve hesap köşesi), lessons/presentation, l10n, test/finance_test.dart ve integration_test/expense_store_test.dart.

1. Beş bulgu kapandı mı?
2. Ödeme yöntemi: yalnız tahsilatta zorunlu mu, veritabanı kısıtı doğru mu, veli yanıtına sızıyor mu?
3. statement.ts: due (ilk ödenmemiş borcun gecikme günü), weeks (haftalık tahsilat) ve ders konusunun başlık olması doğru mu? Kısmi ödeme, peşin ödeme, iptal ve ayın 29-31. günlerini dene.
4. Mobil: öğrenci seçilerek açılan tahsilat formunda kaybolan yanıt çift kayda yol açabiliyor mu? Taslak başka öğrenciye yanlışlıkla yazılabiliyor mu? Kullanılan ve kalan ders hesabı, geri gezinme ve veli menüsü doğru mu?
5. apps/backend: npm run typecheck, npm run build, npm test, kendi izole PostgreSQL 17 kapsayıcında (55482) npm run db:deploy ve npm run test:e2e. apps/mobile: flutter analyze --no-pub, flutter test --no-pub. Bağımsız olanları aynı anda çalıştır.
6. Geçici iOS simülatöründe BASLA.md davet testini veli ve öğrenci için yinele (veli menüsü değişti). Elle klavye turunu yeniden deneme.

Kısa Türkçe rapor ver: sürüm, her bulgu için kapandı veya açık, yeni bulgular dosya ve satırıyla, gerçek test sayıları, denenmeyenler. Çalıştırmadığın kontrolü geçti yazma.
```

## 33 · Antigravity · DD-09 son düzeltme incelemesi

```text
Raporladığın NM1, NL1 ve NL2 bulgularının düzeltmelerini bağımsız incele. docs/STATUS.md içindeki "DD-09 · İkinci inceleme ve düzeltmeler" kaydını oku.

Taban aynı (main / 15eae53), 40 dosya, yeni SHA-256 özeti bf2242712aa2c80a99970cd442902106e2babfbf149ec914c1a8b6d05b1dcec8. Aynı komutla doğrula, eşleşmezse dur. Önceki sınırlar geçerli: hiçbir proje dosyasını değiştirme, kurulum, stage, commit ve push yok, yalnız kendi başlattığın süreçleri kapat.

Önceki sürümden sonra yalnız şunlar değişti: apps/backend/src/finance (statement, finance.service, openapi), test/finance.e2e-spec.ts; apps/mobile lib/features/finance (domain/finance.dart, data/finance_api.dart, presentation/finance_bloc.dart, finance_page.dart) ve test/finance_test.dart.

1. NM1: statement.ts içindeki remaining, aynı gün satış, geçmiş tarihli ders, iptal edilen paket ve ders düzeltmesinde eksi veya yanlış hak üretiyor mu? recordedAt ve voidedAt yanıta sızıyor mu?
2. NL1: öğrenci değişince taslak temizleniyor, öğrenci seçilmeden yazılan tutar korunuyor mu?
3. NL2: _unconfirmed ve _seen ile aynı tahsilat aynı anahtarla gidiyor mu? Düzenlenen içerik önce kayıtlı listeyi gösterip sonra yeni anahtar alıyor mu? Kayıp yanıttan sonra ikinci bir kayıp doğru işleniyor mu?
4. apps/backend: npm run typecheck, npm test, kendi izole PostgreSQL 17 kapsayıcında (55482) npm run db:deploy ve npm run test:e2e. apps/mobile: flutter analyze --no-pub, flutter test --no-pub. Simülatör turu gerekmez.

Kısa Türkçe rapor ver: sürüm, her bulgu için kapandı veya açık, varsa yeni bulgular dosya ve satırıyla, gerçek test sayıları, denenmeyenler. Çalıştırmadığın kontrolü geçti yazma.
```

## 34 · Antigravity · DD-10A inceleme ve QA

```text
Ders Defteri DD-10A değişikliğini bağımsız incele ve doğrula. AGENTS.md, docs/STATUS.md başındaki özet, docs/DD-10A-TEKNIK-PLAN.md ve docs/DECISIONS.md içindeki karar 36'yı oku. Kodun tamamını Claude Code yazdı.

main / 6a2a4b4 tabanını, izlenmeyenler dahil 44 uygulama dosyasını ve 4a6fafcbbe8d179b6cc7209476eeae28f0fce2af7fa7c986511a5fe284aa0bf9 SHA-256 özetini doğrula. Komut: git status --short -uall apps | awk '{print $2}' | LC_ALL=C sort | xargs shasum -a 256 | shasum -a 256. Eşleşmezse dur ve bildir. Kaynak, test, belge, ayar, kilit veya bağımlılık dosyasını değiştirme. Kurulum, otomatik düzeltme, stage, commit, push ve gerçek veri yok. Yalnız dışlanan geçici çıktıları üret, yalnız kendi başlattığın süreçleri ve kapsayıcıları kapat. Başka kapsayıcılara ve açık simülatöre dokunma. Bitince özeti yeniden hesapla.

AŞAMA 1 · Kod incelemesi (önce bitir, ayrı raporla)
- Erişim ve gizlilik: apps/backend/src/notifications. Başka alanın öğretmeni, bağlantısı kaldırılmış veli veya öğrenci, başka çocuğa ait haber görebiliyor mu? Veli ve öğrenci ödeme haberi, geri bildirim metni veya başkasının ders talebini görebiliyor mu? reminders yanıtında öğrenci adı var mı?
- Doğruluk: feed.ts içinde 7 günlük sınır, hatırlatma süresi, grup dersi ve grup ödevi tekilliği, ders talebinde kimin haber aldığı, geri alınan değerlendirme, gecikme günü ve saat dilimi.
- Okundu işareti: eşzamanlı istek, geç gelen yanıt ve gelecek tarih görülmemiş haberi gizleyebilir mi?
- Migration 202612240003_dd10a: mevcut veriyle güvenli mi, kısıtlar NULL değerlerde doğru mu?
- Mobil: notifications_cubit.dart. Çıkış, oturum sonu, rol veya alan değişimi ve geç gelen yanıtta önceki hesabın hatırlatması cihazda kalabilir mi? Bağlantı yokken ne oluyor? local_reminders.dart kimlikleri çakışır mı? session_cubit.dart, session_api.dart ve account_widgets.dart değişikliği eski davranışı bozuyor mu?
- Yerel ayar: AndroidManifest.xml, build.gradle.kts ve AppDelegate.swift.

AŞAMA 2 · QA
1. apps/backend: npm run typecheck, npm run build, npm test. BASLA.md adımlarıyla kendi izole PostgreSQL 17 kapsayıcında (55482 portu) npm run db:deploy, npm run db:status, npm run test:e2e.
2. apps/mobile: flutter analyze --no-pub, flutter test --no-pub. Bağımsız olanları aynı anda çalıştır.
3. Yeni ve geçici bir iOS simülatöründe ve mümkünse geçici bir Android emülatöründe flutter test integration_test/reminders_test.dart --no-pub -d <cihaz>.
4. Mümkünse elle: bildirim iznini ver, 5 dakikalık hatırlatmayla yakın bir ders planla, uygulamayı arka plana al ve bildirimi gör. Aynı akışta çıkış yap, bildirim gelmemeli. Sessiz saat içindeki hatırlatma telefonda çıkmamalı, listede görünmeli.

Türkçe raporda sürüm, komutlar, test sayıları, dosya ve satırıyla Critical/High/Medium/Low bulgular, ortam engelleri ve denenmeyenler yer alsın. Çalıştırmadığın kontrolü geçti yazma. İnceleme ve QA'yı iki ayrı başlıkta ver.
```

## 35 · Antigravity · DD-10A düzeltme incelemesi

```text
Ders Defteri DD-10A düzeltmelerini bağımsız incele. AGENTS.md, docs/STATUS.md içindeki “DD-10A · Bağımsız kontrol ve düzeltmeler” ve docs/DD-10A-TEKNIK-PLAN.md dosyasını oku. Düzeltmeleri Claude Code yazdı.

main / 6a2a4b4 tabanını, izlenmeyenler dahil 44 uygulama dosyasını ve f8b8250703c24b12bcbc506bc082d05777e8780ae9d2972146c1fd6dd618152f SHA-256 özetini doğrula. Komut: git status --short -uall apps | awk '{print $2}' | LC_ALL=C sort | xargs shasum -a 256 | shasum -a 256. Eşleşmezse dur ve bildir. Hiçbir proje dosyasını değiştirme. Kurulum, stage, commit, push ve gerçek veri yok. Yalnız kendi başlattığın süreçleri ve kapsayıcıları kapat.

1. M1–M3 ve L1–L5 bulgularını tek tek kapandı, açık veya kısmi olarak değerlendir. statement.ts içindeki openDues mevcut finans sonuçlarını değiştiriyor mu? notifications_cubit.dart içinde ret ve çevrim dışı ayrımı doğru mu? local_reminders.dart yalnız zamanı geçen hatırlatmayı mı atlıyor?
2. apps/backend: npm run typecheck, npm run build, npm test ve kendi izole PostgreSQL 17 kapsayıcında (55482 portu) npm run db:deploy, npm run test:e2e. apps/mobile: flutter analyze --no-pub, flutter test --no-pub.
3. Geçici bir iOS simülatöründe veya Android emülatöründe integration_test/reminders_test.dart. Mümkünse elle: izin ver, 5 dakikalık hatırlatmayla yakın ders planla, arka planda bildirimi gör, çıkıştan sonra gelmediğini ve sessiz saatte yalnız listede göründüğünü doğrula.

Bütün komutları ön planda çalıştır, arka plan görevi bırakma. Tek ve eksiksiz Türkçe raporda sürüm, sonuçlar, dosya ve satırıyla yeni bulgular, ortam engelleri ve denenmeyenler yer alsın.
```

## 36 · Antigravity · DD-10C inceleme ve QA

```text
DD-10C'yi bağımsız incele, ardından ayrı aşamada QA yap. Önce AGENTS.md, docs/AI_WORKFLOW.md, docs/DD-10C-TEKNIK-PLAN.md, docs/DECISIONS.md karar 32, 33, 35 ve 37, docs/ROADMAP.md DD-10C satırı ve docs/STATUS.md geliştirme kaydını oku. Kaynak, test, ayar, belge ve kilit dosyalarını değiştirme. Paket kurma, otomatik düzeltme ve Git yazımı yapma. Yalnız dışlanan derleme ve geçici test çıktıları oluşabilir.

Sürüm: main, taban f2e0fec, commit edilmemiş 40 uygulama dosyası, SHA-256 072a8d0278d861f792265ee5d7e36351fd9b72e871b5edeaaa84be6235d735b2. Özeti depo kökünde STATUS'taki komutla başta ve sonda doğrula. İzlenmeyen dosyaları da oku. Uyuşmazlık varsa dur ve bildir.

1. AŞAMA · KOD İNCELEMESİ
- GET /reports/students/{id} yalnız alan sahibi öğretmene mi açık? Başka öğretmen, öğrenci, veli ve başka öğrenci kaydı için reddi incele.
- learning.service.ts'ten record.ts'e taşınan okumada öğrenci ve veli yanıtı değişti mi? Raporun record bölümü velinin gördüğünden fazlasını içeriyor mu?
- Odak süresinde yalnız şu an bağlı öğrenci hesabının biten oturumlarının haftalık toplamı mı dönüyor? Saat dilimi, ay sınırı ve bağlantı kaldırma durumlarını kontrol et.
- PDF'e özel not, değerlendirme, sonraki hedef, odak süresi, ödeme, gider veya başka çocuk girebilir mi? Excel'e gider veya iptal edilmiş kayıt girebilir mi, toplamlar bakiyeyle uyuşuyor mu?
- ExportCubit'te yarış durumları, kayıt sırasında veri tazelenmesi, vazgeçme, hata ve yeniden deneme. Oturum veya yetki kaybında ekranın kapanması.
- Ortak bileşene taşınan hafta grafiği ve dönem çubuğu D40, D57 ve finans ana ekranını bozdu mu?
Bulguları Critical, High, Medium, Low sırasıyla dosya, satır, tetikleyici, etki ve önerilen testle yaz.

2. AŞAMA · QA
- BASLA.md'deki izole PostgreSQL ortamıyla: typecheck, build, birim (beklenen 17/17), e2e (87/87). apps/mobile içinde flutter analyze ve flutter test (271/271).
- Yerel sunucu ve sentetik hesaplarla elle tur: öğretmen, öğrenci profili, Gelişim raporu, ay değiştirme, Veli raporu, PDF ve Excel kaydetme. Veli, Haftalık rapor, PDF hazırlama ve kaydetme. Dosyaları aç, içeriği ekranla karşılaştır. Öğrencinin odak ekranındaki yeni görünürlük metnini kontrol et.
- iOS ve Android'de integration_test/save_dialog_test.dart. Kaydet'e basınca varsayılan ayarla, vazgeçince --dart-define=DD_SAVE=false ile geçmeli. iOS'ta Kaydet henüz hiç denenmedi. Simülatör dokunmayı kabul etmiyorsa Device Hub açık olabilir, kullanıcıya sor.
- D70, D78, D80 iki temada, 390 × 844, dar ekran ve büyük yazıda. docs/design/FIGMA.md bağlantılarıyla karşılaştır.
Yalnız kendi başlattığın süreçleri kapat.

Türkçe raporla: sürüm özeti (baş ve son), inceleme bulguları, QA sonuçları komut ve platform bazında, denenmeyenler ve ortam engelleri. Düzeltmeyi Claude Code'a bırak.
```

## 37 · Antigravity · DD-10C düzeltme kontrolü

```text
DD-10C düzeltmelerini bağımsız kontrol et. AGENTS.md ve docs/STATUS.md içindeki "DD-10C · Bağımsız kontrol ve düzeltmeler" bölümünü oku. Düzeltmeleri Claude Code yazdı.

main, taban f2e0fec, 40 uygulama dosyası, SHA-256 5b9b566d3ea3ed74a20f3b5adba7be879c797d24a58275ead7b3f4738c2e39db. Özeti depo kökünde STATUS'taki DD-10C özet komutuyla başta ve sonda doğrula. Uyuşmazsa dur ve bildir. Hiçbir proje dosyasını değiştirme. Kurulum ve Git yazımı yok. Yalnız sentetik veri kullan, yalnız kendi başlattığın süreçleri kapat.

1. İNCELEME: L1 (apps/backend/test/auth.spec.ts) ve L2 (apps/mobile/lib/features/reports/presentation/export_panel.dart, apps/mobile/test/reports_test.dart) kapandı mı? Dosya hazırlanırken, kaydedilirken ve hata sonrasında seçim doğru çalışıyor mu? L3'ün bilinen sınır sayılma gerekçesini değerlendir.
2. TEST: apps/backend içinde npm run typecheck ve npm test (17/17). apps/mobile içinde flutter analyze --no-pub ve flutter test --no-pub (271/271). Sunucu kaynağı değişmedi, e2e'yi yineleme.
3. ELLE TUR: BASLA.md ile yerel sunucuyu ve geçici Android emülatöründe uygulamayı çalıştır. Öğretmen: öğrenci profili, Gelişim raporu, PDF hazırla, PDF ve Excel kaydet. Veli: Haftalık rapor, PDF hazırla, kaydet. Kaydedilen dosyaları aç, ekranla karşılaştır. Veli PDF'inde özel not, ödeme, gider ve başka çocuk olmamalı.
4. iOS simülatöründe mümkünse integration_test/save_dialog_test.dart: Kaydet, ardından --dart-define=DD_SAVE=false ile Vazgeç.

Türkçe raporla: sürüm, L1-L3 sonucu, yeni bulgular, testler, elle tur, denenmeyenler. Yapamadığını geçti yazma.
```

## 38 · Antigravity · DD-10B inceleme ve QA

```text
DD-10B'yi bağımsız incele, ardından ayrı aşamada QA yap. Önce AGENTS.md, docs/AI_WORKFLOW.md, docs/DD-10B-TEKNIK-PLAN.md, docs/DECISIONS.md karar 38, docs/ROADMAP.md DD-10B satırı ve docs/STATUS.md geliştirme kaydını oku. Kodu Claude Code yazdı. Hiçbir proje dosyasını değiştirme. Paket kurma, otomatik düzeltme ve Git yazımı yapma. Yalnız dışlanan derleme ve geçici test çıktıları oluşabilir.

Sürüm: main, taban a03cac8, commit edilmemiş 22 uygulama dosyası, SHA-256 2c42ff74273c27a9c31df44117f8a4522ef06f240724e20e469d16c8e9835258. Özeti depo kökünde STATUS'taki DD-10B komutuyla başta ve sonda doğrula. İzlenmeyen dosyaları da oku. Uyuşmazlık varsa dur ve bildir.

1. AŞAMA · KOD İNCELEMESİ
- GET /subscription yalnız öğretmen rolü seçili alan sahibine mi açık? Yalnız kendi üyeliğini mi döndürüyor?
- İstemcinin üyelik oluşturabileceği veya değiştirebileceği bir yol var mı?
- Üyelik ile ders borcu, tahsilat ve paket arasında bir etki var mı?
- Yenilemesi kapatılmış, bitmiş ve hiç olmayan üyelik doğru ayrılıyor mu? Migration ile şema aynı mı?
- SessionCubit'te yeni adım: geri dönüş, uygulamaya dönüş, oturum ve yetki kaybı, rol değişimi.
- D10 fiyat, açık satın alma veya ücretsiz özellikleri Plus'a dahil gösteren bir metin içeriyor mu?
Bulguları Critical, High, Medium, Low sırasıyla dosya, satır, tetikleyici, etki ve önerilen testle yaz.

2. AŞAMA · QA
- BASLA.md'deki izole PostgreSQL ortamıyla: typecheck, build, birim (beklenen 17/17), e2e (91/91). apps/mobile içinde flutter analyze --no-pub ve flutter test --no-pub (281/281).
- Yerel sunucu ve sentetik hesaplarla elle tur: öğretmen, Hesabım, Ders Defteri Plus, geri. Öğrenci ve velide satır görünmemeli. Yalnız kendi test veritabanında Subscription satırı ekleyerek etkin, yenilenmeyen ve bitmiş durumları gör.
- D10 iki temada, 390 × 844, dar ekran ve büyük yazıda. docs/design/FIGMA.md bağlantılarıyla karşılaştır. Bilinçli farklar docs/design/DESIGN.md DD-10B bölümünde.
Yalnız kendi başlattığın süreçleri kapat.

Türkçe raporla: sürüm özeti (baş ve son), inceleme bulguları, QA sonuçları komut ve platform bazında, denenmeyenler ve ortam engelleri. Yapamadığını geçti yazma. Düzeltmeyi Claude Code'a bırak.
```

## 39 · Antigravity · DD-10J inceleme ve QA

```text
DD-10J'yi bağımsız incele, ardından ayrı aşamada QA yap. Önce AGENTS.md, docs/AI_WORKFLOW.md, docs/DD-10J-TEKNIK-PLAN.md, docs/DECISIONS.md karar 38 ve 39, docs/ROADMAP.md DD-10J satırı ve docs/STATUS.md geliştirme kaydını oku. Kodu Claude Code yazdı. Hiçbir proje dosyasını değiştirme. Paket kurma, otomatik düzeltme ve Git yazımı yapma. Yalnız dışlanan derleme ve geçici test çıktıları oluşabilir.

Sürüm: main, taban 69883ec, commit edilmemiş 29 uygulama dosyası, SHA-256 4df1ce0cfd1fa880f0e3cee0e50259beec33fe797e34ab6434452bf25d7c77fd. Özeti depo kökünde STATUS'taki DD-10J komutuyla başta ve sonda doğrula. İzlenmeyen dosyaları da oku. Uyuşmazlık varsa dur ve bildir.

1. AŞAMA · KOD İNCELEMESİ
- Taslak metin herhangi bir uçtan (ders, öğrenme, rapor, bildirim) öğrenciye veya veliye dönebilir mi?
- Onaydan sonra yalnız seçilen rol mü görüyor? Bağlantısı kaldırılan, başka öğrenciye bağlı veya başka alandaki hesap erişebilir mi?
- Paylaşılan metin geri alınmadan değişebilir mi? Eski sürüm, tekrar ve eş zamanlı istekler doğru mu?
- Plus denetimi sunucuda mı? Üyelik bitince geri alma hâlâ çalışıyor mu?
- Mobilde alıcı veya metin değiştikten sonra "Yeniden dene" ekranda görünenden farklı bir içerik ya da alıcı gönderebilir mi?
- SessionCubit'te yeni adım: geri dönüş, uygulamaya dönüş, oturum ve yetki kaybı, rol değişimi.
- Migration ile şema aynı mı? Ders verisi dışarı gönderiliyor mu?
Bulguları Critical, High, Medium, Low sırasıyla dosya, satır, tetikleyici, etki ve önerilen testle yaz.

2. AŞAMA · QA
- BASLA.md'deki izole PostgreSQL ortamıyla: typecheck, build, birim (beklenen 17/17), e2e (100/100). apps/mobile içinde flutter analyze --no-pub ve flutter test --no-pub (297/297).
- Yerel sunucu ve sentetik hesaplarla elle tur. Yalnız kendi test veritabanında öğretmene etkin Subscription satırı ekle. Dersi tamamla, Akıllı özet'i aç, metni düzenle, yalnız veliyle paylaş. Velinin gördüğünü, öğrencinin görmediğini doğrula. Paylaşımı geri al ve velide kapandığını gör. Üyeliği bitirip Plus satırını kontrol et. Grup dersinde iki öğrencinin özetinin ayrı kaldığını dene.
- D77 iki temada, 390 × 844, dar ekran ve büyük yazıda. docs/design/FIGMA.md bağlantılarıyla karşılaştır. Bilinçli farklar docs/design/DESIGN.md DD-10J bölümünde.
Yalnız kendi başlattığın süreçleri kapat.

Türkçe raporla: sürüm özeti (baş ve son), inceleme bulguları, QA sonuçları komut ve platform bazında, denenmeyenler ve ortam engelleri. Yapamadığını geçti yazma. Düzeltmeyi Claude Code'a bırak.
```

## 40 · Antigravity · DD-10H inceleme ve QA

```text
DD-10H'yi bağımsız incele, ardından ayrı aşamada QA yap. Önce AGENTS.md, docs/AI_WORKFLOW.md, docs/DD-10H-TEKNIK-PLAN.md, docs/DECISIONS.md karar 40, docs/ROADMAP.md DD-10H satırı ve docs/STATUS.md geliştirme kaydını oku. Kodu Claude Code yazdı. Hiçbir proje dosyasını değiştirme. Paket kurma, otomatik düzeltme ve Git yazımı yapma. Yalnız dışlanan derleme ve geçici test çıktıları oluşabilir.

Sürüm: main, taban 639b568, commit edilmemiş 39 uygulama dosyası, SHA-256 7d29126df02a434a6d8f038488f624e79210c4b9a21e59234e417d141c81851d. Özeti depo kökünde STATUS'taki DD-10H komutuyla başta ve sonda doğrula. İzlenmeyen dosyaları da oku. Uyuşmazlık varsa dur ve bildir.

1. AŞAMA · KOD İNCELEMESİ
- Üçüncü hesap (başka öğretmen, başka veli, aynı çocuğun diğer velisi, çocuğunun sohbetini deneyen veli) herhangi bir uçtan mesajı, görseli veya bildirimi görebilir mi, yazabilir mi?
- Bağlantı kaldırılınca okuma, yazma, görsel, geri çekme ve bildirim kapanıyor mu? Aynı işlem anahtarının tekrarı kapanmış sohbete erişim veriyor mu? Yeni davet eski yazışmayı açıyor mu?
- Geri çekme yalnız gönderene mi açık? Metin ve görsel veritabanından gerçekten siliniyor mu?
- Okundu işareti geri gidebilir mi, başka sohbetin mesajıyla ilerletilebilir mi? Eş zamanlı gönderimde sıra ve sayfalama mesaj atlar mı?
- Mobilde yoklama, eski sayfa yükleme, gönderme ve geri çekme çakışınca mesaj kaybolur, iki kez gider veya geri çekilen içerik geri gelir mi? Zamanlayıcı sayfa kapanınca ve arka planda duruyor mu?
- SessionCubit'te yeni adım: geri dönüş, bildirimden açılış, uygulamaya dönüşte yazılan metin, oturum ve yetki kaybı, rol değişimi.
- Ortak bileşene taşınan görsel seçici ödev ve yanlış defterinde aynı mı çalışıyor? Migration ile şema aynı mı?
Bulguları Critical, High, Medium, Low sırasıyla dosya, satır, tetikleyici, etki ve önerilen testle yaz.

2. AŞAMA · QA
- BASLA.md'deki izole PostgreSQL ortamıyla: typecheck, build, birim (beklenen 17/17), e2e (108/108). apps/mobile içinde flutter analyze --no-pub ve flutter test --no-pub (312/312).
- Yerel sunucu ve sentetik hesaplarla elle tur: öğretmen, öğrenci ve veli. İki yönde metin ve fotoğraf gönder, okunmamış sayısını ve bildirimi izle, bildirimden sohbeti aç, mesaj geri çek, 50'den fazla mesajda öncekileri yükle, bağlantıyı kesip yeniden gönder. Sohbet açıkken bağlantıyı kaldır ve kapandığını gör.
- D61 ve D62 iki temada, 390 × 844, dar ekran, büyük yazı ve açık klavye. docs/design/FIGMA.md bağlantılarıyla karşılaştır, koyu çerçeveler henüz karşılaştırılmadı. Bilinçli farklar docs/design/DESIGN.md DD-10H bölümünde.
Yalnız kendi başlattığın süreçleri kapat.

Türkçe raporla: sürüm özeti (baş ve son), inceleme bulguları, QA sonuçları komut ve platform bazında, denenmeyenler ve ortam engelleri. Yapamadığını geçti yazma. Düzeltmeyi Claude Code'a bırak.
```

## 41 · Antigravity · DD-10H düzeltme kontrolü

```text
DD-10H düzeltmelerini bağımsız kontrol et. AGENTS.md ve docs/STATUS.md içindeki "DD-10H · Bağımsız kontrol ve düzeltme" bölümünü oku. Düzeltmeleri Claude Code yazdı. Hiçbir proje dosyasını değiştirme. Paket kurma ve Git yazımı yapma.

Sürüm: main, taban 639b568, commit edilmemiş 39 uygulama dosyası, SHA-256 2b9ba60acab058c76437503934acad6b45c9b490fd3fb6573aaf18c9a39169e6. Özeti STATUS'taki DD-10H komutuyla başta ve sonda doğrula. Uyuşmazlık varsa dur ve bildir.

İnceleme, yalnız değişen alanlar:
- M1: apps/backend/src/lessons/command.ts ve messages.service.ts. Kapanan sohbette aynı anahtarın tekrarı öğretmen, öğrenci ve velide 404 mü? authorize verilmeyen diğer writeCommand çağrılarının (ders, ödev, finans, özet, öğrenme) tekrar davranışı aynı kaldı mı?
- L1: chat_cubit.dart. Karşı tarafın geri çektiği görsel bellekten siliniyor mu? Yeni geri çekilmiş görseli açmak yalnız o mesajı mı etkiliyor, gerçekten kapanmış sohbet yine kapanıyor mu?
- chat_view.dart: gönderim sürerken metin veya görsel değişirse yeni içerik kayboluyor, eskisi iki kez gidiyor mu? Gönderince liste sona iniyor mu?

QA: izole PostgreSQL ile typecheck, build, birim (17/17), e2e (108/108). apps/mobile içinde flutter analyze --no-pub ve flutter test --no-pub (316/316). Yerel sunucuda M1 tekrar isteğini üç rolle dene. Yalnız kendi başlattığın süreçleri kapat.

Türkçe raporla: sürüm özeti (baş ve son), M1 ve L1 kapandı mı, yeni bulgular (Critical, High, Medium, Low; dosya, satır, etki, önerilen test), komut sonuçları, denenmeyenler. Yapamadığını geçti yazma.
```

## 42 · Antigravity · DD-10I inceleme ve QA

```text
DD-10I'yi bağımsız incele, ardından ayrı aşamada QA yap. Önce AGENTS.md, docs/AI_WORKFLOW.md, docs/DD-10I-TEKNIK-PLAN.md, docs/DECISIONS.md karar 41, docs/ROADMAP.md DD-10I satırı ve docs/STATUS.md geliştirme kaydını oku. Kodu Claude Code yazdı. Hiçbir proje dosyasını değiştirme. Bağımlılık değiştirme, otomatik düzeltme ve Git yazımı yapma. Yalnız dışlanan derleme ve geçici test çıktıları oluşabilir.

Sürüm: main, taban 90eb26f, commit edilmemiş 46 uygulama dosyası, SHA-256 1656bfa5e1a37468bf70322c666e6475e6aa839964d85ebafab2d7952c56d592. Özeti depo kökünde STATUS'taki DD-10I komutuyla başta ve sonda doğrula. İzlenmeyen dosyaları da oku. Uyuşmazlık varsa dur ve bildir. docs/ROADMAP.md 197. satırdaki bozuk bağlantı görevden önce vardı.

1. AŞAMA · KOD İNCELEMESİ
- GET /agenda: başka öğretmen, bağlantısı kaldırılmış veli veya öğrenci ders ya da ödev görebilir mi? Yer, bağlantı, not, ücret sızıyor mu? Grup dersinde veli diğer öğrencileri görür mü?
- phone_calendar.dart: kullanıcının kendi etkinliği veya takvimi silinebilir mi? Yarıda kesilme, takvim değiştirme, yeniden kurulum, izin kaybı ve silinmiş takvimde ders çift yazılır veya geride kalır mı?
- connections_cubit.dart: çıkış, oturum sonu, rol değişimi, geç gelen yanıt ve üst üste kayıtta önceki hesabın dersi takvimde veya araçta kalabilir mi? Bağlantı yokken ad gizleme çalışıyor mu? Hata sessizce yutuluyor mu?
- Gizlenen ad veya kapatılan aracın bilgisi ortak alana, takvime ya da iOS/Android araç koduna ulaşıyor mu?
- owner_follower.dart: hatırlatmaların eski davranışı aynı kaldı mı?
- iOS LessonWidgets hedefi, yetki dosyaları, Info.plist izin metinleri, Android manifest ve alıcıları. Gün dönümü, süren ders, süresi dolan veri ve bozuk veri.
Bulguları Critical, High, Medium, Low sırasıyla dosya, satır, tetikleyici, etki ve önerilen testle yaz.

2. AŞAMA · QA
- BASLA.md'deki izole PostgreSQL ortamıyla: typecheck, build, birim (beklenen 17/17), e2e (112/112). apps/mobile içinde flutter analyze --no-pub ve flutter test --no-pub (348/348).
- Yalnız geçici simülatör ve emülatörde integration_test/connections_test.dart (2/2). Önce uygulamayı kur ve takvim iznini ver. Bu test derleme klasöründeki uygulamayı değiştirir, elle turdan önce lib/main.dart ile yeniden derle.
- Yerel sunucu ve sentetik hesaplarla elle tur, üç rol: takvimi bağla, izni reddet, adı aç ve kapat, dersi taşı ve iptal et, rol değiştir, çıkış yap. Her adımda telefon takvimine ve iki araca bak. Araç ders başlayınca kendiliğinden değişiyor mu?
- D63 ve D81 iki temada, 390 × 844, dar ekran ve büyük yazıda. docs/design/FIGMA.md bağlantılarıyla karşılaştır. Bilinçli farklar docs/design/DESIGN.md DD-10I bölümünde.
Yalnız kendi başlattığın süreçleri kapat.

Türkçe raporla: sürüm özeti (baş ve son), inceleme bulguları, QA sonuçları komut ve platform bazında, denenmeyenler ve ortam engelleri. Yapamadığını geçti yazma. Düzeltmeyi Claude Code'a bırak.
```

## 43 · Antigravity · DD-10I düzeltme kontrolü

```text
DD-10I bulgularının düzeltmesini bağımsız kontrol et. Önce docs/STATUS.md "DD-10I · Bağımsız kontrol ve düzeltme" kaydını oku. Kodu Claude Code yazdı. Hiçbir proje dosyasını değiştirme. Bağımlılık değiştirme, otomatik düzeltme ve Git yazımı yapma. Yalnız dışlanan derleme ve geçici test çıktıları oluşabilir.

Sürüm: main, taban 90eb26f, commit edilmemiş 46 uygulama dosyası, SHA-256 c2209937ffcb9972cf1f3dca6e7d747c7502b282f54cc4cb5e89de3747968bbe. Özeti STATUS'taki DD-10I komutuyla başta ve sonda doğrula. Uyuşmazlık varsa dur ve bildir. Önceki incelemenin sürümü 1656bfa5… idi.

İnceleme, yalnız apps/mobile içinde değişen alanlar: connections_cubit.dart, connections_page.dart, home_board.dart, l10n (toolsFailed), connections_test.dart.
- M1: bağlantısız açılışta tercihler geliyor mu, ad gizlenip takvim ve araç kapatılabiliyor mu? Yalnız araç tercihi değişince takvimdeki dersler kalıyor mu, tersi de doğru mu? Bağlantı gelince dersler geri yazılıyor mu? Bilinmeyen liste "Ders yok" diye gösteriliyor mu? Kayıt, yenileme ve hesap değişimi üst üste gelince eski tercih veya önceki hesabın dersi geri gelebilir mi?
- L1: araç hatası iki ekranda görünüyor mu, "Kaydedildi" çıkıyor mu, yeniden deneme çalışıyor mu?
- L2: izin kapalıyken takvimi kapatınca "Takvim izni kapalı" çıkıyor mu, izin geri gelince dersler siliniyor mu?
- home_board.dart: önce araç çizimi, sonra zamanlama sırası doğru mu? iOS ortak alanının her yazımda açılması sorun yaratır mı?

QA:
- apps/mobile içinde flutter analyze --no-pub ve flutter test --no-pub (354/354). Sunucu kodu değişmedi, sunucu testlerini tekrarlamak gerekmez.
- integration_test/connections_test.dart geçici Android emülatöründe ve geçici iOS simülatöründe (2/2). Önce uygulamayı kur ve takvim iznini ver. Önceki kontrolde Android çalıştırılmamıştı.
- Yapabiliyorsan cihazda elle: uçak modunda aç, adı gizle, takvime ve araca bak, bağlantıyı aç. Araç ders başlayınca kendiliğinden değişiyor mu?
Yalnız kendi başlattığın süreçleri kapat.

Türkçe raporla: sürüm özeti (baş ve son), M1, L1 ve L2 kapandı mı, yeni bulgular (Critical, High, Medium, Low; dosya, satır, etki, önerilen test), komut sonuçları, denenmeyenler. Yapamadığını geçti yazma.
```

## 44 · Antigravity · DD-10D inceleme ve QA

```text
DD-10D'yi bağımsız incele, ardından ayrı aşamada QA yap. Önce AGENTS.md, docs/AI_WORKFLOW.md, docs/DD-10D-TEKNIK-PLAN.md, docs/DECISIONS.md karar 21, 38 ve 42, docs/ROADMAP.md DD-10D satırı ve docs/STATUS.md geliştirme kaydını oku. Kodu Claude Code yazdı. Hiçbir proje dosyasını değiştirme. Bağımlılık değiştirme, otomatik düzeltme ve Git yazımı yapma. Yalnız dışlanan bağımlılık, derleme ve geçici test çıktıları oluşabilir.

Sürüm: main, taban 8936f26, commit edilmemiş 58 uygulama dosyası, SHA-256 83bf932486acff83f9b7216a6cbb6a32f3619adf3c0a94de75d6fe63986b4ce3. Özeti STATUS'taki DD-10D komutuyla başta ve sonda doğrula. İzlenmeyen dosyaları da oku. Uyuşmazlık varsa dur ve bildir.

1. AŞAMA · KOD İNCELEMESİ
- apps/backend/src/admin giriş: şifre, tek kullanımlık kod, eş zamanlı giriş, zamanlama farkı, hız sınırı, oturum süresi, reset ve disable sonrası eski oturum.
- Sınır: yönetici oturumu herhangi bir öğretmen, öğrenci veya veli ucunu açabilir mi, tersi mümkün mü? Yanıt, hata veya denetim kaydı öğrenci, alan adı, not, ders veya finans bilgisi sızdırıyor mu?
- Dondurma: aynı anda yapılan giriş ve şifre yenileme hesabı açık bırakabilir mi? GET /me ve alan seçimindeki değişiklik diğer rolleri bozar mı?
- Hediye Plus: satın alma satırı değişebilir mi, gün sonu ve üst sınır doğru mu, hasPlus ile GET /subscription tutarlı mı?
- Denetim: değişiklik kayıtsız kalabilir mi, tetikleyici aşılabilir mi? Migration ile şema aynı mı?
- apps/admin: çerez, CSP ve nonce, sunucu eylemleri, başka siteden form, gerekçe alanında HTML, hata ayrıntısı sızıntısı, istemciye giden veri, DD_API_URL denetimi.
Bulguları Critical, High, Medium, Low sırasıyla dosya, satır, tetikleyici, etki ve önerilen testle yaz.

2. AŞAMA · QA
- BASLA.md'deki izole PostgreSQL ile apps/backend: typecheck, build, birim (beklenen 19/19), e2e (121/121).
- apps/admin: npm ci, typecheck, build, npm test (8/8). apps/mobile: flutter analyze --no-pub, flutter test --no-pub (355/355).
- BASLA.md DD-10D adımlarıyla paneli gerçek API'ye bağla. Tarayıcıda yanlış kod, giriş, arama, süzgeç, sayfalama, hediye verme, süresini değiştirme, geri alma, dondurma, açma, denetim, çıkış ve çıkıştan sonra geri tuşunu dene. Dondurulan öğretmen ve bağlı öğrenciyle API'yi de dene.
- Açık ve koyu tema, 1200, 390 ve 320 piksel, %200 yazı, yalnız klavye. Chrome dışında bir tarayıcı da dene.
Yalnız kendi başlattığın süreçleri kapat ve sentetik veri kullan.

Türkçe raporla: sürüm özeti (baş ve son), inceleme bulguları, QA sonuçları komut ve tarayıcı bazında, denenmeyenler ve ortam engelleri. Yapamadığını geçti yazma. Düzeltmeyi Claude Code'a bırak.
```

## 45 · Antigravity · DD-10F inceleme ve QA

```text
DD-10F'yi bağımsız incele, ardından ayrı aşamada QA yap. Önce AGENTS.md, docs/AI_WORKFLOW.md, docs/DD-10F-TEKNIK-PLAN.md, docs/DECISIONS.md karar 42 ve 43, docs/ROADMAP.md DD-10F satırı ve docs/STATUS.md geliştirme kaydını oku. Kodu Claude Code yazdı. Hiçbir proje dosyasını değiştirme. Bağımlılık değiştirme, otomatik düzeltme ve Git yazımı yapma. Yalnız dışlanan bağımlılık, derleme ve geçici test çıktıları oluşabilir.

Sürüm: main, taban 018fa93, commit edilmemiş 14 uygulama dosyası, SHA-256 24f07061dda611d96e66bbdf7bcd1255cfcd1f784cd67bdb8a97bed17209a09c. Özeti STATUS'taki DD-10F komutuyla başta ve sonda doğrula. İzlenmeyen dosyaları da oku. Uyuşmazlık varsa dur ve bildir.

1. AŞAMA · KOD İNCELEMESİ
- apps/backend/src/operations yedek: sayılar ve arşiv gerçekten aynı anı mı okuyor? pg_dump, şifreleme veya disk hatasında yarım dosya geçerli ad alabilir mi? Şifresiz veri, parola veya kayıt içeriği diske, argümanlara, günlüğe veya hata iletisine sızar mı?
- Saklama: 30 gün sınırı, saat dilimi, yanlış dosyanın silinmesi, yeni yedek başarısızken eskinin silinmesi.
- Geri yükleme: dolu veya yanlış veritabanına yazabilir mi, yarıda kesilince ne kalır, kesik veya değişmiş dosya kabul edilir mi, karşılaştırma hangi farkı kaçırır?
- src/admin/secret-box.ts ve giriş: şifreleme, e-postaya bağlama, ayar yokken ve yanlışken davranış, hesabın varlığını açığa çıkaran fark, sözleşmedeki 503.
- package.json: yeni age-encryption bağımlılığı.
Bulguları Critical, High, Medium, Low sırasıyla dosya, satır, tetikleyici, etki ve önerilen testle yaz.

2. AŞAMA · QA
- BASLA.md'deki izole PostgreSQL ile (DD_ADMIN_KEY ve DD_PG_CONTAINER dahil) apps/backend: typecheck, build, birim (beklenen 21/21), e2e (128/128, atlanan yok), migration ve şema farkı. apps/admin: npm test (8/8).
- Kabul: API üzerinden sentetik öğretmen, öğrenci ve ders oluştur. BASLA.md DD-10F adımlarıyla yedekle ve ayrı PostgreSQL sunucusuna yükle. Tablo sayılarını ve bir öğrenci–ders ilişkisini komut çıktısına güvenmeden iki veritabanında kendi sorgunla karşılaştır. API'yi geri yüklenen veritabanına bağla: öğretmen kaydı görür, başka öğretmen göremez.
- Yedek sırasında yazma yap. Geri yüklemeyi yarıda kes. Dolu hedef, yanlış anahtar, kesik dosya, eksik ayar ve olmayan klasörü dene.
- Yönetici: create, giriş, DD_ADMIN_KEY değişince giriş, reset. Veritabanında ve yedekte anahtarın düz metin olmadığını doğrula.
- Mobil ve panel kodu değişmedi, cihaz ve görsel kontrol gerekmez.
Yalnız kendi başlattığın süreçleri ve kapsayıcıları kapat. Sentetik veri kullan. Geçici anahtar ve yedekleri sil.

Türkçe raporla: sürüm özeti (baş ve son), inceleme bulguları, QA sonuçları komut bazında, denenmeyenler ve ortam engelleri. Yapamadığını geçti yazma. Düzeltmeyi Claude Code'a bırak.
```

## 46 · Antigravity · DD-10E inceleme ve QA

```text
DD-10E'yi bağımsız incele, ardından ayrı aşamada QA yap. Önce AGENTS.md, docs/AI_WORKFLOW.md, docs/RELEASE.md, docs/DECISIONS.md karar 44, docs/ROADMAP.md DD-10E satırı ve docs/STATUS.md geliştirme kaydını oku. Kodu Claude Code yazdı. Hiçbir proje dosyasını değiştirme, Git yazımı yapma. Genel Flutter ayarlarını değiştirme.
Kesin sınır: Apple hesabına kayıt açma. iOS cihaz derlemesini yalnız --no-codesign ile al. Kalıcı imza anahtarı oluşturma, mağazaya yükleme yapma.

Sürüm: main, taban d22715c, commit edilmemiş 12 uygulama dosyası, SHA-256 2a46e844ed2553a0b7f2948cd6e469246cb4e3b19bcc17d93393948157c2536b. Özeti STATUS'taki DD-10E komutuyla başta ve sonda doğrula. İzlenmeyen dosyaları da oku. Uyuşmazlık varsa dur ve bildir.

1. AŞAMA · KOD İNCELEMESİ
- android/app/build.gradle.kts: yayın derlemesi herhangi bir durumda debug anahtarına düşebilir mi? key.properties yokken, eksikken ve yanlışken ne olur, parola günlüğe sızar mı? Dosya ve anahtar Git dışında mı?
- Kimlik: Kotlin paketi, manifest, home_widget sınıf adı, iOS uygulama ve araç kimliği, uygulama grubu Dart, Swift ve iki entitlements dosyasında aynı mı? iOS ve Android'de eski com.example kaldı mı?
- project.pbxproj ve PrivacyInfo.xcprivacy: iki hedefte de var mı, bildirilen neden kullanımla uyumlu mu, bildirilmeyen başka kullanım var mı?
Bulguları Critical, High, Medium, Low sırasıyla dosya, satır, tetikleyici, etki ve önerilen testle yaz.

2. AŞAMA · QA
- apps/mobile: flutter analyze --no-pub, flutter test --no-pub (355/355).
- docs/RELEASE.md adımlarıyla (--no-pub kullanma) imzasız AAB, APK ve iOS yayın derlemesi. Çıktıda kimliği, adı, sürümü, imza durumunu ve PrivacyInfo dosyasını doğrula. debuggable ve düz HTTP izni olmamalı.
- Geçici bir anahtar ve key.properties ile imzalı APK al, imzanın o anahtara ait olduğunu doğrula, emülatörde aç. Bitince ikisini de sil. key.properties önceden varsa dokunma ve bildir.
- Geçici iOS simülatörü ve Android emülatöründe integration_test/connections_test.dart (2/2). Önce uygulamayı kur ve takvim iznini ver. Bir ana ekran aracını ekleyip yeni kimlikle veri aldığını gör.
- Sunucu ve panel kodu değişmedi, testleri gerekmez.
Yalnız kendi başlattığın süreçleri ve cihazları kapat. Sentetik veri kullan.

Türkçe raporla: sürüm özeti (baş ve son), inceleme bulguları, QA sonuçları komut ve cihaz bazında, denenmeyenler ve ortam engelleri. Yapamadığını geçti yazma. Düzeltmeyi Claude Code'a bırak.
```

## 47 · Antigravity · DD-10G inceleme ve QA

```text
DD-10G regresyonunu bağımsız incele, ardından ayrı aşamada QA yap. Önce AGENTS.md, docs/AI_WORKFLOW.md, docs/ROADMAP.md DD-10G satırı ve docs/STATUS.md geliştirme kaydını oku. Kodu Claude Code yazdı. Hiçbir proje dosyasını değiştirme, Git yazımı yapma. Apple hesabına kayıt açma, kalıcı imza anahtarı oluşturma.

Sürüm: main, taban ca6ec56, commit edilmemiş 2 test dosyası, SHA-256 9d3209c00d6fb231f09feba3fa77b3f3b6994fc9df900f7657a2d8b5553c4ba7. Uygulama kodu değişmedi. Özeti STATUS'taki DD-10G komutuyla başta ve sonda doğrula. Uyuşmazlık varsa dur ve bildir.
Disk: bu bilgisayarda yer az. Başlamadan df -h ile kontrol et, 10 GB altındaysa dur ve bildir. Simülatörü ve emülatörü sırayla kullan.

1. AŞAMA · KOD İNCELEMESİ
- integration_test/session_test.dart ve test/account_widget_test.dart: testler hatalı bir uygulamada gerçekten kalır mı? Yetki denetimleri doğru oturum ve alanla mı yapılıyor, 404 yanlış nedenle geçebilir mi? Yeni yardımcılar bir hatayı gizleyebilir mi?
- Dört kabul senaryosunda kapsanmayan kritik bir durum var mı?
Bulguları Critical, High, Medium, Low sırasıyla dosya, satır, tetikleyici, etki ve önerilen testle yaz.

2. AŞAMA · QA
- BASLA.md'deki izole PostgreSQL ile apps/backend: birim (21/21), e2e (128/128, atlanan yok). apps/admin: build, npm test (8/8). apps/mobile: flutter analyze --no-pub, flutter test --no-pub (356/356).
- Geçici iOS simülatörü ve Android emülatöründe session_test.dart: veli ve öğrenci (DD_TEST_LESSONS=true, öğrencide ayrıca DD_STUDENT_INVITE=true) ile grup (yalnız DD_TEST_CLASSROOM=true). Her koşuda yeni sentetik hesap. BASLA.md'deki tekrar notlarını uygula.
- Mümkünse gerçek uygulamada elle tur: yanlış ve doğru giriş, öğrenci, ders tamamlama, ikinci öğretmenle erişim denemesi. Ana ekran aracını ekleyip veri aldığını gör.
- iOS'ta giriş yap, uygulamayı sil, yeniden kur ve oturumun açık kaldığı bulgusunu doğrula.
Yalnız kendi başlattığın süreçleri ve cihazları kapat. Sentetik veri kullan.

Türkçe raporla: sürüm özeti (baş ve son), inceleme bulguları, dört senaryonun platform bazında sonucu, diğer QA sonuçları, denenmeyenler ve ortam engelleri. Açık kritik hata olup olmadığını açıkça yaz. Yapamadığını geçti yazma. Düzeltmeyi Claude Code'a bırak.
```

## 48 · Antigravity · iOS oturum düzeltmesi inceleme ve QA

```text
iOS oturum düzeltmesini bağımsız incele, ardından ayrı aşamada QA yap. Önce AGENTS.md, docs/AI_WORKFLOW.md, docs/DECISIONS.md karar 45 ve docs/STATUS.md geliştirme kaydını oku. Kodu Claude Code yazdı. Hiçbir proje dosyasını değiştirme, Git yazımı yapma. Apple hesabına kayıt açma, kalıcı imza anahtarı oluşturma.

Sürüm: main, taban 5267c47, commit edilmemiş 6 uygulama dosyası, SHA-256 220be7e5c62ff6730dcdaa3b3d17fe68e8ff0e5ab8f39b7ee1919335f5a7d381. Özeti STATUS'taki iOS oturum düzeltmesi komutuyla başta ve sonda doğrula. İzlenmeyen dosyaları da oku. Uyuşmazlık varsa dur ve bildir.
Disk: başlamadan df -h ile kontrol et, 10 GB altındaysa dur ve bildir. Simülatörü ve emülatörü sırayla kullan.

1. AŞAMA · KOD İNCELEMESİ
- lib/features/auth/data/session_store.dart: silinip kurulan uygulamada eski oturumun okunabildiği bir yol var mı? Geçerli bir oturum yanlışlıkla silinebilir mi? Yarıda kesilme, klasör veya Anahtar Zinciri hatası ve eş zamanlı çağrılarda ne olur? Hata, açılışta kullanıcıyı takılı bırakır mı?
- Çıkış, denetim başarısızken de yerel oturumu siliyor mu? Android'in davranışı aynı mı?
- Giderler ve takvim seçimleri korunuyor mu? Oturum açılmadan önceki kişinin bilgisi görünebilir mi?
- session_api.dart ve pubspec: taşınan kodda istenmeyen fark var mı? Testler hatalı bir depoda gerçekten kalır mı?
Bulguları Critical, High, Medium, Low sırasıyla dosya, satır, tetikleyici, etki ve önerilen testle yaz.

2. AŞAMA · QA
- apps/mobile: flutter analyze --no-pub, flutter test --no-pub (361/361).
- Geçici iOS simülatöründe integration_test/session_store_test.dart: --dart-define=DD_KEEP=true ile koş, uygulamayı xcrun simctl uninstall ile sil, --dart-define=DD_REINSTALLED=true ile yeniden koş.
- BASLA.md'deki yerel API ile gerçek uygulamada iOS'ta: giriş yap, kapatıp aç (oturum sürmeli), bir gider ekle, uygulamayı sil ve yeniden kur (giriş ekranı gelmeli), aynı hesapla gir (gider durmalı).
- Geçici iOS simülatörü ve Android emülatöründe session_test.dart veli koşusu (DD_TEST_LESSONS=true). Android'de kapatıp açınca oturum sürmeli.
- docs/RELEASE.md adımlarıyla imzasız iOS (--no-codesign) ve Android yayın derlemesi.
- Sunucu ve panel kodu değişmedi, testleri gerekmez.
Yalnız kendi başlattığın süreçleri ve cihazları kapat. Sentetik veri kullan.

Türkçe raporla: sürüm özeti (baş ve son), inceleme bulguları, QA sonuçları komut ve cihaz bazında, denenmeyenler ve ortam engelleri. Yapamadığını geçti yazma. Düzeltmeyi Claude Code'a bırak.
```
