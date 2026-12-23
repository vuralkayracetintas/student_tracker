# DD-06 · Takvim ve ders akışı

22 Aralık 2026 · Başlangıç `main` / `97366dc` · Kritik görev. [Durum](STATUS.md) · [Kabul ölçütleri](ROADMAP.md) · [Karar 28](DECISIONS.md)

## Kapsam ve karar sınırı

[D17–D28](design/FIGMA.md) öğretmenin bireysel ders akışını kapsar. Öğrencinin hesabı olmadan ders planlanabilir. DD-05 bağlantısı kurulduğunda öğrenci yalnız kendi programına erişir. D66, D67 ve D82 ayrı ekran olarak eklenmez. Durum, not görünürlüğü ve sonuçlanmamış derslerin bulunabilmesi her durumda kabul kapsamında.

[Karar 28](DECISIONS.md) ile beş seçim onaylandı. Ücretsiz iptal ve erteleme, tek etkili telafi, öğretmenin değiştirebildiği ücretsiz devamsızlık, net süre ve gerekçeli düzeltme uygulanır. Gider cihazda kalır. Bedel, paket ve tahsilat sunucu üzerinden eşitlenir.

DD-07 grup ve ödev yönetimini, DD-08 öğrenci ve veli ekranlarını, DD-09 finans yönetimini genişletir. Özel ders ücreti uygulamada tahsil edilmez. Öğretmen müfredat oluşturmaz.

## Uygulama sırası

1. **Program ve planlama** · NestJS ders modülünü mevcut oturum ve Prisma katmanına bağla. Ders, katılımcı ve öğrenci aynı alana ait olmalı. D17–D20 için tarih aralığı, müsaitlik, çakışma, ara, tatil ve tekrar düzenini sunucuda doğrula. Zamanı UTC anı ve serinin yerel saat dilimi ile sakla. Tek ders, bu ve sonrası, tüm seri değişikliklerinde tamamlanmış derslerin geçmişini koru.
2. **Talep ve öneri** · D21–D22 için bağlı öğrencinin talebi, öğretmen onayı ve alternatif saat önerisini ayır. Öneri ancak ilgili öğrencinin kabulüyle kesinleşir. Kabulde çakışmayı tekrar kontrol et. DD-08 ekranlarını beklemeden öğrenci tarafının sözleşmesini e2e ile doğrula.
3. **Ders yönetimi** · D23–D28 için planlandı, sürüyor, tamamlandı, ertelendi ve iptal edildi geçişlerini sunucu denetlesin. Duraklama ve devamı sunucu zamanıyla kaydet. Bitiş saati geçip sonuçlanmamış dersi işlem bekleyenler arasında göster. Zaman geçmesi tek başına ders sonucu üretmesin.
4. **İçerik ve erişim** · Konu, katılım, değerlendirme ve sonraki hedefi kaydet. Not varsayılan olarak özel. Öğrenci, veli ve ikisiyle paylaşım ayrı seçenekler. Notun ekini her okumada aynı kurala tabi tut. Liste, özet ve doğrudan dosya erişiminde aynı sınırı uygula.
5. **Sonuç ve tekrar** · Ders sonu verilerini, varsa onaylı paket veya ders bedeli etkisini ve bildirim niyetini tek veritabanı işleminde kaydet. İşlem anahtarını içerikle eşleştir. Ayrı anahtarlarla yarışan istekleri de veritabanında tek ders sonucu ile sınırla. Çelişen tekrar önceki sonucu değiştirmesin. Para için kayan nokta kullanma. [OpenAPI](../apps/backend/src/auth/openapi.ts) belgesini ve hata yanıtlarını eş zamanlı güncelle.
6. **Flutter** · `features/lessons` altında veri, alan modeli ve sunumu ayır. Ders akışı için BLoC, yerel seçimler için Cubit kullan. D01'deki örnek programın kimliği olmadığı için gerçek dersleri API üzerinden aç. D01 → D23 → D24 → D26 → D28 geçişlerini ve takvimden erişimi sınayarak ilerle. Rol veya alan değişiminde önceki dersleri temizle.

## Kabul kanıtı

| Senaryo | Beklenen sonuç |
|---|---|
| Hesapsız öğrenciye planlama, ardından davet kabulü | Bağlı öğrencinin programında aynı ders bir kez görünür. Başka öğrenciye ve öğretmene açılmaz. |
| Bağlantı kaldırma, aynı alanda ikinci çocuk bağlantısı açık | Kaldırılan çocuğun dersi, notu ve eki artık okunamaz. Diğer çocuğun erişimi sürer. |
| Dört görünürlük seçeneği, doğrudan ek isteği | Özel içeriğe yalnız öğretmen erişir. Paylaşılan içerikte rol ve ilgili öğrenci bağı birlikte doğrulanır. |
| Aynı veya farklı işlem anahtarları ile eş zamanlı bitirme, kayıp yanıt sonrası tekrar | Tek sonuç ve gerekiyorsa tek paket düşümü oluşur. Kısmi hata tüm işlemi geri alır. |
| Yerel gün sınırı, yaz saati geçişi, seri düzenleme, eş zamanlı rezervasyon | Yerel takvim günü ve saat korunur. Geçmiş kayıt değişmez ve çakışan iki ders kesinleşmez. |
| Duraklama, sonuçsuz geçmiş ders, düzeltme ve para hassasiyeti | Geçmiş ders kendiliğinden ücretlenmez. Net süre, bedel ve hak hareketleri sayısal örneklerle sınanır. |
| İki tema, 390 × 844, dar ekran ve büyük yazı | Türkçe metinler taşmaz. Yükleniyor, boş, dolu, hata ve yeniden deneme durumları çalışır. |

Yerel sentetik PostgreSQL ve Flutter kontrolleri için [kurulum](../BASLA.md) kullanılır. Yetki, çocuk verisi, migration ve eş zamanlı işlemler nedeniyle Codex testlerinden sonra aynı değişiklikler için Claude Code incelemesi ve ardından Antigravity QA zorunludur.

## Uygulama ve API

Bütün uçlar `/api/v1/lessons` altındadır. Kimlik, alan sahipliği ve üyelik her istekte yeniden denetlenir. Öğrenci ve veli için etkin alan, rol, kabul eden hesap ve iptal edilmemiş davet birlikte aranır. Öğrenci bağlantısı kaldırıldığında o hesabın açık talepleri de kapanır. D09'daki takvim bağlantısı bu dersleri gösterir. DD-08 ana ekranları bu çalışmaya dahil değildir.

| Yöntem ve yol | Davranış |
|---|---|
| GET / | `from` dahil, `until` hariç haftalık program. Yaz saati geçişinde istemci iki yerel pazartesinin UTC karşılığını yollar. Öğretmen ayrıca sonuçsuz geçmiş dersleri ve müsaitlik düzenini alır. |
| POST / ve POST /hours | Öğretmen tek ders veya seri planlar, haftalık aralığı, ara süresini ve tatilleri kaydeder. |
| POST /requests ve POST /requests/{id} | Öğrenci talep açar. Öğretmen kabul, ret veya alternatif saat gönderir. Öneriyi yalnız talep sahibi kabul veya reddedebilir. |
| GET /{id} ve POST /{id}/transition | Dersi açma, başlatma, duraklatma, devam, saat veya bedel değişimi, iptal, erteleme ve bağlı telafi. |
| POST /{id}/notes ve GET /{id}/notes/{noteId}/attachment | Varsayılan özel not. Ek, nota erişebilen hesaba ayrı istekle döner. Genel dosya bağlantısı üretilmez. |
| POST /{id}/complete ve POST /{id}/correct | Gerekçeli düzeltmeler yeni sürüm ekler. Eski kaydın ters tutarı ve yeni etki aynı işlemde saklanır. |

Yazma isteklerinde `key` UUID'dir. Alan kilidinden sonra oturum tekrar okunur. Aynı anahtar ve aynı içerik ilk yanıtı döndürür. Farklı içerik veya eski ders sürümü 409 üretir. Yeni anahtarlı eş zamanlı ikinci tamamlama da 409 döner. `LessonCommand` işlem kaydı bildirim niyetini taşır. Bildirim gönderimi DD-10 kapsamındadır.

## İnceleme sonrası davranış

- Yeni saat önermek öğretmene aittir. Bağlı öğrenciye yalnız kendi talebindeki öneriyi kabul veya reddetme izni verilir. Seri işlemi, açıkça seçilen ders ile kapsama giren gelecek planları etkiler. Başka bir geçmiş ders işlem beklemeye devam eder. Karar 28 eki gereği seri içindeki `reschedule` ve `following` işleminde seçili ders ile taşınan sonraki derslere aynı yeni `seriesId` verilir. Eski ve yeni seriyi düzenlemek diğerini etkilemez. Çakışmada tüm değişiklikler geri alınır.
- Bitişi geçmiş planlı ders doğrudan sonuçlandırılırken öğretmen net saniyeyi girer. Olağan aktif derste sadece sunucu sayacı geçerlidir. Sayaç, düzeltme sözleşmesindeki 86.400 saniye sınırını aşarsa otomatik bedel çıkmaz. Öğretmen net süreyi girer. Ücretsiz devamsızlıkta manuel süre gerekmez. Eksik süre için `DURATION_REQUIRED`, yetersiz paket için `PACKAGE_EMPTY` döner.
- D27, öğretmene aynı öğrencinin daha önce tamamlanmış son 10 dersindeki katılımlı ve konu girilmiş son sürümleri gösterir. Öğrenci ve veli yalnız kendi erişebildikleri dersin konusunu ve katılımını görür. Öğretmen değerlendirmesi ve sonraki hedefi bu hesaplara gönderilmez.
- `one_active_per_workspace` kısmi indeksi ve ücret denetimi migration SQL'inde tutulur. Yeni migration oluştururken bu korumaların kaldırılmadığını kontrol et. PostgreSQL 17 ve Prisma 7.10.1 ile dağıtım sonrası `prisma migrate diff --from-config-datasource --to-schema prisma/schema.prisma --script` boş sonuç verdi.

### Bölüm 22 incelemesinden sonra

- D01'de 401 oturumu kapatır. 403 üyeliği yeniden okur. Aynı alan hâlâ seçiliyse otomatik istek döngüsünü durdurur ve yeniden deneme ile çıkış sunar.
- Arka plandan dönüşte oturum doğrulanınca D01 yeni tarihle açılır. Takvim bugüne bakıyorsa gün değişimini izler. Öğretmenin açık dersi sunucudaki sayaçla yenilenir. Yerel not taslağı korunur. Takvimdeki “+” her seferinde formu açar.
- D20'de bitişte seçilen 00.00 gün sonudur. İstemci 24.00 gösterir ve sunucuya 1440 dakika yollar. D26'da öğretmen ücret türünü görür. Tamamlanmış paket dersinin düzeltmesi için hak yoksa önceki kayıt korunur.
- Mevcut `POST /{id}/transition` içinde `undoStart` eylemi yalnız aktif derste, `confirmed: true` ile geçerlidir. Duraklatılmış ders de aktiftir. Durum planlandı olur, sayaç sıfırlanır. Not ve ekler korunur. Başlatmayı geri almak ders sonucu oluşturmaz.
- Aynı uçta `noteVisibility` eylemi `noteId` ve `visibility` alır. Önce paylaşımı geri alarak `private` durumuna dönülür. Özel not yeniden `student`, `guardian` veya `both` ile paylaşılabilir. Yeni içerik veya dosya üretilmez. Önceden görüntülenmiş kopyalar geri çağrılamaz.
- İki eylem de yalnız alan sahibi öğretmene açıktır. Ders sürümü ve işlem anahtarı zorunludur. Sürüm artışı eş zamanlı değişiklikleri korur. Önceden başarılı bir işlemi aynı anahtarla tekrarlamak daha yeni görünürlük değişikliğini geri almaz.

### Bölüm 22A sonrası öne dönüş

- D01 ve takvim oturum denetimi başarısız olursa eski içeriği gizler. “Yeniden dene” hesabı tekrar doğrular. Ağ değişimini dinleyen yeni bir servis yoktur.
- Öğretmen formdayken gün değişirse taslağın tarihine dokunulmaz. Takvim önceki bugünü gösteriyorsa dönüşte yeni güne geçer. Başka bir gün seçildiyse seçim korunur.
- Açık ders yenilenirken onay penceresinden gelen ilk yazma aynı kimlik, sürüm ve işlem anahtarıyla yenileme sonrasına bırakılır. Ders artık erişilebilir değilse bekleyen işlem uygulanmaz. Sunucu eski sürümle gönderilen yazmayı reddeder.
- Oturum denetimi sırasında ders ekranı gizlenir. Hesap, alan ve rol aynı kaldığında öğrenci talebinin taslağı ve kayıp yanıtın tekrar anahtarı bellekte kalır. Öğrenci ve veli ders detayını yenilerken önceki not ve ekler temizlenir.

### Bölüm 22B sonrası doğrulama

- Oturum denetimi ve hata ekranı, durumu korunan ders görünümünden ayrı çizilir. Kullanıcı çevrim dışı kaldığında yeniden deneyebilir veya çıkış yapabilir.
- Kullanıcının takvimden yaptığı seçim, bekleyen otomatik gün değişiminin önüne geçer. Bu kural hafta isteği hata verdiğinde de geçerlidir.
- Öğrenci veya veli geri dönerken ek isteği sürse bile ders yeniden okunur. Eski istekten gelen dosya veya hata, yeni görünümü değiştiremez. Bu öncelik yazma işlemlerini kesmez.

## Teknik sınırlar

- DD-06 her ders için tek öğrenci tutar. D19, D18 içinde açılır. Seri 1–4 haftada bir, en fazla 52 ders olarak üretilir. Müsaitlik seçilen günlere ortak bir saat aralığı uygular. Çakışma ve ara denetimi planlama ve saat değişimi sırasında yapılır.
- Sunucu saatlik ücreti tam saniye ve kuruş cinsinden tek yuvarlamayla hesaplar. Örneğin 10.001 kuruş/saat ve 1.800 net saniye 5.001 kuruştur. Tamamlanmış dersi seri düzenlemesi değiştirmez. Bir derslik paket hareketi, yetersiz bakiye ve düzeltme e2e'de sentetik bakiye ile sınanır. Paket yükleme, tahsilat ve gider ekranları DD-09'a aittir.
- Talep onayından doğan ders ilk kayıtta ücretsizdir. Öğretmen ders tamamlanana kadar ders detayında ücret türünü seçebilir. Paket hakkı yetersizse tamamlama ve hareket birlikte geri alınır.
- D25, seçilen görseli en fazla 720 × 720 piksele küçültmeyi ister. 60.000 baytı aşan görseli kabul etmez. API'de ek en çok 80.000 karakter Base64 olarak saklanır. Yalnız sentetik veri kullanılır. Nesne depolama ve gerçek veri saklama politikası henüz seçilmedi.
- `DD_TEST_LESSONS=true` ile [cihaz kontrolü](../apps/mobile/integration_test/session_test.dart) çalıştırılır. [Yerel rehberdeki](../BASLA.md) davet hazırlığını kullan. Flutter komutuna `--dart-define=DD_TEST_LESSONS=true --dart-define=DD_STUDENT_INVITE=true` ekle.
