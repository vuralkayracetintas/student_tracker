# DD-08 · Öğrenci ve veli deneyimi

[Karar 32](DECISIONS.md#dd-08--karar-32--öğrenci-ve-veli-deneyimi--23-aralık-2026) ve [kabul](ROADMAP.md) uyarınca kritik kapsam. Çocuk verisine erişim ve migration içerir. Odak, yanlış defteri, denemeler ve rozetler DD-08A'da, D56 DD-09'da. Harici depolama, bildirim ve gerçek çocuk bilgisi yok.

## Sunucu

Yeni [learning modülü](../apps/backend/src/learning/learning.service.ts) `/api/v1/learning` altındadır. Yetki DD-06'daki ortak denetimi kullanır: oturum, seçili alan ve rol, kabul edilmiş ve kaldırılmamış davet. Bağlı olmayan kayıt 404, uygun olmayan rol 403 alır. Yazmalar alan kilidi ve işlem anahtarıyla yürür. [Sözleşme](../apps/backend/src/learning/openapi.ts).

| İşlem | Rol | Davranış |
|---|---|---|
| GET /learning | Öğrenci, veli | Seçili alanda bağlı kayıtlar. |
| GET /learning/students/{id} | Öğrenci, veli | Tek kaydın dersleri, paylaşılan notları ve ödevleri. Açık talepler ve çalışma planı yalnız öğrenciye döner. |
| POST /learning/homework/{id} | Öğrenci | Not ve isteğe bağlı görselle teslim. Sürüm denetlenir. Kontrol bekleyen veya tamamlanan ödev 409 alır. |
| GET /learning/homework/{id}/resource | Öğrenci, veli | Ödeve eklenen kaynağın görseli. |
| GET /learning/homework/{id}/image/{version} | Öğrenci | Kendi teslim görseli. |
| POST /learning/plan, /learning/plan/{id} | Öğrenci | Plan maddesi ekle, işaretle veya sil. |
| GET /classroom/recipients/{id}/image/{version} | Öğretmen | Öğrencinin gönderdiği görsel. |

- **Hiç seçilmeyen alanlar** · Ücret, paket, değerlendirme, sonraki hedef, öğrenci kaydındaki hedef, özel notlar, grup adı ve üyeleri. E2E testi yanıtı katı şemayla karşılaştırır, belgelenmemiş alan testi düşürür.
- **Veri modeli** · `202612230002_dd08` WorkEntry'ye `fromStudent`, `text` ve `image` ekler. Veritabanı kısıtı bu içeriği yalnız öğrencinin tesliminde kabul eder. StudyItem hem kayda hem yazan hesaba bağlıdır. Aynı kayda sonradan bağlanan başka bir hesap önceki planı göremez.
- **Eşzamanlılık** · Öğrencinin uygulama teslimi ve öğretmenin elden teslimi [aynı geçişi](../apps/backend/src/classroom/work.ts) kullanır. Aynı anda gelen isteklerden biri kaydedilir.

## Mobil

[Learning özelliği](../apps/mobile/lib/features/learning/) LearningBloc ve tek repository kullanır. Çocuk değişince önceki veri hemen kaldırılır, geç gelen yanıt atılır. Başarısız yenilemede eski veri gösterilmez. Teslim veya plan formu açıkken ya da kayıt yanıt beklerken uygulamaya dönüş yenilemesi ertelenir, formdan çıkınca yapılır. Yanıtı kaybolan plan maddesi düzenlenirse yeni kayıttan önce plan yenilenip gösterilir. Rapor hesapları [domain katmanındadır](../apps/mobile/lib/features/learning/domain/learning.dart). Haftalar cihazın yerel saatiyle pazartesi başlar.

| Ekran | Yer |
|---|---|
| D03, D04 | Rolün ana sayfası. Alt menü hesap, program, ödev ve rapora gider. |
| D41, D42, D43, D72 | DD-06 takvimi, talep formu, talepler ve ders özeti yeniden kullanılır. D43'e ana sayfadaki saat önerisinden de gidilir. |
| D73 | Talep kaydedildikten sonra gösterilir. |
| D44, D45, D55 | Ödev listesi ve ayrıntısı. Teslim formu yalnız öğrencidedir. |
| D47, D58, D71 | Tüm dönemin katılımı, ödevleri, sonuçları, geri bildirimi ve konuları. |
| D53, D79 | Çocuk listesi ve üstteki seçim. |
| D54, D57 | Ders geçmişi ve hafta seçilebilen rapor. |
| D74 | Çalışma planı. |

## Uygulama yorumları

Ürün kararını tamamlayan teknik tercihler. Ürün sahibi değiştirebilir.

- Öğretmen bir kaynağı veya şablonu ödeve eklediğinde başlığı, metni, bağlantısı ve görseli o ödevin öğrencisine ve velisine açılır. Eklenmemiş kaynaklar ve öğrenci dosyası kapalı kalır.
- Teslim notu ve görseli öğrenci ile öğretmen arasındadır. Veli teslim durumunu, geri bildirimi ve sonuçları görür.
- Deneme türündeki ödevlerin sonuçları diğerlerinden ayrı toplanır. Yalnız tamamlanan son kontrol sayılır. Konu hedefi tanımlı olmadığından yüzde gösterilmez.
- Derse katılmayan öğrencinin konu listesine o dersin konusu eklenmez.

## Sınırlar

Bir kaydın bütün dersleri ve ödevleri tek okumada gelir. Görsel içerikleri dahil değildir. Uzun geçmişte sayfalama ayrıca değerlendirilmelidir (DD-07 M4 ile aynı sınır). Teslim geri çekilemez, öğretmen düzeltme istediğinde yeniden gönderilir. Figma MCP kotası dolu olduğundan canlı çerçeveler okunamadı. Ekranlar mevcut tema ve bileşenlerle yapıldı.
