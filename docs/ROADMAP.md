# Küçük teslimlerle geliştirme

DD görev, D ekran kodudur. [Durum](STATUS.md) aktif işi, [kararlar](DECISIONS.md) bağlayıcı sınırları gösterir. Aşağıdaki sıra planlama içindir. Kullanıcı başlatmadan yeni göreve geçilmez. Codex planlar, uygular ve otomatik testleri çalıştırır. Claude Code bağımsız inceler, ardından Antigravity doğrular. Codex bulguları değerlendirir, düzeltmeleri ve tekrar testlerini tamamlayıp durumu kaydeder. [İş akışı](AI_WORKFLOW.md) kontrol kapsamını ve kullanıcı onayını, [istemler](PROMPTS.md) araçlara devri açıklar.

## DD-00 · Envanter

Proje kökü, mevcut uygulamalar, Flutter/Dart, Node, paket yöneticisi, Git durumu, test komutları ve eksikler raporlanır. Salt okunur envanter ve ayrıca istenen monorepo düzenlemesi tamamlandı. [Teknik inceleme](DD-00-TEKNIK-INCELEME.md) o tarihteki durumu gösterir.

## DD-01 · Uygulama iskeletleri

Bağımlılık DD-00. Codex geliştirme ve testleri üstlenir. Aşağıdaki kabul ölçütlerinin sonuçlarını ve bekleyen bağımsız kontrolleri [durum kaydından](STATUS.md) izle.

1. Git kökü, dal, başlangıç commit'i, çalışma ağacı ve izlenmeyen dosyaları kontrol et. `apps/mobile/` içindeki Flutter uygulamasını koru. İçe aktarımları, SDK değerlerini ve kimlikleri gerekçesiz değiştirme.
2. `apps/mobile/` içinde gerekirse mevcut bağımlılıkları `flutter pub get` ile çöz. `flutter analyze`, `flutter test` ve `flutter devices` çalıştır. `flutter run -d <cihaz>` ile erişilebilir iOS simülatörü veya Android cihazında açılışı gözle. Platformu ve sonucu kaydet. Cihaz yoksa açılış beklemede kalır.
3. `apps/backend/` içeriğini incele. Yalnız yer tutucu varsa TypeScript NestJS iskeleti kur. Mevcut kodu koru, iç içe Git oluşturma. Mevcut paket yöneticisini ve kilidi kullan. Seçim yapılmadıysa npm ve `package-lock.json` önerilir. Seçimi belgele.
4. Uygulama ve e2e testi aynı önek yapılandırmasını kullanır. `GET /api/v1/health` HTTP 200 ve ek alan olmadan tam `{"status":"ok"}` döndürür. Backend build, unit ve e2e testlerini gerçek proje komutlarıyla geçir.
5. Yerel sunucuyu gerçekten başlat. Durum kodunu ve JSON gövdesini HTTP ile ayrıca kontrol et. Örneğin port 3000 ise `curl -i http://127.0.0.1:3000/api/v1/health` kullan. Yalnız kendi başlattığın süreci kapat. Fiziksel cihazdaki localhost bilgisayarı göstermez.
6. Codex her iki uygulamanın çalışma ve test komutlarını belgeler. Claude Code ortak öneki, sağlık sözleşmesini, mobil kimlikleri ve test kapsamını inceler. Ardından Antigravity cihaz açılışını, e2e ve yerel HTTP sonucunu bağımsız doğrular.
7. Codex bulguları değerlendirir, gerekli düzeltme ve tekrar kontrollerinden sonra değişen dosyaları, sonuçları ve engelleri `docs/STATUS.md` içine kaydeder. Eksik kontrol varken DONE verme. DD-02'ye otomatik geçme.

**Kapsam dışı** PostgreSQL, Prisma, kimlik doğrulama, ödeme ve finans, bulut, ürün arayüzü ve Next.js kurulumu.

## DD-02 · Öğretmenin günü

[Teknik plan ve tasarım incelemesi](DD-02-TEKNIK-PLAN.md) D01'in bileşenlerini, veri sınırını, durumlarını ve test senaryolarını açıklar. İlk teslim D01 ile sınırlı olarak [kapatıldı](STATUS.md). D59 Görünüm aşağıdaki öneriler arasında kalır.

## DD-03 · Giriş, üyelik ve rol seçimi

21 Aralık 2026'da kullanıcı onayıyla [kapatıldı](STATUS.md).

[Teknik plan](DD-03-TEKNIK-PLAN.md) D05, D06, D07 ve D09'un hesap akışını, ilk migration'ı ve yetki kontrollerini ele alır. [Karar 18](DECISIONS.md) ile e-posta ve şifreyle giriş, adres doğrulama, şifre yenileme, özel öğretmen alanı ve rol seçimi netleşti. [Karar 19](DECISIONS.md) kimlik doğrulama sorumluluğunu NestJS'e verir. [Karar 20](DECISIONS.md) öğretmen başına tek özel alanı ve aynı rolle alanlar arası geçişi tanımlar. [Karar 21](DECISIONS.md) üç ürün rolünü, hesap bağlantılarını ve yönetici erişiminin sınırlarını belirler. [Karar 22](DECISIONS.md) ilk erişimi ve Hesabım geçişlerini tanımlar. [Karar 23](DECISIONS.md) cihaz başına oturumu, 30 günlük hareketsizlik sınırını ve sunucudan iptali belirler. Hesap ve oturumlar için [ilk Prisma şeması](../apps/backend/prisma/schema.prisma) uygulandı. D08'e yönlendirme kayıt oluşturmaz. Davet kullanımı DD-05 kapsamındadır. [Kritik görev kontrolleri](AI_WORKFLOW.md) uygulanır.

**DD-03 incelemesinden sonraki kontroller**

- DD-05'te davet veya üyelik yazan uçlar sahip olmayan üyeye öğretmen rolü verememeli. [Hesap servisindeki](../apps/backend/src/auth/account.service.ts) etkin üyelik ve sahiplik denetimleri okuma ve seçimde korunmalı. Yazma sınırı için olumsuz test eklenmeli.
- Gerçek veri öncesinde oturum ve kod saklama süreleriyle düzenli temizliği belirle. Gerçek e-posta sağlayıcısından önce kalıcı teslimi ve tekrar denemeyi, çoklu sunucu öncesinde paylaşılan hız sınırını ve güvenilen proxy zincirini doğrula. [Açık sınırlar](DECISIONS.md) ve [son kanıtlar](STATUS.md) ayrı izlenir.

## DD-04 · Öğrenci yönetimi

**DONE** · 22 Aralık 2026'da kullanıcı onayıyla [kapatıldı](STATUS.md). [Teknik plan](DD-04-TEKNIK-PLAN.md) ve [karar 24 ve 25](DECISIONS.md) kapsamında D01 → D11 → D12 → D02 akışı, Türkçe arama ve öğretmenler arası veri ayrımı doğrulandı. Migration ve özel veri erişimi için [bağımsız inceleme ve QA](AI_WORKFLOW.md) raporları alındı. D65 ertelendi.

**Kapanış sonrası takip**

- [ ] Canlı Figma erişimi olan ortamda D11, D12 ve D02'yi [açık ve koyu tema referanslarıyla](design/FIGMA.md) bağımsız karşılaştır. [Onaylı uyarlamaları](design/DESIGN.md) dikkate al.
- [ ] iOS'ta sentetik hesapla giriş ve öğrenci kaydı sonrasında uygulama sürecini sonlandırıp yeniden aç. Yeni süreçte oturumun ve öğrenci listesinin geri geldiğini doğrula. Android'de bu kontrol geçti.

## DD-05 · Öğrenci ve veli davet sistemi

**DONE** · 22 Aralık 2026. Kullanıcı onayıyla kapatıldı. [Teknik plan](DD-05-TEKNIK-PLAN.md) ve [kapanış kaydı](STATUS.md). DD-03'ten devreden öğretmen rolü yükseltme girişimi ve DD-04 alan ayrımı için olumsuz testler eklendi. Hedef e-posta, 24 saatlik kod, bağlantı sınırları ve iptal [karar 26](DECISIONS.md) ile onaylandı. Claude Code fark incelemesinde D1–D3 kapandı. Claude Code 20C, Y1 ve geri dönüş notunu kapattı. Antigravity 21 aynı sürümde işlevsel kabul engeli bildirmedi. Aşağıdaki üç takip maddesi açık kaldı. Codex'in yerel kontrolleri önce tamamlaması yönündeki özel talimat yalnız DD-05 için geçerliydi.

### DD-05 takip maddeleri

- [ ] D08 ve D13 için iki temayı canlı Figma ile bağımsız karşılaştır. [Tasarım uyarlamalarını](design/DESIGN.md) dikkate al.
- [ ] Android'de 504 sonrası klavye kapanırken hızlı sistem geri hareketini tekrar dene. Klavye kapalıyken geçiş doğrulandı. İlk kesintinin nedeni açık.
- [ ] T1 kapsamında bir sonraki D08 değişikliğinde kabul beklerken iki geri yolunu, D08 oturum sonunu, mevcut veli rolüyle belirsiz kabulü ve oturumsuz sistem geri hareketini kalıcı widget testlerine ekle. [Geçici doğrulama sonuçları](STATUS.md) 4/4.

## DD-06 · Takvim ve ders akışı

[Karar 28 ve seri ayrımı](DECISIONS.md) ile [teknik plan](DD-06-TEKNIK-PLAN.md) uygulandı. “Bu ve sonrası” ile taşınan dersler kendi serisine geçer. Eski ve yeni seri bağımsız düzenlenir. Kullanıcı 23 Aralık 2026’da aşağıdaki takip maddelerini açık tutarak [işlevsel kapanışı](STATUS.md#dd-06--kapanış-kaydı--23-aralık-2026) onayladı.

### DD-06 takip maddeleri

22C incelemesinden kalan üç düşük öncelikli risk için Antigravity 23’te cihaz senaryoları tamamlanamadı. [QA kaydında](STATUS.md#dd-06--antigravity-23-bağımsız-qa--23-aralık-2026) otomatik testler ve ortam engelleri ayrı gösterildi.

- [ ] **C2** · Veli ders detayını elle yenilerken uygulamayı arka plana alın ve öğretmen hesabından paylaşımı geri çekin. İlk istek sürerken geri dönün. İstek bağlantı hatasıyla bittiğinde eski not ve ek gizli kalmalı. Geciken ek yanıtı ayrı bir testte doğrulandı.
- [x] **C2 sunucu erişimi** · Antigravity 23’te paylaşım geri alınınca veliye 0 not döndü, doğrudan ek isteği 404 aldı. Öğrenciye yeniden paylaşılınca veli erişimi kapalı kaldı.
- [ ] **C1** · Android’de çevrim dışı hata ekranında sistem geri tuşunun alttaki not veya ders sonu taslağını kapatıp kapatmadığını sınayın.
- [ ] **C3** · Açık tarih penceresinde yenileme tamamlanmadan seçilen günün ilk seçimde uygulanıp uygulanmadığını sınayın.

Diğer takip maddeleri

- [ ] [D18 tarayıcı bağlantısından](design/FIGMA.md) D17–D28 için iki temayı cihaz görünümüyle bağımsız karşılaştır.
- [ ] D25’te işletim sisteminin galerisinden görsel seçip nota eklemeyi cihazda doğrula.
- [ ] Aktif ders sırasında cihazı uykuya alıp geri dönünce sayacın doğru süreyi gösterdiğini doğrula.
- [ ] Android'de arama sonrası öğrenci profiline geçişte “Üçgenler” hedefinin bulunamadığı tekil sonucu izle. Arama, klavye ve profil geçişlerini ayrı gözlemle.
- [ ] Geçmiş saatli talepleri ve bekleyen talep sayısı sınırını ürün sahibiyle netleştir. Bekleyenlerin sayfalanmasını ve seri çakışmasının tarihini göstermeyi değerlendir.

## DD-07 · Gruplar, yoklama ve ödevler

[Karar 29](DECISIONS.md) ve [teknik plan](DD-07-TEKNIK-PLAN.md) doğrultusunda D14–D16 ve D29–D34 öğretmen akışı geliştirildi. Üye değişikliği önceki kayıtları etkilemez. Ders sonu ödevi seçilen katılımcılara atanabilir. 23 Aralık 2026'da kullanıcı onayıyla [işlevsel olarak kapatıldı](STATUS.md#dd-07--kapanış-kaydı--23-aralık-2026).

### DD-07 takip maddeleri

[Antigravity 26](STATUS.md#dd-07--antigravity-26-bağımsız-inceleme-ve-qa--23-aralık-2026) sırasında denenemeyen kontroller. İlk olarak galeri seçimi önerilir.

- [ ] İşletim sisteminin galerisinden görsel seçip DD-07 görsel ekleme akışını iOS ve Android'de doğrula.
- [ ] Android'de çevrim dışıyken sistem geri tuşunun yoklama ve ödev taslağına etkisini sına.
- [ ] İki ayrı cihazdan aynı anda yoklama ve teslim gönder. Tek sonuç oluşmalı, diğer cihaz çakışmayı göstermeli.
- [ ] D14–D16 ve D29–D34 ekranlarını iki temada [canlı Figma](design/FIGMA.md) ile bağımsız karşılaştır.

## DD-08 · Öğrenci ve veli deneyimi

[Karar 32](DECISIONS.md) ve [teknik plan](DD-08-TEKNIK-PLAN.md) doğrultusunda geliştirildi. 24 Aralık 2026'da kullanıcı onayıyla [işlevsel olarak kapatıldı](STATUS.md#dd-08--kapanış-kaydı--24-aralık-2026).

- [x] Antigravity bağımsız kod incelemesi.
- [x] Antigravity e2e, regresyon ve cihaz doğrulaması.
- [x] Antigravity M1 ve L1 düzeltme incelemesi.

### DD-08 takip maddeleri

Ortam engeli nedeniyle denenemeyen kontroller. İlk olarak galeri seçimi önerilir.

- [ ] DD-08 ekranlarını iki temada [canlı Figma](design/FIGMA.md) ile karşılaştır.
- [ ] İşletim sisteminin galerisinden görsel seçip ödev teslimini iOS ve Android'de dene. Çalışma planını, taslak açıkken arka plana alıp dönmeyi ve Android geri tuşunu da cihazda elle kontrol et.

## DD-08A · Odak, yanlış defteri, denemeler ve rozetler

[Karar 33](DECISIONS.md) ve [teknik plan](DD-08A-TEKNIK-PLAN.md) doğrultusunda geliştirildi. 24 Aralık 2026'da [işlevsel olarak kapatıldı](STATUS.md#dd-08a--kapanış-kaydı--24-aralık-2026).

- [x] Antigravity bağımsız kod incelemesi.
- [x] Antigravity e2e, regresyon ve iOS doğrulaması.
- [x] Antigravity düzeltme incelemesi.

### DD-08A takip maddeleri

- [ ] Android cihazda odak sayacını, arka plandan dönüşü ve sistem geri tuşunu dene.
- [ ] İşletim sisteminin galerisinden görsel seçip yanlış defterine soru ekle.
- [ ] D46, D48–D52, D75 ve D76'yı iki temada [canlı Figma](design/FIGMA.md) ile karşılaştır.

## DD-09 · Gelir, gider, tahsilat ve paketler

[Karar 35](DECISIONS.md) ve [teknik plan](DD-09-TEKNIK-PLAN.md) doğrultusunda geliştirildi. 24 Aralık 2026'da [işlevsel olarak kapatıldı](STATUS.md#dd-09--kapanış-kaydı--24-aralık-2026).

- [x] Sunucu, mobil ve otomatik testler.
- [x] Antigravity bağımsız kod incelemesi.
- [x] Antigravity e2e, regresyon ve iOS doğrulaması.
- [x] Antigravity düzeltme ve Figma uyarlaması incelemesi.

### DD-09 takip maddeleri

- [ ] Gidere fiş veya fatura görseli ekle.
- [ ] Aylık gelir ve gider raporunu (D40) Excel ve PDF olarak dışa aktar. Öğrenci bazında ödeme dökümü DD-10C ile eklendi.
- [ ] iOS cihazda finans ekranlarını elle dolaş.
- [ ] Android cihazda finans ekranlarını, gider saklamayı ve sistem geri tuşunu dene.

## DD-10A · Bildirimler ve hatırlatmalar

[Karar 36](DECISIONS.md) ve [teknik plan](DD-10A-TEKNIK-PLAN.md) doğrultusunda geliştirildi. 24 Aralık 2026'da [işlevsel olarak kapatıldı](STATUS.md#dd-10a--kapanış-kaydı--24-aralık-2026). DD-10'un diğer alt görevleri öneri olarak kalır.

- [x] Sunucu, mobil ve otomatik testler.
- [x] Antigravity bağımsız kod incelemesi.
- [x] Antigravity e2e, regresyon ve cihaz doğrulaması.
- [x] Antigravity düzeltme incelemesi ve Android'de elle bildirim turu.

### DD-10A takip maddeleri

- [ ] iOS cihazda izin penceresini, arka planda hatırlatmayı ve çıkış sonrasını elle dene.
- [ ] Fiziksel Android cihazda uyku ve yeniden başlatma sonrası hatırlatmayı dene.
- [ ] Yayından önce Android kesin alarm izninin mağaza beyanını değerlendir.
- [ ] Anlık gönderim, ders iptali ve saat değişikliği haberleri için ürün kararı al.

## DD-10C · Gelişim raporu ve dosyalar

[Karar 37](DECISIONS.md) ve [teknik plan](DD-10C-TEKNIK-PLAN.md) doğrultusunda geliştirildi. 24 Aralık 2026'da [işlevsel olarak kapatıldı](STATUS.md#dd-10c--kapanış-kaydı--24-aralık-2026).

- [x] Sunucu, mobil ve otomatik testler.
- [x] Antigravity bağımsız kod incelemesi, e2e ve regresyon testleri.
- [x] L1 ve L2 düzeltmelerinin bağımsız kontrolü.
- [x] Android'de sunucuya bağlı elle tur ve kaydedilen dosyaların kontrolü.

### DD-10C takip maddeleri

- [ ] iOS'ta dosya kaydetme ve vazgeçmeyi `integration_test/save_dialog_test.dart` ile doğrula. Yayından önce gerekli.
- [ ] Dosya kaydetmeyi gerçek telefonda, dökümü Microsoft Excel'de dene.
- [ ] Gerekirse PDF'e Yunan ve diğer alfabeler için ek yazı tipi ekle.

## DD-10B · Ders Defteri Plus üyeliği

[Karar 38](DECISIONS.md) ve [teknik plan](DD-10B-TEKNIK-PLAN.md) doğrultusunda geliştirildi. 24 Aralık 2026'da [işlevsel olarak kapatıldı](STATUS.md#dd-10b--bağımsız-kontrol-ve-düzeltme--24-aralık-2026).

- [x] Sunucu, mobil ve otomatik testler.
- [x] Antigravity bağımsız kod incelemesi, e2e ve regresyon testleri.
- [x] iOS simülatöründe sunucuya bağlı tur.

### DD-10B takip maddeleri

- [ ] Mağaza kimlikleri, ürünler, fiyatlar ve servis seçiminden sonra satın alma ve geri yüklemeyi ayrı görevde bağla.
- [ ] D10 turunu Android'de ve gerçek telefonda dene.
- [x] DD-10J'de akıllı özeti Plus üyeliğine bağla.

## DD-10J · Akıllı özet

[Karar 39](DECISIONS.md) ve [teknik plan](DD-10J-TEKNIK-PLAN.md) doğrultusunda geliştirildi. 24 Aralık 2026'da [işlevsel olarak kapatıldı](STATUS.md#dd-10j--bağımsız-kontrol-ve-düzeltme--24-aralık-2026).

- [x] Sunucu, mobil ve otomatik testler.
- [x] Antigravity bağımsız kod incelemesi, e2e ve regresyon testleri.
- [x] iOS simülatöründe sunucuya bağlı tur.

### DD-10J takip maddeleri

- [ ] D77 turunu Android'de ve gerçek telefonda dene.
- [ ] Ürün sahibi yapay zekâ hizmetini ve modelini seçince taslak üretimini ve ses kaydını aynı ayrı görevde yap. Mikrofon izni, ses saklama kuralı ve metne dönüştürme hizmeti o görevde kararlaştırılır.
- [ ] Paylaşılan özet için bildirim gerekip gerekmediğine karar ver.

## DD-10H · Mesajlar

[Karar 40](DECISIONS.md) ve [teknik plan](DD-10H-TEKNIK-PLAN.md) doğrultusunda geliştirildi. 24 Aralık 2026'da [işlevsel olarak kapatıldı](STATUS.md#dd-10h--bağımsız-kontrol-ve-düzeltme--24-aralık-2026).

- [x] Sunucu, mobil ve otomatik testler.
- [x] Antigravity bağımsız kod incelemesi, e2e ve regresyon testleri.
- [x] iOS simülatöründe sunucuya bağlı tur.
- [x] Düzeltmelerin bağımsız kontrolü.

### DD-10H takip maddeleri

- [ ] Grup sohbeti ayrı görevdir. Öğrencilerin birbirinin adını ve mesajını görmesi ayrı ürün kararı gerektirir.
- [ ] Anlık bildirim servisi seçilince yeni mesajı ve ayar seçeneğini ekle.
- [ ] Kaldırılan bağlantıların mesajları için saklama süresini gerçek veriden önce belirle.
- [ ] D61 ve D62 turunu Android'de ve gerçek telefonda, galeriden seçilen fotoğrafla dene.

## DD-10I · Takvim ve ana ekran aracı

[Karar 41](DECISIONS.md) ve [teknik plan](DD-10I-TEKNIK-PLAN.md) doğrultusunda geliştirildi. 25 Aralık 2026'da [işlevsel olarak kapatıldı](STATUS.md#dd-10i--bağımsız-kontrol-ve-düzeltme--25-aralık-2026).

- [x] Sunucu, mobil, yerel araçlar ve otomatik testler.
- [x] Antigravity bağımsız kod incelemesi, e2e ve regresyon testleri.
- [x] Düzeltmelerin bağımsız kontrolü.

### DD-10I takip maddeleri

- [ ] Sunucuya bağlı cihaz turu: üç rol, rol değişimi, çıkış, uçak modunda ad gizleme. Ders başlayınca aracın kendiliğinden değiştiğini de gör.
- [ ] Çevrim dışı kullanım. Çocuk bilgisinin telefonda saklanması ayrı ürün kararı gerektirir.
- [ ] Gerçek iPhone'da uygulama grubu kaydı ve gerçek Google hesabıyla takvim denemesi.

## DD-10D · Yönetim paneli

[Karar 42](DECISIONS.md) ve [teknik plan](DD-10D-TEKNIK-PLAN.md) doğrultusunda geliştirildi. 26 Aralık 2026'da [işlevsel olarak kapatıldı](STATUS.md#dd-10d--bağımsız-kontrol--26-aralık-2026).

- [x] Sunucu, Next.js paneli, mobilde hediye üyelik ve otomatik testler.
- [x] Antigravity bağımsız kod incelemesi, e2e ve regresyon testleri.

### DD-10D takip maddeleri

- [ ] Paneli Safari veya Firefox'ta, ekran okuyucuyla ve gerçek doğrulama uygulamasıyla dene.
- [ ] Destek talepleri ve özellik bayrakları. Kapsamı ürün sahibi belirler.
- [ ] Yayından önce panelin erişim sınırını ve HTTPS'i belirle (DD-10E). Doğrulama anahtarı DD-10F'de şifrelendi.

## DD-10F · Operasyon

[Karar 43](DECISIONS.md) ve [teknik plan](DD-10F-TEKNIK-PLAN.md) doğrultusunda geliştirildi. 26 Aralık 2026'da [işlevsel olarak kapatıldı](STATUS.md#dd-10f--bağımsız-kontrol--26-aralık-2026).

- [x] Şifreli yedek, izole ortama geri yükleme, karşılaştırma, 30 günlük saklama ve otomatik testler.
- [x] Yönetici doğrulama anahtarının şifrelenmesi.
- [x] Antigravity bağımsız kod incelemesi ve QA.

### DD-10F takip maddeleri

- [ ] Barındırma seçilince günlük zamanlayıcıyı, hata uyarısını ve yedeğin ayrı bir yere kopyalanmasını kur.
- [ ] Canlı geri yükleme adımlarını yaz: oturumları kapatma ve yedekten sonraki silme, iptal ve dondurmaları yeniden uygulama.
- [ ] Prisma komut satırı aracının getirdiği `mysql2` açığını (GHSA-f763-mv98-7rv9) düzelten uyumlu sürüm çıkınca güncelle.

## DD-10E · Yayın ve imzalama

[Karar 44](DECISIONS.md) ve [yayın rehberi](RELEASE.md) doğrultusunda geliştirildi. 26 Aralık 2026'da [işlevsel olarak kapatıldı](STATUS.md#dd-10e--bağımsız-kontrol--26-aralık-2026), kalıcı imza ertelendi.

- [x] Kalıcı kimlik, görünen ad, debug anahtarından ayrılan Android yayını, iOS gizlilik dosyası.
- [x] İki platformda imzasız yayın derlemesi.
- [x] Antigravity bağımsız kod incelemesi ve QA.

### DD-10E takip maddeleri

- [ ] Ürün sahibi hazır olunca Apple kaydı, kalıcı Android anahtarı ve imzalı derlemeler. Simge ve kalıcı ad.
- [ ] Ana ekran aracını yeni kimlikle iki platformda ana ekrana ekleyip gör. DD-10G'de disk dolduğu için denenemedi.
- [ ] Barındırma seçilince HTTPS adresi ve panelin erişim sınırı.
- [ ] `home_widget` eski Kotlin Gradle eklentisini kullanıyor. Flutter'ın ileriki sürümü derlemeyi reddetmeden güncelle.

## DD-10G · Regresyon

26 Aralık 2026'da [işlevsel olarak kapatıldı](STATUS.md#dd-10g--bağımsız-kontrol--26-aralık-2026). [Geliştirme sonuçları](STATUS.md#dd-10g--geliştirme-kaydı--26-aralık-2026).

- [x] Giriş, öğrenci oluşturma, ders tamamlama ve yetkisiz erişim iOS simülatöründe ve Android emülatöründe.
- [x] Bütün sunucu, panel ve mobil otomatik testler. Açık kritik hata yok.
- [x] Antigravity bağımsız kod incelemesi ve QA.

### DD-10G takip maddeleri

- [x] iOS'ta uygulama silinip yeniden kurulunca eski oturum açılmaz ([karar 45](DECISIONS.md)). [Bağımsız kontrol](STATUS.md#ios-oturum-düzeltmesi--bağımsız-kontrol--26-aralık-2026) geçti.
- [ ] iPhone'da gider ekle, uygulamayı silip yeniden kur ve aynı hesapla girince giderin durduğunu elle gör.
- [ ] Gerçek uygulamada elle tur ve iOS'ta dosya kaydetme penceresi.
- [ ] Simge, ad, imza ve barındırma tamamlanınca yayın adayında dört senaryoyu gerçek telefonda tekrarla.

## Ekran sahipliği ve ölçülebilir kabul

[Yerel ekran listesi](design/screens.json) ile [tema bağlantıları](design/FIGMA.md) ad ve kod kaynağıdır. Aşağıdaki **plan önerisi** her kodu tek satırda gösterir. Ekran atanması uygulandığı anlamına gelmez.

- **Kesin düzeltme** D08 için DD-03 yalnız yönlendirme yapar. Davetin gerçek sahibi DD-05'tir.
- **Mevcut kapsam** [Karar 32](DECISIONS.md) ile DD-08'in ekranları kesinleşti. D46, D48–D52, D75 ve D76 DD-08A'ya, D56 DD-09'a taşındı. Veli erişim sınırı korunur.
- **Yeni atama önerileri** Önceden açıkta olan D10 ve D59–D82 aşağıdaki satırlara eklendi. DD-10 alt görevleri öneridir. Mevcut görevlerdeki ek ekranlar da onaylanmadan kapsamı genişletmez.

| Görev | Ekranlar | Asgari kabul |
|---|---|---|
| DD-02 | D01 Öğretmenin günü, D59 Görünüm | İki temada yükleniyor, dolu, boş ve hata görünümleri taşmaz. Yeniden deneme başarıya döner. D59 önerisinde tema seçimi D01’e yansır. |
| DD-03 | D05 Hoş geldin, D06 Giriş yap, D07 Rol seçimi, D09 Hesabım, D01 profil simgesi | NestJS'te kayıt, giriş ve çıkış doğrulanır. Migration çalışır. E-posta doğrulanır, şifre yenilenir, öğretmen tek bir özel alan açabilir. Tek hesap öğretmen, öğrenci ve veli rollerini birlikte taşıyabilir. Hesaplar otomatik birleşmez. Tek rol otomatik seçilir, çoklu rolde yalnız bağlı roller seçilebilir. Aynı role bağlı birden fazla alan varsa kullanıcı seçim ve geçiş yapabilir. Yetkisiz geçiş reddedilir. Rolü olmayan kullanıcı alan açma veya davet seçeneklerini görür. Davet yönlendirmesi kayıt oluşturmaz. Öğretmen D01'den D09'a geçer. Öğrenci ve veli geçici olarak D09'da başlar. D09'dan rol ve alan değişimi ile çıkış çalışır. Geçerli oturum yeniden açılışta korunur. Normal çıkış tek cihazı, şifre yenileme tüm cihazları etkiler. |
| DD-04 | D02 Öğrenci profili, D11 Öğrencilerim, D12 Yeni öğrenci | [Karar 24 ve 25](DECISIONS.md) ile hesapsız öğrenci oluşturulur, listelenir, aranır ve yeniden açılır. “isik” araması “Işık” kaydını özgün yazımıyla getirir. İkinci öğretmen erişemez. D65 arşiv ertelendi, yeni görev numarası belirlenmedi. |
| DD-05 | D08 Davetle katıl, D13 Davetler | Öğrenci ve veli davetleri ayrı çalışır. Davet yalnız hedef rolü bağlar. Yalnız hedef adresi doğrulayan hesap 24 saat içinde bir kez katılır. İptal edilmiş, yenilenmiş, süresi geçmiş veya kullanılmış kod reddedilir. Tek öğrenci ve çoklu veli sınırları korunur. Bağlantı kaldırıldığında yalnız ilgili erişim sonlanır. Bağlantısız kullanıcı çocuğu göremez. |
| DD-06 | D17 Takvim, D18 Yeni ders, D19 Ders tekrarı, D20 Müsait saatler, D21 Ders talepleri, D22 Saat önerisi gönder, D23 Ders detayı, D24 Aktif ders, D25 Yeni not, D26 Ders sonu, D27 Konu takibi, D28 Ders özeti · Karar 28 ile durum, görünürlük ve gün sonu mevcut ekranlara dahil | Planlanan ders öğrenci programında görünür, başlatılır ve tamamlanır. Eş zamanlı tekrarlar tek sonuç verir. Özel not ve eki yalnız öğretmene açılır. Sonuçsuz geçmiş ders işlem bekler. |
| DD-07 | D14 Gruplarım, D15 Yeni grup, D16 Yoklama, D29 Ödev takibi, D30 Ödev ata, D31 Ödev kontrolü, D32 Kütüphane, D33 Şablonlar, D34 Öğrenci dosyası | Aynı gruptaki iki öğrencinin yoklaması ve ödev teslimi ayrı kaydedilir. Biri devamsızken diğerinin dersi ve teslimi korunur. Düzeltme yalnız ilgili öğrenciye yansır. |
| DD-08 | D03 Öğrencinin günü, D04 Veli özeti, D41 Derslerim, D42 Ders talebi, D43 Saat önerisini onayla, D44 Ödevlerim, D45 Ödev teslimi, D47 Gelişimim, D53 Çocuklarım, D54 Ders geçmişi, D55 Ödev durumu, D57 Haftalık rapor, D58 Gelişim raporu, D71 Konularım, D72 Ders ayrıntısı, D73 Talep gönderildi, D74 Çalışma planı, D79 İkinci çocuk | Öğretmenin saat önerisi öğrenci onayından sonra kesinleşir. Katılım ve gelişim bağlı çocukla sınırlıdır. Çocuk değişiminde önceki çocuğun verisi görünmez. |
| DD-08A | D46 Odaklan, D48 Yanlış defteri, D49 Soru ekle, D50 Denemelerim, D51 Yeni deneme, D52 Rozetler, D75 Odak süresi, D76 Odak oturumu | Ödeve bağlı bir odak oturumu yeniden gönderilse de bir kez kaydedilir. Yanlış soru, net ve rozet yalnız sahibine görünür. Süre başarıdan ayrı ölçülür. |
| DD-09 | D35 Gelir ve gider, D36 Ödeme takibi, D37 Tahsilat kaydı, D38 Gider ekle, D39 Ders paketi, D40 Raporlar, D56 Ödemeler, D68 Paket hareketleri, D69 Ücretlendirme | DD-06 öncesi saklama kararı uygulanır. Aynı ders iki paket düşümü yaratmaz. 100 birim borca 40 birim tahsilat sonrası bakiye 60 olur. Veli yalnız bağlı çocuğun ödeme durumunu görür, gideri göremez. |
| DD-10A | D60 Bildirimler, D64 Hatırlatmalar | Hatırlatma açıkken doğru alıcıya gider. Tercihi kapalı kullanıcıya veya ilgisiz hesaba gönderilmez. |
| DD-10B | D10 Üyelik | Abonelik durumunun değişmesi öğrencinin ders borcunu değiştirmez. Ders tahsilatı üyelik başlatmaz. |
| DD-10C | D70 Öğretmen gelişim raporu, D78 Rapor hazır, D80 Veli PDF özeti | Aynı veriyle öğretmen raporu ve veli PDF’i üretilir. Veli çıktısında başka çocuk, öğretmen gideri ve özel not bulunmaz. |
| DD-10H | D61 Mesajlar, D62 Sohbet | İki katılımcı konuşmayı açabilir. Üçüncü hesap konuşmayı okuyamaz veya mesaj gönderemez. |
| DD-10I | D63 Bağlantılar, D81 Ana ekran araçları | Takvim paylaşımı veya widget görünürlüğü kapatılınca ilgili yüzeyde gizlenen ders ayrıntıları görünmez. |
| DD-10J | D77 Akıllı özet | Öğretmen onayı öncesinde taslak öğrenciye veya veliye görünmez. Onay sonrası yalnız seçilen alıcı görebilir. |

### Önerilen sıra ve teknik sınırlar

- DD-02 önce D01 ile başlar. DashboardBloc, ThemeCubit, sahte repository ve ortak tema kullanılır. [Tasarım ölçütleri](design/DESIGN.md) uyarınca 390 × 844, dar ekran ve büyük yazıda iki tema denenir. BLoC ve widget testleri hatadan yeniden denemeyi kapsar. Gerçek API ve auth eklenmez.
- DD-03 API sözleşmesini, Prisma şemasını ve izole PostgreSQL test ortamını [yerel rehber](../BASLA.md) üzerinden doğrula. DD-04 ilk uçtan uca öğrenci akışıdır. DD-05 ayrı öğrenci ve veli davetlerini bu kayıtlarla eşler. [Mimari](ARCHITECTURE.md) veri modeli ve olumsuz erişim testlerini açıklar.
- DD-06 için [karar 28](DECISIONS.md) ve [teknik planı](DD-06-TEKNIK-PLAN.md) uygula. Aynı ve farklı işlem anahtarlarıyla tekrar, saat dilimi ve para hassasiyetini test et. DD-07 grup ve ödevi, DD-08 öğrenci ve veli erişimini, DD-09 finans işlemlerini genişletir.
- DD-10 yayın hazırlığı ve ek özellikleri kapsar. Önceki genel plandaki odak modu DD-08A'ya önerildi. Bildirim, abonelik, rapor, erişim ve cihaz kontrolleri bağımsız değerlendirilebilir.

### Mobil ekran kodu olmayan DD-10 önerileri

| Görev | İş | Asgari kabul |
|---|---|---|
| DD-10D | Next.js yönetim paneli | Yetkili hesap platform aboneliğini görür. Yönetici yetkisiyle öğretmenin özel notlarına, öğrenci bilgilerine veya öğretmenin kişisel finans kayıtlarına erişim panelde ve API'de engellenir. |
| DD-10E | Yayın ve imzalama | Onaylı kimliklerle iOS ve Android yayın derlemeleri alınır. Android release debug anahtarıyla imzalanmaz. |
| DD-10F | Operasyon | Sentetik veri yedeği izole ortama geri yüklenir. Kayıt sayıları ve örnek öğrenci–ders ilişkisi karşılaştırılır. |
| DD-10G | Regresyon | iOS ve Android’de giriş, öğrenci oluşturma, ders tamamlama ve yetkisiz erişim senaryolarının her biri için sonuç kaydedilir. Açık kritik hata kalmaz. |

## Yayın öncesi son QA · Sesli erişilebilirlik

[Karar 16](DECISIONS.md) uyarınca tüm geliştirmeler tamamlandığında yayın adayında ekran okuyucularla ana akışları doğrula. [DD-02 rehberinin](DD-02-MANUEL-QA.md) 3A ve 3B adımlarını o sürüme uyarlayarak aşağıdaki kontrolleri ayrı raporla.

- [ ] Fiziksel iPhone, cihaz dili İngilizce · VoiceOver ile Türkçe telaffuzu kontrol et (N1-a).
- [ ] Fiziksel iPhone, cihaz dili Türkçe · VoiceOver ile aynı akışı dinle.
- [ ] Android · TalkBack ile aynı akışı dinle, cihaz dilini kaydet.

D01'de “Bugünkü program” ve ders sayısı tek odakta Türkçe ve tekrarsız okunmalı. Sürümü, cihazı, duyulan ifadeyi ve varsa bulguları [STATUS](STATUS.md) içinde kaydet. Otomatik testler sesli dinleme kanıtı sağlamaz.

## Doğrulama düzeni

Normal yerel testte dışlanan derleme, önbellek ve geçici çıktılara izin ver. Tam salt okunur incelemede yazma. SDK yoksa veya test gövdesi başlayamadıysa engeli kaydet. Çalışmayan kontrolü başarılı ya da uygulama assertion hatası sayma. Backend için önce `apps/backend/package.json` ve kilidi oku. Üretim veritabanında test çalıştırma. Sentetik veri kullan.
