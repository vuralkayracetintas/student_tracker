# İş devri

- **Sıradaki görev** → DD-01 · Uygulama iskeletleri (başlamadı)
- **Geçerli düzen** → [Karar 15](DECISIONS.md) ve [AI iş akışı](AI_WORKFLOW.md). Codex ana geliştirici, Claude Code bağımsız kod inceleyicisi, Antigravity bağımsız QA sorumlusudur. [Devir](../DD-DEVIR.md) ile [DD-00 teknik incelemesi](DD-00-TEKNIK-INCELEME.md) tarihsel kayıtlardır.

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

## DD-01 planı

1. Git durumunu ve izlenmeyen dosyaları kontrol et. `apps/mobile/` içinde mevcut testi ve analizi tekrarla, uygulamayı cihazda veya emülatörde aç.
2. `apps/backend/` içeriğini kontrol et. Mevcut dosyaları ezmeden ve yeni Git deposu açmadan NestJS iskeletini kur. Paket yöneticisini ve kilit dosyasını kaydet.
3. `GET /api/v1/health` için HTTP 200 ve `{"status":"ok"}` yanıtını test et. Derleme, test ve yerel HTTP kontrolünü belgele. Kimlik doğrulama, veri tabanı, yönetim paneli ve ürün ekranlarını ayrı tut.
