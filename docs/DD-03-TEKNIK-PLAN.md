# DD-03 · Giriş, üyelik ve rol seçimi

21 Aralık 2026 · Başlangıç `main` / `1da9521` · **[DONE · Kullanıcı onayıyla kapatıldı](STATUS.md)** · Kritik risk

Kullanıcı giriş yaptıktan sonra hangi öğretmenin alanında, hangi rolle çalışacağını görür. Örneğin kendi öğrencilerini yöneten bir öğretmen, çocuğunun öğretmenine ait alanda yalnızca veli olarak işlem yapabilir. İki alanın verisi ve yetkileri birbirine taşınmaz.

## Kapsam ve dayanak

- **Kesin** · [Kararlar 01–03, 09–13, 18–23](DECISIONS.md), [ürün kuralları](PRODUCT.md) ve [mimari](ARCHITECTURE.md) geçerli. Tek hesap birden çok role bağlanabilir. Öğrenci kaydı hesaptan bağımsızdır. Sunucu her korumalı işlemde üyelik, rol, ilgili kayıt ve görünürlük kurallarını uygular.
- **DD-03** · D05, D06, D07 ve D09'un kimlik ve hesap işlevleri, PostgreSQL ve Prisma için ilk sürümlü migration, REST ve OpenAPI sözleşmesi. Mobilde Türkçe, açık ve koyu tema, iOS ve Android. D01'e profil simgesi eklenir. D08'e yalnız yönlendirme yapılır.
- **Sonraki görevler** · Öğrenci kayıtları DD-04, gerçek davet oluşturma, kullanma ve hesap bağlama DD-05. D03 ve D04 ana sayfaları, D59, mesajlaşma, finans, abonelik ve admin paneli bu teslimde yapılmaz. Ekran kodu D03, görev kodu DD-03 ile karıştırılmamalı.
- **Başlangıç sürümü** · [Uygulama kökü](../apps/mobile/lib/app/app.dart) doğrudan D01'i ve sahte veriyi açıyordu. [Backend](../apps/backend/src/app.module.ts) yalnız sağlık denetimi sunuyordu. Mevcut [API öneki](../apps/backend/src/create-app.ts), sağlık sözleşmesi, paket kimlikleri, yerelleştirme ve DD-02 testleri korunacak.

## Uygulanan çözüm · DD-03

Kullanıcı altı ürün kararından sonra DD-03 geliştirmesini onayladı. Bu bölüm uygulanan teknik seçimleri kaydeder. Aşağıdaki ilk taslak ve örnekler planlama geçmişidir. Güncel doğrulamalar [durum kaydında](STATUS.md), çalıştırma adımları [başlangıç rehberinde](../BASLA.md).

- [Prisma şeması](../apps/backend/prisma/schema.prisma) ve [ilk migration](../apps/backend/prisma/migrations/202612210001_dd03/migration.sql) PostgreSQL kullanır. Kullanıcı yalnız e-posta doğrulaması tamamlanınca oluşturulur. İlk sürümde tek yerel giriş yöntemi olduğu için e-posta ve Argon2id özeti doğrudan User üzerinde. Bekleyen doğrulama ve sıfırlama istekleri Challenge içinde. Ayrı bir kimlik sağlayıcısı veya öğrenci tablosu eklenmedi.
- [HTTP sözleşmesi](../apps/backend/src/auth/openapi.ts) giriş doğrulama şemalarından OpenAPI 3.1 üretir. Yerel doğrulama ve yenilemede 15 dakikalık tek kullanımlık kod, girişte 12–128 karakterlik şifre ve cihaz başına rastgele Bearer anahtarı kullanılır. Veritabanı kod ve oturum anahtarının yalnız özetini tutar. İstek sınırlaması bu sürümde sunucu sürecinin belleğindedir.
- `POST /auth/verify-email` gövdesi `code` ve `password` gerektirir. Sunucu, bekleyen kayıtla şifre eşleşmesini Argon2 ile denetler. Hatalı eşleşme kullanıcı oluşturmaz. Başarılı doğrulama aynı adresteki diğer kayıt kodlarını geçersiz kılar. Şifre sıfırlamada `password` yeni şifredir.
- Kayıt ve kurtarma isteği, yerel posta yapılandırması kontrolünden sonra 202 döner. Hesap uygunluğu ve teslim süreç içinde asenkron yürür. En çok 64 posta işi kabul edilir. [Şifre işlemleri](../apps/backend/src/auth/password-work.ts) aynı anda dört işlemle sınırlıdır. En çok 32 ek istek geliş sırasıyla iki saniyeye kadar bekler. Kapasite veya bekleme süresi aşımında 429 döner. Her kimlik işleminde IP başına, ayrıca varsa adres veya kod özeti başına dakikada 10 istek sınırı uygulanır. Yerelde `DD_TRUSTED_PROXIES` boş bırakılır. Güvenilen tekil IP adresleri virgülle ayrılabilir. Genel güven veya ağ aralığı kabul edilmez.
- SIGINT ve SIGTERM ile olağan kapanışta NestJS yeni posta işlerini kabul etmeyi durdurur. Bekleyen işler için en fazla üç saniye bekler. Süre aşımında iptal sinyali gönderilir ve kalan iş sayısı kayda geçer. Süreç çökmesi ve süre aşımında teslim garanti edilmez. O anda üretilmiş bir kodun özeti, geçerliliğini yitirdikten sonra bir sonraki temizliğe kadar kalabilir.
- [Yerel posta kutusu](../apps/backend/src/auth/mailbox.ts) yalnız geliştirme ve test içindir. Gerçek e-posta sağlayıcısı tanımlanmadı. Şifre yenileme hesabın bütün oturumlarını kapatır. Normal çıkış mevcut oturumu iptal eder. Ağ kesilirse mobil cihaz kendi kaydını siler ve sunucuda iptalin doğrulanmadığını bildirir. Sonradan otomatik iptal kuyruğu yoktur.
- [SessionCubit](../apps/mobile/lib/app/session_cubit.dart) ekran geçişlerini tek seferde bir işlemle yürütür. [SessionApi](../apps/mobile/lib/features/auth/data/session_api.dart) Flutter güvenli depolaması ve HTTP kullanır. Son kullanım, korumalı isteğin sunucuda kimlik doğrulamasından geçtiği andır. Arka planda periyodik yenileme yoktur. Açılışta sunucu doğrulaması tamamlanmadan korumalı ekran gösterilmez. Arka plandan dönüşte mevcut ekran korunarak denetim yapılır. Çevrimdışı dönüş yeni yetki vermez. Oturum geçersizse D05'e, etkin üyelik kaldırılmışsa güncel seçime dönülür. Bilinmeyen roller atlanır. Çıkışta yerel silme ve okunabilen oturumun sunucuda iptali birbirinden bağımsız denenir. Yerel silme başarısızsa D05'te oturumun geri gelebileceği bildirilir.
- D05–D09 iki temada uygulanır. D08'de yalnız geri dönülebilen açıklama vardır. D01'de örnek program etiketi ve sağ üstte Hesabım simgesi bulunur. D09'da görünüm tercihi mevcut ThemeCubit ile çalışır. Mesajlar, abonelik, takvim, D59 ve işlevsiz kaydet düğmesi eklenmedi. Öğrenci ve veli kendi ekranları gelene dek D09'a gider.
- [Cihaz testi](../apps/mobile/integration_test/session_test.dart) giriş, alan oluşturma, uygulama ağacını yeniden kurarak güvenli kayıttan oturum geri yükleme, çıkış ve yeniden açılışı kapsar. İşletim sistemi sürecini tamamen sonlandırma, bağımsız görsel QA ve üçüncü taraf e-posta teslimi bu testle kanıtlanmaz.

## Canlı tasarım ve iş kuralları

Brave üzerinden [Figma'daki Giriş ve hesap grubunu](https://www.figma.com/design/HEhelYN42QVaBDyLn6AS5p?node-id=4-1204) iki temada inceledim. D07 açık çerçeve 390 × 844. Aşağıdaki kimlikler [dizin](design/FIGMA.md) ve [ekran listesi](design/screens.json) ile eşleşiyor. Tasarım öğeleri ürün kararı yerine geçmez.

| Ekran · açık / koyu | Figma'da görülen | Önerilen davranış ve sınır |
|---|---|---|
| D05 · `4:1073` / `4:1485` | Yeni hesap, davet ve mevcut üyelik | Kayıt ve giriş D06'nın ilgili modunu açar. Davet seçimi D08 sınırına gider. |
| D06 · `4:1154` / `4:1566` | “Tekrar merhaba!”, giriş ve kayıt sekmeleri, e-posta, şifre, yenileme ve davet | Yalnız onaylanan yöntemi göster. Doğrulama, bekleme, hata ve kurtarma durumlarını ayrıca tasarla. Örnek e-postayı veya şifreyi doldurma. |
| D07 · `4:1204` / `4:1616` | “Tek hesap / Üç rol”, öğretmen, öğrenci, veli ve davet düğmesi | Yalnız geçerli alan ve rol çiftlerini listele. Aynı role sahip farklı alanları adlarıyla ayır. Başlıkta sabit rol sayısı vaat etme. |
| D08 · `4:1284` / `4:1696` | Kod, öğrenci, öğretmen ve hesap bağlama | DD-03'te geri dönülebilen bilgilendirme göster. Kod toplama, çözümleme, kişisel veri gösterimi, üyelik oluşturma veya davet tüketimi yok. |
| D09 · `4:1329` / `4:1741` | Görünüm, profiller, rol değişimi, çıkış ve diğer ayarlar | Etkin alanı ve rolü göster. Rol veya alan değişimi D07'ye, çıkış D05'e döner. Öğretmen D01'in sağ üstündeki profil simgesinden gelir. Öğrenci ve veli için D09 geçici ana ekrandır. İlgisiz ayarları ve işlevsiz kaydet düğmesini etkin gösterme. |

Her iki temada [tasarım rehberindeki](design/DESIGN.md) renkleri, yerel fontları ve ortak bileşenleri kullan. D06'da klavye açıkken alanlar, hata metni ve ana düğme kaydırmayla erişilebilir kalmalı. Form etiketleri ve odak sırası otomatik test edilir. Sesli cihaz doğrulaması karar 16 ile yayın öncesine ertelendi.

## Onaylanan ürün akışı · 21 Aralık 2026

[Karar 18](DECISIONS.md) ile aşağıdaki üç davranış kesinleşti.

1. **D06** · E-posta ve şifreyle kayıt ve giriş, adres doğrulama ve unutulan şifreyi yenileme. Başarılı oturum açma ile rol seçimi ayrı aşamalardır.
2. **Öğretmen alanı** · Öğretmen kendi özel çalışma alanını açık bir işlemle oluşturabilir. Giriş veya rol seçimi sırasında kendiliğinden alan açılmaz.
3. **D07** · Sunucudan gelen tek etkin rol otomatik seçilir. Birden fazla etkin rol varsa yalnız bağlı roller gösterilir. Rolü olmayan kullanıcıya varsayılan rol atanmaz.

### Çalışma alanları · Karar 20

[Karar 20](DECISIONS.md) ile ilk sürümde her öğretmenin yalnız bir özel alan açabileceği kesinleşti. Alanı yalnız sahibi yönetir. Kurum ve ortak öğretmen yönetimi kapsam dışındadır. Öğretmenin başka alanlardaki öğrenci veya veli üyelikleri sahiplik sınırına dahil değildir.

Öğrenci birden fazla öğretmene bağlanabilir. Veli birden fazla çocuğunu takip edebilir. Aynı alandaki iki çocuk için tek veli rolü yeterlidir. Her çocuğun bağlantısı ayrıca doğrulanır. Seçilen role birden fazla alan bağlıysa kullanıcı alanı seçer ve sonradan değiştirebilir.

### Rol ve alan örnekleri

| Sunucunun doğruladığı üyelikler | Girişten sonraki davranış |
|---|---|
| Bir alanda yalnız öğretmen | Rol sorulmadan o alana geçilir. |
| A alanında öğretmen, B alanında veli | Öğretmen veya veli seçilir. Seçilen rol yalnız bağlı alanda açılır. |
| Aynı alanda öğretmen ve veli | Tek alan olsa da iki rol vardır. Kullanıcı rolü seçer. |
| A ve B alanlarında yalnız veli | Veli rolü otomatik seçilir. Kullanıcı A veya B'yi seçer. İlk alan kendiliğinden açılmaz. |
| İki farklı öğretmenin alanında yalnız öğrenci | Öğrenci rolü otomatik seçilir. Kullanıcı öğretmenin alanını seçer ve tekrar giriş yapmadan diğerine geçebilir. |
| Etkin üyelik yok | Korumalı veri gösterilmez. Kullanıcı öğretmen alanı açmayı veya davetle katılmayı seçebilir. |

## Kimlik doğrulama · Karar 19

[Karar 19](DECISIONS.md) ile NestJS içinde kimlik doğrulama onaylandı. Flutter D06 formunu sunar. NestJS kayıt, doğrulama, giriş, şifre yenileme ve oturumu yönetir. PostgreSQL ve Prisma hesapları ve erişim ilişkilerini saklar. E-posta gönderimi için kullanılacak hizmet yalnız iletileri taşır. DD-03'te harici kimlik sağlayıcısı kurulmayacak.

## Hesaplar ve yetkilendirme · Karar 21

[Karar 21](DECISIONS.md) ile ilk sürümün ürün rolleri öğretmen, öğrenci ve veliyle sınırlı. Bir hesap birden çok role sahip olabilir. Farklı hesaplar otomatik olarak birleştirilmez. E-posta doğrulaması tek başına öğrenci veya veli bağlantısı kurmaz.

Platform yönetimi D07'de rol olarak sunulmaz. Yönetici yetkisi öğretmenlerin özel notlarına, öğrenci bilgilerine ve öğretmenlerin kişisel finans kayıtlarına erişim sağlamaz. DD-03'te yönetim paneli geliştirilmez. Öğrenci ve veli için ayrı davetler DD-05'te uygulanır.

## İlk erişim ve ekran geçişleri · Karar 22

[Karar 22](DECISIONS.md) ile aşağıdaki geçişler onaylandı. Hedef ekranı kullanıcının tüm rollerine bakarak seçme. Sunucunun doğruladığı etkin rolü ve alanı kullan.

| Durum | Hedef ve davranış |
|---|---|
| Yeni hesap, etkin rol yok | Öğretmen alanı açma ve davetle katılma seçeneklerini göster. D08'den geri dönüşte üyelik değişmez. |
| Öğretmen | D01 açılır. Sağ üstteki profil simgesi D09'u açar. Bildirim simgesi ayrı kalır. |
| Öğrenci veya veli | Sırasıyla D03 ve D04 hazır olana kadar D09 açılır. D01 gösterilmez. |
| D09 Hesabım | Etkin rolü ve alanı göster. Rol veya alan değişiminden sonra doğrulanmış seçimin hedefini aç. Çıkış yapıldığında korumalı ekranları kapat. |

**Uygulama önerisi** · İlk erişim seçeneklerini D07'nin boş üyelik görünümünde sun. Bu görünümde açıklama ve çıkış da bulunsun. Hesabım'dan rol veya alan değiştirmek için D07'yi yeniden kullan. D07'den D09'a erişim de sunulabilir. Çıkıştan sonra D05'e dön.

## Kullanıcı oturumları · Karar 23

[Karar 23](DECISIONS.md) ile cihaz başına bağımsız oturum onaylandı. Aynı hesap eşzamanlı olarak birden fazla cihazda kullanılabilir. Flutter oturum bilgisini cihazın güvenli depolama alanında saklar. Yeniden açılışta geçerli oturum için şifre istemez.

| Olay | Beklenen davranış |
|---|---|
| Oturum 30 gün kullanılmadı | Süre o oturumun son kullanımından hesaplanır. 30 gün dolduğunda yeniden giriş gerekir. Başka cihazdaki kullanım süreyi uzatmaz. |
| D09'dan normal çıkış | Yalnız mevcut cihazdaki oturum kapanır. |
| Şifre başarıyla yenilendi | İşlemin yapıldığı cihaz dahil hesabın tüm mevcut oturumları geçersiz olur. |
| Sunucu oturumu iptal etti | İptal edilen oturum tekrar kullanılamaz. |

## Önerilen oturum akışı

1. Uygulama başlarken güvenli depolamadaki oturum bilgisini sunucuda doğrula. Süresi dolmuş veya iptal edilmiş oturum bilgisini temizle. Oturum yoksa D05'i aç. Denetim bitene kadar önceki kullanıcının verisini gösterme. Ağ hatasında yeniden deneme sun.
2. Başarılı girişten sonra `GET /api/v1/me` ile güncel hesabı ve etkin üyelikleri al. Kullanıcı doğrulandıktan sonra bile boş üyelik listesi geçerlidir. Kendiliğinden öğretmen yetkisi verme.
3. Bir alan ve rol çifti etkinleştirilirken sunucu üyeliği yeniden denetler. Öğretmen D01'e gider. Öğrenci ve veli geçici olarak D09'a gider. D01'in sentetik verisini gerçek kullanıcı verisi gibi sunma. Gerçek ders API'si kapsam dışında.
4. Rol veya alan değişiminde eski isteklerin geç yanıtlarını yok say. Eski veriyi, gezinme geçmişini ve alana bağlı BLoC örneklerini temizle. Yeni bağlamı ancak sunucu onayından sonra aç. Başka cihazdaki oturumu değiştirme.
5. İptal edilen üyelikte ilgili ekranı kapat, `/me` ile listeyi yenile. Kimlik geçersizse tekrar giriş iste. Çıkışta cihazdaki hassas verileri temizle ve sunucu oturumunu sonlandır. Çevrimdışı çıkışta sunucu iptalini doğrulanmış sayma.

**Flutter** · `features/auth` altında giriş ve kurtarma, `features/account` altında üyelik ve rol seçimi. Uygulama kökündeki `SessionCubit` oturum geçişlerini yönetir. Basit form durumu için Cubit değerlendirilebilir. `ThemeCubit` oturumdan bağımsız kalır. UI repository arayüzlerini kullanır. Korumalı rotaları uygulama açılışında, geri navigasyonda ve doğrudan bağlantılarda denetle.

**NestJS** · Kimlik doğrulama, üyelik ve alan erişimi sorumluluklarını modüler monolitte ayır. Guard kimliği doğrular. Servis güncel üyeliği ve istenen işlemi kontrol eder. Sorgular yetkili alan ve kayıt ilişkisiyle sınırlanır. Erişim tanımı yoksa reddet. [OWASP yetkilendirme rehberi](https://cheatsheetseries.owasp.org/cheatsheets/Authorization_Cheat_Sheet.html).

## Önerilen ilk PostgreSQL modeli

| Kayıt | Kısıt ve kullanım |
|---|---|
| `users` | Uygulama hesabı, durum ve görünen ad. Öğrenci profili ayrı kalır. |
| `identities` | Yerel giriş kimliğini hesaba bağlar. E-posta, doğrulama durumu ve parola özeti için saklama, benzersizlik ve adres normalleştirme kurallarını şema öncesinde belirle. E-posta benzerliğinden ilişki çıkarma. |
| `workspaces` | Alan ve etkinlik durumu. Zorunlu ve benzersiz `owner_user_id` ile aynı öğretmenin eşzamanlı isteklerle ikinci alan açmasını engelle. |
| `memberships` | `(workspace_id, user_id)` benzersiz. Etkin ve iptal edilmiş üyeliği ayır. Hesabın üyelikleri için kullanıcı ve durum üzerinden sorgu planını doğrula. |
| `membership_roles` | `(membership_id, role)` benzersiz. İzin verilen değerler `teacher`, `student`, `guardian`. Öğretmen rolünü yalnız alan sahibinin üyeliğinde kabul et. Başka alandaki rolü aynı kullanıcıya ait olsa bile devralma. |
| `sessions` | Hesap başına birden çok oturum. Her kayıtta hesap, son kullanım (`last_used_at`), iptal zamanı (`revoked_at`) ve isteğe bağlı üyelik/rol seçimi bulunur. Seçimi her korumalı işlemde yeniden doğrula. |

Önerilen modelde alan, sahip üyeliği ve öğretmen rolü tek transaction içinde oluşur. Hata durumunda kısmi kayıt kalmaz. Tekrarlanan isteğin ikinci alan açmasını engelle. Üyelik iptali öğrenci geçmişini silmez. Öğrenci, veli bağlantısı ve davet tabloları ilgili görevlerde eklenir.

**Migration planı** · Hesap ve alan kısıtları netleştikten sonra `apps/backend/prisma/` altında ilk şema ve sürümlü migration tasarla. İzole PostgreSQL'de boş veritabanına uygula, yeniden çalıştırmada bekleyen değişiklik olmadığını doğrula. Yalnız sentetik test verisiyle kısıtları, iptali ve işlem geri almayı sına. Geri dönüşü ayrı test veritabanında yedekten geri yükleme veya düzeltici migration ile doğrula. Paylaşılan veritabanını sıfırlama.

## REST ve OpenAPI taslağı

Planlama başlangıcında yalnız sağlık yolu mevcuttu. Aşağıdaki yollar ilk sözleşme taslağıdır. Temel yol `/api/v1`. Oturumun nasıl kurulacağı, yenileneceği ve iptal edileceği NestJS sözleşmesinde belirlenmeli. OpenAPI'de her işlem için erişim şartı, istek ve yanıt şeması, hata kodları ve sentetik örnekler tanımlanır.

| Yöntem ve yol | Erişim ve normal sonuç | Hata veya sınır |
|---|---|---|
| `GET /api/v1/health` (tam yol) | Herkese açık, mevcut 200 ve yalnız `{"status":"ok"}` | Öneksiz `GET /health` 404 kalır. |
| `GET /me` | Doğrulanmış oturum. 200 ile hesap kimliği, etkin üyelikler ve seçili bağlam. Üyelik olmadan da çalışır. | Geçersiz oturum 401. Çocuk, ücret, özel not veya sağlayıcı sırrı dönmez. |
| `PUT /me/context` | Oturum sahibi `membershipId` ve `role` gönderir. 200 ile sunucunun doğruladığı seçim döner. Aynı seçimi tekrarlamak yeni kayıt üretmez. | Başkasının veya iptal edilmiş üyeliği, bağlı olmayan rol 403. Önceki geçerli seçim değişmez. |
| `POST /workspaces` | Özel öğretmen alanı açma isteği. Doğrulanmış hesap için 201 önerilir. Sahip sunucudaki kimlikten türetilir. | İstemcinin sahip veya rol atamasını reddet. İkinci alan oluşturma girişiminde 409 önerilir. |
| `POST /auth/logout` | Geçerli cihaz oturumunu iptal et, 204. | İptal edilen oturumla sonraki korumalı istek 401. Diğer cihazlardaki oturumlar korunur. |

**Örnek** · Aynı kullanıcının A alanında öğretmen, B alanında veli olduğu bir oturumda `GET /me` çıktısı aşağıdaki biçimde olabilir.

```json
{
  "user": { "id": "u1" },
  "memberships": [
    { "id": "m1", "workspace": { "id": "a", "name": "Alan A" }, "roles": ["teacher"] },
    { "id": "m2", "workspace": { "id": "b", "name": "Alan B" }, "roles": ["guardian"] }
  ],
  "context": null
}
```

`{"membershipId":"m2","role":"guardian"}` kabul edilir. `{"membershipId":"m2","role":"teacher"}` için 403 ve `{"code":"CONTEXT_FORBIDDEN"}` beklenir. A alanında öğretmen olması B alanı için yetki vermez. İstemci rol ve alan listelerinin tüm kombinasyonlarını üretmez. Sunucu kullanıcının gönderdiği kimliklerden bağımsız olarak her işlemde aynı ilişkiyi doğrular.

**Hata davranışı** · Geçersiz girdi 400, kimlik doğrulaması gereken oturum 401, yetersiz yetki 403, hız sınırı 429. Ağ veya geçici hizmet hatasında güvenli yeniden deneme sun. Mobil istemci kararlı hata kodunu Türkçe metne çevirir. Ham hata, kimlik bilgisi, parola veya doğrulama kodu loglara ve BLoC durum geçmişine girmez.

### NestJS kimlik modülü · Uygulama önerileri

D06 ile API arasında kayıt, doğrulama, giriş ve kurtarma sonuçlarını ayrı modelle. E-posta teslimini bir arayüzle ayır. Testlerde yalnız sentetik adresler ve yerel test posta kutusu kullan. E-posta hizmetini ve gerçek gönderim ayarlarını ayrıca seç.

- **Önerilen uçlar** · `POST /auth/register` ve `POST /auth/password/forgot` için hesap varlığını açıklamayan 202, `POST /auth/verify-email` ve `POST /auth/password/reset` için başarıda 204, `POST /auth/login` için başarıda 200 önerilir. Giriş hatalarını genelleştir, denemeleri sınırla. Kurtarma kodları süreli, tek kullanımlık ve amaca bağlı olmalı. Parolalar için bakımı süren bir Argon2id kütüphanesi değerlendir. [OWASP giriş](https://cheatsheetseries.owasp.org/cheatsheets/Authentication_Cheat_Sheet.html), [kurtarma](https://cheatsheetseries.owasp.org/cheatsheets/Forgot_Password_Cheat_Sheet.html) ve [parola saklama](https://cheatsheetseries.owasp.org/cheatsheets/Password_Storage_Cheat_Sheet.html).
- **Süre denetimi önerisi** · İlk kullanım zamanını girişte sunucu saatiyle kaydet. Önce iptali ve 30 günlük süreyi denetle. Yalnız geçerli oturumdaki kullanıcı etkinliği son kullanım zamanını ilerletsin. Arka plan yenilemesini etkinlik sayma. Süresi dolan oturumu geç gelen istekle yeniden etkinleştirme.
- **İptal önerisi** · Yeni şifreyi kaydetme ve mevcut oturumları iptal etme işlemlerini aynı veritabanı işlemi içinde tamamla. Yalnızca sıfırlama bağlantısı istemek oturumları kapatmasın.
- **Teknik seçimler** · Oturum bilgisinin biçimini, taşıma ve yenileme yöntemini, güvenli depolama paketini ve çevrimdışı çıkışta sunucu iptalinin nasıl tamamlanacağını sözleşme aşamasında belirle. [OWASP oturum yönetimi](https://cheatsheetseries.owasp.org/cheatsheets/Session_Management_Cheat_Sheet.html).

## Önerilen uygulama sırası

| Aşama | Çıktı ve geçiş ölçütü |
|---|---|
| 1 · Ürün kararları | Karar 18–23 kaydedildi. Geliştirme onayından sonra sözleşme ve veri modeli aşamasına geçilir. |
| 2 · Sözleşme ve veri | OpenAPI taslağı, Prisma şeması, izole PostgreSQL ve migration testleri hazırlanır. Kimlik modülüne yalnız gerekli bağımlılıklar eklenir. |
| 3 · Sunucu | Giriş, oturum, üyelik denetimi ve çıkış gerçek HTTP ve veritabanı testleriyle doğrulanır. Sağlık sözleşmesi korunur. |
| 4 · Flutter | D05–D07 ve D09 iki temada geliştirilir. D01'deki profil simgesi D09'u açar. D08 yönlendirmesi yazma yapmaz. Testlerdeki sahte veri kaynağıyla aynı arayüzü kullanan gerçek veri kaynağı yerel API'ye bağlanır. |
| 5 · Bağımsız doğrulama | Codex testlerinden sonra Claude Code kritik kodu inceler, Antigravity aynı sürümün iOS ve Android akışlarını doğrular. Bulgular giderilir, etkilenen kontroller tekrarlanır. |

Bu aşamalar DD-03 içindeki iş sırasıdır. Kullanıcı DD-03 kodlamasını onayladı. DD-04'e otomatik geçilmez.

### Entegrasyon ön koşulları

21 Aralık'taki ilk kontrolde Node 22.23.4, npm 10.9.9 ve Docker CLI 29.9.3 bulundu. Docker Engine bağlantısı kurulamadı. `psql` ve `pg_isready` kabuk yolunda yoktu. Bu gözlem PostgreSQL'in makinede bulunmadığını kanıtlamaz. Migration öncesi erişilebilir bir test veritabanı seçilmeli. Geliştirme sırasında Docker Desktop başlatıldı ve izole PostgreSQL ortamı doğrulandı.

Backend şu an `127.0.0.1` üzerinde dinliyor. Simülatör, emülatör ve fiziksel cihaz için erişim yöntemlerini ayrı doğrula. Cihazdan çalıştırmak için sunucuyu kendiliğinden tüm ağ arayüzlerine açma. Geliştirme bağlantısı ve yönlendirme adreslerini ortam yapılandırmasında tut. Doğrulama ve şifre yenileme bağlantıları için yayın kimlikleri ve geri dönüş adreslerini gerçek gönderim öncesinde netleştir. Testlerde yalnız sentetik hesap kullan.

## Kabul testleri ve kanıt

| Senaryo | Beklenen sonuç |
|---|---|
| Boş veritabanı, tekrar migration, hatalı alan açılışı | Temiz kurulum başarılı, ikinci çalıştırmada bekleyen migration yok, başarısız işlem artık üyelik bırakmaz. |
| E-posta doğrulama ve şifre yenileme | Doğrulama tamamlanır. Şifre yenilendikten sonra eski şifre reddedilir ve yeni şifreyle giriş yapılır. Kullanılmış veya süresi dolmuş bağlantı tekrar kabul edilmez. |
| Yeniden açılış ve güvenli depolama | iOS ve Android'de uygulamayı tamamen kapatıp aç. Geçerli oturum şifresiz devam eder. Oturum bilgisi güvenli depolamada tutulur, düz metin tercihlerinde ve günlüklerde bulunmaz. |
| 30 günlük sınır | Test saatini kullan. Aynı anda başlayan bağımsız oturumlardan biri 30 gün dolmadan hemen önce geçerli, diğeri tam 30 gün dolduğunda geçersizdir. 30 gün geçtikten sonra da eski oturumla giriş yapılamaz. |
| İki cihaz, farklı kullanım zamanları | A ve B aynı gün giriş yapar. A'da 29. gün kullanım olur. 30. gün yalnız B yeniden giriş ister. A'nın süresi kendi son kullanımına göre hesaplanır. |
| İki cihazda şifre yenileme ve sunucudan iptal | Başarılı şifre yenilemeden sonra her iki eski oturumla da korumalı istek reddedilir. Ayrı senaryoda sunucudan iptal edilen oturum uygulama yeniden açıldığında geri yüklenemez. |
| Geçersiz veya süresi dolmuş oturum, yanlış giriş | Korumalı içerik görünmez. Kayıtlı e-posta bilgisi sızmaz. Seçili yöntemin süresi geçmiş veya tekrar kullanılan doğrulama verisi reddedilir. |
| Rol ve alan örnekleri | Yukarıdaki durumlar ayrı sınanır. Tek rolde rol sorulmaz. Birden fazla rolde yalnız bağlı roller seçilebilir. İptal edilen üyelik seçeneklere girmez. |
| Kayıtlı adresle yeniden kayıt ve hesap doğrulama | Hesaplar otomatik birleşmez. Mevcut üyelikler değişmez. Yeni öğrenci veya veli bağlantısı oluşmaz. |
| Tanımsız rol veya platform yöneticisi rolüyle alan seçme isteği | D07 bu seçenekleri sunmaz. API isteği reddeder. Geçerli üyelik ve önceki seçim korunur. |
| Aynı öğretmenden eşzamanlı iki alan açma isteği | Tek alan, tek sahip üyeliği ve tek öğretmen rolü oluşur. Başka bir alanın sahibi olarak yetki alınamaz. |
| İki öğretmene bağlı öğrenci veya iki alana bağlı veli | Tek etkin rol varsa yalnız alan sorulur. Birden çok rol varsa önce rol seçilir. A'dan B'ye geçişte A'nın geç yanıtı ve geri gezinme geçmişi B'de veri göstermez. A'daki üyeliğin iptali B'deki erişimi kaldırmaz. |
| A öğretmeni, B velisi, üçüncü kullanıcı, iptal edilen üyelik | Geçerli çiftler çalışır. Başkasının üyeliği, çapraz rol ve iptal edilen erişim sonraki istekte reddedilir. Rol değişiminde eski yanıt yeni ekrana ulaşmaz. |
| D05, D06 ve D07'den davet yönlendirmesi ve geri dönüş | Davet çözülmez. Kullanıcı, üyelik, öğrenci veya bağlantı kaydı oluşmaz. |
| Yeni hesap, etkin rol yok | Her iki seçenek görünür. Davet yönlendirmesinden dönüşte rol atanmaz. Öğretmen alanı oluşturulup üyelik doğrulanınca D01 açılır. |
| D01 → D09 | Sağ üstteki profil simgesi Hesabım'ı açar. Bildirim simgesi ayrı kalır. Her iki temada dar ekran ve büyük yazıyla dokunma alanları çakışmaz. |
| Öğrenci ve veliyle ilk giriş, D09'dan rol veya alan değiştirme | İki rol de ayrı ayrı D09'a ulaşır. Öğretmenden veliye geçilince geri tuşu veya doğrudan bağlantı D01'i açmaz. Yetkili öğretmen rolüne dönünce D01 açılır. |
| D09, cihazlar arası rol seçimi ve çıkış | A'dan çıkış sonrası A'nın eski oturumu reddedilir, B'deki oturum çalışır. A'nın güvenli depolamasında oturum bilgisi kalmaz. Çıkış sonrası geri tuşu veya doğrudan bağlantı ile korumalı ekrana dönülemez. |
| D05, D06, D07, D09 · iOS ve Android | Açık ve koyu temada 390 × 844, 320 × 568, %200 yazı ve klavye açıkken taşma yok. Bekleme, hata ve tekrar deneme sınanır. Çift gönderimde mükerrer kayıt oluşmaz. |
| Regresyon | Sağlık yolu 200, öneksiz yol 404. D01'in önceki durumları ve tema davranışı korunur. Giriş öncesi D01 verisi gösterilmez. |

DD-03'te üyelik sınırları sentetik verilerle doğrulanır. Öğrenciye, özel nota, ekine, başka çocuğa ve grup arkadaşının ücretine erişim testleri ilgili kaynaklar eklendikçe gerçek uçlarda tekrarlanır. DD-05'te öğrenci ve veli davetlerinin birbirinin yerine kullanılamadığını, yönetim paneli aşamasında yönetici yetkisiyle özel not, öğrenci bilgisi veya kişisel finans verisi okunamadığını doğrula. Henüz olmayan uçların testi geçmiş sayılmaz.

**Geliştirme sonrası komutlar** · `apps/backend` içinde `npm run typecheck`, `npm run build`, `npm test`, `npm run test:e2e`. Prisma kurulunca migration komutlarını seçilen sürümle belgele. `apps/mobile` içinde `flutter analyze`, `flutter test`, `flutter devices` ve iki hedefte `flutter run`. Gerçek API bağlantısını ve reddedilen erişimlerin veri değiştirmediğini ayrıca kontrol et.

**Kapanış** · [İş akışına](AI_WORKFLOW.md) göre kritik bağımsız inceleme ve QA zorunlu. Kimlik, rol, alan, oturum veya migration ile ilgili açık kabul engeli varken DD-03 kapanmaz. Sonuçlar sürüme ve araca göre [durum kaydına](STATUS.md) işlenir. Bu plan test veya uygulama kanıtı oluşturmaz.
