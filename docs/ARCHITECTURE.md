# Teknik başlangıç

## Monorepo

Tek Git kökü `student_tracker/`. Mobil uygulama Flutter ve BLoC/Cubit, sunucu NestJS ve PostgreSQL, yönetim paneli Next.js kullanacak. Yönetim paneli aynı API üzerinden çalışacak.

```text
apps/mobile/    Mevcut Flutter projesi ve altı platform hedefi
apps/backend/   NestJS + TypeScript için ayrıldı
apps/admin/     Next.js için ayrıldı
docs/           Ürün, kararlar, görevler ve tasarım
```

OpenAPI ile istemci üretimi benimsenirse `packages/api-contracts/` eklenebilir.

## Mobil

Giriş noktası `apps/mobile/lib/main.dart`, başlangıç testi `apps/mobile/test/widget_test.dart`. Flutter komutlarının çalışma dizini `apps/mobile/`.

- Önerilen modüller `apps/mobile/lib/` altında yer alır. Uygulama kurulumu, yönlendirme ve bağımlılıklar için `app/`, ortak altyapı için `core/`, tema ve bileşenler için `design_system/`, işlevler için `features/` kullan.
- Veri akışı → Widget → BLoC veya Cubit → gerektiğinde use case → repository arayüzü → API ya da yerel kaynak. Önce sahte veri ile geliştirilip aynı arayüz üzerinden gerçek API'ye geçilebilir. Ağ cevabını UI modelinden ayır.
- Önce flutter_bloc, gerekirse bloc_test. GoRouter, Dio, Freezed, GetIt/Injectable, Drift ve Rive iş açıldıkça değerlendirilecek. Bütün bağımlılıkları peşinen kurma. Erişim anahtarlarını state loglarına veya genel kalıcı state deposuna yazma.
- Çevrim dışı ders notu taslakları ve bağlantı gelince eşitleme planı. Paket düşümünü ve tahsilatı sunucu doğrulamadan kesinleşmiş gösterme. Pomodoro için her saniye API çağırma.

## Sunucu

NestJS modüler monolit. Controller giriş doğrulaması ve HTTP cevabını, servis iş kurallarını, veri katmanı sorguları yönetir. Önerilen ORM Prisma. PostgreSQL şema değişikliklerini sürümlü migration ile yap. REST API için /api/v1 ve OpenAPI sözleşmesi önerilir. Auth sağlayıcısı ve dağıtım altyapısı henüz seçilmedi.

### Veri modeline başlangıç

| Sorumluluk | Önerilen yapılar |
|---|---|
| Kimlik ve alan | users, workspaces, memberships, membership_roles |
| Öğrenci ve aile | students, student_accounts, guardian_links, invitations |
| Gruplar | groups, group_members |
| Takvim | lesson_series, lessons, lesson_participants, lesson_requests |
| Ders içeriği | lesson_notes, lesson_topics, attachments |
| Ödev | assignments, assignment_recipients, submissions |
| Finans | packages, package_movements, charges, receipts, expenses |
| Platform | subscriptions, notification_outbox, audit_events |

Bu tablo bir taslak. Her kayıtta ilgili öğretmen alanını ve sahiplik zincirini açık tut. Hesapsız öğrenci için users kaydı zorunlu olmasın. Bir öğrenci farklı öğretmenlerde ayrı kayda bağlanabilir. Kullanıcı e-postasından otomatik aile veya öğretmen ilişkisi çıkarma.

### İlk API sözleşmesi önerisi

| Yöntem ve yol | Amaç |
|---|---|
| GET /api/v1/health | Yerel sağlık kontrolü, 200 ve {"status":"ok"} |
| GET /api/v1/me | Sunucunun doğruladığı kimlik, roller, alanlar |
| POST /api/v1/students | İlgili öğretmen alanında öğrenci oluştur |
| GET /api/v1/students | Sadece izinli öğrencileri sayfala |
| POST /api/v1/lessons | Öğretmen bir ders planlar |
| POST /api/v1/lessons/{id}/start | Yetki ve durum kontrolünden sonra başlat |
| POST /api/v1/lessons/{id}/complete | Yoklama, not ve ilgili hareketleri bir kez kaydet |

Ders bitirmede tekrar gönderime karşı işlem anahtarı ve veritabanı kısıtları kullan. Aynı dersi iki farklı anahtarla eş zamanlı bitirme durumunu da test et. Gerekli kayıtları tek transaction içinde yap. Bildirim niyetini aynı transaction içinde sakla, bildirim gönderimini commit sonrasına bırak. Süreleri ve ders serilerini saat dilimiyle modelle. Parayı kayan noktalı sayıda tutma.

Firebase FCM, Crashlytics, RevenueCat, R2, Redis, BullMQ ve Socket.IO aday servislerdir. İlk dikey akış bu servislere bağımlı olmamalı.
