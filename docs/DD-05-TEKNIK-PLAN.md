# DD-05 · Öğrenci ve veli davet sistemi

22 Aralık 2026 · Başlangıç `main` / `24a0bff` · Kritik görev. [Durum ve kanıtlar](STATUS.md) · [Yerel kurulum](../BASLA.md)

## Ürün sınırı

[Karar 20–24](DECISIONS.md) gereği kayıt bir öğretmenin özel alanına aittir. Öğrenci ve veli ayrı davetlerle bağlanır. Bir hesap farklı alanlarda farklı roller taşıyabilir. Bir veli birden fazla çocuğa, bir öğrenci birden fazla öğretmene bağlanabilir. Hesap veya öğrenci kaydı birleştirilmez. Öğretmen rolü davetle kazanılamaz.

**[Karar 26](DECISIONS.md) · 22 Aralık 2026** · Öğretmen hedef e-postayı girer, tek kullanımlık kodu kopyalar ve kendisi iletir. Kod yalnız o adresi doğrulamış hesap için 24 saat geçerlidir. Her kayda en fazla bir öğrenci hesabı ve birden çok veli bağlanabilir. Aynı hesap aynı kayıtta iki rol alamaz. Öğretmen yeniden kod üretebilir, daveti iptal edebilir veya bağlantıyı kaldırabilir. Kod üretimi için ek ortam ayarı gerekmez. 24 saatlik süre kabul edilmiş bağlantıları etkilemez.

Dersler, D03/D04 ana ekranları, toplu davet, gerçek e-posta gönderimi, bağlantı URL'si ve adres defterine erişim bu çalışmanın dışındadır.

## Akışlar

1. Öğretmen D11 → D02 → D13 ile öğrencinin bağlantılarını açar. Öğrenci veya veli hesabını seçer. E-posta ve rolü doğruladıktan sonra kodu oluşturur. Yalnız üretim yanıtında görünen kod D13'ten kopyalanabilir. Aynı hedef ve rol için yeni kod eski bekleyen kodu iptal eder. Farklı hedefin kodunu değiştirmeden önce açıkça iptal etmek gerekir.
2. Alıcı D05/D06 üzerinden giriş yapar veya kaydolup adresini doğrular. Girişten sonra D08'e döner. Mevcut kullanıcı D09 → Rol veya alan değiştir → D07 → Davet kodu kullan yolunu izler. D08 kodu kontrol eder. Çocuk bilgisi önizlemede yoktur. Kullanıcı alanı, rolü ve kendi adresini görüp açıkça onaylar.
3. Uygulama üyelikleri sunucudan yeniden okur. Tek seçenek otomatik seçilir. Birden fazla seçenekte D07 açılır. D09 yalnız seçilen bağlantıların ad ve dersini gösterir. Öğretmenin özel hedefi ve diğer çocuklar görünmez. Kaldırılan bağlantı sonraki sunucu sorgusunda, yenilemede veya uygulamaya dönüşte kaybolur. Canlı bildirim yoktur.

### Bağlantı kesintisi ve erişim kaybı

- Önizleme sırasında bağlantı kesilirse veya sunucu 5xx dönerse kod tekrar kontrol edilebilir. Kabul sırasında aynı hatalar oluşursa işlem sunucuda tamamlanmış olabilir. D08 kodu temizler ve “Bağlantıları yenile” sunar. Bu durumda yenileme düğmesi, ekranın geri düğmesi ve sistem geri hareketi aynı hesap yenilemesini başlatır. Yeni kabul isteği gönderilmez. İstek sürerken geri hareketi bekleyen işlemi kapatmaz. Hesap yeniden okunur, tek seçenek varsa seçilir, birden çok seçenek varsa D07 açılır. Mevcut bir rol aynı alandaki başka öğrenciye ait olabilir. Tek başına bağlantının başarı kanıtı sayılmaz.
- D13'te 403 alınırsa form kaldırılır ve D11 ile aynı erişim uyarısı gösterilir. Oturum yenilenirken uyarı zaten kontrol ekranında görünüyorsa ikinci uyarı çıkmaz. 404 halinde eski işlem tekrarlanamaz. Kullanıcı listeyi yeniler. Sistem geri hareketi ile ekranın geri düğmesi önce açık formu veya onayı kapatır. İstek sürerken geri hareketi bekler.

## API ve kalıcılık

Tüm yollar `/api/v1` altında Bearer oturumu gerektirir. [OpenAPI üretimi](../apps/backend/src/auth/openapi.ts) ve [uygulama](../apps/backend/src/invitations/) aynı girdi sözleşmelerini kullanır.

| Yöntem ve yol | Sonuç |
|---|---|
| GET /students/{id}/invitations | Alan sahibine etkin bağlantılar ve süresi dolmamış davetler. Kod ve özeti dönmez. |
| POST /students/{id}/invitations | `role` ve `email` ile 201. Kimlik, kod ve davet bilgileri. Çakışmada 409. |
| POST /students/{id}/invitations/{invitationId}/revoke | `linked` beklenen durumdur. Bekleyen davet için false, kabul edilmiş bağlantı için true. Durum değişmişse 404, başarılıysa 204. |
| POST /invitations/preview | Yalnız `code`. 200 ile alan adı ve hedef rol. Kodu tüketmez. |
| POST /invitations/accept | Yalnız `code`. Atomik kabul ve rol atama, 204. |
| GET /me | `linkedStudents` yalnız etkin oturum, üyelik, alan, rol ve doğru bağlantı birlikte varsa doludur. |

- [Migration](../apps/backend/prisma/migrations/202612220001_dd05/migration.sql) yeni Invitation tablosunu ekler. Kabul edilmiş ve geri alınmamış satır bir öğrenci bağlantısıdır. Rol ve kabul tutarlılığı SQL kısıtlarıyla, etkin bağlantı tekilliği kısmi indekslerle korunur.
- Rastgele 16 karakterin yalnız özeti saklanır. Kod URL'ye eklenmez. Yanlış hesap, kullanılmış, iptal edilmiş, süresi dolmuş ve bilinmeyen biçimce geçerli kodlar aynı 404 yanıtını verir. Biçim ve ek alan hatası 400, oturum hatası 401, öğretmen bağlamı hatası 403. Önizleme ve kabul için ayrı ayrı IP başına dakikada 20 istek sınırı uygulanır.
- Davet yazmaları aynı alan satırında `FOR NO KEY UPDATE` ile sıraya girer. Öğrenci eklemenin yabancı anahtar denetimi bu kilit sürerken tamamlanabilir. Son bağlantı kaldırıldığında yalnız o alan ve role ait MembershipRole silinir. Yabancı anahtar ilgili cihaz seçimlerini temizler. Diğer çocuklar, roller ve alanlar korunur.
- Kopyalanan kod sistem panosunda kalabilir. E-posta kişisel veridir. Süresi dolan veya iptal edilmiş satırların saklama ve silme süreleri gerçek veri öncesinde netleştirilmelidir. Testler yalnız sentetik hesaplarla çalışır.

## Doğrulama sırası

Yalnız DD-05 için kullanıcı isteğiyle Codex önce yerel kontrollerin tamamını yürütür. [Backend e2e](../apps/backend/test/invitations.e2e-spec.ts), [Flutter testleri](../apps/mobile/test/invitations_test.dart), [cihaz akışı](../apps/mobile/integration_test/session_test.dart) ve iki tema karşılaştırması ayrı raporlanır. Kritik kapsam gereği son aşamada aynı sürüm için Claude Code bağımsız incelemesi ve ardından Antigravity QA gerekir. İstemler rapor sayılmaz. Sonraki görevlerde genel iş akışı geçerlidir.
