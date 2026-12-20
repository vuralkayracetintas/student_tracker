# Küçük teslimlerle geliştirme

Bu sıralama öneridir. Görev numarası DD, tasarım numarası D ile başlar. Her adımın kabul ölçütü ayrı. Önce çalışır tek akış, ardından kapsam genişletme.

| Görev | İş | Kabul ölçütü |
|---|---|---|
| DD-00 | Salt okunur envanter | Proje kökü, mevcut uygulamalar, Flutter/Dart, Node, paket yöneticisi, Git durumu, test komutları ve eksikler raporlanır. |
| DD-01 | Uygulama iskeletleri | `apps/mobile` korunur ve açılır. `apps/backend` içinde NestJS `GET /api/v1/health` isteğine 200 ve `{"status":"ok"}` döner. İki tarafta başlangıç testleri geçer. |
| DD-02 | Öğretmenin günü D01 | Fake repository, DashboardBloc ve tema seçimi. İki tema, yükleniyor, boş, hata/yeniden dene ve dolu görünüm. Küçük ekran taşması kontrol edilir. |
| DD-03 | Kimlik ve alan modeli D05–D09 | Kimlik sağlayıcısı kararı alınır. Göç dosyaları, çoklu rol ve alan erişim testleri yazılır. Yetkisiz rol değişimi reddedilir. |
| DD-04 | İlk uçtan uca akış D11, D12, D02 | Öğretmen hesapsız öğrenci oluşturur. Kayıt yeniden açıldığında görünür. İkinci öğretmen erişemez. |
| DD-05 | Veli ve öğrenci davetleri D08, D13 | Süreli davet bir kez kullanılır. Bağlantısı olmayan kişi çocuğun verisini okuyamaz. |
| DD-06 | Bireysel ders D17–D28 | Öğretmen planlar, başlatır ve bitirir. Çifte istek tek sonuç üretir. Öğrenci programında ilgili ders görünür. Özel not sızmaz. |
| DD-07 | Grup ve ödev D14–D16, D29–D34 | Tek grup dersinde devamsızlık ve ödev teslimi kişi bazında ayrılır. |
| DD-08 | Öğrenci ve veli D03, D04, D41–D58 | Talep ve saat önerisi onayı, katılım ve gelişim. Velide yalnız bağlı çocuk verisi gösterilir. |
| DD-09 | Finans D35–D40 | Saklama kararı netleşir. Aynı ders iki kez paket düşmez. Kısmi tahsilat doğru bakiye üretir. |
| DD-10 | Yayın hazırlığı ve ek özellikler | Bildirimler, odak modu, abonelik, raporlar, erişim ve cihaz testlerini ayrı görevlere böl. `apps/admin` altındaki Next.js panelini ayrı teslim olarak planla. |

## Test düzeni

`apps/mobile/` içinde sırasıyla `flutter pub get`, `flutter analyze` ve `flutter test` çalıştır. Flutter SDK bulunmuyorsa kaydet. DD-01 ile backend kurulduğunda `apps/backend/package.json` ve ilgili kilit dosyasını oku. Gerçek paket yöneticisinin test, build ve e2e komutlarını kullan. Testi üretim veritabanında çalıştırma. Sağlık kontrolü örneği, yerel sunucu 3000 portundaysa `curl -i http://localhost:3000/api/v1/health`. Mobil ağ bağlantısını test ederken fiziksel cihazda localhost bilgisayarı göstermez.
