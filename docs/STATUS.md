# İş devri

- **Sıradaki görev** → DD-01 · Uygulama iskeletleri (başlamadı)
- **Son teslim** → DD-00 · Envanter tamamlandı, 20 Aralık 2026 · Codex
- **Git** → Başlangıçta proje veya üst dizinlerinde depo yoktu. `git init` ile yalnızca `student_tracker/` kökünde depo açıldı. `main` dalında ilk commit henüz yok. Uzak depo tanımlı değil. Dosyalar izlenmiyor, stage, commit veya push yapılmadı.

## DD-00 envanteri

| Alan | Bulgular |
|---|---|
| Kök | `student_tracker/`. Yerel yol `/Users/vural/vkcode/student_tracker`. |
| Mobil | `apps/mobile/` içinde Flutter 3.50.3 stable, Dart 3.14.3 ve Pub. Paket `student_tracker` 1.0.0+1. Android, iOS, web, macOS, Linux ve Windows hedefleri mevcut. |
| Uygulama | `apps/mobile/lib/main.dart` sayaç örneği. Tek Flutter testi `apps/mobile/test/widget_test.dart`. Mevcut `material_ui` ve `cupertino_icons` korundu. BLoC/Cubit kararı kesin, `flutter_bloc` henüz eklenmedi. |
| Kimlikler | Android ve Linux `com.example.student_tracker`, iOS ve macOS `com.example.studentTracker`. Mevcut değerler korundu. Yayın kimlikleri açık. |
| Sunucu ve yönetim | `apps/backend/` ve `apps/admin/` yalnızca `.gitkeep` içeriyor. NestJS + TypeScript + PostgreSQL ve Next.js kararı kesin. Kurulum, API, veri tabanı ve testler henüz yok. |
| Araçlar | Git 2.54.0, Node.js 22.23.4, npm 10.9.9. pnpm ve Yarn PATH üzerinde bulunamadı. Node projesi veya kilit dosyası olmadığından proje için paket yöneticisi henüz seçilmedi. |
| Tasarım | `docs/design/` içindeki konsept ve rehber incelendi. `screens.json` ve `FIGMA.md` içinde 82 ekran ve 164 açık/koyu bağlantısı eşleşti. Canlı Figma erişimi sınanmadı. |

## Monorepo düzenlemesi

Kullanıcı, DD-00 envanteriyle birlikte aşağıdaki düzenlemeleri de istedi.

- Mevcut Flutter projesi, platformlar, IDE ayarları, mobil `.gitignore` ve README ile birlikte `apps/mobile/` altına taşındı. Kaynak kod, test, uygulama kimlikleri, `pubspec.yaml` ve `pubspec.lock` değişmedi.
- `AGENTS.md`, `CLAUDE.md`, `BASLA.md` ve `docs/` köke taşındı. `AGENTS.md`, `BASLA.md`, `docs/ARCHITECTURE.md`, `docs/DECISIONS.md`, `docs/PROMPTS.md`, `docs/ROADMAP.md` ve bu kayıt güncellendi.
- Köke `README.md` ve ortak `.gitignore`, iki boş uygulama dizinine `.gitkeep` eklendi. Yeni bağımlılık veya ürün özelliği eklenmedi.

## Doğrulama

| Komut | Sonuç |
|---|---|
| `git rev-parse --show-toplevel`, `git status --short --branch` | Tek kök, `main`, commit yok. |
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
