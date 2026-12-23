# Ders Defteri · AI geliştirme iş akışı

[Karar 15, 17 ve 27](DECISIONS.md) görev paylaşımını ve oturum yönetimini belirler. [STATUS](STATUS.md) aktif işi ve kanıtları, [ROADMAP](ROADMAP.md) kabul ölçütlerini, [PROMPTS](PROMPTS.md) harici araçlara devir örneklerini içerir. Ürün ve teknoloji kararları [PRODUCT](PRODUCT.md) ve [ARCHITECTURE](ARCHITECTURE.md) üzerinden izlenir.

## Otonom geliştirme ve oturum yönetimi

Codex kullanıcının hedefini ilgili görev kaydıyla birleştirir. Onaylanan işin teknik adımlarını tek akışta yürütür. Kullanıcıdan talimatını yeniden yazmasını veya Codex'in ürettiği bir metni geri göndermesini istemez.

| Durum | Codex nasıl ilerler? |
|---|---|
| Görev onaylandı | Planı ve mimariyi değerlendirir. Geliştirme kapsamdaysa uygular, test eder, doğrulanan hataları düzeltir, etkilenen testleri tekrarlar ve belgeler. Yalnız planlama onayı kod yazma yetkisi vermez. |
| Ürün seçimi, önemli mimari değişiklik veya yeni görev gerekiyor | Gerekçeyi ve öneriyi kısa sunar. Karara bağlı kısmı bekletir. Yetki kapsamındaki bağımsız işleri sürdürür. |
| Kullanıcı “evet” veya “devam” dedi | Açıkça önerilen tek adımı yürütür. Örneğin yalnız teknik planlama önerildiyse sadece planlar. Birden fazla seçenek varsa eksik kararı sorar. |
| Git işlemi gerekiyor | Genel devam yanıtıyla stage, commit veya push yapmaz. Onaylanan commit planının dosyalarını stage edebilir. Push için ayrıca açık talimat gerekir. Kullanıcı iki işlemi tek mesajda yetkilendirebilir. |
| Harici rapor geldi | Raporun kendisi yeterlidir. Hangi sürümün incelendiğini doğrular ve ilgili adımdan devam eder. |

**Aynı oturumda** değişmeyen bağlamı kullan. Kapsam, dosya veya sürüm değiştiğinde ilgili kısımları yeniden kontrol et. Ayrıntıları görev kaydında tut. Kullanıcıya sonucu, varsa açık riski ve tek sonraki adımı bildir. Aynı onayı tekrar isteme.

### Yeni sohbet ve kısa devir

Her ana DD görevi için aynı repository'de yeni bir Codex sohbeti açılır. Planlama, geliştirme, testler, bağımsız raporların değerlendirilmesi, düzeltmeler, kapanış ve onaylı Git işlemleri görev boyunca aynı sohbette kalır.

1. **Başlangıç** · Kullanıcının “DD-06’ya başlayalım” gibi kısa talebi ilgili görevi başlatır. Codex [AGENTS.md](../AGENTS.md) ile [STATUS.md](STATUS.md) başındaki özeti okur. `git status --short --branch -uall` ve `git log -1 --oneline` ile mevcut durumu doğrular. Önceden var olan değişiklikleri korur. Görev başlangıcını gerçek HEAD üzerinden kaydeder.
2. **Kapsam** · Yol haritasındaki ilgili satırı, açık kararları ve varsa görev planını incele. Onaylı işi ilerlet. Açık ürün kararlarını kullanıcıyla netleştir. Görev başlatmak Git işlemlerine izin vermez.
3. **Bağlam ve token kullanımı** · Önce ilgili başlıkları, dosya yollarını ve değişiklikleri bul. Uzun günlüklerden sonuçları ve hata çevresini al. Daha fazla ayrıntıyı teşhis gerektiğinde oku. Eski görevlerin istemlerini, tam raporlarını ve ekran görüntülerini yeni sohbete taşıma. Zorunlu kontrolleri ve sürüm kanıtlarını koru.
4. **Devir** · Aşama değiştiğinde ve kapanışta STATUS'un ilk `##` başlığından önceki özeti güncelle. Görev ve durum, kapsam, dal ve doğrulanan sürüm, sonuçlar, açık kararlar, yetki sınırı ve tek sonraki adımı kısa tut. Ayrıntıları görev kaydında ve ilgili belgelerde sakla. Yeni sohbet için yalnız görev kodunu ve kısa başlama cümlesini öner.
5. **Kesinti** · Görev yarıda kaldıysa aynı sohbetten devam edilebilir. Yeni sohbet gerekirse “DD-06’ya devam edelim” gibi bir talepte kayıtlı aşamayı Git ile karşılaştır. Sonuçları yalnız doğrulandıkları sürüm için kullan. Yapılmış işi tekrarlama. Kayıtta açık görev yoksa “devam” ifadesinden yeni görev veya Git onayı çıkarma.

## Roller ve yazma sınırı

| Araç | Sorumluluk | Teslim |
|---|---|---|
| **Codex — Lead Software Architect & Primary Developer** | Teknik planlama ve görev yönetimi, yazılım ve veritabanı mimarisi, API tasarımı, Flutter, NestJS ve Next.js geliştirme, Figma tasarımını uygulama, refactoring, hata düzeltme ve dokümantasyon | Uygulama değişikliği, birim ve widget testleri dahil ilgili otomatik testler, sonuçlar, gereken bağımsız kontrol istemleri ve iş devri |
| **Claude Code — Independent Senior Code Reviewer** | Bağımsız kod incelemesi, mimari tutarlılık, güvenlik, performans, iş kuralları, sınır durumları, teknik borç ve test kapsamı | Kanıtlı bulgular, etkileri, kapsam dışı kalan noktalar ve düzeltme önerileri |
| **Antigravity — QA & Automation Engineer** | Entegrasyon, uçtan uca ve regresyon testleri, kullanıcı senaryoları, çalışma zamanı hataları, UI/UX, farklı ekran boyutları ve Figma ile görsel karşılaştırma | Ortam ve senaryo bazında gerçek sonuçlar, tekrar adımları, görsel farklar ve engeller |

Varsayılan yazar Codex'tir. Claude Code ve Antigravity, kullanıcı açıkça geliştirme görevi vermedikçe uygulama kaynaklarını değiştirmez. İnceleme ve QA sırasında test dosyaları, yapılandırma, bağımlılıklar, kilit dosyaları ve belgeler de korunur. Otomatik düzeltme, paket kurulumu veya Git yazımı yapılmaz. Gerekli bir düzeltmeyi raporla, Codex uygulasın. Açıkça devredilen yazma görevinde kapsamı ve tek yazarı kaydet. Kendi yazdığı değişikliği inceleyen aracın değerlendirmesini bağımsız sayma.

## Görevin riskine göre kapsam

Codex planlarken değişikliğin etkisine göre kontrol kapsamını ve gerekçesini belirler. Dosya sayısı tek başına ölçüt değildir.

| Kapsam | Örnek | Uygulama |
|---|---|---|
| Basit | Yazım, bağlantı veya davranışı etkilemeyen yerel düzenleme | Codex ilgili farkı ve kontrolleri doğrular. Gereksiz bağımsız aşamaları atlar, gerekçeyi kaydeder. |
| Standart | DD-01 uygulama iskeletleri veya DD-02 ekranı | Codex testlerinden sonra Claude Code incelemesi ve ardından Antigravity doğrulaması değişen davranışlara odaklanır. |
| Kritik | Kimlik, yetki, öğretmenler arası veri izolasyonu, çocuk verisi, migration, finans, eş zamanlı paket düşümü veya yayın imzası | Bağımsız kod incelemesi ve ilgili bağımsız QA zorunludur. Araç erişimi veya kanıt eksikse ilgili aşama açık kalır. Düzeltmenin etkilediği kritik davranış yeniden bağımsız doğrulanır. |

Basit görevde bağımsız kontrol gerekmiyorsa harici istem hazırlama. Standart ve kritik görevlerde yukarıdaki inceleme sırasını koru.

## Dokuz adımlı yaşam döngüsü

1. **Codex planlar.** Kullanıcının başlattığı görevi, kabul ölçütlerini, kapsam dışını, etkilenen dizinleri, riskleri ve testleri belirler. Dalı, başlangıç commit'ini, mevcut farkları ve izlenmeyen dosyaları kontrol eder. Başkasının değişikliklerini ayırır.
2. **Codex uygular.** Yalnız onaylı kapsamı geliştirir. Mevcut mimari kararları ve uygulama kimliklerini korur. Tasarım işinde ekran kodunu ve iki tema referansını kullanır.
3. **Codex test eder.** İlgili otomatik testleri yazar veya günceller, analiz ve testleri çalıştırır. Sonuçları ve engelleri ayırır. Bağımsız kontrol gerektiğinde ilgili araç için istem hazırlar.
4. **Claude Code bağımsız inceler.** Aynı değişikliği kabul ölçütleri ve mimariyle karşılaştırır, bulgularını raporlar. Kodu düzeltmez.
5. **Antigravity bağımsız doğrular.** İncelenen sürümde ilgili otomasyonu ve kullanıcı senaryolarını çalıştırır. Görsel kapsam varsa iki temayı ve farklı boyutları kontrol eder. Uygulamayı değiştirmez.
6. **Codex bulguları değerlendirir ve düzeltir.** Her bulguyu kanıtıyla ele alır. Doğrulanan hatayı düzeltir ve uygun olduğunda önce hatayı gösteren bir regresyon testi ekler. Katılmadığı bulguyu gerekçelendirir. Açık ürün kararını kullanıcıya iletir.
7. **Etkilenen kontroller tekrarlanır.** Codex önce başarısız senaryoyu, sonra ilgili testleri yeniden çalıştırır. İnceleme kapsamı değiştiyse ilgili farkı Claude Code'a, etkilenen senaryoları Antigravity'ye yeniden verir. Yeni bulgu çıkarsa 6. adıma dönülür.
8. **Codex iş devrini kaydeder.** [STATUS.md](STATUS.md) içindeki durumu, gerçek sonuçları, açık riskleri ve sıradaki adımı günceller. Harici sonuç bekleniyorsa ara durum kaydı bırakır. Zorunlu kontroller eksikken DONE yazmaz.
9. **Kullanıcı onayıyla commit alınır.** Codex onaylanan dosyaları ve son farkı kontrol eder. Yalnız açıkça onaylanan kapsamı stage eder ve commit alır. Onay yoksa değişiklikler çalışma ağacında kalır. Push için ayrıca açık talimat gerekir.

## İnceleme ve QA nasıl yürütülür?

### Ortak başlangıç

- [AGENTS.md](../AGENTS.md), bu belge, görev kaydı, ilgili kararlar ve kabul ölçütlerini okuyun. Dalı ve başlangıç commit'ini doğrulayın. `git status --short --branch`, `git diff`, `git diff --cached` ve `git ls-files --others --exclude-standard` ile izlenmeyenleri de inceleyin. Başlangıçtan sonra commit varsa o aralığı da karşılaştırın.
- Aynı dalda olmak commit dışındaki dosyaların aynı olduğunu kanıtlamaz. İstemdeki değişen dosyaları çalışma ağacıyla karşılaştırın. Farklı sürümdeki sonucu güncel göreve taşımayın. Eksik dosya veya erişim varsa açıkça kaydedin.
- Yalnız sentetik veri ve yerel test ortamı kullanın. Üretim verisi, sır, kişisel yol veya gerçek çocuk bilgisi raporlamayın.

### Claude Code incelemesi

Önce kabulü engelleyen bulguları bildirin. Her bulguda önem düzeyini (Critical, High, Medium, Low), dosya ve satırı, tetikleyici koşulu, beklenen ve gerçek davranışı, etkiyi ve önerilen testi belirtin. Olasılığı doğrulanmış hatadan ayırın. Bulgu yoksa incelenen kapsamı ve kalan test boşluklarını yazın.

- Mobilde katman bağımlılıklarını, BLoC/Cubit geçişlerini, UI içindeki iş kurallarını, hata ve yeniden deneme davranışını inceleyin.
- API ve veri katmanında sözleşmeyi, yetki ve sahiplik denetimlerini, veri görünürlüğünü, sorgu maliyetini ve ilgiliyse transaction ile eş zamanlılık sınırlarını inceleyin.
- Testlerin gerçek kabul ölçütlerini, olumsuz senaryoları ve sınır durumlarını kapsadığını kontrol edin. Çalıştırılmayan testler için başarı iddia etmeyin.

### Antigravity doğrulaması

| Alan | Göreve göre uygulanacak kontrol | Beklenen kanıt |
|---|---|---|
| Entegrasyon ve e2e | Gerçek proje komutları, API yanıtı, uygulama bağlantısı ve kullanıcı akışı | Komut, ortam, beklenen ve gözlenen sonuç |
| Regresyon ve çalışma zamanı | Değişen akış, komşu davranışlar, hata ve tekrar deneme, istisnalar | Tekrar adımları, temizlenmiş hata özeti, etkilenen platform |
| UI/UX | [Tasarım rehberi](design/DESIGN.md), [Figma dizini](design/FIGMA.md), açık/koyu tema, 390 × 844, dar ekran ve büyütülmüş yazı | Ekran kodu, tema, boyut, taşma veya etkileşim farkı ve erişilebilen görsel kanıt |

Yerel testlerde yalnız dışlanan derleme, önbellek ve geçici çıktılara izin verilir. Tam salt okunur görevde hiçbir dosyaya yazmayın. Yalnız kendi başlattığınız süreçleri kapatın. Cihaz, bağımlılık veya Figma erişimi eksikse çalışabilen kontrolleri tamamlayın. Yerel konseptle karşılaştırmayı canlı Figma doğrulaması olarak göstermeyin.

## İstemler, kanıt ve kapanış

Codex yalnız gerekli harici kontroller için [PROMPTS.md](PROMPTS.md) örneklerini güncel göreve uyarlar. Her araç için ayrı, doğrudan kopyalanabilir bir metin sunar. Görev kodu, sürüm, değişen ve yeni dosyalar, kapsam dışı alanlar, kabul ölçütleri ve yazma sınırını belirtir. Claude Code için riskleri ve inceleme sorularını, Antigravity için komutları, platformları, test verisini ve beklenen sonuçları ekler. İnceleme sonrası sürüm değiştiyse QA istemini günceller.

**Bir istemin hazırlanması, aracın çalıştırıldığını göstermez.** Codex'in kendi testleri, başka bir aracın raporu yerine geçmez. Her aşamanın sonucunu ayrı tutun.

| Durum | Ne zaman kullanılır? |
|---|---|
| Bekliyor | İstem hazır olsa bile araç çalıştırılmadı veya sonucu gelmedi. |
| Engellendi | Cihaz, erişim, bağımlılık veya yazma kısıtı kontrolü durdurdu. Nedeni ve eksik doğrulamayı yazın. |
| Başarısız / bulgu var | Çalışan test beklentiyi karşılamadı veya incelemede somut sorun bulundu. |
| Geçti / incelendi | İlgili araç gerçekten çalıştı ve güncel değişiklik için sonuç sundu. İnceleme sonucu ile test sonucunu ayrı yazın. |
| Uygulanmadı | Görev kapsamı gerektirmiyor. Gerekçesini belirtin. Zorunlu incelemeyi bu şekilde kapatmayın. |

Codex sonuçları göreve ve incelenen sürüme bağlar. Kabulü engelleyen bulgu veya açık zorunlu kontrol varsa görevi beklemede tutar. Teknik tamamlanma ile commit onayı ayrı kaydedilir. Yeni göreve kendiliğinden geçilmez.

```text
Görev ve kapsam · risk gerekçesi · dal ve başlangıç commit'i
Değişen dosyalar · kabul ölçütleri
Codex · çalıştırılan komutlar, testler ve sonuçlar
Claude Code · incelenen sürüm, durum, bulgular ve kanıt
Antigravity · platform, senaryolar, durum ve kanıt
Codex · bulgu kararları, düzeltmeler ve tekrar testleri
Bekleyen kontroller · sıradaki adım · varsa gereken karar veya harici araç · Git yetkisi
```
