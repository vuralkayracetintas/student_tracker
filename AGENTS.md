# Ders Defteri • Ortak proje talimatı

- Kullanıcıya Türkçe yanıt ver. Kod tanımlayıcıları İngilizce, kullanıcı metinleri Türkçe ve yerelleştirmeye uygun olsun.
- Yeni oturumda önce `docs/STATUS.md`, `docs/DECISIONS.md`, `docs/PRODUCT.md` ve `docs/ROADMAP.md` içindeki aktif görevi oku. İlgili iş için `docs/ARCHITECTURE.md` ve arayüz için `docs/design/DESIGN.md` ile `docs/design/FIGMA.md` dosyalarına bak. Sohbet geçmişine erişim varsayma.
- En güncel kullanıcı kararını uygula. İş kuralı ve görsel örnek çelişirse gerçek ürün kuralını koru, farkı raporla. Örnek adlar, tutarlar ve tarihler sabit iş kuralı değildir.
- Önce repo yapısını, mevcut değişiklikleri ve çalıştırılabilir komutları keşfet. Tek seferde yalnızca istenen görev üzerinde çalış. Başka aracın veya kullanıcının değişikliklerini silme. İstenmedikçe commit, push, canlı ortam işlemi veya veri sıfırlama yapma.
- Tek Git kökü `student_tracker/`. Flutter komutlarını `apps/mobile/` içinde çalıştır. Mevcut Flutter projesini yeniden oluşturma. NestJS için `apps/backend/`, Next.js için `apps/admin/` ayrıldı. Uygulama dizinlerinde Git deposu başlatma.
- Mobil Flutter + BLoC/Cubit. Karmaşık akışlarda BLoC, sade yerel durumlarda Cubit. Riverpod ekleme. Widget içinde HTTP, ücret hesabı veya yetki kararı yazma.
- Sunucu NestJS + TypeScript + PostgreSQL. Yetki, ders durumu, paket hareketi ve ücret kayıtları sunucunun sorumluluğunda. Erişimi kullanıcı ve ilgili kayıt ilişkisiyle denetle. Yalnızca seçilen role güvenme.
- Öğretmen kendi müfredatını oluşturmaz. Derslerde işlenen konular kaydedilir. Öğrenciden uygulama içinde özel ders ücreti alınmaz. Uygulama aboneliği ayrıdır.
- Sır, üretim verisi ve gerçek çocuk bilgisi kullanma. Testlerde sentetik veriler kullan. Konsept görselini ekran arka planı yapma. Arayüzü bileşenler halinde geliştir, açık ve koyu temayı birlikte doğrula.
- Kod değiştiğinde ilgili analiz ve testleri çalıştır. Kullanılmayan komutları başarı sayma. Sonuçta değişen dosyaları, test komutlarını, geçmeyen kontrolleri ve sonraki adımı belirt. Yazma yetkili görev sahibi docs/STATUS.md kaydını günceller. Salt okunur incelemelerde dosya değiştirme.
