# İş devri

- **DD-01 · DONE (teknik kabul)** · 12 dosyalı backend için bağımsız inceleme ve regresyon raporları alındı. Zorunlu kontroller tamamlandı. Ek simülatör dokunma kontrolü ortam nedeniyle açık. **Sıradaki adım** kullanıcıyla commit kapsamını netleştirmek. DD-02 başlamadı.
- **Geçerli düzen** → [Karar 15](DECISIONS.md) ve [AI iş akışı](AI_WORKFLOW.md). Codex ana geliştirici, Claude Code bağımsız kod inceleyicisi, Antigravity bağımsız QA sorumlusudur. [Devir](../DD-DEVIR.md) ile [DD-00 teknik incelemesi](DD-00-TEKNIK-INCELEME.md) tarihsel kayıtlardır.
- **Son teslim** → DD-01 · Uygulama iskeletleri · Codex · 20 Aralık 2026. [Kabul ölçütleri](ROADMAP.md) ve [yerel çalışma komutları](../BASLA.md).

## DD-01 · Uygulama iskeletleri

Standart görev. Mevcut Flutter uygulamasının açılışı ve yeni HTTP sözleşmesi bağımsız kontrol gerektiriyor. DD-02, ürün arayüzü, PostgreSQL, Prisma, kimlik doğrulama, ödeme, bulut ve Next.js kapsam dışında kaldı.

| Sıra | Sorumlu | Durum |
|---|---|---|
| 1–3 | Codex | Plan, uygulama ve yerel kontroller tamamlandı. |
| 4 | Claude Code | Güncel sürüm incelendi. Critical, High ve Medium bulgu kalmadı. Üç yeni Low öneri var. |
| 5 | Antigravity | Güncel backend regresyonu geçti. Mobilde gerçek dokunma ortam engeli nedeniyle doğrulanamadı. |
| 6–8 | Codex | İki güncel rapor ayrı değerlendirildi. Koşullu HTTP davranışı sınandı. Kapsam içinde kod düzeltmesi gerekmedi. |
| 9 | Codex | Commit onayı yok. Stage, commit veya push yapılmadı. |

### Güncel teslim · 20 Aralık 2026

Dal `main`, başlangıç `d687527`. Codex, çalışma ağacındaki 12 backend dosyasının toplamını doğruladı. Claude Code raporundaki değerle eşleşiyor. Kullanıcının bu sürüm için ilettiği Antigravity özeti ayrıca bir sağlama toplamı çıktısı içermiyor.

- `apps/backend/` içinde değişen dosyalar `package.json`, `tsconfig.json`, `src/main.ts`, `src/create-app.ts`, `src/health/health.controller.ts` ve `test/health.e2e-spec.ts`. Yeni dosyalar `tsconfig.build.json`, `src/port.ts` ve `test/port.spec.ts`. Bağımlılıklar, kilit dosyası, mobil ve admin aynı kaldı.
- Belge değişiklikleri `BASLA.md`, `docs/ROADMAP.md`, `docs/PROMPTS.md` ve `docs/STATUS.md`. Önceki çalışma ağacı korundu.
- **Güncel backend SHA-256** · `9539b52d7b3078383929226762782e60e1a27585ba7933e62808f87985d69e95`. Git tarafından henüz izlenmeyen 12 dosyayı `apps/backend/` içinde şu sırayla doğrula.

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
