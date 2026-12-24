# DD-10H · Mesajlar

[Karar 40](DECISIONS.md) ve [kabul](ROADMAP.md) uyarınca D61 ve D62. Çocukla yazışma ve fotoğraf içerdiği için kritik kapsam. Grup sohbeti, anlık bildirim, dosya ve ses kapsam dışıdır.

## Sunucu

- **Sohbet** · Kabul edilmiş ve kaldırılmamış her davet bir sohbettir, ayrı sohbet tablosu yoktur. Sohbetin iki ucu alanın öğretmeni ve daveti kabul eden hesaptır. Kuralın tek kaynağı [links.ts](../apps/backend/src/messages/links.ts).
- **Kayıt** · [Message](../apps/backend/prisma/schema.prisma) gönderen tarafı, metni, isteğe bağlı görseli ve artan sıra numarasını tutar. Okundu bilgisi davette iki sıra numarasıdır, yalnız ileri gider. Migration `202612240006_dd10h`.

| Uç | İş |
|---|---|
| `GET /messages` | Sohbetler, son mesaj ve okunmamış sayısı |
| `GET /messages/{id}?before=` | En yeni 50 mesaj veya verilenden öncekiler |
| `POST /messages/{id}` | Metin (en çok 1000 karakter) ve/veya tek görsel. Aynı anahtar ikinci mesaj oluşturmaz, kapanan sohbette iki tarafa da 404 döner. |
| `POST /messages/{id}/seen` | Okundu işareti |
| `POST /messages/{id}/{messageId}/withdraw` | Yalnız gönderenin mesajı. Metin ve görsel silinir, satır kalır. |
| `GET /messages/{id}/{messageId}/image` | Görsel, listelerde yalnız varlığı yazar |

- **Erişim** · Sohbetin tarafı olmayan hesap her uçta 404 alır, veli çocuğunun sohbetini açamaz. E-posta adresini yalnız öğretmen görür.
- **Bildirim** · Okunmamış sohbet başına tek satır, mesaj metni olmadan. Okununca kaybolur.

## Mobil

- D61'e hesap sayfasından, öğrenci ve veli ana ekranından ve öğretmenin öğrenci profilinden girilir. Bildirim doğrudan sohbeti açar, geri tuşu bildirimlere döner.
- Anlık gönderim olmadığından açık sohbet 6, liste 20 saniyede bir okunur. Uygulama arka plandayken durur, dönünce hemen okur.
- Gönderilemeyen metin alanda kalır. Aynı içeriğin yeniden gönderimi aynı anahtarı kullanır.
- Görsel dokununca indirilir. Geri çekilen mesajın açılmış görseli ekrandan ve bellekteki durumdan silinir.
- Görsel seçici [ortak bileşene](../apps/mobile/lib/design_system/picture_field.dart) taşındı, ödev ve yanlış defteri de onu kullanır.

## Uygulama yorumları ve sınırlar

Ürün sahibi değiştirebilir.

- Bağlantı kaldırılınca sohbet iki tarafta da kapanır, mesajlar sunucuda kalır. Yeni davet boş bir sohbet açar. Silme süresi açık saklama kararına bağlıdır.
- Aynı öğretmende iki çocuğu olan velinin iki ayrı sohbeti olur.
- Geri çekmede süre sınırı yoktur. Karşı taraf mesajı daha önce okumuş olabilir, ekran bunu söyler.
- Yoklama en yeni 50 mesajı yeniler. Karşı taraf daha eski bir mesajı geri çekerse açık ekrandaki yüklü kopya, sohbet yeniden açılınca silinir.
- “Görüldü” bilgisi karşı tarafa gösterilmez.
- Uygulama kapalıyken yeni mesaj haberi gelmez. Bildirim ayarlarında mesaj için ayrı seçenek yoktur.
- Geri çekilen içerik veritabanı yedeklerinden silinmez. Yedek saklama süresi canlı ortam kararıdır.
