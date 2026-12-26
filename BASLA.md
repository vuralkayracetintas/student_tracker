# Ders Defteri • Başlangıç

Bu monorepoda [Flutter uygulaması](apps/mobile/) ve [NestJS API](apps/backend/) ayrı çalışır. [apps/admin](apps/admin/) Next.js yönetim panelidir. Sağlık kontrolü veritabanı gerektirmez. DD-03 hesap, DD-04 öğrenci, DD-05 davet ve DD-06 ders akışları için aşağıdaki geçici PostgreSQL ortamını kullan.

## Yeni görev için sohbet açma

Her ana DD görevi için Codex'te aynı `student_tracker/` projesinde yeni bir sohbet aç. Örneğin **DD-06’ya başlayalım** yazman yeterli. Codex [ortak talimatı](AGENTS.md) ve [kısa devir özetini](docs/STATUS.md) okur, Git durumunu doğrular ve [iş akışı](docs/AI_WORKFLOW.md), [kararlar](docs/DECISIONS.md) ile [yol haritasının](docs/ROADMAP.md) ilgili bölümlerini inceler.

Normal akışta aynı sohbette kal. Bağımsız kontroller için Codex [istemleri](docs/PROMPTS.md) hazırlar. İnceleme ve QA raporlarını görevdeki yazara ilet. Yazar bulguları değerlendirir, kapsam içindeki hataları düzeltir, tekrar test eder ve devri günceller. Hesap anahtarı, `.env` veya gerçek öğrenci verisi paylaşma. Stage, commit ve push için açık yetki gerekir.

Yarıda kalan görev için yeni sohbet gerekirse görev koduyla “DD-06’ya devam edelim” gibi kısa bir mesaj yaz. Eski konuşmayı ve kaydedilmiş raporları tekrar göndermen gerekmez.

## Limit dolduğunda

Aynı `student_tracker/` klasörünü kullan. [Aktif görev](docs/ACTIVE_TASK.md) ne yapıldığını, [devir kaydı](docs/HANDOFF.md) kimin yazabileceğini gösterir.

| Durum | Ne yazmalısın? |
|---|---|
| Limit yaklaşıyor | Mevcut araca **Claude'a devret** veya **Antigravity'ye devret** yaz. Yazmayı bıraktığında diğer araçta **Devral** yaz. |
| Limit aniden doldu | Önceki araç durduğunda diğer araçta **Aktif görevi devral ve devam et** yaz. |
| Sadece kayıt istiyorsun | Mevcut araca **Durum kaydet** yaz. |
| Codex'e dönüyorsun | Geçici yazara **Normal düzene dön** yaz. Yazmayı bıraktığında Codex'te **Devral** yaz. |

İnceleme ve QA sırasında araç yalnız o kontrolü sürdürür. Aynı anda iki araca geliştirme yaptırma. Bu düzen kota ölçmez ve başka uygulama başlatmaz. [Karar 30 ve devir akışı](docs/AI_WORKFLOW.md#araçlar-arası-devir).

## Yerel çalışma

1. `student_tracker/` kökünde `git status --short --branch -uall` ve `git log -1 --oneline` ile dalı, değişiklikleri ve son commit'i kontrol et.
2. Mevcut Flutter uygulamasını yeniden oluşturma. Aşağıdaki komutlar Codex'in yerel geliştirme çalışması içindir ve geçici çıktılar yazabilir. Tam salt okunur incelemede yazma. Flutter SDK ile aşağıdaki komutları repo kökünden başlayarak çalıştır. Doğrulanan sürümler [DD-00 kaydında](docs/STATUS.md) yer alır.

```sh
cd apps/mobile
flutter pub get
flutter analyze
flutter test
flutter devices
```

3. API'yi başlattıktan sonra aynı dizinden `flutter run -d <cihaz> --no-pub` çalıştır. Cihazı `flutter devices` listesinden seç. Geçerli oturum yoksa D05 açılır. DD-01 sayacı ve DD-02'nin doğrudan D01 açılışı tarihsel davranışlardır.

### NestJS · yerel geliştirme

Repo kökünden ayrı bir terminal aç. DD-01'de Node.js 22.23.4 ve npm 10.9.9 kullanıldı. `npm ci` mevcut `node_modules` dizinini yeniler. Bu kurulum adımını temiz kurulumda kullan. Bağımsız inceleme ve QA sırasında paket kurma.

```sh
cd apps/backend
npm ci
npm run db:generate
npm run typecheck
npm run build
npm test
npm run test:e2e
PORT=3000 npm start
```

`npm run typecheck` kaynakları ve testleri kontrol eder. `npm run build` yalnızca `src/` içeriğini derler. `npm start` derlenmiş `dist/main.js` dosyasını çalıştırır. Kaynak değiştiğinde yeniden derle. `DD_TEST_DATABASE_URL` yoksa PostgreSQL testleri atlanır. Bu koşuda yalnız sağlık testlerinin geçmesi DD-03 için yeterli değildir.

`test/` altında birim testlerini `*.spec.ts`, uçtan uca testleri `*.e2e-spec.ts` olarak adlandır. `*.e2e.spec.ts` kullanırsan dosyayı yalnızca birim testi komutu çalıştırır.

Sunucu yalnız `127.0.0.1` üzerinde dinler. `PORT` tanımsızsa 3000 kullanılır. Boş değer veya 1–65535 aralığı dışındaki değerler başlangıçta reddedilir. Port doluysa boş bir port seç ve aşağıdaki adresleri güncelle. E2E testi kendi geçici portunu açıp kapatır.

Başka bir terminalde iki yolu kontrol et. Sağlık kontrolünde tam JSON yanıtını almak için `If-None-Match` gibi koşul başlıkları göndermeden aşağıdaki istekleri kullan.

```sh
curl -i http://127.0.0.1:3000/api/v1/health
curl -i http://127.0.0.1:3000/health
```

İlk istek HTTP 200, `Cache-Control: no-store` ve tam `{"status":"ok"}` JSON gövdesi döndürür. `X-Powered-By` başlığı gönderilmez. İkinci istek HTTP 404 döndürür. İşin bitince yalnızca kendi başlattığın sunucuyu `Ctrl+C` ile durdur.

### DD-03–05 · Yerel hesap, öğrenci ve cihaz testi

Yukarıdaki sağlık sunucusunu durdur. `apps/backend` içinde, Node 22 ve çalışan Docker Engine ile aşağıdaki komutları aynı terminalde çalıştır. Yalnızca sentetik hesaplar kullan. [Compose](apps/backend/compose.yaml) veriyi bellekte tutar. Kapsayıcı durduğunda bu test verileri kaybolur. Paylaşılan veya gerçek bir veritabanını kullanma.

```sh
export COMPOSE_PROJECT_NAME="ddtest_$(openssl rand -hex 4)"
export DD_DB_PASSWORD="$(openssl rand -hex 24)"
export DD_DB_PORT=55432
export DATABASE_URL="postgresql://dd:$DD_DB_PASSWORD@127.0.0.1:$DD_DB_PORT/dd_test"
export DD_TEST_DATABASE_URL="$DATABASE_URL"
export NODE_ENV=development
export DD_MAIL_DIR="$(mktemp -d)"
export DD_ADMIN_KEY="$(openssl rand -base64 32)"
docker compose up -d --wait
export DD_PG_CONTAINER="$(docker compose ps -q db)"
npm run db:generate
npm run db:deploy
npm run db:status
npm run build
npm run test:e2e
npm run --silent openapi > "$DD_MAIL_DIR/openapi.json"
PORT=3000 npm start
```

Kayıt ve şifre yenileme için gerçek e-posta gönderilmez. `DD_MAIL_DIR` yalnız sahibinin okuyabildiği mutlak bir dizin olmalıdır. Geliştirme ve test modunda her ileti ayrı bir JSON dosyasına yazılır. Sunucuyu başlatmadan önce `open "$DD_MAIL_DIR"` ile klasörü açabilirsin. HTTP 202 isteğin kabul edildiğini bildirir. İleti arka planda hazırlanır. Yeni iletinin `code` alanını uygulamadaki doğrulama kutusuna gir. Kayıt doğrulamasında aynı kayıt isteğinde belirlediğin şifreyi yeniden yaz. Şifre yenilemede yeni şifreni gir. Kod 15 dakika geçerlidir. Kodu veya dosyayı raporlara ve Git'e ekleme.

Mobil debug derlemesi iOS simülatöründe `127.0.0.1:3000`, Android emülatöründe `10.0.2.2:3000` kullanır. Başka bir uç için `--dart-define=DD_API_URL=https://example.test/api/v1` biçiminde tam temel adres ver. Debug dışındaki derlemeler HTTPS adresi gerektirir.

**DD-04 manuel kontrolü** · Öğretmen alanını aç. Ana ekranda alttan ikinci simgeye dokun. “Yeni öğrenci” ile “Örnek Işık” ve “Geometri” girip kaydet. Profilde ders görünmeli. Listeye dön ve “ışık” ara. Profili yeniden aç. Ayrı bir öğretmen hesabında bu kayıt görünmemeli. Örnek programdaki sayı sabit kalır. [Teknik plan](docs/DD-04-TEKNIK-PLAN.md) kapsamı ve API'yi açıklar.

### DD-05 · İzole davet testi

Yalnız yerel ve sentetik hesaplarla çalış. [Davet kuralları ve uçlar](docs/DD-05-TEKNIK-PLAN.md). Yukarıdaki kurulumdan sonra davetler ek ayar olmadan çalışır. Aşağıdaki değişken yalnız otomatik cihaz testi için ikinci bir sentetik hesap oluşturur. Fixture komutundan önce aynı kabukta çalıştır.

```sh
export DD_TEST_INVITATIONS=1
```

D13 için öğrencinin profilinden Davetler'i aç. Alıcı e-postası ve rolüyle kodu oluştur. İkinci hesapla D08'de önce kontrol et, sonra bağla. D09'da yalnız ilgili öğrenci ve ders görünür. Kodun tekrar kullanımını, yanlış hesabı ve iptali kontrol et. Gerçek öğrenci bilgisi, kod, parola, oturum veya fixture içeriğini raporlara koyma.

**Otomatik cihaz testi** · Yukarıdaki sunucuyu `Ctrl+C` ile durdur. Aşağıdaki komutları değişkenlerin tanımlı olduğu aynı kabukta çalıştır. Her cihaz için yeni bir dosya ve yalnız test amaçlı boş bir simülatör veya emülatör kullan. Test sentetik hesapla giriş yapar, alan ve öğrenci oluşturur, uygulama ağacını yeniden kurup arama ve profil açmayı dener, ardından çıkışı denetler.

```sh
# apps/backend · Android için 127.0.0.1 yerine 10.0.2.2 kullan
PORT=3000 node dist/main.js &
api_pid=$!
export DD_API_URL=http://127.0.0.1:3000/api/v1
fixture="$DD_MAIL_DIR/device-$(openssl rand -hex 4).json"
node -r ts-node/register test/device-fixture.ts "$fixture"
cd ../mobile
flutter devices
printf 'Test cihazı kimliği: '
read -r device
flutter test integration_test/session_test.dart --no-pub -d "$device" --dart-define-from-file="$fixture"
cd ../backend
kill -INT "$api_pid"
```

DD-05 cihaz testi veli davetini, bağlantı kaldırmayı ve eski kodun reddini doğrular. Öğrenci daveti için yeni bir fixture ile Flutter komutuna `--dart-define=DD_STUDENT_INVITE=true` ekle. DD-03/DD-04 temel akışını tek başına çalıştırmak için `unset DD_TEST_INVITATIONS` kullan.

**DD-06 cihaz kontrolü** · Yukarıdaki davetli test için her koşuda yeni hesaplar ve geçici cihaz kullan. Flutter komutuna `--dart-define=DD_TEST_LESSONS=true` ekle. Öğrenciyle kontrol için ayrıca `--dart-define=DD_STUDENT_INVITE=true` ekle. Öğretmen takvimden ders planlar, başlatır, duraklatır, özel not kaydeder, devam eder ve işlenen konuyla tamamlar. Bağlı hesap DD-08 ana sayfasıyla başlar, raporda katılımı, takvimde ders özetini ve konuyu görür. Öğretmenin özel notu görünmez. [Ders uçları ve teknik sınırlar](docs/DD-06-TEKNIK-PLAN.md).

**Cihaz testini tekrarlarken** · iOS simülatöründe uygulama kurulu kaldıysa önceki oturum açılır. Her koşudan önce geçici simülatörde `xcrun simctl uninstall "$device" com.vkcode.lessonbook` çalıştır. Android'de “Sunucuya ulaşılamadı” görürsen emülatörün uçak modunu kontrol et. İki platformu birlikte koşarken giriş sınırına takılmamak için iki API'yi ayrı portlarda başlat.

**DD-07 cihaz kontrolü** · Yeni bir sentetik öğretmen ve boş test cihazıyla yukarıdaki komuta `--dart-define=DD_TEST_CLASSROOM=true` ekle. Bu koşuda DD_TEST_LESSONS kapalı kalsın. İki senaryo aynı saati kullanır. Öğretmen iki kişilik grup açar, dersi başlatır, bir öğrenciyi devamsız kaydeder ve dersle birlikte ödev verir. Bir teslim alınca diğer öğrencinin teslimi beklemede kalır. [DD-07 teknik planı](docs/DD-07-TEKNIK-PLAN.md).

İş bitince başlattığın sunucuyu durdur. Aynı kabukta yalnız bu geçici proje için `docker compose down` çalıştır. Test posta dizinini ve geçici cihaz ayarlarını güvenli şekilde kaldır. Yerel test dosyalarıyla oluşturulan uygulamayı dağıtma.

### DD-10D · Yönetim paneli

Yukarıdaki geçici veritabanı ve çalışan API gerekir. `apps/backend` içinde, `DATABASE_URL` ve API ile aynı `DD_ADMIN_KEY` tanımlı kabukta yöneticiyi oluştur. Komut şifreyi ve doğrulama uygulaması anahtarını bir kez gösterir.

```sh
npm run build
npm run admin -- create yonetici@example.test
```

Anahtarı doğrulama uygulamana ekle. Bilgileri kaybedersen `create` yerine `reset`, yöneticiyi kapatmak için `disable` kullan. Sonra `apps/admin` içinde paneli başlat ve `http://127.0.0.1:3001` adresini aç.

```sh
npm ci
npm run build
npm test
DD_API_URL=http://127.0.0.1:3000/api/v1 npm start
```

Oturum çerezi yalnız güvenli bağlantıda çalışır. Chrome `127.0.0.1` adresini güvenli sayar. Safari'de `npm start` yerine `npm run dev` kullan. `DD_API_URL` yerel adres dışında HTTPS olmalıdır.

### DD-10F · Yedekleme ve geri yükleme

Yukarıdaki geçici veritabanıyla aynı kabukta, `apps/backend` içinde çalıştır. Yalnız sentetik veri kullan. `keygen` açma anahtarını dosyaya yazar ve sunucuya verilecek açık anahtarı gösterir.

```sh
npm run build
backup_dir="$(mktemp -d)"
npm run backup -- keygen "$backup_dir/anahtar.txt"
export DD_BACKUP_RECIPIENT="$(sed -n 's/# public key: //p' "$backup_dir/anahtar.txt")"
npm run backup -- create "$backup_dir"
```

Yedeği ayrı ve boş bir PostgreSQL sunucusuna geri yükle. Komut bütün tabloları yedekle karşılaştırır, dolu bir veritabanına yazmaz.

```sh
restore_password="$(openssl rand -hex 24)"
docker run -d --rm --name dd_restore -e POSTGRES_USER=dd -e POSTGRES_PASSWORD="$restore_password" -e POSTGRES_DB=dd_restored -p 127.0.0.1:55433:5432 postgres:17-alpine
until docker exec dd_restore pg_isready -h 127.0.0.1 -U dd -d dd_restored; do sleep 1; done
export DD_RESTORE_DATABASE_URL="postgresql://dd:$restore_password@127.0.0.1:55433/dd_restored"
export DD_BACKUP_IDENTITY_FILE="$backup_dir/anahtar.txt"
DD_PG_CONTAINER=dd_restore npm run backup -- restore "$backup_dir"/dd-*.age
docker stop dd_restore
rm -r "$backup_dir"
```

Bilgisayarda PostgreSQL 17 araçları kuruluysa `DD_PG_CONTAINER` gerekmez. Gerçek kullanımda açma anahtarı sunucuda tutulmaz. [Sınırlar](docs/DD-10F-TEKNIK-PLAN.md#sınırlar).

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
| [RELEASE.md](docs/RELEASE.md) | Yayın derlemesi, kimlik ve imza |
| [ROADMAP.md](docs/ROADMAP.md) | İlk teslimler ve kabul testleri |
| [PROMPTS.md](docs/PROMPTS.md) | Bağımsız inceleme ve QA için devir örnekleri |
| [STATUS.md](docs/STATUS.md) | Bir sonraki oturuma devredilecek işler |
| [DECISIONS.md](docs/DECISIONS.md) | Karar değişikliklerinin geçmişi |

[DD-DEVIR.md](DD-DEVIR.md) ile [DD-00 teknik incelemesi](docs/DD-00-TEKNIK-INCELEME.md) tarihsel kayıtlardır. Eski görevleri yeniden çalıştırma. Güncel karar ve iş devri için depo yeterlidir.

## Talimatları doğrulama

Her araçta ayrı ayrı “Kod değiştirmeden rolünü, yazma yetkini, yüklediğin proje talimatını, state yönetimini, kapsam dışı özelliği ve sıradaki görevi söyle” diye sor. Beklenen yanıt BLoC/Cubit, öğretmen müfredat editörü kapsam dışı ve `docs/STATUS.md` içinde belirtilen aktif görev. Gerekirse AGENTS.md ve docs/STATUS.md dosyalarını açıkça bağlama ekle. Mevcut kullanıcı ayarları veya alt dizin kuralları önceliği değiştirebilir.

Araç belgeleri → [Codex](https://developers.openai.com/codex/guides/agents-md/) · [Claude Code](https://code.claude.com/docs/en/memory) · [Antigravity](https://antigravity.google/docs/rules/)
