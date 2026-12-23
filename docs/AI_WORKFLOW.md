# Ders Defteri · AI geliştirme iş akışı

[Karar 15, 17, 27, 30 ve 31](DECISIONS.md) görev paylaşımını ve oturum yönetimini belirler. [ACTIVE_TASK](ACTIVE_TASK.md) kısa çalışma kaydıdır. [HANDOFF](HANDOFF.md) devir durumunu, [STATUS](STATUS.md) aşama sonuçlarını ve kanıtları, [ROADMAP](ROADMAP.md) kabul ölçütlerini, [PROMPTS](PROMPTS.md) bağımsız kontrol istemlerini içerir.

## Otonom geliştirme ve oturum yönetimi

Claude Code kullanıcının hedefini ilgili görev kaydıyla birleştirir. Onaylanan işin teknik adımlarını tek akışta yürütür. Kullanıcıdan talimatını yeniden yazmasını veya kendi ürettiği bir metni geri göndermesini istemez.

| Durum | Claude Code nasıl ilerler? |
|---|---|
| Görev onaylandı | Planı ve mimariyi değerlendirir. Geliştirme kapsamdaysa uygular, test eder, doğrulanan hataları düzeltir, etkilenen testleri tekrarlar ve belgeler. Yalnız planlama onayı kod yazma yetkisi vermez. |
| Ürün seçimi, önemli mimari değişiklik veya yeni görev gerekiyor | Gerekçeyi ve öneriyi kısa sunar. Karara bağlı kısmı bekletir. Yetki kapsamındaki bağımsız işleri sürdürür. |
| Kullanıcı “evet” veya “devam” dedi | Açıkça önerilen tek adımı yürütür. Örneğin yalnız teknik planlama önerildiyse sadece planlar. Birden fazla seçenek varsa eksik kararı sorar. |
| Git işlemi gerekiyor | Genel devam yanıtıyla stage, commit veya push yapmaz. Onaylanan commit planının dosyalarını stage edebilir. Push için ayrıca açık talimat gerekir. Kullanıcı iki işlemi tek mesajda yetkilendirebilir. |
| Harici rapor geldi | Raporun kendisi yeterlidir. Hangi sürümün incelendiğini doğrular ve ilgili adımdan devam eder. |

**Aynı oturumda** değişmeyen bağlamı kullan. Kapsam, dosya veya sürüm değiştiğinde ilgili kısımları yeniden kontrol et. Ayrıntıları görev kaydında tut. Kullanıcıya sonucu, varsa açık riski ve tek sonraki adımı bildir. Aynı onayı tekrar isteme.

### Yeni sohbet ve kısa devir

Her ana DD görevi için aynı depoda yeni bir Claude Code sohbeti açılır. Normal akışta aynı görev bu sohbette yürütülür. Karar 30 ile başka bir araçta sürdürülen çalışma aynı görev kodunu ve başlangıç commit'ini korur.

1. **Başlangıç** · Kullanıcının “DD-06’ya başlayalım” gibi kısa talebi ilgili görevi başlatır. Claude Code [AGENTS.md](../AGENTS.md) ile [STATUS.md](STATUS.md) başındaki özeti okur. `git status --short --branch -uall` ve `git log -1 --oneline` ile mevcut durumu doğrular. Önceden var olan değişiklikleri korur. Görev başlangıcını gerçek HEAD üzerinden kaydeder.
2. **Kapsam** · Yol haritasındaki ilgili satırı, açık kararları ve varsa görev planını incele. Onaylı işi ilerlet. Açık ürün kararlarını kullanıcıyla netleştir. Görev başlatmak Git işlemlerine izin vermez.
3. **Bağlam ve token kullanımı** · Önce ilgili başlıkları, dosya yollarını ve değişiklikleri bul. Uzun günlüklerden sonuçları ve hata çevresini al. Daha fazla ayrıntıyı teşhis gerektiğinde oku. Eski görevlerin istemlerini, tam raporlarını ve ekran görüntülerini yeni sohbete taşıma. Zorunlu kontrolleri ve sürüm kanıtlarını koru.
4. **Devir** · Aşama değiştiğinde ve kapanışta STATUS'un ilk `##` başlığından önceki özeti güncelle. Görev ve durum, kapsam, dal ve doğrulanan sürüm, sonuçlar, açık kararlar, yetki sınırı ve tek sonraki adımı kısa tut. Ayrıntıları görev kaydında ve ilgili belgelerde sakla. Yeni sohbet için yalnız görev kodunu ve kısa başlama cümlesini öner.
5. **Kesinti** · Görev yarıda kaldıysa aynı sohbetten devam edilebilir. Yeni sohbet gerekirse “DD-06’ya devam edelim” gibi bir talepte kayıtlı aşamayı Git ile karşılaştır. Sonuçları yalnız doğrulandıkları sürüm için kullan. Yapılmış işi tekrarlama. Kayıtta açık görev yoksa “devam” ifadesinden yeni görev veya Git onayı çıkarma.

## Araçlar arası devir

Bu bölüm aynı çalışma ağacını kullanan Claude Code ve Antigravity için geçerlidir. Kısa komutlar kullanıcının sohbet mesajlarıdır. Araçlar birbirini başlatmaz. Kullanıcı istediğinde Claude Code inceleme ve QA istemini Antigravity'ye komut satırından iletebilir ve raporu alabilir (karar 34). Devir kaydı bir çalışma anlaşmasıdır, süreçleri kilitlemez.

### Ara kayıt

1. Yeni görevde önce eski işin kapandığını ve yeni görevin kullanıcı tarafından başlatıldığını doğrula. Önceki sonuçları STATUS'ta koru. ACTIVE_TASK ve HANDOFF içindeki alanları yeni görev için yenile. Başlangıçta var olan kullanıcı değişikliklerini ayır.
2. Geliştiren araç plan, ürün kararı, migration, backend, anlamlı bir ekran grubu, önemli hata, düzeltme ve test koşusu sonrasında **kendiliğinden** ACTIVE_TASK'ı günceller. Uzun bir iş kesilebilecekse önce üzerinde çalışacağı dosya ve adımı kaydeder. Kota uyarısını beklemez.
3. ACTIVE_TASK'ta görev, aşama, dal, başlangıç ve son HEAD, kapsam, yazar katkıları, yapılan iş, yarım kalan dosya, gerçek test sonucu, engel, açık karar, izinler ve sıradaki tek adım bulunur. Ayrıntılı kayıtlar için STATUS'a bağlantı ver. Aşama değişiminde STATUS özetini de yenile. HANDOFF'u yazar veya devir durumu değişince güncelle. Sır, kişisel yol, gerçek veri ve uzun günlükleri kaydetme.
4. İnceleme, QA ve tam salt okunur işler sırasında hiçbir proje dosyasına yazma. Ara sonucu ve kesildiğin noktayı yanıtta bildir. Raporu alan yazar kayıtları günceller. Kayda geçmeyen bir kontrolü tamamlanmış sayma.

### Kısa komutlar

| Kullanıcı mesajı | İşlem |
|---|---|
| Durum kaydet | Yazar ara kaydı günceller ve devam yetkisini korur. Salt okunur görevde yalnız özet verir. |
| Claude'a devret · Antigravity'ye devret | Yazar sürümü ve kalan işi kaydeder. HANDOFF'ta kaynak, hedef, rol ve kapsamı belirtir. Durumu “Devir bekliyor”, yazarı “Yok” yapar ve yazmayı bırakır. Hedef araçta kullanıcı “Devral” der. |
| Devral · Aktif görevi devral ve devam et | Hedef araç aşağıdaki doğrulamadan sonra kayıtlı aşamayı sürdürür. Ani kesintide önceden hazırlanmış devir aranmaz. |
| Normal düzene dön | Geçici yazar varsa Claude Code'a devreder. Claude Code'da söylendiğinde devralma kontrolüyle varsayılan düzene dönülür. Önceki katkılar ve açık kontroller korunur. |

### Devralma ve kesinti

1. Önce kök AGENTS.md, STATUS başındaki özet, ACTIVE_TASK ve HANDOFF'u oku. Aşağıdaki salt okunur kontrollerle dalı, HEAD'i, izlenen ve izlenmeyen farkları karşılaştır. Gerekirse başlangıçtan sonraki commit'leri ve ilgili dosyaları incele.

   ```sh
   git status --short --branch -uall
   git rev-parse HEAD
   git diff --stat
   git diff --cached --stat
   git ls-files --others --exclude-standard
   ```

2. Devir hedefiyle veya görevle çelişki varsa yazmadan önce çöz. Ani kesintide önceki yazarın kaydı kalabilir. Kullanıcının yeni araçtaki açık devralma isteği aynı kapsam için yeterlidir. Önceki araç hâlâ yazıyorsa veya aynı dosyalardaki değişikliklerin kime ait olduğu belirsizse çakışmayı netleştir. Eski oturum geri geldiğinde HANDOFF'u yeniden okumadan yazmaya başlamaz.
3. Kaydedilmemiş ilerlemeyi Git farklarından belirle. Önceki çalışmayı koru. Yarım kalmış komutun sonucunu denetle, sürümü değişmiş veya kanıtı eksik kontrolleri yeniden çalıştır. Kullanıcıya onaylanmış kararları tekrar sorma. Gerekli yeni ürün kararı veya onay bekleniyorsa o sınırı koru.
4. Aşama geliştirme veya düzeltmeyse HANDOFF'a geçici tek yazarı, devralınan kapsamı ve son doğrulamayı yaz. ACTIVE_TASK'ta önceki katkıları koru ve ilk açık adımdan devam et. Planlama, inceleme veya QA kapsamını geliştirmeye genişletme. Salt okunur aşamada kayıtları değiştirmeden yalnız uygun bağımsız rolü yürüt. Görev kapalıysa kendiliğinden yeni işe geçme.
5. Kapanışta kanıtları STATUS'a aktar. ACTIVE_TASK'ta kapanışı, HANDOFF'ta “Kapalı” ve “Yok” yazar bilgisini kaydet. Devralma stage, commit, push, veri sıfırlama veya canlı ortam izni vermez.

### Bağımsız kontroller

Bu belgedeki araç adları varsayılan görev dağılımını gösterir. Devirde aşağıdaki eşleştirmeyi **değişikliği yazan araca göre** uygula. Geliştirici kendi testlerini yapar. Ardından inceleme, sonra QA gelir.

| Değişikliği yazan | Bağımsız inceleme | Bağımsız QA |
|---|---|---|
| Claude Code | Antigravity | Antigravity |
| Antigravity (Karar 30) | Claude Code | Claude Code |
| Codex (DD-07'nin ilk uygulaması) | Claude Code | Antigravity |

Bir görevde birden çok yazar katkıda bulunduysa dosya veya değişiklik bazında katkıları ayır. Kendi katkısını inceleyen veya test eden araç o bölümün bağımsız kontrolünü kapatamaz. Karar 31'in iki araçlı düzeninde aynı değişikliğin incelemesi ve QA'sı aynı araçta toplanabilir. İki aşamayı ayrı yürüt ve ayrı kaydet. İnceleme sonucu QA yerine geçmez. Uygun araç yoksa ilgili kontrolü beklemede tut. Onaylı ve kontrol sonucuna bağlı olmayan işler sürdürülebilir. Her raporu gerçek araç, kapsam ve sürümle kaydet.

## Roller ve yazma sınırı

| Araç | Sorumluluk | Teslim |
|---|---|---|
| **Claude Code — Lead Software Architect & Primary Developer** | Teknik planlama ve görev yönetimi, yazılım ve veritabanı mimarisi, API tasarımı, Flutter, NestJS ve Next.js geliştirme, Figma tasarımını uygulama, refactoring, hata düzeltme ve dokümantasyon. Antigravity'nin yazdığı değişikliklerde bağımsız kod incelemesi | Uygulama değişikliği, birim ve widget testleri dahil ilgili otomatik testler, sonuçlar, gereken bağımsız kontrol istemleri ve iş devri. İncelemede kanıtlı bulgular, etkileri ve düzeltme önerileri |
| **Antigravity — QA & Automation Engineer** | Entegrasyon, uçtan uca ve regresyon testleri, kullanıcı senaryoları, çalışma zamanı hataları, UI/UX, farklı ekran boyutları, cihaz testleri ve Figma ile görsel karşılaştırma. Claude Code'un yazdığı değişikliklerin bağımsız incelemesi. Karar 30 ile geçici geliştirme | Ortam ve senaryo bazında gerçek sonuçlar, tekrar adımları, görsel farklar ve engeller |

Varsayılan yazar Claude Code'dur. Karar 30 kapsamında kullanıcının geliştirme aşamasını açıkça devretmesi geçici yazarı yetkilendirir. İnceleme ve QA sırasında test dosyaları, yapılandırma, bağımlılıklar, kilit dosyaları ve belgeler de korunur. Otomatik düzeltme, paket kurulumu veya Git yazımı yapılmaz. Gerekli düzeltmeyi görevdeki yazara raporla.

## Görevin riskine göre kapsam

Claude Code planlarken değişikliğin etkisine göre kontrol kapsamını ve gerekçesini belirler. Dosya sayısı tek başına ölçüt değildir.

| Kapsam | Örnek | Uygulama |
|---|---|---|
| Basit | Yazım, bağlantı veya davranışı etkilemeyen yerel düzenleme | Claude Code ilgili farkı ve kontrolleri doğrular. Gereksiz bağımsız aşamaları atlar, gerekçeyi kaydeder. |
| Standart | DD-01 uygulama iskeletleri veya DD-02 ekranı | Claude Code testlerinden sonra Antigravity'nin incelemesi ve ardından QA doğrulaması değişen davranışlara odaklanır. |
| Kritik | Kimlik, yetki, öğretmenler arası veri izolasyonu, çocuk verisi, migration, finans, eş zamanlı paket düşümü veya yayın imzası | Bağımsız kod incelemesi ve ilgili bağımsız QA zorunludur. Araç erişimi veya kanıt eksikse ilgili aşama açık kalır. Düzeltmenin etkilediği kritik davranış yeniden bağımsız doğrulanır. |

Basit görevde bağımsız kontrol gerekmiyorsa harici istem hazırlama. Standart ve kritik görevlerde yukarıdaki inceleme sırasını koru.

## Dokuz adımlı yaşam döngüsü

1. **Claude Code planlar.** Kullanıcının başlattığı görevi, kabul ölçütlerini, kapsam dışını, etkilenen dizinleri, riskleri ve testleri belirler. Dalı, başlangıç commit'ini, mevcut farkları ve izlenmeyen dosyaları kontrol eder. Başkasının değişikliklerini ayırır.
2. **Claude Code uygular.** Yalnız onaylı kapsamı geliştirir. Mevcut mimari kararları ve uygulama kimliklerini korur. Tasarım işinde ekran kodunu ve iki tema referansını kullanır.
3. **Claude Code test eder.** İlgili otomatik testleri yazar veya günceller, analiz ve testleri çalıştırır. Sonuçları ve engelleri ayırır. Bağımsız kontrol gerektiğinde ilgili araç için istem hazırlar.
4. **Antigravity bağımsız inceler.** Aynı değişikliği kabul ölçütleri ve mimariyle karşılaştırır, bulgularını raporlar. Kodu düzeltmez.
5. **Antigravity bağımsız doğrular.** İncelenen sürümde ilgili otomasyonu ve kullanıcı senaryolarını çalıştırır. Görsel kapsam varsa iki temayı ve farklı boyutları kontrol eder. Uygulamayı değiştirmez.
6. **Claude Code bulguları değerlendirir ve düzeltir.** Her bulguyu kanıtıyla ele alır. Doğrulanan hatayı düzeltir ve uygun olduğunda önce hatayı gösteren bir regresyon testi ekler. Katılmadığı bulguyu gerekçelendirir. Açık ürün kararını kullanıcıya iletir.
7. **Etkilenen kontroller tekrarlanır.** Claude Code önce başarısız senaryoyu, sonra ilgili testleri yeniden çalıştırır. İlgili farkı ve etkilenen senaryoları Antigravity'ye yeniden verir. Düzeltmeyi Antigravity yazdıysa farkı Claude Code inceler. Yeni bulgu çıkarsa 6. adıma dönülür.
8. **Claude Code iş devrini kaydeder.** [STATUS.md](STATUS.md) içindeki durumu, gerçek sonuçları, açık riskleri ve sıradaki adımı günceller. Harici sonuç bekleniyorsa ara durum kaydı bırakır. Zorunlu kontroller eksikken DONE yazmaz.
9. **Kullanıcı onayıyla commit alınır.** Claude Code onaylanan dosyaları ve son farkı kontrol eder. Yalnız açıkça onaylanan kapsamı stage eder ve commit alır. Onay yoksa değişiklikler çalışma ağacında kalır. Push için ayrıca açık talimat gerekir.

## İnceleme ve QA nasıl yürütülür?

### Ortak başlangıç

- [AGENTS.md](../AGENTS.md), bu belge, görev kaydı, ilgili kararlar ve kabul ölçütlerini okuyun. Dalı ve başlangıç commit'ini doğrulayın. `git status --short --branch`, `git diff`, `git diff --cached` ve `git ls-files --others --exclude-standard` ile izlenmeyenleri de inceleyin. Başlangıçtan sonra commit varsa o aralığı da karşılaştırın.
- Aynı dalda olmak commit dışındaki dosyaların aynı olduğunu kanıtlamaz. İstemdeki değişen dosyaları çalışma ağacıyla karşılaştırın. Farklı sürümdeki sonucu güncel göreve taşımayın. Eksik dosya veya erişim varsa açıkça kaydedin.
- Yalnız sentetik veri ve yerel test ortamı kullanın. Üretim verisi, sır, kişisel yol veya gerçek çocuk bilgisi raporlamayın.

### Bağımsız kod incelemesi

Değişikliği yazmayan araç uygular.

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

Claude Code yalnız gerekli harici kontroller için [PROMPTS.md](PROMPTS.md) örneklerini güncel göreve uyarlar. Her araç için ayrı, doğrudan kopyalanabilir bir metin sunar. Görev kodu, sürüm, değişen ve yeni dosyalar, kapsam dışı alanlar, kabul ölçütleri ve yazma sınırını belirtir. İnceleme için riskleri ve soruları, QA için komutları, platformları, test verisini ve beklenen sonuçları ekler. İnceleme sonrası sürüm değiştiyse QA istemini günceller.

**Bir istemin hazırlanması, aracın çalıştırıldığını göstermez.** Geliştiricinin kendi testleri, başka bir aracın raporu yerine geçmez. Her aşamanın sonucunu ayrı tutun.

| Durum | Ne zaman kullanılır? |
|---|---|
| Bekliyor | İstem hazır olsa bile araç çalıştırılmadı veya sonucu gelmedi. |
| Engellendi | Cihaz, erişim, bağımlılık veya yazma kısıtı kontrolü durdurdu. Nedeni ve eksik doğrulamayı yazın. |
| Başarısız / bulgu var | Çalışan test beklentiyi karşılamadı veya incelemede somut sorun bulundu. |
| Geçti / incelendi | İlgili araç gerçekten çalıştı ve güncel değişiklik için sonuç sundu. İnceleme sonucu ile test sonucunu ayrı yazın. |
| Uygulanmadı | Görev kapsamı gerektirmiyor. Gerekçesini belirtin. Zorunlu incelemeyi bu şekilde kapatmayın. |

Claude Code sonuçları göreve ve incelenen sürüme bağlar. Kabulü engelleyen bulgu veya açık zorunlu kontrol varsa görevi beklemede tutar. Teknik tamamlanma ile commit onayı ayrı kaydedilir. Yeni göreve kendiliğinden geçilmez.

```text
Görev ve kapsam · risk gerekçesi · dal ve başlangıç commit'i
Değişen dosyalar · kabul ölçütleri
Yazar · çalıştırılan komutlar, testler ve sonuçlar
Bağımsız inceleme · araç, incelenen sürüm, durum, bulgular ve kanıt
Bağımsız QA · araç, platform, senaryolar, durum ve kanıt
Yazar · bulgu kararları, düzeltmeler ve tekrar testleri
Bekleyen kontroller · sıradaki adım · varsa gereken karar veya harici araç · Git yetkisi
```
