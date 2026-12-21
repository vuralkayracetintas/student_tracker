# DD-04 · Öğrenci yönetimi

21 Aralık 2026 · Başlangıç `main` / `0780529` · [Kritik görev](AI_WORKFLOW.md) · [Güncel kanıtlar](STATUS.md)

**DONE · 22 Aralık 2026** · Kabul ölçütleri karşılandı ve kullanıcı görevin kapatılmasını onayladı. Bağımsız canlı Figma karşılaştırması ve iOS süreç kontrolü [yol haritasında](ROADMAP.md#dd-04--öğrenci-yönetimi) izleniyor.

## Ürün sınırı

[Karar 24](DECISIONS.md) her öğretmenin kendi alanında hesap gerektirmeyen bağımsız kayıtlar açmasını kesinleştirir. Aynı adla iki kayıt yapılabilir. Aramada isim benzerliği kayıtları birleştirmez. Ad soyad ve ders zorunlu, sınıf ve hedef isteğe bağlıdır. Düzenleme, silme, arşiv, davet, veli bağlantısı, iletişim, ders planlama ve finans işlemi yoktur. D65 ertelendi. DD-05 başlamadı.

## Mobil akış

| Ekran | Açık ve koyu Figma düğümleri | Beklenen davranış |
|---|---|---|
| D11 Öğrencilerim | 4:1902 ve 4:2295 | D01 alt menüsünün ikinci simgesi gerçek listeyi açar. Aramayı temizleme, boş liste, sonuç bulunamadı, hata, tekrar deneme ve sayfalama desteklenir. |
| D12 Yeni öğrenci | 4:1981 ve 4:2374 | Boş zorunlu alanlar kaydı durdurur. Gönderim sürerken ikinci gönderim ve geri çıkış engellenir. Ağ hatasında girilen bilgiler korunur. Oturum veya yetki kaybında form kapatılır. |
| D02 Öğrenci profili | 3:94 ve 3:402 | Başarılı kaydın sonucu açılır. Listeden açılışta profil yeniden istenir. Geri dönüş mevcut arama ve sayfayı korur. Yeni kayıt sonrası liste ilk sayfadan filtresiz açılır. |

[Görsel uyarlamalar](design/DESIGN.md) ve [Figma bağlantıları](design/FIGMA.md) iki tema için geçerlidir. D01 hâlâ örnek programdır. Liste yalnız öğretmene açılır. Öğrenci ve veli D09'da kalır.

SessionCubit oturumu, [StudentsCubit](../apps/mobile/lib/features/students/presentation/students_cubit.dart) ekran ve istekleri yönetir. Arama 320 ms bekler. Geç kalan yanıt yeni sonucu değiştiremez. 401 sonrasında karşılama ekranında oturumun sona erdiği açıklanır. 403 sonrası kullanıcıya erişim uyarısı gösterilir ve üyelik bilgileri yeniden sorgulanır. Eşzamanlı oturum kontrolünde erişim reddedilirse güvenli kontrol ekranı tekrar deneme sunar. Öğrenci verileri kalıcı cihaz deposuna yazılmaz.

## Teknik seçimler

[Migration](../apps/backend/prisma/migrations/202612210002_dd04/migration.sql) yalnız Student tablosunu ve iki indeksi ekler. Workspace silme kısıtı bağlı öğrencileri korur. Mevcut hesaplar ve oturumlar değişmez. Gerçek veri içeren bir ortamda geri dönüş gerekirse önce yazmayı durdur, arama anahtarlarını döneceğin sürümün kurallarıyla özgün adlardan yeniden üret ve kayıtları koru. Tablo silme veya veritabanı sıfırlama yapma.

[Karar 25](DECISIONS.md) için [ikinci DD-04 migration dosyası](../apps/backend/prisma/migrations/202612210003_dd04_search/migration.sql) eski sürümün Türkçe küçük harfe çevrilmiş NFC anahtarlarını günceller. Eski yazıcıları durdur, migration uygula ve yeni sunucuyu başlat. Değişen alan yalnızca `searchName`. Dönüşüm kayıplı olduğu için eski anahtarları düz harflerden tahmin etme.

| Sözleşme | Sonuç |
|---|---|
| `GET /api/v1/students?q=ışık&page=1` | 200 · items, total, page ve pageSize. Her satırda id, fullName, subject ve grade. Hedef yalnız profilde. |
| `POST /api/v1/students` | 201 · Profil. fullName en çok 120, subject 80, grade 40 ve goal 300 karakter. Boş isteğe bağlı alanlar gönderilmez. |
| `GET /api/v1/students/{id}` | 200 · Liste satırı ve goal. Başka alanın kaydı ve bulunmayan UUID aynı 404 yanıtını alır. |

- [Sunucu](../apps/backend/src/students/students.service.ts) Bearer oturumunu, etkin kullanıcıyı, öğretmen seçimini, o kullanıcıya ait etkin üyeliği ve etkin alan sahipliğini doğrular. Alanı oturumdan çıkarır. İstemciden kullanıcı veya alan kimliği almaz. Geçersiz girdi 400, geçersiz oturum 401, yetkisiz bağlam 403 döner.
- Arama ad soyad içinde NFC ve Türkçe küçük harf dönüşümünden sonra hem sorguda hem kayıtta ç, ğ, ı, ö, ş, ü harflerini sırasıyla c, g, i, o, s, u ile eşleştirir. SQL desen karakterleri düz metin olarak aranır. Sonuçlar oluşturma zamanı ve UUID'ye göre azalan sırayla, 20'şer gelir. Toplam ve sayfa aynı veritabanı görünümünden okunur. Farklı sayfa istekleri arasında yeni kayıtlar sıralamayı kaydırabilir.
- Mobil uygulama değişmeyen formun tekrarında aynı 32 haneli onaltılık requestId değerini gönderir. Aynı alan ve anahtarla eşzamanlı gönderim tek kayıt verir. Farklı gövdeyle aynı anahtar 409 döndürür. Anahtar yoksa sunucu yeni anahtar üretir. Formdan çıkıp yeniden açmak yeni kayıt başlatır.
- Arama metni kişisel bilgi içerebilir. Gerçek veri öncesi proxy ve izleme günlüklerinde sorgu değerlerini dışla. Kayıt gövdesi, token ve öğrenci adlarını raporlama. Büyük listelerde alt dize aramasının performansını gerçekçi sentetik verilerle ölç.

## Kabul ve devir

[Yerel rehber](../BASLA.md) ile bağımsız bir test veritabanında migration, [OpenAPI](../apps/backend/src/auth/openapi.ts), tip kontrolü, derleme, birim ve e2e testlerini doğrula. İkinci öğretmen liste, arama veya profil yoluyla ilk öğretmenin öğrencisine erişememeli. Etkin olmayan üyelik ve alan ile iptal edilmiş oturum ayrıca sınanmalı.

İki temada 390 × 844 ve 320 × 568, büyütülmüş yazı ve klavyeyle gezintiyi dene. [Cihaz testi](../apps/mobile/integration_test/session_test.dart) yeni hesapla alan açmayı, iki öğrenci oluşturmayı, oturumu geri yüklemeyi, “isik” aramasında yalnız “Örnek Işık” kalmasını, profili açmayı ve çıkışı kapsar. Uygulama ağacını yeniden kurmak işletim sistemi sürecini yeniden başlatma kanıtı sağlamaz.

Claude Code bağımsız incelemesi ve ardından Antigravity QA sonucu zorunlu. [Devir istemleri](PROMPTS.md) ilk inceleme için 16, düzeltmeler için 16B ve QA için 17. bölümde. Çalışmayan kontroller ve kabulü etkileyen bulgular [durum kaydında](STATUS.md) açık kalır.
