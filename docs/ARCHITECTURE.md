# Teknik başlangıç

## Monorepo

Tek Git kökü `student_tracker/`. Mobilde Flutter, BLoC/Cubit ve feature-first Clean Architecture, sunucuda TypeScript ile NestJS modüler monoliti, PostgreSQL, Prisma, REST ve OpenAPI, yönetim panelinde Next.js kesinleşti. [Kararlar 09–11](DECISIONS.md) teknoloji seçimini, [yol haritası](ROADMAP.md) kurulum sırasını belirler. Yönetim paneli aynı API üzerinden çalışır.

```text
apps/mobile/    Mevcut Flutter projesi ve altı platform hedefi
apps/backend/   NestJS, Prisma, sağlık, hesap ve öğrenci modülleri
apps/admin/     Next.js yönetim paneli
docs/           Ürün, kararlar, görevler ve tasarım
```

OpenAPI sözleşmesi gereklidir. Otomatik istemci üretimi seçilirse `packages/api-contracts/` eklenebilir.

## Mobil

Giriş noktası `apps/mobile/lib/main.dart`, başlangıç testi `apps/mobile/test/widget_test.dart`. Flutter komutlarının çalışma dizini `apps/mobile/`.

- Özellik bazlı modüller `apps/mobile/lib/` altında yer alır. Uygulama kurulumu, yönlendirme ve bağımlılıklar için `app/`, ortak altyapı için `core/`, tema ve bileşenler için `design_system/`, işlevler için `features/` kullan.
- Veri akışı → Widget → BLoC veya Cubit → gerektiğinde use case → repository arayüzü → API ya da yerel kaynak. Önce sahte veri ile geliştirilip aynı arayüz üzerinden gerçek API'ye geçilebilir. Ağ cevabını UI modelinden ayır.
- DD-02'de ilk özellik `features/dashboard/{presentation,domain,data}`. Sunumda DashboardBloc, tema tercihi için ThemeCubit kullan. Domain katmanını widget ve API modellerinden bağımsız tut. Veri katmanı repository arayüzünü uygular. Kullanılmayan sınıflar oluşturma. [D01 tasarım ve test ölçütleri](design/DESIGN.md).
- Önce flutter_bloc, gerekirse bloc_test. GoRouter, Dio, Freezed, GetIt/Injectable, Drift ve Rive iş açıldıkça değerlendirilecek. Bütün bağımlılıkları peşinen kurma. Erişim anahtarlarını state loglarına veya genel kalıcı state deposuna yazma.
- Çevrim dışı ders notu taslakları ve bağlantı gelince eşitleme planı. Paket düşümünü ve tahsilatı sunucu doğrulamadan kesinleşmiş gösterme. Pomodoro için her saniye API çağırma.

## Sunucu

NestJS modüler monolit. Controller giriş doğrulaması ve HTTP cevabını, servis iş kurallarını, veri katmanı sorguları yönetir. ORM olarak Prisma kullan. PostgreSQL şema değişikliklerini sürümlü migration ile yap. REST yolları `/api/v1` altında. OpenAPI sözleşmesinde hata kodlarını, sayfalamayı ve yetkileri belirt. Kimlik doğrulamayı NestJS üstlenir. Dağıtım altyapısı henüz seçilmedi.

### DD-01 · Kesin sağlık sözleşmesi

[Uygulama girişi](../apps/backend/src/main.ts) ve [e2e testi](../apps/backend/test/health.e2e-spec.ts) aynı [createApp](../apps/backend/src/create-app.ts) fonksiyonunu kullanır. `api/v1` öneki burada tanımlanır. Gerçek yerel sunucuda ve e2e testinde `GET /api/v1/health` HTTP 200 ve tam olarak `{"status":"ok"}` JSON gövdesini döndürür. `GET /health` HTTP 404 döndürür. Bu aşamada PostgreSQL, Prisma, kimlik doğrulama, ödeme, ürün arayüzü, bulut veya admin kurulmaz.

### DD-03 · Erişim kuralları

[Karar 18 ve 19](DECISIONS.md) uyarınca e-posta ve şifreyle giriş, kayıt, adres doğrulama, şifre yenileme ve oturum yönetimi NestJS içinde yürütülecek. Hesaplar PostgreSQL'de Prisma üzerinden yönetilecek. E-posta teslimi ayrı bir entegrasyondur. [DD-03 planı](DD-03-TEKNIK-PLAN.md) önerilen sözleşmeyi ve testleri içerir. Öğretmen kendi özel alanını açabilir. Alan ve rol ilişkilerini sunucu doğrular.

[Karar 20](DECISIONS.md) uyarınca öğretmen yalnız kendi alanını yönetir. Başka alanlara öğrenci veya veli olarak bağlanabilir. Sahiplik sınırı bu üyelikleri kısıtlamaz. Kurum ve ortak öğretmen yönetimi ilk sürümün dışındadır.

Girişten sonra tek etkin rol otomatik seçilir. Birden fazla rol varsa kullanıcı seçer. Seçilen rol birden fazla alanda geçerliyse kullanıcı alanı seçer ve alanlar arasında geçiş yapabilir. Sunucu her geçişte rol ile alanı aynı etkin üyelik üzerinde doğrular. Aynı alandaki birden fazla çocuk için veli bağlantılarını ayrı denetler.

[Karar 22](DECISIONS.md) uyarınca mobil uygulama hedef ekranı doğrulanmış etkin role göre belirler. Üyeliği olmayan kullanıcıya alan oluşturma ve davet seçenekleri sunulur. D01 yalnız öğretmen rolünde açılır. Öğrenci için hedef D03, veli için D04'tür (DD-08). Öğrenci veya veli rolündeyken, aynı hesabın öğretmen üyeliği bulunsa bile geri gezinme veya doğrudan bağlantıyla D01'e erişilemez. D09'daki rol veya alan değişiminde yeni üyelik ve rol doğrulandıktan sonra hedef ekran yeniden belirlenir.

Önce kimlik, üyelik ve alan erişimini doğrula. Hesabı öğretmenin tuttuğu öğrenci kaydından ayır. Rol veya istemciden gelen alan kimliği tek başına yetki sağlamaz. Her işlemde sunucuda üyelik, kayıt ilişkisi ve görünürlük denetlenir. Veli bağlantısı kaldırılınca erişim kesilir. Başka öğretmenin öğrencisine, başka velinin çocuğuna, özel nota veya ekine ve grup arkadaşının ücretine erişimin reddini ayrı ayrı test et. DD-04'te hesapsız öğrenci oluşturma, listeleme ve yeniden açmayı bu sınırlar üzerinden doğrula.

[Karar 21](DECISIONS.md) uyarınca ilk sürümde bir üyeliğe yalnız öğretmen, öğrenci ve veli rolleri atanabilir. Aynı hesap birden çok rol taşıyabilir. Hesapları otomatik birleştirme. DD-05'te öğrenci ve veli davetlerini ayrı doğrula. İstemcinin gönderdiği rol davetin hedef rolünü değiştiremez.

DD-06'da öğretmen ders başlatmayı veya not paylaşımını geri aldığında alan kilidi, işlem anahtarı ve ders sürümü birlikte doğrulanır. Not kimliği seçilen dersle eşleştirilir. Notun görünürlüğü değişince mevcut ekin sonraki okuması da yeni görünürlüğü kullanır. Başlatmayı geri alma işlemi ders revizyonu veya finans hareketi üretmez.

Platform yönetimi bağımsız bir yetkidir ve D07'de seçilemez. Sunucu, yönetici yetkisiyle öğretmenin özel notlarına, öğrenci bilgilerine ve öğretmenin kişisel finans kayıtlarına erişimi reddeder. Yönetim paneli verileri, destek yanıtları ve denetim kayıtları üzerinden de bu bilgileri açma.

### DD-03 · Kullanıcı oturumları

[Karar 23](DECISIONS.md) uyarınca NestJS aynı hesap için birden fazla cihaz oturumunu destekler. Her oturumun son kullanımını ve iptal durumunu ayrı denetler. Son kullanımdan itibaren 30 gün dolduğunda oturum geçersizdir. Normal çıkış yalnız o cihazdaki oturumu kapatır. Şifre yenileme başarıyla tamamlandığında hesabın tüm mevcut oturumları iptal edilir.

Flutter oturum bilgisini cihazın güvenli depolama alanında tutar. Uygulama yeniden açıldığında sunucunun doğruladığı geçerli oturumla şifre sormadan devam eder. Süresi dolmuş veya sunucudan iptal edilmiş bir oturumla korumalı ekranlar açılamaz. iOS'ta Anahtar Zinciri uygulama silinince kalır. Bu yüzden yeni kurulum, kurulum işaretini bulamazsa eski oturumu siler ([karar 45](DECISIONS.md)). [Teknik plan](DD-03-TEKNIK-PLAN.md) önerilen veri modeli ve iptal testlerini ayrıntılandırır.

### DD-03 · Uygulanan veri modeli

[Prisma şeması](../apps/backend/prisma/schema.prisma) User, Challenge, Workspace, Membership, MembershipRole ve Session kayıtlarını içerir. E-posta doğrulaması tamamlanmadan User oluşmaz. Tekil sahip kısıtı Workspace üzerindedir. [NestJS modülü](../apps/backend/src/auth/auth.module.ts) korumalı istekleri oturum ve üyelik üzerinden denetler. [Mobil istemci](../apps/mobile/lib/features/auth/data/session_api.dart) oturum bilgisini güvenli depolamada saklar. Güncel teknik seçimler ve sınırlar [DD-03 planında](DD-03-TEKNIK-PLAN.md) yer alır.

### DD-04 · Öğretmene özel öğrenci kayıtları

[Karar 24](DECISIONS.md) gereği her Student tek bir Workspace'e aittir. Hesap bağı ve ad üzerinde benzersizlik yoktur. [Öğrenci servisi](../apps/backend/src/students/students.service.ts) oturumu, seçilen öğretmen rolünü, etkin üyeliği ve alan sahipliğini birlikte denetler. İstemci alan seçemez. Alan ve istek kimliği birlikte benzersizdir. Liste ve profil farklı alanlar döndürür. Arama anahtarı ve işlem kimliği istemciye dönmez.

Flutter'da SessionCubit öğretmen alanına geçişi, StudentsCubit o alandaki listeyi, formu ve profili yönetir. [DD-04 planı](DD-04-TEKNIK-PLAN.md) kayıt tekrarı, hata ve veri sınırlarını açıklar.

### DD-07 · Grup katılımcıları ve ödevler

[Karar 29](DECISIONS.md) için StudyGroup ve GroupMember düzenlenebilir üyeliği tutar. Planlama sırasında kişi başına bir Lesson satırı oluşturulur. Aynı oturumun satırları meetingId paylaşır. primaryRow takvimdeki tek temsilciyi belirler. Öğretmen alanında aynı anda bir temsilcinin aktif olmasına izin veren kısmi benzersiz indeks ve alan kilidi birlikte kullanılır. Tekil dersler önceki davranışı korur.

Assignment her alıcıya ayrı Recipient bağlar. WorkEntry teslim ve kontrol geçmişini tutar. Dersle birlikte oluşturulan ödevler alıcı üzerinden aynı alan, öğrenci ve ders üçlüsüne bağlıdır. Material içindeki kişiye özel kayıtlar grup ödevine aktarılamaz. [API ayrıntıları ve sınırlar](DD-07-TEKNIK-PLAN.md) ile [Prisma şeması](../apps/backend/prisma/schema.prisma) aşağıdaki önerilerden önce gelir.

### DD-08 · Bağlı hesapların okuma sınırı

Öğrenci ve veli verisi yalnız [learning modülünden](../apps/backend/src/learning/learning.service.ts) ve DD-06 ders uçlarından okunur. Öğretmenin classroom uçları bu rollere kapalıdır. WorkEntry öğrencinin gönderdiği içeriği, StudyItem hesaba özel çalışma planını tutar. Teslim ve kontrol geçişi öğretmen ve öğrenci için ortaktır. [Ayrıntılar](DD-08-TEKNIK-PLAN.md).

### Sonraki özellikler için veri modeli önerisi

Öğretmen başına tek özel alan ve öğretmene özel öğrenci profili kesinleşti. Aşağıdaki diyagramda mevcut şemanın dışındaki bağlantılar ve kısıtlar öneridir.

```mermaid
erDiagram
  USER ||--o| WORKSPACE : owns
  USER ||--o{ SESSION : has
  USER ||--o{ MEMBERSHIP : has
  WORKSPACE ||--o{ MEMBERSHIP : contains
  MEMBERSHIP ||--o{ MEMBERSHIP_ROLE : holds
  WORKSPACE ||--o{ STUDENT : owns
  STUDENT ||--o| STUDENT_ACCOUNT : linked
  USER ||--o{ STUDENT_ACCOUNT : uses
  USER ||--o{ GUARDIAN_LINK : guards
  STUDENT ||--o{ GUARDIAN_LINK : permits
  WORKSPACE ||--o{ LESSON : owns
  LESSON ||--o{ LESSON_PARTICIPANT : has
  STUDENT ||--o{ LESSON_PARTICIPANT : attends
  LESSON_PARTICIPANT ||--o{ STUDENT_NOTE : has
  LESSON ||--o{ HOMEWORK : assigns
  HOMEWORK ||--o{ HOMEWORK_RECIPIENT : reaches
  STUDENT ||--o{ HOMEWORK_RECIPIENT : receives
```

- Önerilen modelde `workspaces.owner_user_id` zorunlu ve benzersizdir. Öğretmen rolü yalnız alan sahibinin etkin üyeliğinde geçerlidir. `memberships.user_id` tek başına benzersiz olamaz.
- Aday benzersizlikler `membership(workspace_id, user_id)`, `membership_role(membership_id, role)` ve `lesson_participant(workspace_id, lesson_id, student_id)`.
- Katılımcıyı aynı alandaki ders ve öğrenciye bağlayan bileşik yabancı anahtarlar değerlendirilebilir.
- Aday indeksleri gerçek sorgularla sınayın. Takvim için `(workspace_id, starts_at)`, öğrenci geçmişi için `(workspace_id, student_id, lesson_id)`.

| Sorumluluk | Önerilen yapılar |
|---|---|
| Kimlik ve alan | users, sessions, workspaces, memberships, membership_roles |
| Öğrenci ve aile | students, student_accounts, guardian_links, invitations |
| Gruplar | groups, group_members |
| Takvim | lesson_series, lessons, lesson_participants, lesson_requests |
| Ders içeriği | lesson_notes, student_notes, lesson_topics, attachments |
| Ödev | assignments, assignment_recipients, submissions |
| Finans | packages, package_movements, charges, receipts, expenses |
| Platform | subscriptions, notification_outbox, audit_events |

Bu tablo bir taslak. Her kayıtta ilgili öğretmen alanını ve sahiplik zincirini açık tut. Öğrenci kaydı hesap gerektirmez. Kullanıcı e-postasından otomatik aile veya öğretmen ilişkisi çıkarma.

### REST yollarından örnekler

Hesap, öğrenci, davet ve [ders](../apps/backend/src/lessons/openapi.ts) yolları [OpenAPI belgesinde](../apps/backend/src/auth/openapi.ts) tanımlıdır. [DD-06 teknik planı](DD-06-TEKNIK-PLAN.md) takvim ve ders işlemlerini açıklar.

| Yöntem ve yol | Amaç |
|---|---|
| GET /api/v1/me | Sunucunun doğruladığı kimlik, roller, alanlar |
| POST /api/v1/students | İlgili öğretmen alanında öğrenci oluştur |
| GET /api/v1/students | Öğretmenin kendi alanında ada göre ara ve sayfala |
| GET /api/v1/students/{id} | Aynı alandaki profili getir |
| POST /api/v1/lessons | Öğretmen bir ders planlar |
| POST /api/v1/lessons/{id}/transition | Yetki ve sürüm kontrolünden sonra başlat, duraklat, sürdür veya planı değiştir |
| POST /api/v1/lessons/{id}/complete | Katılım, işlenen konular ve ilgili hareketleri bir kez kaydet |

### DD-06–DD-09 · Ders ve finans tutarlılığı

Karar 28 uyarınca giderler yalnız öğretmenin cihazında saklanır. Ders bedeli, paket ve tahsilatlar sunucuda tutulup eşitlenir. Veliye yalnız bağlı çocuğun ödeme durumu açılır. Gerekçeli düzeltmeler eski hareketi ters kayıtla kapatır. İptal ve erteleme ücretsizdir. Bağlı telafi tek sonuç üretir. Devamsızlık öğretmen aksini seçmedikçe ücretsizdir. Saatlik ücret duraklamalar hariç net süreden hesaplanır. Bakiye ayrı saklanmaz, ders sonuçları ve [defter kayıtlarından](DD-09-TEKNIK-PLAN.md) hesaplanır.

Sunucuya ait ders tamamlama sonuçlarında tekrar gönderime karşı işlem anahtarı ve veritabanı kısıtları kullan. Aynı derse eş zamanlı iki istek geldiğinde hem aynı hem farklı işlem anahtarlarıyla tek sonuç ve gerekiyorsa yalnızca bir paket düşümü oluştuğunu test et. Gerekli kayıtları tek transaction içinde yap. Bildirim niyetini aynı transaction içinde sakla, bildirim gönderimini commit sonrasına bırak. Süreleri ve ders serilerini saat dilimiyle modelle. Parayı kayan noktalı sayıda tutma. Saat dilimi ve para hassasiyeti için ayrı testler yaz.

### DD-10A · Bildirimler

Haberler ayrı bir tabloda tutulmaz, her okumada mevcut kayıtlardan güncel yetkiyle üretilir. Ayrı bildirim niyeti saklamak, anlık gönderim eklenirse gerekir. Hatırlatmalar açık hesaba bağlıdır, çıkışta ve rol değişiminde cihazdan silinir. Ayrıntılar [teknik planda](DD-10A-TEKNIK-PLAN.md).

### DD-10C · Raporlar

Rapor velinin okuduğu kaydı, öğretmene özel değerlendirmeleri ve odak toplamlarını ayrı bölümlerde döndürür. PDF ve Excel telefonda üretilir, sunucuda dosya saklanmaz. PDF üreticisi yalnız veli bölümünü alır. Ayrıntılar [teknik planda](DD-10C-TEKNIK-PLAN.md).

### DD-10B · Uygulama üyeliği

Üyelik kaydı öğretmenin hesabına bağlıdır, finans tablolarıyla ilişkisi yoktur. İstemci yalnız okur. Mağaza bağlantısında kaydı sunucunun doğruladığı satın alma yazacaktır. Ayrıntılar [teknik planda](DD-10B-TEKNIK-PLAN.md).

### DD-10J · Akıllı özet

Özet ders kaydına bağlıdır ve taslakla paylaşımı tek görünürlük alanı ayırır. Alıcı rolünü sunucu ders okumasında denetler. Metin üreten bir hizmet yoktur. Ayrıntılar [teknik planda](DD-10J-TEKNIK-PLAN.md).

### DD-10H · Mesajlar

Sohbet, öğretmen ile kabul edilmiş davetin hesabı arasındadır ve erişimi davetin geçerliliğine bağlıdır. Canlı bağlantı veya anlık gönderim servisi yoktur, açık ekran aralıklarla okur. Görsel mesaj satırında saklanır. Ayrıntılar [teknik planda](DD-10H-TEKNIK-PLAN.md).

### DD-10I · Takvim ve ana ekran aracı

Telefonun dışarı yazacağı bilgi tek bir okuma ucundan gelir, bu uçta yer, not ve ücret yoktur. Tercihler ve eşitleme telefondadır. Gizlenen bilgi yerel araca ve takvime hiç yazılmaz. Ayrıntılar [teknik planda](DD-10I-TEKNIK-PLAN.md).

### DD-10D · Yönetim paneli

Yönetici kullanıcı değildir: ayrı tablo, ayrı oturum ve ayrı uçlar kullanır, iki oturum türü birbirinin uçlarını açmaz. Panel yalnız `/admin` uçlarını çağırır, bu uçlar öğrenci, ders ve finans tablolarını okumaz. Ayrıntılar [teknik planda](DD-10D-TEKNIK-PLAN.md).

### DD-10F · Yedekleme

Yedek ve geri yükleme API'de değil, sunucudaki komuttadır. Dosya açık anahtarla şifrelenir, açma anahtarı sunucuda bulunmaz. Geri yükleme yalnız boş veritabanına yazar ve her tabloyu yedekle karşılaştırır. Ayrıntılar [teknik planda](DD-10F-TEKNIK-PLAN.md).

### Servis adayları

Firebase veya Supabase veri katmanı ekleme. E-posta, bildirim, analitik, nesne depolama ve abonelik sağlayıcıları ayrı seçilir. Firebase FCM, Crashlytics, RevenueCat, R2, Redis, BullMQ ve Socket.IO aday servislerdir. İlk dikey akış bu servislere bağımlı olmamalı.

## DD-05 · Davet güvenlik sınırı

[InvitationsModule](../apps/backend/src/invitations/invitations.module.ts) oturum ve alan sahipliği kontrollerini DD-03 ve DD-04 ile paylaşır. [Invitation](../apps/backend/prisma/schema.prisma) bir öğrenci ve tek hedef rol taşır. Kabul ve üyelik rolü aynı işlemde yazılır. Davet üzerinden öğretmen rolü hem sözleşmede hem PostgreSQL'de yasaktır. [Karar 26](DECISIONS.md) gereği doğrulanmış hedef e-posta ve 24 saatlik süre sunucuda denetlenir. Etkin bağlantı için kayıt ve hesap çifti tekildir. Aynı kayda ikinci öğrenci hesabı eklenemez. [Teknik plan](DD-05-TEKNIK-PLAN.md) eşzamanlılık, iptal ve son bağlantının kaldırılmasını açıklar.

Flutter'da [davet özelliği](../apps/mobile/lib/features/invitations/) D08 için JoinCubit, D13 için InvitationsCubit kullanır. InvitationApi doğrulanmış oturumu SessionApi ile paylaşır. D09, GET /me yanıtındaki sınırlı bağlantıları kullanır. Öğrenci ve veli, öğretmenin öğrenci API'sine erişemez.
