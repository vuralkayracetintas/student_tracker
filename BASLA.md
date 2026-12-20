# Ders Defteri • Başlangıç

Bu monorepoda [Flutter örneği](apps/mobile/) ve [NestJS sağlık servisi](apps/backend/) ayrı çalışır. [apps/admin](apps/admin/) Next.js için ayrıldı. DD-01 için veritabanı veya bulut hesabı gerekmez.

## Yerel çalışma

1. `student_tracker/` kökünü aç. [Ortak talimatı](AGENTS.md), [AI iş akışını](docs/AI_WORKFLOW.md) ve [durum kaydını](docs/STATUS.md) oku. [Kararları](docs/DECISIONS.md) ve [ilgili görevi](docs/ROADMAP.md) incele. `git status --short --branch` ile dalı ve değişiklikleri, `git ls-files --others --exclude-standard` ile izlenmeyen dosyaları kontrol et.
2. Mevcut Flutter uygulamasını yeniden oluşturma. Aşağıdaki komutlar Codex'in yerel geliştirme çalışması içindir ve geçici çıktılar yazabilir. Tam salt okunur incelemede yazma. Flutter SDK ile aşağıdaki komutları repo kökünden başlayarak çalıştır. Doğrulanan sürümler [DD-00 kaydında](docs/STATUS.md) yer alır.

```sh
cd apps/mobile
flutter pub get
flutter analyze
flutter test
flutter devices
```

3. DD-01 için erişilebilir bir iOS simülatörü veya Android cihazında aynı dizinden `flutter run -d <cihaz> --no-pub` çalıştır. Cihazı `flutter devices` listesinden seç. Sayaç 0 ile açılır. Cihaz yoksa açılışı beklemede bırak. Mevcut platform dosyalarını ve kimliklerini koru.
4. [Görev istemlerinden](docs/PROMPTS.md) yalnızca aktif görevi seç. Codex planlar, uygular ve testleri yazarak çalıştırır. Claude Code bağımsız inceler. Ardından Antigravity doğrular. Codex bulguları değerlendirir, düzeltir, tekrar test eder ve durumu kaydeder. DD-01 mevcut mobil uygulamayı doğrular ve backend iskeletini kurar. İlk ürün ekranı DD-02 kapsamındadır.
5. Araçlar arasında aynı kökü, dalı ve güncel durum kaydını paylaş. Hesap anahtarı, `.env` veya gerçek öğrenci verisi ekleme. Açık talimat olmadan stage, commit veya push yapma. Her görev sonunda sıradaki adımı, aracı ve istemi ver. Her geliştirme tesliminde Claude Code ve Antigravity için iki ayrı istem sun. Gerçek sonuç gelene kadar ilgili kontrolleri beklemede tut.

### NestJS · yerel geliştirme

Repo kökünden ayrı bir terminal aç. DD-01'de Node.js 22.23.4 ve npm 10.9.9 kullanıldı. `npm ci` mevcut `node_modules` dizinini yeniler. Bu kurulum adımını temiz kurulumda kullan. Bağımsız inceleme ve QA sırasında paket kurma.

```sh
cd apps/backend
npm ci --ignore-scripts
npm run typecheck
npm run build
npm test
npm run test:e2e
PORT=3000 npm start
```

`npm run typecheck` kaynakları ve testleri kontrol eder. `npm run build` yalnızca `src/` içeriğini derler. `npm start` derlenmiş `dist/main.js` dosyasını çalıştırır. Kaynak değiştiğinde yeniden derle.

`test/` altında birim testlerini `*.spec.ts`, uçtan uca testleri `*.e2e-spec.ts` olarak adlandır. `*.e2e.spec.ts` kullanırsan dosyayı yalnızca birim testi komutu çalıştırır.

Sunucu yalnız `127.0.0.1` üzerinde dinler. `PORT` tanımsızsa 3000 kullanılır. Boş değer veya 1–65535 aralığı dışındaki değerler başlangıçta reddedilir. Port doluysa boş bir port seç ve aşağıdaki adresleri güncelle. E2E testi kendi geçici portunu açıp kapatır.

Başka bir terminalde iki yolu kontrol et. Sağlık kontrolünde tam JSON yanıtını almak için `If-None-Match` gibi koşul başlıkları göndermeden aşağıdaki istekleri kullan.

```sh
curl -i http://127.0.0.1:3000/api/v1/health
curl -i http://127.0.0.1:3000/health
```

İlk istek HTTP 200, `Cache-Control: no-store` ve tam `{"status":"ok"}` JSON gövdesi döndürür. `X-Powered-By` başlığı gönderilmez. İkinci istek HTTP 404 döndürür. İşin bitince yalnızca kendi başlattığın sunucuyu `Ctrl+C` ile durdur.

## Hangi bilgi nerede?

| Dosya | Kullanım |
|---|---|
| [AGENTS.md](AGENTS.md) | Üç aracın ortak kısa kuralları |
| [CLAUDE.md](CLAUDE.md) | Claude Code için ortak talimat ve bağımsız inceleme sınırları |
| [AI_WORKFLOW.md](docs/AI_WORKFLOW.md) | Roller, risk düzeyi, dokuz aşama ve kanıt kuralları |
| [PRODUCT.md](docs/PRODUCT.md) | Kapsam, roller, iş kuralları ve açık kararlar |
| [ARCHITECTURE.md](docs/ARCHITECTURE.md) | Flutter, NestJS, veri ve API taslağı |
| [DESIGN.md](docs/design/DESIGN.md) | Tasarım dili ve örnek tema değerleri |
| [FIGMA.md](docs/design/FIGMA.md) | 82 ekranın iki temadaki bağlantıları |
| [screens.json](docs/design/screens.json) | Aynı ekranların makinece okunabilir listesi |
| [ROADMAP.md](docs/ROADMAP.md) | İlk teslimler ve kabul testleri |
| [PROMPTS.md](docs/PROMPTS.md) | Doğrudan yapıştırılabilir görevler |
| [STATUS.md](docs/STATUS.md) | Bir sonraki oturuma devredilecek işler |
| [DECISIONS.md](docs/DECISIONS.md) | Karar değişikliklerinin geçmişi |

[DD-DEVIR.md](DD-DEVIR.md) ile [DD-00 teknik incelemesi](docs/DD-00-TEKNIK-INCELEME.md) tarihsel kayıtlardır. Eski görevleri yeniden çalıştırma. Güncel karar ve iş devri için depo yeterlidir.

## Talimatları doğrulama

Her araçta ayrı ayrı “Kod değiştirmeden rolünü, yazma yetkini, yüklediğin proje talimatını, state yönetimini, kapsam dışı özelliği ve sıradaki görevi söyle” diye sor. Beklenen yanıt BLoC/Cubit, öğretmen müfredat editörü kapsam dışı ve `docs/STATUS.md` içinde belirtilen aktif görev. Gerekirse AGENTS.md ve docs/STATUS.md dosyalarını açıkça bağlama ekle. Mevcut kullanıcı ayarları veya alt dizin kuralları önceliği değiştirebilir.

Araç belgeleri → [Codex](https://developers.openai.com/codex/guides/agents-md/) · [Claude Code](https://code.claude.com/docs/en/memory) · [Antigravity](https://antigravity.google/docs/rules/)
