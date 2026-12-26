# DD-10I · Takvim ve ana ekran aracı

[Karar 41](DECISIONS.md) ve [kabul](ROADMAP.md) uyarınca D63 ve D81. Çocuk verisi uygulamanın dışına çıktığı için kritik kapsam. Google hesabı bağlama, takvim aboneliği, çevrim dışı kullanım ve yedekleme kapsam dışıdır.

## Sunucu

`GET /agenda` ([servis](../apps/backend/src/agenda/agenda.service.ts)) seçili rolün son 7 ve gelecek 60 gündeki derslerini ve en çok 20 ödevini verir. Yer, bağlantı, not, ücret ve hedef yanıtta yoktur. İptal edilen ve ertelenen dersler gelmez. Öğretmene kontrol bekleyen, öğrenci ve veliye açık ödevler gelir. Migration yoktur.

## Mobil

[Bağlantılar özelliği](../apps/mobile/lib/features/connections/presentation/connections_cubit.dart) takvimi ve aracı açık hesapla birlikte tutar.

- **Tercihler** · Telefonda, alan ve rol başına saklanır. Takvim kapalı, araçlar açık, adlar gizli başlar.
- **Takvim** · [Yazıcı](../apps/mobile/lib/features/connections/data/phone_calendar.dart) her etkinliğin açıklamasına dersin kimliğini koyar. Yalnız bu işareti taşıyan etkinlikleri değiştirir. Değişmeyen ders yeniden yazılmaz.
- **Araç** · Uygulama bir haftalık dersleri ve en çok üç ödevi ortak alana yazar. Gizlenen ad ve kapatılan aracın bilgisi bu alana hiç yazılmaz. Bir hafta güncellenmeyen araç uygulamayı açmayı ister.
- **Yenileme** · Açılışta, uygulamaya dönüşte, ana sayfada ve bu cihazdan yapılan kayıttan sonra. Araç, ders başlangıcı ve bitişinde kendisi yeniden çizilir.
- **Hesap değişimi** · Çıkış, oturum sonu, rol veya alan değişimi dersleri takvimden ve araçtan siler. Bağlantı yokken yeniden açılış silmez. Adı gizlemek bağlantı olmadan da çalışır. Ders listesi o açılışta hiç okunmadıysa, tercihi değişen takvim veya araç bağlantı gelene kadar boş kalır.
- **Ortak kod** · Hatırlatmalar da artık [OwnerFollower](../apps/mobile/lib/app/owner_follower.dart) ile hesabı izler.
- **Yerel kod** · iOS `LessonWidgets` uzantısı ve `group.com.example.studentTracker` uygulama grubu, Android'de iki araç sağlayıcısı.
- **Paketler** · `device_calendar_plus` takvim, `home_widget` ortak alan ve yeniden çizim için.

## Uygulama yorumları ve sınırlar

Ürün sahibi değiştirebilir.

- Çıkış yapınca veya rol değiştirince dersler telefonun takviminden de silinir. Geçmiş dersler takvimde 7 gün kalır.
- Araçta ad başlangıçta gizlidir. Tasarımdaki “Kilit ekranında isimleri gizle” yerine ad araca hiç yazılmaz, böylece her yerde gizli kalır.
- Başka cihazdan yapılan değişiklik, bu telefonda uygulama açılınca takvime ve araca yansır.
- Takvim izni sonradan kapatılırsa uygulama yazdığı dersleri silemez. İzin yeniden açılınca düzeltir.
- iCloud veya başka bir hesabın takvimi diğer cihazlara ve paylaşılan kişilere de gider. Seçim ekranı bunu söyler.
- Kullanıcı etkinliğin açıklamasını silerse uygulama o etkinliği artık tanımaz ve dersi yeniden ekler.
- Uygulama grubu gerçek iPhone'da Apple hesabına kayıt gerektirir. Kalıcı kimlik [karar 44](DECISIONS.md) ile seçildi, kayıt henüz yapılmadı.
