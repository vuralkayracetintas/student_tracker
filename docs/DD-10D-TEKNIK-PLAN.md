# DD-10D · Yönetim paneli

[Karar 42](DECISIONS.md) ve [kabul](ROADMAP.md) uyarınca. Yönetici hesapları kapatabildiği ve giriş yetkisi taşıdığı için kritik kapsam. Destek talepleri, özellik bayrakları ve platform geliri kapsam dışıdır.

## Sunucu

[admin modülü](../apps/backend/src/admin/admin.service.ts), migration `202612250001_dd10d`.

- **Ayrı kimlik** · `Admin` ve `AdminSession`, `User` ve `Session` tablolarından bağımsızdır. Yönetici oturumu öğretmen uçlarında, kullanıcı oturumu yönetici uçlarında 401 alır. Test, sözleşmedeki bütün korumalı uçları iki yönde dener.
- **Giriş** · Şifre ve doğrulama uygulamasının 6 haneli kodu (RFC 6238) tek istekte. Kod bir kez kullanılır. Bütün retler aynı yanıtı verir. Oturum 30 dakika işlem yapılmayınca veya 12 saatte biter.
- **Okunan bilgi** · E-posta, kayıt tarihi, durum ve üyelik. Servis alan adını, öğrenciyi, dersi ve finansı hiç sorgulamaz. Öğretmen olmayan hesap 404 verir.
- **Dondurma** · Hesabı kapatır ve bütün oturumlarını bitirir. Bağlı öğrenci ve veliler alana erişemez, `GET /me` de alanı artık listelemez. Kayıt silinmez.
- **Hediye Plus** · Ayrı `PlusGift` satırıdır, `Subscription` satırına dokunmaz. Satın alma varsa önce o görünür. Seçilen günün sonunda (Türkiye saati) biter, en çok 366 gün.
- **Denetim** · Değişiklik ve kaydı aynı işlemde yazılır. Tetikleyici, kayıtların değiştirilmesini ve silinmesini veritabanında reddeder. Girişler ve bilinen yöneticinin başarısız girişleri de yazılır.

| Uç | İş |
|---|---|
| `POST /admin/login`, `POST /admin/logout`, `GET /admin/me` | Oturum |
| `GET /admin/overview` | Toplam sayılar |
| `GET /admin/accounts`, `GET /admin/accounts/{id}` | Arama, durum süzgeci, hesap ve geçmişi |
| `POST /admin/accounts/{id}/suspend`, `…/restore` | Dondur, aç |
| `POST /admin/accounts/{id}/gift`, `…/gift/revoke` | Hediye ver, geri al |
| `GET /admin/audit` | Denetim kaydı |

Yönetici yalnız [komutla](../apps/backend/src/admin/cli.ts) oluşturulur, yenilenir veya kapatılır. Kullanımı [yerel rehberde](../BASLA.md).

## Panel

[apps/admin](../apps/admin/), Next.js 16. Tarayıcı API'ye doğrudan bağlanmaz.

- Oturum anahtarı `HttpOnly`, `SameSite=Strict` çerezdedir. Sayfadaki betikler okuyamaz.
- Sayfalar sunucuda çizilir. Betikler yalnız yanıta özel nonce ile çalışır. Başka sitelerden gelen form reddedilir. Formlar betik olmadan da çalışır.
- Yetkiyi panel değil API verir. Panel her istekte 401 alırsa girişe döner.
- Renkler ve yazı tipleri [tasarım belgesinden](design/DESIGN.md). Tema cihazı izler. Figma'da panel çerçevesi yoktur.

## Mobil

Hediye üyelik D10'da “Hediye üyelik” adıyla ve bitiş tarihiyle görünür.

## Yorumlar ve sınırlar

Ürün sahibi değiştirebilir.

- Dondurulan öğretmenin bağlı öğrenci ve velileri de o alanı göremez. Aynı hesabın başka alanlardaki veli veya öğrenci erişimi de kapanır.
- Dondurulan öğretmen girişte özel bir ileti görmez, genel giriş hatası alır.
- Yayından önce: panelin internete açılma biçimi (VPN veya adres sınırı), HTTPS ve doğrulama anahtarının veritabanında şifrelenmesi DD-10E ve DD-10F'de kararlaştırılır. Anahtar şu an veritabanında düz metindir.
- API giriş sınırı adres başına dakikada 10'dur. Panelden gelen istekler API'ye tek IP olarak görünür.
