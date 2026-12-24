# DD-10A · Bildirimler ve hatırlatmalar

[Karar 36](DECISIONS.md#dd-10a--karar-36--bildirimler-ve-hatırlatmalar--24-aralık-2026) ve [kabul](ROADMAP.md) uyarınca D60 ve D64. Çocuk verisi, yetki ve migration içerdiği için kritik kapsam. Anlık gönderim, mesaj bildirimi (DD-10H) ve e-posta kapsam dışı.

## Sunucu

[Bildirim modülü](../apps/backend/src/notifications/feed.ts) haberleri saklamaz. Her okumada mevcut kayıtlardan, o anki yetkiyle üretir. Bu yüzden kaldırılan bağlantı, iptal edilen ders veya geri alınan değerlendirme eski bir bildirimle görünmez.

| İşlem | Davranış |
|---|---|
| GET /notifications | Son 7 günün haberleri, tercihler ve telefonun kuracağı en çok 50 hatırlatma (30 gün). |
| POST /notifications/settings | Tercihleri kaydeder. Tekrarlanabilir. |
| POST /notifications/read | Gösterilen listenin saatine kadar okundu sayar. İşaret geri gitmez, geleceğe taşınmaz. |

| Haber | Öğretmen | Öğrenci | Veli |
|---|---|---|---|
| Yaklaşan ders | Evet, grup için bir kez | Kendi dersi | Bağlı çocuk |
| Yaklaşan ödev teslimi | Evet, grup için bir kez | Açık ödevi | Bağlı çocuk |
| Ödev hareketi | Öğrencinin teslimi | Yeni ödev, değerlendirme | Yeni ödev, değerlendirme |
| Ders talebi | Yeni talep, öğrencinin yanıtı | Öğretmenin yanıtı | Yok |
| Geciken borç | Evet | Yok | Yok |

- **Tercih** · Hesap, alan ve rol başına ayrıdır. Kapatılan tür listeden de telefondan da kalkar.
- **Veri modeli** · `202612240003_dd10a` `AlertSetting` tablosunu, ders talebine oluşturma ve yanıt bilgisini, ödeve oluşturma zamanını ekler. Migration öncesindeki talep ve ödevler migration zamanını alır, bir hafta yeni görünebilir.

## Mobil

[Bildirim özelliği](../apps/mobile/lib/features/notifications/presentation/notifications_cubit.dart) listeyi ve cihazdaki hatırlatmaları açık hesapla birlikte tutar.

- **Giriş yerleri** · Öğretmenin günündeki zil, öğrenci ve veli ana sayfasındaki zil, Hesabım. Pembe nokta okunmamış haberi gösterir.
- **Hatırlatmalar** · Her yenilemede baştan kurulur. Açılışta, uygulamaya dönüşte, ana sayfada ve bu cihazdan yapılan her kayıttan sonra yenilenir.
- **Hesap değişimi** · Çıkış, oturum sonu, rol veya alan değişimi hatırlatmaları siler. Geç gelen yanıt silinen planı geri getirmez. Bağlantı yoksa son plan korunur.
- **İzin** · İlk açılışta sorulmaz. Tercihler kaydedilirken veya uyarı kartına dokununca istenir.
- **Paketler** · `flutter_local_notifications` ve `timezone`. Android için compileSdk 37 ve desugaring eklendi.

## Uygulama yorumları

Ürün sahibi değiştirebilir.

- Telefon bildiriminde öğrenci adı yazmaz, ders veya ödev adı ve saat yazar. Kilit ekranında çocuk bilgisi görünmez.
- Ders hatırlatması ders bitince, ödev hatırlatması teslim edilince veya süresi dolunca listeden kalkar.
- “Ödev teslimi” kapatılınca yeni ödev, teslim ve değerlendirme haberleri de gelmez.
- Seçenekler ders için 5, 15, 30 dakika, 1 saat, 1 gün, ödev için 3 saat, 1 gün, 2 gündür.

## Sınırlar

- Başka cihazdan iptal edilen veya taşınan dersin eski hatırlatması, bu telefonda uygulama yeniden açılana kadar çıkabilir. Kesin çözüm anlık gönderimdir.
- Yalnız seçili rol ve alanın hatırlatmaları kurulur.
- Android 14 ve sonrasında kesin alarm izni kapalı gelir. İstenmediği için hatırlatma geç çıkabilir.
- Hatırlatmaya dokununca uygulama açılır, ilgili ders doğrudan açılmaz.
- Ders iptali ve saat değişikliği ayrı haber olarak yer almaz.
- Figma MCP kotası dolu olduğundan D60 ve D64 açık tema tarayıcıdan karşılaştırıldı. Tasarımdaki “Yeni mesaj” DD-10H'ye kaldı.
