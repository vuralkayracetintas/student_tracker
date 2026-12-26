# Karar kaydı

Bu kayıt yürürlükteki kararları, geçmişi ve açık seçimleri ayırır. Uygulama durumunu [STATUS](STATUS.md), teslim sınırlarını [ROADMAP](ROADMAP.md) gösterir. Seçilen teknolojiler ilgili görev açıldığında kurulur.

## Karar geçmişi

| No | Durum | Karar |
|---|---|---|
| 01 | Kesin | Flutter ve BLoC/Cubit. Riverpod önerisi iptal edildi. |
| 02 | Kesin | Özel NestJS API. PostgreSQL temel veri modeli. İleride admin paneli. |
| 03 | Kesin | Öğretmen, öğrenci ve veli. Grup ve kişi bazlı takip. |
| 04 | Kesin | Müfredat editörü yok. Ders bazında işlenen konu kaydı var. |
| 05 | Kesin | Ders ücreti uygulama içinden tahsil edilmeyecek. Ürün aboneliği ayrı. |
| 06 | Tasarım | Tek giriş, bağlı roller, iki tema. Ders Defteri geçici ad. |
| 07 | Tarihsel | İlk öneri tek repo, Next.js, Prisma, OpenAPI ve özellik bazlı modüler yapıydı. 09–11 ile kesinleşti. |
| 08 | Kısmen açık | Kimlik hizmeti DD-03 için karar 19 ile netleşti. Finans ve devamsızlık karar 28 ile netleşti. Yayın kimlikleri ve abonelik fiyatı açık. |
| 09 | Kesin · 2026-12-20 | 07 güncellendi. Kullanıcı kararıyla mevcut Flutter projesini koruyarak mobil, API ve yönetimi tek depoda ayırıyoruz. `apps/mobile` Flutter, `apps/backend` NestJS, `apps/admin` Next.js. DD-00 yerleşimi, DD-01 ve DD-10 kapsamlarını etkiler. |
| 10 | Kesin · 2026-12-20 | 01 ve 07 kapsamındaki mobil seçimler kesinleşti. Mobilde Flutter + BLoC/Cubit, feature-first Clean Architecture. DD-02 ile sunum, domain ve veri sorumluluklarını özellik içinde ayır. |
| 11 | Kesin · 2026-12-20 | 02 ve 07 kapsamındaki sunucu seçimleri kesinleşti. Özel TypeScript NestJS modüler monoliti, PostgreSQL, Prisma, REST ve OpenAPI. DD-01 yalnız iskelet ve sağlık kontrolü, kimlik ve veri modeli DD-03 kapsamındadır. Firebase veya Supabase veri katmanı eklenmez. |
| 12 | Kesin · 2026-12-20 | 03–06 için erişim sınırı. Rol seçimi yetki vermez. Öğrenci kaydı hesaptan bağımsızdır. Özel notlar ve dosyalar aynı erişim sınırını izler. Yönetim paneline öğretmenlerin özel finans kayıtları varsayılan olarak kapalıdır. DD-03–DD-10. Karar 21 yönetici erişimini daha ayrıntılı sınırlar. |
| 13 | Kesin · 2026-12-20 | D08 çakışması giderildi. DD-03 yalnız yönlendirme, davet oluşturma ve kullanma DD-05. Diğer yeni ekran atamaları ve alt görevler yol haritasında öneri olarak izlenir. |
| 14 | Tarihsel · 2026-12-20 | Önceki görev dağılımı karar 15 ile yürürlükten kalktı. Tek yazar ve depo üzerinden iş devri korundu. |
| 15 | Kesin · 2026-12-20 | Kullanıcı, ana geliştirme ile bağımsız incelemeyi ayırmak için DD-01 ve sonraki tüm görevlerde [AI iş akışını](AI_WORKFLOW.md) seçti. Codex mimari, geliştirme, otomatik testler, düzeltme, belgeler ve görev yönetiminden sorumludur. Claude Code bağımsız kod incelemesi yapar, ardından Antigravity bağımsız QA yürütür. Basit işlerde gereksiz adımlar atlanabilir. Kritik işlerde bağımsız inceleme ve doğrulama zorunludur. Commit kullanıcı onayı gerektirir. |
| 16 | Kesin · 2026-12-21 | Kullanıcı, ekranları ve akışları birlikte değerlendirmek için VoiceOver ve TalkBack ile sesli doğrulamayı tüm geliştirmeler bittikten sonraki [yayın öncesi son QA aşamasına](ROADMAP.md) erteledi. Dinleme DD-02 kapanış koşullarından çıkarıldı. Geliştirme sırasında semantik etiketler ve otomatik testler korunur. Karar 15 kapsamındaki bağımsız inceleme düzeni devam eder. |
| 17 | Kesin · 2026-12-21 | Otonom geliştirme ve oturum yönetimi. Kullanıcı, tekrarlanan istemleri ve gereksiz bağlam kullanımını azaltmak için Codex'in onaylı işi tek akışta yürütmesini seçti. Codex kendisine geri gönderilecek istem üretmez. Gerektiğinde Claude Code ve Antigravity için ayrı istemler verir. Yeni oturum [STATUS](STATUS.md) ve Git durumundan ilerler. Ürün kararları, önemli mimari değişiklikler, yeni görevler ve Git yazma işlemleri kullanıcı onayına bağlıdır. Karar 15'in rol ve bağımsız kontrol kuralları korunur. |
| 18 | Kesin · 2026-12-21 | DD-03 için e-posta ve şifreyle giriş, doğrulama ve şifre yenileme, öğretmenin kendi özel alanını açması, tek rolde otomatik geçiş ve birden çok rolde seçim onaylandı. Aşağıda kapsamı ve gerekçesi yer alır. |
| 19 | Kesin · 2026-12-21 | DD-03'te e-posta ve şifreyle kimlik doğrulamayı projenin NestJS backend'i yönetecek. Karar 08'in kimlik hizmeti maddesini kapatır ve karar 18'i tamamlar. |
| 20 | Kesin · 2026-12-21 | DD-03'te öğretmen başına tek özel çalışma alanı olacak. Aynı rolle birden çok alana bağlı kullanıcı alanını seçebilir ve değiştirebilir. Karar 12 ve 18'i tamamlar. |
| 21 | Kesin · 2026-12-21 | İlk sürümde üç ürün rolü, tek hesapta çoklu rol, ayrı öğrenci ve veli davetleri onaylandı. Farklı hesaplar otomatik birleşmez. Platform yöneticisinin özel verilere erişimi kapalıdır. Karar 03, 12, 13 ve 20'yi tamamlar. |
| 22 | Kesin · 2026-12-21 | DD-03'te ilk erişim, role göre açılış, D01'den Hesabım'a geçiş ve Hesabım işlemleri onaylandı. Karar 13 ve 18–21 geçerli. |
| 23 | Kesin · 2026-12-21 | DD-03'te cihaz başına kalıcı oturum, 30 gün kullanılmama sınırı, güvenli depolama ve sunucudan iptal onaylandı. Normal çıkış yalnız o cihazı, şifre yenileme tüm cihazları etkiler. Karar 19 ve 22'yi tamamlar. |
| 24 | Kesin · 2026-12-21 | DD-04'te her öğretmen kendi alanında hesapsız öğrenci kaydı açar. Aynı isimli kayıtlar otomatik birleşmez. Ad soyad ve ders zorunlu, sınıf ve hedef isteğe bağlıdır. Liste, arama, ekleme ve profil onaylandı. D65 arşiv ertelendi. Davetler DD-05'te kalır. |
| 25 | Kesin · 2026-12-21 | DD-04'te İngilizce klavyeyle de arama yapılabilmesi için I, ı, İ, i eşleşir. Ç, ğ, ö, ş, ü düz karşılıklarıyla da bulunur. “ilgin” → “Ilgın”, “sule” → “Şule”. Yalnız arama anahtarı değişir. Özgün ad, kimlik ve öğretmen ayrımı korunur. |
| 26 | Kesin · 2026-12-22 | DD-05 davetleri yalnız hedef e-postayı doğrulamış hesaba, tek rol ve tek öğrenci kaydı için açılır. Öğretmen 24 saatlik kodu kendisi iletir. Karar 20, 21 ve 24'ü tamamlar. |
| 27 | Kesin · 2026-12-22 | DD-06'dan itibaren her ana DD görevi yeni bir Codex sohbetinde başlar. Önceki görevlerin bağlamını gereksiz yere taşımamak için Codex kısa devri STATUS başında tutar. Görev koduyla başlama talebi yeterlidir. Karar 17'yi tamamlar. |
| 28 | Kesin · 2026-12-22 | DD-06 için iptal, telafi, devamsızlık, süre, düzeltme, finans sınırı ve ekran kapsamı aşağıda kesinleşti. |
| 29 | Kesin · 2026-12-23 | DD-07 grup katılımcıları, kişi bazında ücret ve elden teslim, öğretmen kaynakları aşağıda kesinleşti. |
| 30 | Kesin · 2026-12-23 | Kullanım sınırında veya kesintide aynı görevi ortak ara kayıtla başka bir araca devretme. Tek yazar, bağımsız inceleme ve QA korunur. |
| 31 | Kesin · 2026-12-23 | Claude Code ana geliştirici ve baş mimar. Antigravity bağımsız QA & Automation Engineer. Codex'in kullanım limiti dolduğu için iki araçlı düzene geçildi. Karar 15'in rol dağılımını, 17 ve 27'nin araç adını, 30'un varsayılan yazarını günceller. |
| 32 | Kesin · 2026-12-23 | DD-08 ekran kapsamı, uygulamadan ödev teslimi, değerlendirme ve hedefin özel kalması, yalnız öğrenciye görünen çalışma planı aşağıda kesinleşti. DD-08A ve D56 ayrımı onaylandı. |
| 33 | Kesin · 2026-12-24 | DD-08A'da denemeye göre seçilen net kuralı, erken biten odakta gerçek süre, yalnız öğrenciye görünen odak verisi ve yalnız çabaya dayalı rozetler aşağıda kesinleşti. |
| 34 | Kesin · 2026-12-24 | DD-08A için Claude Code inceleme ve QA'yı Antigravity'ye kendisi aktarır, raporu kendisi alır. Görev bitince commit ve push, ardından sıradaki görev onaylandı. Roller ve bağımsız kontrol değişmez. |
| 35 | Kesin · 2026-12-24 | DD-09 paket borcu, elle yazılan dönem ücreti, 7 günlük gecikme ve velinin ödeme görünümü aşağıda kesinleşti. |
| 36 | Kesin · 2026-12-24 | DD-10A uygulama içi liste ve telefonun kurduğu hatırlatmalar, yalnız öğretmene ödeme uyarısı ve sessiz saatler aşağıda kesinleşti. |
| 37 | Kesin · 2026-12-24 | DD-10C'de öğretmen haftalık toplam odak süresini görür. PDF velinin gördükleriyle sınırlıdır, Excel ödeme dökümü yalnız öğretmenindir. Karar 33'ün görünürlük maddesini ve karar 35'in Excel ile PDF ertelemesini günceller. |
| 38 | Kesin · 2026-12-24 | DD-10B mağaza bağlantısı olmadan üyelik kaydını ve D10'u kurar. Hiçbir özellik kilitlenmez, üyelik yalnız öğretmenindir. Fiyat ve mağaza seçimi açık kalır. |
| 41 | Kesin · 2026-12-25 | DD-10I telefonun takvimini kullanır, öğrenci adı başlangıçta kapalıdır, ana ekran aracı iki platformda ve üç rolde yapılır. Çalışmayan satırlar D63'ten çıkar. |

10–13, [devir kaydındaki](../DD-DEVIR.md) kullanıcı kararlarını eski önerilerden ayırır. Güncel iş paylaşımını 31, çalışma oturumlarını 17 ve 27, uygulamadaki kullanıcı oturumlarını 23 belirler. [Oturum devri](AI_WORKFLOW.md) çalışma düzenini açıklar. Teknoloji kararları değişmedi. [DD-00 incelemesi](DD-00-TEKNIK-INCELEME.md) tarihsel kanıttır. Oradaki araç ve dizin önerileri kendiliğinden yürürlüğe girmez.

## DD-01 · Uygulama kaydı

`apps/backend/` içinde önceki bir paket yöneticisi veya kilit dosyası yoktu. Bu nedenle önerilen npm ve `package-lock.json` kullanıldı. Seçim yalnızca backend için geçerlidir. [Kurulum ve test adımları](../BASLA.md).

## DD-02 · Tasarım referansı · 20 Aralık 2026

Figma MCP kotası nedeniyle ilk plan [yerel konseptin](design/konsept.png) sol ekranı ve [tasarım rehberi](design/DESIGN.md) ile hazırlandı. Ardından kullanıcı tarayıcıdan güncel tasarımı inceleyerek planı doğrulamayı seçti. [Teknik plan](DD-02-TEKNIK-PLAN.md) D01 dolu görünümü için açık ve koyu Figma çerçevelerini esas alır. Örnek veriler ve simgeler yeni ürün kararı oluşturmaz. D59 veya uygulama geliştirmesi için ayrıca talimat gerekir.

## DD-03 · Karar 18 · Giriş, özel alan ve rol seçimi · 21 Aralık 2026

**Kesin** · Kullanıcı [teknik plandaki](DD-03-TEKNIK-PLAN.md) üç ürün kararını onayladı. Karar 08 kısmen netleşti. Karar 12'nin erişim sınırları geçerli.

1. Ortak giriş e-posta ve şifreyle yapılır. Kayıtta e-posta doğrulama ve unutulan şifreyi yenileme kapsamda. Bu akış D06 tasarımıyla uyumlu. Kimlik hizmetinin işletimi karar 19 ile belirlendi.
2. Her öğretmen kendi özel çalışma alanını oluşturabilir. Bir öğretmenin kayıtları diğerine açılmaz. Öğretmen başına alan sayısı karar 20 ile belirlendi.
3. Başarılı girişten sonra tek bağlı rol otomatik seçilir. Birden çok rol varsa kullanıcı yalnız bağlı roller arasından seçer. Böylece gereksiz seçim adımı kalkar, rol seçimi yeni yetki vermez.

## DD-03 · Karar 19 · Kimlik doğrulama · 21 Aralık 2026

**Kesin** · Kullanıcı, D06 akışını mevcut API içinde yönetmek ve harici kimlik hizmetine bağımlılığı azaltmak için NestJS seçeneğini onayladı. Kayıt, e-posta doğrulama, giriş, şifre yenileme ve oturum yönetimi backend'in sorumluluğunda. Hesaplar PostgreSQL'de Prisma üzerinden yönetilecek. Kimlik doğrulamada bakımı sürdürülen kütüphaneler kullanılacak. Güvenlik güncellemeleri, kurtarma akışı ve oturum iptali proje ekibinin sorumluluğunda.

**Karar anında açık kalanlar** · E-posta gönderim hizmeti, kütüphane seçimi, oturum biçimi, API ayrıntıları ve nihai şema bu kararla kesinleşmedi. Oturum davranışı karar 23 ile belirlendi. [Teknik plan](DD-03-TEKNIK-PLAN.md) DD-03'te uygulanan teknik seçimleri ve kalan sınırları kaydeder. Gerçek e-posta gönderim hizmeti henüz seçilmedi.

## DD-03 · Karar 20 · Çalışma alanları · 21 Aralık 2026

**Kesin** · Kullanıcı, öğretmenlerin özel kayıtlarını ayrı tutarken öğrenci ve velilerin aynı hesapla farklı öğretmenlere bağlanabilmesi için ilk sürümde şu modeli onayladı.

1. Her öğretmen tek bir özel çalışma alanı açabilir. Alanın tek sahibi vardır. Öğretmenler birbirlerinin özel kayıtlarını göremez. Kurum ve ortak öğretmen yönetimi sonraya bırakıldı.
2. Sahiplik sınırı diğer üyelikleri engellemez. Örneğin bir öğretmen başka bir öğretmenin alanında veli olarak yalnız kendi bağlantısının izin verdiği bilgilere erişebilir.
3. Bir öğrenci birden fazla öğretmene bağlanabilir. Bir veli birden fazla çocuğunu takip edebilir. Her çocuk için bağlantı ayrı doğrulanır.
4. Seçilen rol birden fazla alanda geçerliyse kullanıcı bu alanlar arasından seçim yapar ve aynı hesapla geçiş yapabilir. Tek rolün otomatik seçilmesi alanı kendiliğinden seçmez.

**Kapsam** · DD-03 üyelik ve alan seçimini kapsar. Öğrenci kayıtları DD-04, davet ve hesap bağlantıları DD-05 kapsamındadır. Hesap bağlantısı kuralları karar 21 ile netleşti. Nihai şema henüz belirlenmedi.

## DD-03 · Karar 21 · Hesaplar ve yetkilendirme · 21 Aralık 2026

**Kesin** · Kullanıcı, bir kişinin aynı hesapla farklı roller üstlenebilmesi ve özel kayıtların yanlış kişilere açılmaması için şu sınırları onayladı.

1. **DD-03** · İlk sürümün ürün rolleri öğretmen, öğrenci ve veliyle sınırlıdır. Tek hesap birden fazla role sahip olabilir. Kullanıcı yalnız etkin üyeliklerine bağlı rolleri seçebilir. Farklı hesaplar otomatik olarak birleştirilmez.
2. **DD-05** · Öğrenci ve veli bağlantıları ayrı davetlerle kurulur. Öğrenci daveti veli yetkisi vermez, veli daveti de öğrenci yetkisi vermez. DD-03'te D08'e yönlendirme hiçbir bağlantı kurmaz.
3. **Platform yönetimi** · Yönetici yetkisiyle öğretmenlerin özel notlarına, öğrenci bilgilerine veya öğretmenlerin kişisel finans kayıtlarına erişilemez. Bu kural API ve yönetim paneli için geçerlidir. Platform aboneliklerinin yönetimi ayrı kalır.

Davetin doğrulama yöntemini ve bağlantı sınırlarını karar 26 belirler. Manuel hesap birleştirme akışı bu kararla onaylanmadı.

## DD-03 · Karar 22 · İlk erişim ve ekran geçişleri · 21 Aralık 2026

**Kesin** · Kullanıcı, yeni hesapların üyelik edinme yolunu görebilmesi ve her rolün kendi yetkilerine uygun bir ekranla başlaması için aşağıdaki akışı onayladı.

1. Etkin rolü olmayan yeni kullanıcı öğretmen alanı açmayı veya davetle katılmayı seçebilir. DD-03'te davet seçeneği yalnız D08'e yönlendirir. Davetle bağlantı kurma DD-05'te gerçekleşir.
2. Rol ve alan doğrulandıktan sonra öğretmen D01'e gider. Öğrenci ve veli, kendi ana sayfaları (D03 ve D04) hazır olana kadar D09 Hesabım ekranına gider.
3. Öğretmen D01'in sağ üstüne eklenecek profil simgesinden D09'u açar. Bu simge DD-03 için onaylanan bir tasarım ekidir.
4. Kullanıcı D09'dan bağlı roller ve çalışma alanları arasında geçiş yapabilir veya çıkış yapabilir. Yeni seçim doğrulandığında ilgili rolün ekranı açılır.

Oturum süresi ve cihazda saklama kuralları karar 23 ile belirlendi.

## DD-03 · Karar 23 · Kullanıcı oturumları · 21 Aralık 2026

**Kesin** · Kullanıcı, uygulamayı her açtığında yeniden şifre girmeden birden fazla cihaz kullanabilmek ve gerektiğinde erişimi sonlandırabilmek için aşağıdaki modeli onayladı.

1. Uygulama kapatılıp açıldığında geçerli oturum şifre sorulmadan devam eder. Oturum bilgileri cihazın güvenli depolama alanında tutulur.
2. Aynı hesap birden fazla cihazda açık olabilir. Her oturumun kullanım süresi ayrı izlenir. Son kullanımdan itibaren 30 gün boyunca kullanılmayan oturum sona erer. Bir cihazdaki kullanım diğerinin süresini uzatmaz.
3. Normal çıkış yalnız mevcut cihazdaki oturumu kapatır. Şifre başarıyla yenilendiğinde hesabın tüm cihazlardaki mevcut oturumları sona erer. Sunucu gerektiğinde oturumları iptal edebilir.

**Teknik kapsam** · Oturum bilgisinin biçimi, taşınması, yenileme mekanizması, kullanılan paketler ve çevrimdışı çıkışın sunucuyla eşitlenmesi [teknik planda](DD-03-TEKNIK-PLAN.md) ele alınır. Bu karar belirli bir kütüphane veya protokol seçmez.

**Uygulama notu** · DD-03'te rastgele Bearer anahtarı ve sunucuda özetle aranan oturum kaydı kullanıldı. Son kullanım süresi geçerli korumalı istekle güncellenir. Mobil istemci oturum bilgisini güvenli depolamada tutar. Çevrimdışı çıkış yerel kaydı siler, sunucuda iptal doğrulanamadığında kullanıcıyı bilgilendirir. Bu davranışın bağımsız doğrulaması bekleniyor.

## DD-03 · Bağımsız inceleme sonrası teknik uygulama · 21 Aralık 2026

Karar 19 ve 23 kapsamındaki düzeltmeler aşağıdadır. Bunlar yeni ürün kararları oluşturmaz.

- **M1** · Aynı adres için birden çok bekleyen kayıt olabildiğinden doğrulama kodu ve o kayıtta seçilen şifre birlikte denetlenir. Mobil kullanıcı şifreyi yeniden girer. Şifre ekranlar arasında saklanmaz.
- **M2** · Hesabın varlığına bağlı iş ve yerel posta teslimi 202 yanıtından ayrıldı. [OWASP kurtarma rehberindeki](https://cheatsheetseries.owasp.org/cheatsheets/Forgot_Password_Cheat_Sheet.html) asenkron yaklaşım uygulandı. Olağan kapanışta bekleyen işlere üç saniye tanınır. Süre aşımında veya süreç çökerse teslim garantisi yoktur. Gerçek sağlayıcı öncesi kalıcı teslim, hata ve tekrar deneme davranışı ile zamanlama ölçümü açık.
- **M3** · IP sınırına ek olarak her ilgili işlem için normalleştirilmiş adres veya kod üzerinden ayrı sınır uygulanır. Güvenilen proxy varsayılan olarak yoktur. [Express yönlendirme kılavuzu](https://expressjs.com/en/guide/behind-proxies.html) doğrultusunda yalnız bilinen vekil adresleri yapılandırılabilir. Gerçek dağıtım öncesinde proxy zinciri, yönlendirme başlıklarının temizlenmesi, kapasite ve birden çok süreçte ortak sınır doğrulanmalı.
- **L6 açık** · Kullanılmayan kodların ve iptal edilmiş veya süresi dolmuş oturumların saklama süresi kararlaştırılmadı. Saklama ve silme politikası belirlenmeden zamanlanmış silme eklenmedi. Oturumun 30 günlük geçerlilik sınırı ayrı bir kuraldır.

## Öneriler

- Ayrı öğrenci profilleri karar 24 ile kesinleşti. [Mimari taslak](ARCHITECTURE.md) içindeki sonraki görevlerin ilişkileri, indeksleri ve kısıtları nihai şema değildir.
- Docker Compose, otomatik OpenAPI istemci üretimi, ek mobil paketler, servis adayları ve [alt görev dağılımı](ROADMAP.md) ihtiyaç halinde değerlendirilecek.

## DD-05 · Karar 26 · Öğrenci ve veli davetleri · 22 Aralık 2026

**Kesin** · Kullanıcı, yanlış kişiye erişim verilmesini önlemek ve öğretmenin bağlantıları yönetebilmesi için aşağıdaki kuralları onayladı.

1. Yalnız öğrencinin kaydına sahip öğretmen, öğrenci veya veli rolü için hedef e-postayı belirtir. Sadece bu adresi doğrulamış hesap daveti kullanabilir.
2. Öğretmen tek kullanımlık kodu kopyalar ve alıcıya kendisi iletir. Kod üretildiği andan itibaren 24 saat geçerlidir. Bu süre kurulmuş bağlantıyı sonlandırmaz.
3. Öğretmen kodu yenileyebilir veya iptal edebilir. Aynı kayıt, adres ve rol için yenileme önceki bekleyen kodu geçersiz kılar.
4. Her öğrenci kaydına en fazla bir öğrenci hesabı ve birden çok veli bağlanabilir. Aynı hesap aynı kayıtta iki rol alamaz. Diğer kayıt ve alanlardaki roller bağımsızdır.
5. Öğretmen bağlantıyı kaldırabilir. İlgili öğrenciye erişim sona erer. Hesap, öğrenci kaydı ve diğer bağlantılar korunur.

[Teknik plan](DD-05-TEKNIK-PLAN.md) API ve eşzamanlılık kontrollerini açıklar.

## DD-06 · Karar 28 · Takvim ve ders akışı · 22 Aralık 2026

Ürün sahibi beş önerinin ilk seçeneklerini onayladı. Karar 08'in ders ve finans sınırlarını netleştirir. DD-06, DD-07, DD-08 ve DD-09 için geçerlidir.

- İptal ve erteleme ücretsizdir. İlk derse bağlı telafi tamamlanınca bir kez hak düşer veya ücret kaydedilir. Böylece aynı ders iki kez işlenmez.
- Devamsızlıkta varsayılan olarak hak düşmez ve ücret yazılmaz. Öğretmen ilgili ders için bu seçimi değiştirebilir.
- Duraklama net süreye dahil değildir. Saatlik bedel net süreye dayanır. Gerekçeli düzeltmede geçmiş korunur, eski etki geri alınır ve yeni sonuç tek kez uygulanır.
- Giderler öğretmenin cihazında kalır. Ders bedeli, paket ve tahsilatlar cihazlar arasında sunucu üzerinden eşitlenir. Veli yalnız bağlı çocuğun ödeme durumunu görür. Bu ayrım öğretmenin özel giderlerini paylaşmadan ödeme takibi sağlar. Finans yönetimi DD-09'da uygulanır.
- D17–D28 içinde durum, not görünürlüğü ve bekleyen dersler gösterilir. Aynı işlevler için D66, D67 ve D82 ayrı ekran olarak açılmaz.

### Karar 28 eki · Seri ayrımı · 22 Aralık 2026

Ürün sahibi “Bu ve sonrası” ile gün veya saat değiştirildiğinde taşınan derslerin ayrı bir seri oluşturmasını seçti. Eski seri sonradan düzenlense bile yeni serideki derslerin günü ve saati korunur. Böylece ilerideki bir program değişikliği, önceki düzeni güncellerken yanlışlıkla geri alınmaz.

### Karar 28 eki · Yanlış başlatma ve paylaşımı geri alma · 22 Aralık 2026

DD-06 bağımsız incelemesinin ardından ürün sahibi şu seçimleri yaptı.

- Öğretmen yanlış başlattığı dersi onay vererek planlandı durumuna döndürebilir. Durmuş veya çalışan sayaç sıfırlanır. Notlar korunur. Gerçekte yapılmamış bir ders için katılım, ücret ya da paket hareketi oluşmaz.
- Yanlış paylaşılan not ve varsa eki birlikte özel yapılabilir. Öğretmen alıcıları yeniden seçip aynı notu tekrar paylaşabilir. Uygulama bundan sonraki erişimi denetler. Daha önce alınmış kopyalar silinmez.
- Talep yönetimi bu aşamada aynı kalır. Reddedilenler açık listeden çıkar. Öğretmen gönderdiği saat önerisini geri çekemez. Yeni talep durumu veya geçmiş ekranı bu düzeltmeye dahil edilmez.

## DD-07 · Karar 29 · Grup, ödev ve kaynaklar · 23 Aralık 2026

Ürün sahibi dört seçimi onayladı. Karar 03, 12 ve 28'i tamamlar.

- Üyelik değişiklikleri yalnız yeni ders ve ödevlere yansır. Önceden planlanmış tekrarlar dahil mevcut katılımcılar ve alıcılar korunur.
- Ortak fiyat veya paket seçimi başlangıç değeridir. Öğretmen kişi bazında değiştirebilir. Devamsızlıkta karar 28 geçerlidir.
- Öğretmen elden teslimi ve sonucu kişi bazında kaydeder, düzeltme isteyebilir. Böylece DD-08 öğrenci ekranları öncesinde de teslim takibi yapılabilir.
- Kütüphanede metin, bağlantı ve küçük görsel, yeniden kullanılabilir ödev şablonları ve öğrenciye özel kayıtlar desteklenir. Saklama kararı açık olduğu için yalnız yerel ortamda sentetik veri kullanılır.

## Karar 30 · Araçlar arası görev devri · 23 Aralık 2026

Kullanıcı, kullanım limiti dolduğunda beklemeyi ve bağlam kaybını azaltmak için ilk aşamayı onayladı. Karar 15, 17 ve 27'yi tamamlar. DD-07 ve sonraki görevlerde geçerlidir.

- Codex varsayılan geliştiricidir. Kullanıcının devir talebiyle Claude Code veya Antigravity aynı görevin kalan onaylı geliştirmesini üstlenebilir. Aynı anda tek araç yazar. Yeni ana görev yine yeni Codex sohbetinde başlar.
- Yazar [aktif görevi](ACTIVE_TASK.md) iş ilerledikçe günceller. [Devir kaydı](HANDOFF.md) planlı geçişi ve son kayıttan sonra oluşan değişikliklerin kontrolünü destekler. Commit gerekmez. Git, ürün ve mimari kararları için önceki yetki sınırları korunur.
- Bağımsız kontrolü ilgili değişikliği yazmamış araç yapar. Zorunlu kontrolü yapabilecek araç yoksa kontrol bekler. [İş akışı](AI_WORKFLOW.md#araçlar-arası-devir) görev paylaşımını ve dönüşü açıklar.
- Geçişi kullanıcı başlatır. Kota takibi, diğer aracı kendiliğinden çalıştırma ve otomatik görev dağıtımı bu onayın dışındadır.

## Karar 31 · İki araçlı çalışma düzeni · 23 Aralık 2026

Codex'in kullanım limitleri doldu. Kullanıcı geliştirmenin beklememesi için yeni düzeni onayladı. DD-07'nin kalan işinden itibaren geçerlidir.

- **Claude Code** ana geliştirici ve baş mimardır. Teknik planlama, geliştirme, otomatik testler, hata düzeltme, dokümantasyon ve görev yönetimini üstlenir. Başka araç katkı yaptığında o katkıyı bağımsız inceler.
- **Antigravity** bağımsız QA & Automation Engineer rolünü sürdürür. Entegrasyon, e2e, regresyon, cihaz ve görsel doğrulama yapar. Gerektiğinde Karar 30 ile geçici geliştirme üstlenebilir.
- Claude Code'un yazdığı işin bağımsız inceleme ve QA doğrulamasını Antigravity yapar. Antigravity'nin Karar 30 ile yazdığı düzeltmeleri Claude Code bağımsız inceler. Hiçbir araç kendi değişikliğini bağımsız kontrol sayamaz.
- **Uygulama sonucu** · İki araç kaldığı için aynı değişikliğin incelemesi ve QA'sı aynı araçta toplanabilir. İki aşama yine ayrı yürütülür ve ayrı kaydedilir. Karar 30'daki “ayrı araçlarda kalır” koşulu bu düzende uygulanmaz.
- Karar 17 ve 27'deki oturum kuralları Claude Code için geçerlidir. Her ana DD görevi yeni bir Claude Code sohbetinde başlar. Eski belgelerde ana geliştirici olarak geçen “Codex” bu rolde Claude Code olarak okunur. Geçmiş Codex katkıları ve sonuçları değişmez.
- Tek yazar, kritik işlerde zorunlu bağımsız kontrol, Git, ürün ve mimari onay sınırları korunur. Codex'in geri dönüşü yeni bir kullanıcı kararı gerektirir.

## DD-08 · Karar 32 · Öğrenci ve veli deneyimi · 23 Aralık 2026

Ürün sahibi dört seçimi onayladı. Karar 03, 12, 28 ve 29'u tamamlar.

- **Kapsam** · DD-08, D03, D04, D41–D45, D47, D53–D55, D57, D58, D71–D74 ve D79'dur. D46, D48–D52, D75 ve D76 DD-08A'ya, D56 DD-09'a ayrıldı.
- **Teslim** · Öğrenci isteğe bağlı kısa not ve en fazla 60 KB tek JPEG veya PNG ile teslim eder. Her deneme ayrı saklanır. Harici depolama seçilmediği için görsel PostgreSQL'dedir ve yalnız sentetik veri kullanılır.
- **Görünürlük** · Ders sonundaki değerlendirme ve sonraki hedef öğretmene özel kalır. Bu alanlar özel oldukları varsayılarak doldurulmuş olabilir. Raporlar katılım, işlenen konular, paylaşılan notlar, ödev durumu, ödev geri bildirimi ve doğru, yanlış, boş sayılarından oluşur.
- **Çalışma planı** · Öğrenci kendi maddelerini ekler, isterse ödevine bağlar ve tamamlar. Plan yalnız öğrenciye görünür. Öğretmen ve veli göremez.

## DD-08A · Karar 33 · Odak, yanlış defteri, denemeler ve rozetler · 24 Aralık 2026

Ürün sahibi dört seçimi onayladı. Karar 32'yi tamamlar.

- **Net** · Öğrenci her denemede kuralı seçer: 4 yanlış 1 doğruyu, 3 yanlış 1 doğruyu götürür veya yanlış götürmez. Seçim denemeyle saklanır.
- **Yarım oturum** · En az 1 dakika çalışıldıysa gerçek süre yazılır ve günlük hedefe eklenir. Oturum tamamlanmış sayılmaz, tamamlanan oturum rozetlerine katılmaz. Molalar çalışma süresi değildir.
- **Görünürlük** · Odak süresi, yanlış defteri, denemeler ve rozetler yalnız öğrenciye görünür. Öğretmen ve veli göremez. (Karar 37 ile öğretmen haftalık toplam odak süresini görür.)
- **Rozetler** · İlk odak oturumu, 10 tamamlanan oturum, toplam 10 saat, 7 gün üst üste çalışma, ilk deneme ve çözülen 10 yanlış soru. Net veya başarı rozet kazandırmaz. Sıralama ve karşılaştırma yoktur.

## DD-09 · Karar 35 · Gelir, gider, tahsilat ve paketler · 24 Aralık 2026

Ürün sahibi dört seçimi onayladı. Karar 05, 28 ve 29'u tamamlar.

- **Paket** · Satışta paketin tamamı borç, ders hakkı bakiye olarak yazılır. Paketten işlenen ders ayrıca borç oluşturmaz. Kısmi ödeme alınabilir.
- **Dönem ücreti** · Aylık ve haftalık borcu öğretmen açıklama, tutar ve tarihle elle yazar. O dönemin dersleri ücretsiz planlanır. Kendiliğinden borç oluşmaz.
- **Ödeme yöntemi** · Tahsilatta nakit, banka havalesi, kart veya diğer seçilir (24 Aralık eki). Gidere fiş görseli ile Excel ve PDF rapor sonraya bırakıldı.
- **Gecikme** · Borç oluştuktan 7 gün sonra hâlâ ödenmemişse gecikmiş görünür. Tahsilatlar en eski borçtan düşülür.
- **Veli** · Bağlı çocuğun kalan borcunu, ders, paket ve dönem borçlarını, tahsilatlarını ve kalan ders hakkını görür. Öğretmenin tahsilat notu ve giderler kapalıdır. Öğrenci hesabı ödeme bilgisi görmez.

## DD-10A · Karar 36 · Bildirimler ve hatırlatmalar · 24 Aralık 2026

Ürün sahibi DD-10 önerileri içinden 10A'yı başlattı ve dört seçimi onayladı.

- **Gönderim** · Haberler uygulama içindeki listede görünür. Ders ve ödev hatırlatmalarını telefon kendisi kurar. Firebase veya başka bir anlık gönderim servisi eklenmez, bu ayrı bir karardır.
- **Ödeme** · Geciken borcu yalnız öğretmen görür. Veliye kendiliğinden borç hatırlatması gitmez.
- **Sessiz saatler** · Varsayılan 22.00–08.00. Bu aralığa denk gelen hatırlatma telefonda çıkmaz ve ertelenmez, yalnız listede görünür.

## DD-10C · Karar 37 · Gelişim raporu ve dosyalar · 24 Aralık 2026

Ürün sahibi 10C'yi başlattı ve dört seçimi onayladı. Etkilenen görevler DD-08A, DD-09 ve DD-10C.

- **Odak süresi** · Öğretmen, bağlı öğrencinin haftalık toplam odak süresini görür. Karar 33'ün görünürlük maddesi yalnız bu toplam için değişti. Oturumlar, yanlış defteri, denemeler ve rozetler öğrenciye özel kalır, veli odak süresini görmez. Gerekçe, D70 tasarımındaki haftalık çalışma grafiğidir.
- **Öğretmen PDF'i** · Ders sonu değerlendirmesi ve sonraki hedef dosyaya girmez, öğretmen bunları yalnız ekranda görür.
- **Excel** · Seçilen öğrencinin borç ve tahsilat dökümü yalnız öğretmene verilir. Giderler girmez.
- **Veli PDF'i** · Ödeme durumu yer almaz.

## DD-10B · Karar 38 · Ders Defteri Plus üyeliği · 24 Aralık 2026

Ürün sahibi 10B'yi başlattı ve üç seçimi onayladı. Karar 05'i tamamlar, karar 08'in fiyat ve yayın kimliği maddeleri açık kalır.

- **Güncelleme** · Karar 42 ile yönetici süreli hediye Plus verebilir.
- **Mağazasız temel** · Üyelik kaydı, durumu ve D10 yapılır. Satın alma “yakında” olarak kapalıdır, fiyat gösterilmez. Mağaza bağlantısı ayrı görevdir. Gerekçe, uygulama kimliği, mağaza ürünleri ve fiyatların henüz olmamasıdır.
- **Kilit yok** · DD-10C raporları dahil mevcut özellikler ücretsiz kalır. Akıllı özet (DD-10J) geldiğinde Plus özelliği olur.
- **Yalnız öğretmen** · Üyelik öğretmenin hesabına bağlıdır. Öğrenci ve veliden ücret istenmez, Plus ekranı gösterilmez.

## DD-10J · Karar 39 · Akıllı özet · 24 Aralık 2026

Ürün sahibi 10J'yi başlattı. Karar 38'in Plus maddesini uygular.

- **Kapsam** · Tamamlanan her ders için, her öğrenciye ayrı bir özet hazırlanır.
- **Yapay zekâ sonra** · Özellik şimdi yazılır, yapay zekâ isteği eklenmez. Ürün sahibi daha düşük maliyetli modelleri araştırıp hizmeti ayrıca seçecek. O zamana kadar taslak, öğretmenin ders sonu değerlendirmesi ve hedefiyle dolu gelir. Ders verisi dışarı gönderilmez.
- **Ses kaydı** · D77'deki ses satırı bu teslimde yoktur. Ürün sahibi ses kaydını yapay zekâ görevine bıraktı. Gerekçe, konuşmayı değerlendirme ve önerilen çalışma olarak ayıracak olanın yapay zekâ olmasıdır.

## DD-10H · Karar 40 · Mesajlar · 24 Aralık 2026

Ürün sahibi 10H'yi başlattı ve dört seçimi onayladı.

- **Yalnız iki kişi** · Sohbeti yalnız öğretmen ve bağlı hesap okur. Veli, çocuğunun öğretmenle yazışmasını göremez, kendi sohbetinden yazar.
- **Bire bir** · Öğretmen ile öğrenci ve öğretmen ile veli yazışır. Öğrenciler ve veliler birbirine yazamaz. D61'deki grup sohbeti ertelendi.
- **Fotoğraf** · Bir mesaja tek fotoğraf eklenir. Mevcut küçük görsel yöntemi kullanılır, yeni depolama hizmeti eklenmez.
- **Geri çekme** · Gönderen mesajını geri çekebilir. Metin ve fotoğraf sunucudan silinir, iki tarafta “Mesaj geri çekildi” yazar.

## DD-10I · Karar 41 · Takvim ve ana ekran aracı · 25 Aralık 2026

Ürün sahibi 10I'yi başlattı ve dört seçimi onayladı.

- **Telefonun takvimi** · Dersler izin verilince telefondaki ayrı “Ders Defteri” takvimine veya kullanıcının seçtiği hesabın takvimine yazılır. Google hesabı bağlama ve abonelik adresi yapılmaz. Gerekçe, internete açık sunucunun ve yayın kimliğinin henüz olmamasıdır.
- **Ad kapalı başlar** · Takvime ders adı ve saat yazılır. Öğrenci veya grup adını kullanıcı açar, kapatınca adlar silinir. Yer ve bağlantı hiç yazılmaz.
- **Ana ekran aracı** · Küçük ve orta boy, iOS ve Android'de, öğretmen, öğrenci ve veli için.
- **Çıkan satırlar** · D63'teki “Çevrim dışı kullanım” ve “Yedekleme” gösterilmez. Çevrim dışı kullanım ayrı görevdir.

## DD-10D · Karar 42 · Yönetim paneli · 25 Aralık 2026

Ürün sahibi DD-10D'yi başlattı ve dört seçimi onayladı. Karar 21'in yönetici sınırını uygular, karar 38'in üyelik yazma kuralını değiştirir.

- **Kapsam** · Özet sayılar, öğretmen hesapları ve üyelikleri, hesabı dondurma ve açma, denetim kaydı. Destek talepleri ve özellik bayrakları sonraya kalır.
- **Hediye Plus** · Yönetici bitiş tarihi ve gerekçeyle Plus verir veya geri alır. Satın alınan üyeliği yine yalnız doğrulanmış satın alma yazar. Gerekçe, akıllı özetin mağaza bağlantısından önce denenebilmesidir.
- **Ayrı yönetici hesabı, iki adımlı giriş** · Yönetici öğretmen, öğrenci veya veli olamaz. Yetki yalnız sunucudaki komutla verilir. Girişte şifre ve doğrulama uygulamasının 6 haneli kodu birlikte istenir.
- **Görünen bilgi** · Öğretmenin e-postası, kayıt tarihi, hesap durumu ve üyeliği. Alan adı, öğrenci ve ders bilgisi gösterilmez. Öğrenci ve veli hesapları yalnız toplam sayıdır.

## DD-10F · Karar 43 · Yedekleme ve geri yükleme · 26 Aralık 2026

Ürün sahibi DD-10F'yi başlattı ve üç seçimi onayladı. Karar 42'nin yayın öncesine bıraktığı doğrulama anahtarı şifrelemesini tamamlar.

- **30 gün** · Her gün bir yedek alınır, 30 günü dolan silinir. Kullanıcının sildiği bilgi veya geri çektiği mesaj yedeklerde en geç bu sürede kaybolur.
- **Açma anahtarı ayrı** · Sunucu yedeği yalnız şifreler. Açma anahtarını ürün sahibi sunucu dışında saklar. Gerekçe, sunucu ele geçse de eski yedeklerin okunamamasıdır. Anahtar kaybolursa yedekler açılamaz.
- **Doğrulama anahtarı** · Yöneticinin doğrulama uygulaması anahtarı veritabanında ve yedekte şifreli durur. Mevcut yerel yöneticiler `reset` ile yenilenir.

## DD-10E · Karar 44 · Yayın kimliği · 26 Aralık 2026

Ürün sahibi DD-10E'yi başlattı. Karar 08'in kimlik maddesini kapatır, ad ve imza maddeleri açık kalır.

- **Kimlik** · `com.vkcode.lessonbook`, iOS ve Android'de aynı. Ürün sahibi `com.vkcode` ile “ders defteri”nin İngilizcesini istedi, `lessonbook` karşılığını Claude Code seçti. İlk mağaza yüklemesine kadar değiştirilebilir.
- **Ad** · Telefonda “Ders Defteri” yazar. Karar 06'daki gibi geçicidir.
- **Simge** · Ürün sahibi verecek. Gelene kadar Flutter logosu kalır ve mağazaya yükleme yapılmaz.
- **İmza ertelendi** · Apple hesabına kayıt ve kalıcı Android anahtarı sonra yapılacak. Bu yüzden derlemeler imzasızdır.

## DD-10G takibi · Karar 45 · Silinen uygulamanın oturumu · 26 Aralık 2026

Ürün sahibi, DD-10G'de bulunan iOS oturum sorununun düzeltilmesini istedi. Karar 23'teki cihaz başına oturum değişmez.

- **Oturum kurulumla biter** · Uygulama silinip yeniden kurulunca yeniden giriş gerekir. Gerekçe, el değiştiren telefonda önceki hesabın açılmamasıdır.
- **Cihazdaki diğer kayıtlar kalır** · Giderler yalnız telefonda durduğu için silinmez. Bu sınırı Claude Code seçti, ürün sahibi değiştirebilir.

## Açık kararlar · 08'in ayrıntıları

| Ne zaman | Ürün sahibiyle netleştirilecek konular |
|---|---|
| Gerçek veri öncesi | Hesap silme, arşivleme ve geri yükleme, dosya ve çocuk verisi saklama, erişim ve veri minimizasyonu. Karar alınana kadar gerçek veri kullanma. |
| İlgili entegrasyondan önce | Kalıcı ürün adı, yayın imzası, abonelik fiyatları, dağıtım ve bulut, bildirim, analitik, nesne depolama ve abonelik servisleri. Her biri ayrı karardır. |

Karar değişince tarih, gerekçe, etkilenen görev ve önceki karar numarasını ekle. İlgili ürün ve mimari metnini aynı değişiklikte güncelle.
