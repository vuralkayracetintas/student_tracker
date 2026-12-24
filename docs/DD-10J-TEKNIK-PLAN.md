# DD-10J · Akıllı özet

[Karar 39](DECISIONS.md#dd-10j--karar-39--akıllı-özet--24-aralık-2026) ve [kabul](ROADMAP.md) uyarınca D77. Çocuk verisi ve paylaşım yetkisi içerdiği için kritik kapsam. Yapay zekâ isteği, ses kaydı ve bildirim kapsam dışıdır.

## Sunucu

- **Kayıt** · [LessonSummary](../apps/backend/prisma/schema.prisma) ders başına tek satırdır: değerlendirme, önerilen çalışma, görünürlük, sürüm. `private` taslak demektir. Migration `202612240005_dd10j`. Grup dersinde her öğrencinin ders kaydı ayrı olduğu için özeti de ayrıdır.
- **Okuma** · `GET /lessons/{id}/summary` yalnız öğretmene ve yalnız tamamlanan derste açıktır. Kayıt yoksa ders sonu değerlendirmesi ve hedefle dolu bir ilk taslak döner. Okumak kayıt oluşturmaz.
- **Yazma** · `POST` aynı yolda üç işlem alır.

| İşlem | Etki | Plus |
|---|---|---|
| draft | Metni taslak olarak saklar | Gerekir |
| share | Ekranda görünen metni ve seçilen alıcıyı birlikte onaylar | Gerekir |
| revoke | Özeti yeniden taslağa çevirir | Gerekmez |

- **Onay sınırı** · Paylaşılan metin değiştirilemez, önce paylaşım geri alınır. Böylece her değişiklik yeniden onay ister. Eski sürümle gelen istek 409, üyeliği olmayan 409 `PLUS_REQUIRED` alır.
- **Alıcı** · Özet, bağlı öğrenci veya velinin `GET /lessons/{id}` yanıtına yalnız o rol seçildiyse eklenir. Bağlantı kaldırılınca ders de özet de kapanır. Üyeliğin bitmesi paylaşılmış özeti gizlemez.

## Mobil

- Öğretmen D77'yi tamamlanan dersin özetinden açar. Alıcı önceden seçili gelmez, seçilmeden ve metin olmadan onay düğmesi kapalıdır.
- Düzenlenen metin taslak olarak hemen kaydedilir. Bağlantı kesilirse metin ekranda kalır, tekrar deneme aynı işlem anahtarını kullanır.
- Öğrenci ve veli özeti ders ayrıntısında “Öğretmenin özeti” başlığıyla görür.

## Yapay zekâ nereye eklenecek?

[Özet servisindeki](../apps/backend/src/summaries/summaries.service.ts) `firstDraft` yerine geçer. Onay, alıcı ve görünürlük kuralları değişmez. Öncesinde hizmet ve model seçimi, gönderilecek alanlar, veli bilgilendirmesi, kullanım sınırı ve maliyet kararı gerekir.

## Uygulama yorumları ve sınırlar

Ürün sahibi değiştirebilir.

- Satın alma kapalı olduğundan özelliği bugün yalnız veritabanında üyeliği bulunan hesap kullanabilir.
- Paylaşınca bildirim gitmez. Özet haftalık rapora ve PDF'e girmez.
- Ders sonradan düzeltilirse kayıtlı taslak ve paylaşılan metin değişmez.
- Devamsızlıkla kapanan ders için de özet yazılabilir.
