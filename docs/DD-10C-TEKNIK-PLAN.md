# DD-10C · Öğretmen gelişim raporu ve veli PDF'i

[Karar 37](DECISIONS.md#dd-10c--karar-37--gelişim-raporu-ve-dosyalar--24-aralık-2026) ve [kabul](ROADMAP.md) uyarınca D70, D78 ve D80. Çocuk verisi, yetki ve finans dökümü içerdiği için kritik kapsam. Migration yok. Akıllı özet (DD-10J), gider dökümü ve uygulama içinden gönderim kapsam dışı.

## Sunucu

`GET /reports/students/{id}` yalnız öğretmene açıktır. [Rapor servisi](../apps/backend/src/reports/reports.service.ts) üç ayrı bölüm döndürür.

| Bölüm | İçerik | Dosyaya girer mi? |
|---|---|---|
| record | Bağlı velinin okuduğu kaydın aynısı. Dersler, katılım, konular, veliyle paylaşılan notlar, ödevler ve geri bildirim | Evet, PDF yalnız bunu kullanır |
| remarks | Ders sonu değerlendirmesi ve sonraki hedef | Hayır |
| focus | Şu an bağlı öğrenci hesabının aylara ve haftalara göre toplam odak süresi. Hesap yoksa boş | Hayır |

- **Tek kaynak** · Öğrenci, veli ve rapor görünümü [aynı okuma fonksiyonunu](../apps/backend/src/learning/record.ts) kullanır. Test, raporun `record` bölümünün veli yanıtına eşit olduğunu doğrular.
- **Odak** · Yalnız biten oturumların toplamı döner. Oturumlar, çalışma düzeni, günlük hedef, yanlış defteri, denemeler, rozetler ve plan öğrencide kalır. Haftalar D40'taki gibi ayın 1–7, 8–14, 15–21, 22–28 ve 29–31. günleridir, alanın saat dilimi kullanılır.

## Mobil

- **D70** · Öğrenci profilinden açılır. Ay seçilir, odak grafiği ve akademik özet önceki ayla karşılaştırılır. Değerlendirmeler yalnız ders ayrıntısında görünür. “Veli raporu” PDF'in içeriğini gösterir.
- **D78** · PDF veya Excel seçilir ve telefonun kaydetme penceresiyle saklanır.
- **D80** · Veli haftalık rapordan o haftanın PDF'ini hazırlar ve kaydeder.
- **PDF** · [Tek üretici](../apps/mobile/lib/features/reports/presentation/report_pdf.dart) iki rol için de yalnız velinin gördüğü dönem özetini alır. Dosya telefonda hazırlanır, sunucuda saklanmaz.
- **Excel** · [Döküm](../apps/mobile/lib/features/reports/presentation/ledger_sheet.dart) öğrencinin bütün geçerli borç, paket ve tahsilat hareketlerini içerir. İptal edilen kayıtlar ve giderler girmez.
- **Paketler** · `pdf`, `archive`, `flutter_file_dialog`. `excel` paketi `pdf` ile uyumsuz sürümler istediği için dosya doğrudan üretilir.

## Uygulama yorumları

Ürün sahibi değiştirebilir.

- Odak süresi PDF'e girmez, çünkü veli bu süreyi uygulamada da göremez.
- Teslim tarihi gelmemiş ödev, tamamlanana kadar orana katılmaz. Yüzdeler aşağı yuvarlanır.
- Alıştırma ve deneme sonuçları ayrı satırdadır.
- Öğretmen raporu aylık, veli özeti haftalıktır. Excel ayla sınırlı değildir.
- Öğrencinin odak ekranındaki “yalnızca sen görürsün” metni yeni karara göre değiştirildi.

## Sınırlar

- Odak haftaları alanın, ders ve ödev ayları telefonun saat dilimine göredir. Telefon başka saat dilimindeyse ay sınırındaki gece kayıtları farklı aya düşebilir.
- Kaydedilen dosya uygulamanın denetiminden çıkar. Bağlantı kaldırıldığında veya not geri alındığında eski kopya silinmez.
- PDF yazı tipi emoji, Yunan, Kiril ve Arap harflerini içermez. Emoji metinden çıkarılır, diğerleri boş kutu olarak görünür. Türkçe harfler ve √ π ∫ ² gibi işaretler desteklenir.
