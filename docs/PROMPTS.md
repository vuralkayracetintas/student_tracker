# Kopyalanabilir görevler

Aşağıdaki iş paylaşımı öneridir. Üç aracı da aynı işin yazarı olarak çalıştırma. Her yeni oturumda gerçek görev kodunu kullan. Araç görüşmeleri kendiliğinden diğer araçlara aktarılmaz.

## 1 · Codex · DD-00 (envanteri tekrarlamak için)

```text
AGENTS.md, docs/STATUS.md, docs/DECISIONS.md, docs/PRODUCT.md, docs/ARCHITECTURE.md ve docs/ROADMAP.md dosyalarını oku. Yalnızca DD-00 görevini yap. Hiçbir dosyaya yazma ve paket kurma. Repo kökünü, mevcut uygulamaları, Git durumunu, Flutter/Dart ve Node sürümlerini, paket yöneticisini ve mevcut testleri kontrol et. Bu projede kesinleşen kararları, eksik bağımlılıkları ve DD-01 için mevcut dosyaları ezmeyecek bir planı çıkar. Mevcut Flutter uygulaması varsa yeniden oluşturma.
```

## 2 · Claude Code · DD-01

```text
AGENTS.md, docs/STATUS.md içindeki DD-00 raporu, docs/ARCHITECTURE.md, docs/DECISIONS.md ve docs/ROADMAP.md dosyalarını oku. Yalnız DD-01'i uygula. Git durumunu ve izlenmeyen dosyaları kontrol et. apps/mobile içindeki Flutter projesini ve kimliklerini koru. Uygulamayı çalıştır, başlangıç testini gerekirse güncelle. apps/backend içinde var olan dosyaları ezmeden TypeScript NestJS iskeletini kur. Git başlatma. GET /api/v1/health için 200 ve {"status":"ok"} dönen uç ve test yaz. Henüz auth, finans, bulut, veri tabanı veya apps/admin kurulumu yapma. İki uygulamanın analiz, test ve çalıştırma komutlarını belgele. Gerçek sonuçları docs/STATUS.md içine yaz. Commit ve push yapma.
```

## 3 · Antigravity · Bağımsız kontrol

```text
AGENTS.md, docs/STATUS.md ve docs/ROADMAP.md dosyalarını oku. DD-01 değişikliklerini aynı dalda incele. Git diff yanında yeni ve izlenmeyen dosyaları kontrol et. Kaynak kodu veya belgeleri değiştirme. Mobil analiz/test ve backend derleme/test komutlarını gerçek paket yöneticisiyle çalıştır. Yerel sağlık uç noktasını kontrol et. Komut, sonuç, dosya ve satır, tekrar adımları ve önem sırasıyla raporla. Çalıştıramadığın kontrolleri ayrıca belirt. Düzeltme yapma.
```

## 4 · Claude Code · DD-02

```text
DD-01 kontrolleri geçtiyse sadece DD-02'yi uygula. AGENTS.md ile docs/design/DESIGN.md ve docs/design/FIGMA.md içindeki D01 açık/koyu bağlantılarını incele. Figma erişimin yoksa docs/design/konsept.png görselinin sol ekranını ve renk tablosunu kullan, birebir doğrulayamadığın farkları belirt. apps/mobile içinde DashboardBloc, ayrı bir sahte repository ve ortak tema ile öğretmenin gününü geliştir. Gerçek API veya kimlik doğrulama ekleme. Dolu, boş, yükleniyor ve hata/yeniden dene durumlarını test et. 390×844 ve dar ekranda iki temayı karşılaştır. Analiz ve testleri çalıştır, durumu kaydet.
```

## 5 · Codex · Kod inceleme

```text
AGENTS.md ve docs/STATUS.md dosyalarını oku. Son görevin değişikliklerini kabul ölçütleriyle karşılaştır. Kod değiştirme. BLoC geçişleri, gereksiz bağımlılıklar, verinin UI katmanına sızması, eksik hata durumları ve test boşluklarını incele. İlgiliyse rol ve sahiplik denetimiyle çift kayıt riskini kontrol et. Bulguları önem sırasına göre dosya ve satır göstererek yaz. Kanıt bulamadıysan bunu belirt.
```

## 6 · Yeni oturumda devam

```text
AGENTS.md ve docs/STATUS.md ile başla. Git durumunu kontrol et. Aktif görev numarasını, önceki doğrulamayı ve eksikleri özetle. Sadece belirtilen tek görevi yürüt. Durum kaydı ile kod çelişiyorsa önce gerçek durumu bildir. Bittiğinde değişiklikleri ve test sonuçlarını kaydet.
```

Bir hata bulunursa raporu görevin yazarına ilet. Yalnız ilgili düzeltmeyi yaptır, sonra başarısız testi yeniden çalıştır. Aynı dosyaları iki aracın eş zamanlı düzenlemesine izin verme.
