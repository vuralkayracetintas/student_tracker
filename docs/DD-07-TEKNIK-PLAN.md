# DD-07 · Gruplar, yoklama ve ödevler

[Karar 29](DECISIONS.md) ve [kabul](ROADMAP.md) uyarınca kritik kapsam. Öğrenci ve veli ekranları DD-08, finans yönetimi DD-09. Harici depolama, gerçek çocuk bilgisi ve bildirim yok.

1. NestJS ve Prisma ile öğretmen alanına bağlı grupları ve üyeleri kaydet. Üyeliği değiştirirken sürümü denetle. Ders veya ödev oluşturulduğunda o sürümün öğrenci kimliklerini ayrı kaydet.
2. DD-06 ders satırlarını ortak oturum kimliği ile ilişkilendir. Öğretmen takviminde tek satır, bağlı hesaplarda yalnız yetkili oldukları kişinin kaydı görünsün. Zamanlama, sayaç, telafi ve ilk yoklama birlikte, notlar, ücret değişiklikleri ve gerekçeli düzeltmeler kişi bazında çalışsın.
3. Ödev alıcılarının teslim ve kontrol geçmişlerini ayır. Sunucu teslim zamanını ve gecikmeyi belirlesin. Kütüphane ve öğrenci dosyasını yalnız öğretmen açabilsin. Şablon kullanımı yeni ödev oluştursun.
4. Flutter'da mevcut tema, oturum, ders BLoC'u ve öğretmen navigasyonuyla D14–D16 ve D29–D34'ü bağla. API sözleşmesini ve Türkçe metinleri güncelle.
5. İzole PostgreSQL üzerinde migration, eşzamanlı tekrar, alan ve bağlı hesap sınırı, iki kişilik ders ve teslim, düzeltme, paket geri alımı ve üyelik değişimini sına. İki temada 390 × 844 ve dar ekranda büyük yazıyla widget testleri çalıştır. Claude Code incelemesi ve ardından Antigravity QA zorunlu.

## Uygulama ve API

Tüm yollar `/api/v1` altındadır. [Sınıf sözleşmesi](../apps/backend/src/classroom/openapi.ts) ve [ders sözleşmesi](../apps/backend/src/lessons/openapi.ts) istek ve yanıtları tanımlar. Öğretmen alanı sunucu oturumundan belirlenir. Yazma öncesi alan kilitlenir ve üyelik ile sahiplik yeniden okunur. Aynı kullanıcı, alan ve işlem anahtarıyla tekrarda aynı sonuç kimliği döner. Farklı içerik 409 alır.

| İşlem | Davranış |
|---|---|
| GET /classroom | Öğretmene ait öğrenciler, gruplar, kaynak bilgileri ve kişi bazlı teslim geçmişi. Görsel içeriği dahil edilmez. |
| POST /classroom/groups, /classroom/groups/{id} | Yeni grup ve sürüm denetimli düzenleme. Aynı alandan 1–100 farklı öğrenci. Var olan katılım ve ödev satırları değiştirilmez. |
| POST /lessons | Tek öğrenci kimliği veya grup kimliği ve sürümü. Yeni dersler ortak ücret bilgisiyle oluşturulur. Ücret sonradan seçili katılımcıda değişebilir. |
| POST /lessons/{id}/attendance | Oturumdaki bütün katılımcı satırları ve sürümleri bir kez gönderilir. Tek zaman ölçümüyle ortak konu ve kişi bazlı katılım, devamsızlık ücreti, değerlendirme, hedef kaydedilir. Hata tüm işlemi geri alır. |
| POST /lessons/{id}/complete, /correct | Bireysel tamamlama ve gerekçeli kişi düzeltmesi. İlk tamamlamada veya yoklamada isteğe bağlı ödev aynı işlemde oluşturulur. Grup yoklamasında ödev alıcıları dersteki katılımcılardan seçilir. Düzeltme yeni ödev oluşturmaz. |
| POST /classroom/assignments | Bir kişiye veya güncel grup sürümüne ata. Metin, tür, son teslim anı ve varsa kaynak veya şablon. Öğrenciye özel kayıt kaynak olarak seçilemez. |
| POST /classroom/recipients/{id} | Elden teslim, düzeltme isteği, tekrar teslim ve kontrol sonucu. Teslim zamanı sunucuda belirlenir. Her değişiklik sürümlenir. Önceki denemeler korunur. |
| POST /classroom/materials, GET /classroom/materials/{id}/image | Öğretmen alanında metin, HTTPS bağlantısı ve en fazla 60.000 bayt JPEG veya PNG. Görsel ayrı ve yetki denetimli istekle döner. |

## Sınırlar ve doğrulama

- Takvimde tek temsilci görünür. Katılımcı bazındaki Lesson satırlarının saati, sayacı ve ana durumu birlikte yönetilir. Not ve görünürlük değişiklikleri, fiyat, paket, düzeltme ve teslimler kişiye aittir. Öğrenci ve veli yanıtlarına grup listesi, kontrol listesi veya ücret eklenmez.
- DD-07 öğretmen akışında dosya ve video türleri için açıklama ve bağlantı kullanılabilir. PDF veya video yükleme, dış depolama ve öğrenci tarafından uygulamadan teslim bu kapsamın dışındadır.
- Ders ekranları ve ödevler yerel saati gösterir. API teslim anını UTC alır. Gecikme, teslim beklenirken şimdiki zaman, teslim alındığında teslim anı ve ödevin son tarihi karşılaştırılarak hesaplanır.
- Öğretmen görünümü tüm metin ve teslim geçmişini tek okumada getirir. Büyük veri hacimleri için sayfalama ve sorgu maliyeti ayrıca doğrulanmalıdır. Görsel türü boyut ve başlangıç baytlarıyla denetlenir. Gerçek veri öncesi dosya doğrulaması ve saklama kararı açıktır.
- Testler için [yerel akış](../BASLA.md) ve [sürüm kaydı](STATUS.md) geçerlidir.
