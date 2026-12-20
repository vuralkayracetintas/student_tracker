# Ders Defteri • Başlangıç

Bu monorepoda çalışan Flutter örneği [apps/mobile](apps/mobile/) altında. [apps/backend](apps/backend/) NestJS, [apps/admin](apps/admin/) Next.js için ayrıldı. Bu iki dizinde henüz uygulama yok.

## Yerel çalışma

1. `student_tracker/` kökünü aç. [Ortak talimatı](AGENTS.md), [AI iş akışını](docs/AI_WORKFLOW.md) ve [durum kaydını](docs/STATUS.md) oku. [Kararları](docs/DECISIONS.md) ve [ilgili görevi](docs/ROADMAP.md) incele. `git status --short --branch` ile dalı ve değişiklikleri, `git ls-files --others --exclude-standard` ile izlenmeyen dosyaları kontrol et.
2. Mevcut Flutter uygulamasını yeniden oluşturma. Aşağıdaki komutlar Codex'in yerel geliştirme çalışması içindir ve geçici çıktılar yazabilir. Tam salt okunur incelemede yazma. Flutter SDK ile aşağıdaki komutları repo kökünden başlayarak çalıştır. Doğrulanan sürümler [DD-00 kaydında](docs/STATUS.md) yer alır.

```sh
cd apps/mobile
flutter pub get
flutter analyze
flutter test
```

3. Cihaz veya emülatör hazırsa aynı dizinde `flutter run` çalıştır. Mevcut platform dosyalarını ve kimliklerini koru.
4. [Görev istemlerinden](docs/PROMPTS.md) yalnızca aktif görevi seç. Codex planlar, uygular ve testleri yazarak çalıştırır. Claude Code bağımsız inceler. Ardından Antigravity doğrular. Codex bulguları değerlendirir, düzeltir, tekrar test eder ve durumu kaydeder. DD-01 mevcut mobil uygulamayı doğrular ve backend iskeletini kurar. İlk ürün ekranı DD-02 kapsamındadır.
5. Araçlar arasında aynı kökü, dalı ve güncel durum kaydını paylaş. Hesap anahtarı, `.env` veya gerçek öğrenci verisi ekleme. Açık talimat olmadan stage, commit veya push yapma. Her görev sonunda sıradaki adımı, aracı ve istemi ver. Her geliştirme tesliminde Claude Code ve Antigravity için iki ayrı istem sun. Gerçek sonuç gelene kadar ilgili kontrolleri beklemede tut.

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
