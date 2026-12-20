# Teknik başlangıç

## Monorepo

Tek Git kökü `student_tracker/`. Mobilde Flutter, BLoC/Cubit ve feature-first Clean Architecture, sunucuda TypeScript ile NestJS modüler monoliti, PostgreSQL, Prisma, REST ve OpenAPI, ileride yönetim panelinde Next.js kesinleşti. [Kararlar 09–11](DECISIONS.md) teknoloji seçimini, [yol haritası](ROADMAP.md) kurulum sırasını belirler. Yönetim paneli aynı API üzerinden çalışacak.

```text
apps/mobile/    Mevcut Flutter projesi ve altı platform hedefi
apps/backend/   NestJS + TypeScript iskeleti ve sağlık testleri
apps/admin/     Next.js için ayrıldı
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

NestJS modüler monolit. Controller giriş doğrulaması ve HTTP cevabını, servis iş kurallarını, veri katmanı sorguları yönetir. ORM olarak Prisma kullan. PostgreSQL şema değişikliklerini sürümlü migration ile yap. REST yolları `/api/v1` altında. OpenAPI sözleşmesinde hata kodlarını, sayfalamayı ve yetkileri belirt. Auth sağlayıcısı ve dağıtım altyapısı henüz seçilmedi.

### DD-01 · Kesin sağlık sözleşmesi

[Uygulama girişi](../apps/backend/src/main.ts) ve [e2e testi](../apps/backend/test/health.e2e-spec.ts) aynı [createApp](../apps/backend/src/create-app.ts) fonksiyonunu kullanır. `api/v1` öneki burada tanımlanır. Gerçek yerel sunucuda ve e2e testinde `GET /api/v1/health` HTTP 200 ve tam olarak `{"status":"ok"}` JSON gövdesini döndürür. `GET /health` HTTP 404 döndürür. Bu aşamada PostgreSQL, Prisma, kimlik doğrulama, ödeme, ürün arayüzü, bulut veya admin kurulmaz.

### DD-03 · Erişim kuralları

Önce kimlik, üyelik ve alan erişimini doğrula. Hesabı öğretmenin tuttuğu öğrenci kaydından ayır. Rol veya istemciden gelen alan kimliği tek başına yetki sağlamaz. Her işlemde sunucuda üyelik, kayıt ilişkisi ve görünürlük denetlenir. Veli bağlantısı kaldırılınca erişim kesilir. Başka öğretmenin öğrencisine, başka velinin çocuğuna, özel nota veya ekine ve grup arkadaşının ücretine erişimin reddini ayrı ayrı test et. DD-04'te hesapsız öğrenci oluşturma, listeleme ve yeniden açmayı bu sınırlar üzerinden doğrula.

### DD-03 öncesi veri modeli önerisi

Kimlik sağlayıcısı, alan paylaşımı ve yetkiler [açık kararlar](DECISIONS.md) arasındadır. Aşağıdaki ilişkiler, çokluklar ve kısıtlar bunlar netleştikten sonra Prisma şeması için değerlendirilecek. Öğretmen başına ayrı alan ve aynı öğrenciye her öğretmende ayrı profil bir seçenektir. Kurum desteği ileride değerlendirilebilir.

```mermaid
erDiagram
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

- Aday benzersizlikler `membership(workspace_id, user_id)`, `membership_role(membership_id, role)` ve `lesson_participant(workspace_id, lesson_id, student_id)`.
- Katılımcıyı aynı alandaki ders ve öğrenciye bağlayan bileşik yabancı anahtarlar değerlendirilebilir.
- Aday indeksleri gerçek sorgularla sınayın. Takvim için `(workspace_id, starts_at)`, öğrenci geçmişi için `(workspace_id, student_id, lesson_id)`.

| Sorumluluk | Önerilen yapılar |
|---|---|
| Kimlik ve alan | users, workspaces, memberships, membership_roles |
| Öğrenci ve aile | students, student_accounts, guardian_links, invitations |
| Gruplar | groups, group_members |
| Takvim | lesson_series, lessons, lesson_participants, lesson_requests |
| Ders içeriği | lesson_notes, student_notes, lesson_topics, attachments |
| Ödev | assignments, assignment_recipients, submissions |
| Finans | packages, package_movements, charges, receipts, expenses |
| Platform | subscriptions, notification_outbox, audit_events |

Bu tablo bir taslak. Her kayıtta ilgili öğretmen alanını ve sahiplik zincirini açık tut. Hesapsız öğrenci için users kaydı zorunlu olmasın. Bir öğrenci farklı öğretmenlerde ayrı kayda bağlanabilir. Kullanıcı e-postasından otomatik aile veya öğretmen ilişkisi çıkarma.

### DD-03 ve sonrası için önerilen REST yolları

| Yöntem ve yol | Amaç |
|---|---|
| GET /api/v1/me | Sunucunun doğruladığı kimlik, roller, alanlar |
| POST /api/v1/students | İlgili öğretmen alanında öğrenci oluştur |
| GET /api/v1/students | Sadece izinli öğrencileri sayfala |
| POST /api/v1/lessons | Öğretmen bir ders planlar |
| POST /api/v1/lessons/{id}/start | Yetki ve durum kontrolünden sonra başlat |
| POST /api/v1/lessons/{id}/complete | Yoklama, not ve ilgili hareketleri bir kez kaydet |

### DD-06–DD-09 · Ders ve finans tutarlılığı

DD-06 öncesinde [ürün kurallarındaki](PRODUCT.md) iptal, telafi, devamsızlık, düzeltme ve finans saklama sınırlarını karara bağla. Öğretmenin kişisel giderleriyle veliye gösterilecek ödeme durumunu ayır. Tüm finans verisini varsayılan olarak buluta taşıma.

Sunucuya ait ders tamamlama sonuçlarında tekrar gönderime karşı işlem anahtarı ve veritabanı kısıtları kullan. Aynı derse eş zamanlı iki istek geldiğinde hem aynı hem farklı işlem anahtarlarıyla tek sonuç ve gerekiyorsa yalnızca bir paket düşümü oluştuğunu test et. Gerekli kayıtları tek transaction içinde yap. Bildirim niyetini aynı transaction içinde sakla, bildirim gönderimini commit sonrasına bırak. Süreleri ve ders serilerini saat dilimiyle modelle. Parayı kayan noktalı sayıda tutma. Saat dilimi ve para hassasiyeti için ayrı testler yaz.

### Servis adayları

Firebase veya Supabase veri katmanı ekleme. Kimlik, bildirim, analitik, nesne depolama ve abonelik sağlayıcıları ayrı seçilir. Firebase FCM, Crashlytics, RevenueCat, R2, Redis, BullMQ ve Socket.IO aday servislerdir. İlk dikey akış bu servislere bağımlı olmamalı.
