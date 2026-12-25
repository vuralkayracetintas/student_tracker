# Ürün ve iş kuralları

Ders Defteri, özel dersin planlanması, ders sırasındaki kayıt ve ardından yapılan takibi bir araya getirir. İlk hedef kitlesi bağımsız öğretmen, öğrenci ve velidir. Türkçe, iOS ve Android başlangıç kabulüdür. Ders Defteri çalışma adıdır.

## Roller ve erişim

- [Karar 18](DECISIONS.md) uyarınca ortak giriş e-posta ve şifreyle yapılır. Kayıtta e-posta doğrulama ve unutulan şifreyi yenileme desteklenir.
- [Karar 20](DECISIONS.md) uyarınca her öğretmen tek bir özel çalışma alanı açabilir. Hesap açmak tek başına öğretmen yetkisi vermez. İlk sürümde kurum veya ortak öğretmen yönetimi yoktur.
- [Karar 21](DECISIONS.md) ile ilk sürümde öğretmen, öğrenci ve veli rolleri bulunur. Örneğin aynı hesap hem veli hem öğretmen olabilir. Farklı hesaplar otomatik olarak birleştirilmez. Girişten sonra tek bağlı rol otomatik seçilir. Birden fazla rol varsa kullanıcı bağlı roller arasından seçim yapar. Rol seçimi yeni yetki vermez.
- Seçilen rol birden fazla alanda geçerliyse kullanıcı alanı seçer ve aynı hesapla alanlar arasında geçiş yapabilir. Örneğin öğrenci matematik ve İngilizce öğretmenlerinin alanlarını ayrı ayrı açabilir. Bir öğretmen de başka bir alana veli olarak bağlanabilir.
- Öğretmen uygulama hesabı olmayan bir öğrenci kaydı açıp bu öğrenciye ders planlayabilir. Ders, sınıf, hedef, ücret ve veli bilgileri gerektiği kadar alınır. Öğrenci ve veli sonradan kendilerine özel ayrı davetlerle bağlanır. Her davet yalnız ilgili rol için geçerlidir. Bir öğrencinin birden çok öğretmeni, bir velinin birden çok çocuğu olabilir. Bir öğretmenin oluşturduğu özel kayıtlar diğer öğretmene açılmaz.
- Veli sadece bağlantısı doğrulanan çocuğun dersini, katılımını, paylaşılan notunu, ödev durumunu, gelişimini ve ilgili ödeme durumunu okuyabilir. Öğretmen gideri, başka öğrenci ve özel notlar kapalıdır.
- Öğrenci kendi programını, paylaşılan ders notlarını ve ödevlerini takip eder. Grup arkadaşlarının ücret ve teslim bilgilerini görmez.
- Yönetim panelinde öncelik platform aboneliği ve işletim verileridir. Kullanıcı yönetimi, destek, özellik bayrakları ve denetim kayıtları bu kapsamdadır. Platform yöneticisi öğretmenlerin özel notlarına, öğrenci bilgilerine ve öğretmenlerin kişisel finans kayıtlarına erişemez. Platform geliri ile öğretmenin ders gelirini ayır. [Karar 42](DECISIONS.md) ile ilk sürüm özet sayıları, öğretmen hesaplarını, hediye Plus üyeliğini, hesap dondurmayı ve denetim kaydını kapsar. Destek ve özellik bayrakları sonraya kalır.

## DD-04 · Öğrenci kayıtları

[Karar 24](DECISIONS.md) ile öğretmen kendi alanında ad soyad ve ders girerek öğrenci ekler. Sınıf ve hedef isteğe bağlıdır. Öğrenci hesabı gerekmez. Aynı isimdeki kayıtlar birbirinden bağımsızdır. Öğretmen yalnız kendi listesini arar ve profili yeniden açar. Ücret, iletişim, davet, veli bağlantısı ve arşiv bu teslimde yer almaz.

[Karar 25](DECISIONS.md) ile Türkçe harfler düz karşılıklarıyla da aranabilir. “sule” araması aynı alandaki “Şule” ve “Sule” kayıtlarını ayrı ayrı gösterir. Adlar girildiği biçimde görünür.

## Girişten sonra

[Karar 22](DECISIONS.md) uyarınca henüz rolü olmayan yeni kullanıcı kendi öğretmen alanını açabilir veya davetle katılmayı seçebilir. DD-03'te davet seçeneği yalnız bilgilendirmeye yönlendirir. Davet kabulü DD-05'te açılır.

Etkin rol ve alan doğrulandığında öğretmen “Öğretmenin günü” ekranına gider. Sağ üstteki profil simgesi “Hesabım” ekranını açar. Öğrenci “Öğrencinin günü”, veli “Veli özeti” ekranına gider ve “Hesabım”ı alt menüden açar. Kullanıcı buradan rolünü veya çalışma alanını değiştirebilir ve çıkış yapabilir.

## Oturum ve çıkış

[Karar 23](DECISIONS.md) uyarınca aynı hesap birden fazla cihazda açık kalabilir. Uygulama yeniden açıldığında geçerli oturum için şifre sorulmaz. Oturum bilgileri cihazın güvenli depolama alanında saklanır.

Her cihazdaki oturum, son kullanımından itibaren 30 gün kullanılmazsa sona erer. Örneğin telefonu her gün kullanmak tabletteki oturumun süresini uzatmaz. Hesabım'dan çıkış yalnız kullanılan cihazı etkiler. Şifre başarıyla yenilendiğinde tüm cihazlarda yeniden giriş gerekir. Sunucu gerektiğinde oturumu iptal edebilir.

## Ders yaşam döngüsü

1. Öğretmen bireysel veya grup dersi planlar. Saat, süre, tür, yer veya bağlantı ve tekrar düzenini seçer. Müsaitlik, tatiller, ders araları ve çakışmalar dikkate alınır. Öğrenci talep gönderir. Öğretmen onaylayınca ders kesinleşir. Başka saat önerirse öğrencinin kabulü gerekir. Erteleme ve iptal taleplerinde de durum görünür olmalıdır.
2. Dersin ana durumları planlandı, sürüyor, tamamlandı, ertelendi ve iptal edildi. Yanlış başlatılan dersi öğretmen onayla planlandı durumuna döndürebilir. Sayaç sıfırlanır, notlar korunur ve katılım ya da bedel yazılmaz. Saati geçip sonuçlanmayanlar işlem bekleyenler listesinde görünür. Devamsızlık kişi bazında tutulur. Grup dersi bir öğrencinin yokluğu yüzünden iptal olmaz.
3. Öğretmen dersi başlatıp duraklatabilir. Geçen süre, önceki notlar, kontrol edilecek ödevler ve işlenen konular gösterilir. Not seçenekleri yalnızca öğretmen, öğrenciyle, veliyle veya her ikisiyle paylaşım. Varsayılan özel. Dosya bağlantısı notun erişim sınırını korur. Öğretmen paylaşımı geri aldığında not ve eki özel olur. Sonra alıcı seçerek yeniden paylaşabilir.
4. Grup dersinde içerik ortak olabilir. Yoklama, not, ücret, paket hakkı ve ödev teslimi kişi bazındadır. Bitişte katılım, konu, ödev, değerlendirme, sonraki hedef ve gerekiyorsa paket hareketi veya ders bedeli tutarlı kaydedilir. Tekrar gönderim çifte kayıt yaratmaz. Ders ücreti oluşturulması ödeme alındığı anlamına gelmez.
5. Seri için “Yalnız bu ders”, “Bu ve sonrası” ve tüm seri seçenekleri vardır. “Bu ve sonrası” ile taşınan dersler ayrı bir seri oluşturur. Eski ve yeni seri birbirinden bağımsız düzenlenir. Tamamlanan derslerin tarihsel bedeli ve katılımı yeniden hesaplanmaz.

## Diğer akışlar

- Ödevler kişi veya gruba atanır. Öğrenci bazlı çalışma, teslim, kontrol, düzeltme ve tamamlanma. Doğru, yanlış ve boş sayıları, soru görseli ve kaynaklar kaydedilebilir. Gecikme teslim tarihine göre belirlenir. Soru, sayfa, fotoğraf, dosya, video, tekrar ve deneme desteği.
- Konu geçmişi gerçekleşen derslerden oluşur. Öğretmen müfredat editörü yok. Toplam konu hedefi tanımlı değilse yüzde gösterme. Ödev, katılım, sınav başarısı ve bireysel çalışma süresini ayrı ölç.
- Öğretmen dışarıda aldığı ödemeyi elle kaydeder. Desteklenebilecek modeller ders başı, saatlik, paket, aylık, haftalık, deneme ve öğrenciye özel fiyatlardır. Kısmi tahsilat, gecikmiş bakiye, gider ve raporlar. Dersin ödeme durumuyla abonelik erişimini karıştırma.
- Öğrenciye ödeve bağlı Pomodoro, odak süresi, yanlış defteri, hedefler, deneme, kişisel rozetler ve çalışma planı. Veliye bağlı çocuk için paylaşılan ödevler, ilerleme ve haftalık değerlendirme.
- İlerleyen aşamalarda bildirim, şablonlar, arşiv, PDF/Excel dışa aktarma, takvim entegrasyonu, çevrim dışı taslaklar, widget, sesli not ve yapay zekâ destekli taslaklar. Öğretmen onaylamadan yapay zekâ değerlendirmesi paylaşılmaz.

## DD-06 · Ders ve finans sınırı

[Karar 28](DECISIONS.md) gereği iptal ve erteleme ücretsizdir. Bağlı telafi tamamlandığında bir kez hak düşer veya bedel yazılır. Devamsızlık ücretsizdir, öğretmen ders bazında aksini seçebilir. Saatlik ücret duraklamalar çıkarıldıktan sonraki net süreye dayanır. Gerekçeli düzeltmeler eski etkiyi geri alır ve yeni sonucu bir kez uygular. Geçmiş saklanır.

Giderler yalnız öğretmenin cihazında kalır. Ders bedeli, paket ve tahsilatlar sunucu üzerinden eşitlenir. Veli yalnız bağlı çocuğun ödeme durumunu görebilir. Hesap silme, saklama süreleri, abonelik fiyatları, bulut sağlayıcısı ve yayın kimlikleri için [açık kararlar](DECISIONS.md) geçerlidir.

## DD-05 · Öğrenci ve veli davetleri

Öğretmen kendi öğrenci profilinde ayrı davet başlatır. Doğrulanmış hesap kodu inceler ve onaylar. Davet hedef rolü dışında yetki vermez. Kabulden önce çocuk bilgisi görünmez. D09'da etkin alan ve role ait bağlantılar gösterilir. D03/D04 kapsamı açılmaz.

[Karar 26](DECISIONS.md) uyarınca öğretmen 24 saatlik tek kullanımlık kodu kopyalayıp kendisi iletir. Yalnız davet edilen adresi doğrulamış hesap katılabilir. Öğretmen kodu iptal edebilir veya yenileyebilir. Yeni kod eskisini geçersiz kılar.

Bir kayda en fazla bir öğrenci hesabı ve birden çok veli bağlanabilir. Aynı hesap aynı kayıtta iki rol alamaz. Öğretmen bağlantıyı kaldırabilir. [Teknik plan](DD-05-TEKNIK-PLAN.md) erişim ve iptal akışını açıklar.

## DD-07 · Gruplar ve teslimler

[Karar 29](DECISIONS.md) ile gruba sonradan katılan ya da gruptan ayrılan öğrenci için önceki planlar ve ödevler değişmez. Ortak ders fiyatı kişi bazında değiştirilebilir. Öğretmen elden teslimi kaydeder, kontrol eder ve gerektiğinde ilgili öğrenciden düzeltme ister. Kaynaklar, öğrenci dosyası ve şablonlar öğretmen alanındadır. İlk kapsam metin, bağlantı ve küçük görselle sınırlıdır.

## DD-08 · Öğrenci ve veli deneyimi

[Karar 32](DECISIONS.md) ile öğrenci ödevini isteğe bağlı not ve küçük görselle uygulamadan teslim eder. Her deneme geçmişte kalır. Öğretmen düzeltme istediğinde yeniden teslim edebilir. Çalışma planını kendisi yapar ve yalnız kendisi görür.

Veli bağlı çocuğun derslerini, katılımını, işlenen konuları, paylaşılan notları, ödev durumunu, geri bildirimi ve sonuçları okur, kayıt değiştirmez. Birden çok çocuk ayrı gösterilir. Öğretmenin ders sonu değerlendirmesi ve sonraki hedefi iki role de kapalıdır. Raporlar katılımı, ödevleri ve deneme sonuçlarını ayrı gösterir. [Teknik plan](DD-08-TEKNIK-PLAN.md).

[Karar 33](DECISIONS.md) ile öğrenci odak süresini, yanlış defterini, denemelerini ve rozetlerini yalnız kendisi görür. [Karar 37](DECISIONS.md) ile öğretmen yalnız haftalık toplam odak süresini görür. Odak süresini sunucu ölçer, mola sayılmaz. Erken biten oturumun gerçek süresi yazılır. Net, denemede seçilen kurala göre hesaplanır. Rozetler yalnız çabaya dayanır. [Teknik plan](DD-08A-TEKNIK-PLAN.md).

[Karar 35](DECISIONS.md) ile paket satışta tamamen borç yazılır, dönem ücretini öğretmen elle ekler. 7 gün ödenmeyen borç gecikmiştir, tahsilat en eski borçtan düşülür. Veli bağlı çocuğun borcunu, hareketlerini ve kalan ders hakkını okur. Tahsilat notu ve giderler veliye, bütün ödeme bilgisi öğrenci hesabına kapalıdır. [Teknik plan](DD-09-TEKNIK-PLAN.md).

## DD-10A · Bildirimler ve hatırlatmalar

[Karar 36](DECISIONS.md) ile haberler uygulama içi listede görünür, ders ve ödev hatırlatmalarını telefon kurar. Geciken borcu yalnız öğretmen görür. Sessiz saatlerde telefonda hatırlatma çıkmaz ve ertelenmez. Tercihler hesap, alan ve role özeldir. [Teknik plan](DD-10A-TEKNIK-PLAN.md).

## DD-10C · Gelişim raporu ve dosyalar

[Karar 37](DECISIONS.md) ile öğretmen, öğrencinin aylık raporunu görür ve PDF ya da kendisine özel Excel ödeme dökümü kaydeder. Veli bağlı çocuğun haftalık özetini PDF olarak kaydeder. İki PDF de yalnız velinin uygulamada görebildiği bilgileri içerir. Ödeme, gider, özel not, değerlendirme ve odak süresi girmez. [Teknik plan](DD-10C-TEKNIK-PLAN.md).

## DD-10B · Ders Defteri Plus üyeliği

[Karar 38](DECISIONS.md) ile üyelik yalnız öğretmenin hesabına bağlıdır ve ders ödemelerinden bağımsızdır. Akıllı özet dışındaki bütün özellikler ücretsizdir. Satın alma henüz kapalıdır, fiyat gösterilmez. Yenilemesi kapatılan üyelik dönem sonuna kadar sürer. [Teknik plan](DD-10B-TEKNIK-PLAN.md).

## DD-10J · Akıllı özet

[Karar 39](DECISIONS.md) ile öğretmen tamamlanan her ders için bir özet hazırlar, alıcıyı seçer ve onaylar. Onaydan önce öğrenci ve veli taslağı görmez. Paylaşım geri alınabilir. Plus özelliğidir. Yapay zekâ henüz bağlı değildir. [Teknik plan](DD-10J-TEKNIK-PLAN.md).

## DD-10H · Mesajlar

[Karar 40](DECISIONS.md) ile öğretmen bağlı öğrenci ve veliyle bire bir yazışır, mesaja bir fotoğraf ekleyebilir. Sohbeti yalnız iki tarafı okur, veli çocuğunun yazışmasını göremez. Gönderen mesajını geri çekebilir. Bağlantı kaldırılınca sohbet kapanır. [Teknik plan](DD-10H-TEKNIK-PLAN.md).

## DD-10I · Takvim ve ana ekran aracı

[Karar 41](DECISIONS.md) ile kullanıcı derslerini telefonundaki bir takvime yazdırabilir ve ana ekrana sıradaki dersi gösteren araç ekleyebilir. Öğrenci adı ikisinde de kapalı başlar. Çıkış veya rol değişimi dersleri telefondan siler. [Teknik plan](DD-10I-TEKNIK-PLAN.md).
