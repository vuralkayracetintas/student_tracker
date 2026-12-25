# Mobil tasarım rehberi

[Figma ekranları](FIGMA.md) · [Ekran verisi](screens.json) · [İlk konsept](konsept.png)

Her görev için ilgili ekran kodunu ve iki temayı bul. Tasarım erişimi varsa güncel frame'i incele. Bu klasörde bağlantılar ve ilk görsel fikir var. Tüm ekranların dışa aktarımı yok. Erişim yoksa referansla yaklaşık çalıştığını açıkla. Arayüzü ekran görüntüsünden oluşturma. Çizimler için orijinal tasarım dosyasından ayrı dışa aktarılan varlıkları tercih et.

## Görsel dil

390 × 844 tasarım referansı. Kenarlarda yaklaşık 20, kart aralarında 12 mantıksal piksel. İçeriğe göre kaydırma ve esnek yükseklik. Fraunces Black güçlü başlıklar, DM Sans Medium/Bold gövde. Türkçe harfleri kontrol et. Yuvarlak kapsül menü, hafif eğimli tarih etiketi, elde çizilmiş vurgu çizgileri, pastel organik kartlar. Renkli kart üzerindeki metin iki temada da koyu. Durumları renk yanında yazıyla da belirt.

| Anlam | Açık | Koyu |
|---|---|---|
| Zemin | #FFF9F1 | #1C1922 |
| Ana yazı | #251F22 | #FFF5E9 |
| İkincil yazı | #655E64 | #CFC4CF |
| Kenar | #E1D9D3 | #4B4350 |
| Yumuşak zemin | #F2ECE7 | #332F3C |
| Yüzey | #FFFDF9 | #27232E |
| Lavanta | #DFC2FA | #C7A4EA |
| Nane | #BCE6CF | #92D5B5 |
| Pembe | #F9C4DD | #E6A2C2 |
| Sarı | #FFE082 | #F8CD66 |
| Vurgu | #B589DF | #D2A7FA |
| Kart yazısı | #221D24 | #211D21 |
| Menü | #262326 | #FBF3EA |
| Menü yazısı | #FFFBF3 | #211D24 |

Flutter'da ortak ThemeData ve gerekiyorsa ThemeExtension kullan. DD-02 için ThemeCubit kullan. Sistem, açık ve koyu tercihlerini desteklemek önerilir. Sayfaya özel sabit renklerden kaçın. Hareketi azalt ayarına uy.

## İlk uygulama

D01 öğretmenin gününde günlük program, öğrenci sayısı, haftalık ders, sıradaki ders ve alt menü. D02 öğrenci profili ve ders günlüğü. D03 Öğrencinin günü, öğrencinin görevlerini içerir. D04 veli özeti. Görseldeki ders sayıları örnektir. Önce D01'i iki temada ve boş/yükleniyor/hata/dolu durumlarıyla doğrula. 390 × 844, dar ekran ve büyütülmüş yazıyla her iki temada taşma testi yap. Sahte repository ile hata sonrası yeniden denemenin dolu duruma döndüğünü hem DashboardBloc hem widget testinde doğrula. D01'den D23'e, oradan D24 ve D26'ya geçişler ders akışının hedefidir.

## DD-03 · Hesabım'a erişim

[Karar 22](../DECISIONS.md) ile D01'in sağ üstüne D09 Hesabım ekranını açan bir profil simgesi eklenecek. Bu, DD-02'de incelenen D01 tasarımına gelen bir ek. Bildirim simgesini koru. İki simgenin dokunma alanlarını ve erişilebilirlik etiketlerini ayır. Açık ve koyu temada, dar ekranda ve büyük yazıda selamlama metniyle çakışmadıklarını doğrula.

DD-08 ile öğrenci D03, veli D04 ile başlar. D09 etkin rolü ve alanı gösterir. Kullanıcı buradan rol veya alan değiştirebilir ve çıkış yapabilir.

## DD-04 · Liste, kayıt ve profil

[Figma bağlantılarındaki](FIGMA.md) iki tema [karar 24](../DECISIONS.md) ile sınırlandı. D01'de örnek programın sayıları korunur. Alt menünün ikinci simgesi öğretmenin gerçek listesini açar.

- D11'de altı çizili başlık, arama, renkli baş harfler ve seçili öğrenci sekmesi korunur. Sayı arama sonucunu gösterir. Üstte “Yeni öğrenci” eylemi bulunur. Grup, arşiv ve ders günü gösterilmez.
- D12'de ad soyad, ders, sınıf ve hedef yer alır. Son ikisi isteğe bağlı olarak etiketlenir. “Öğrenciyi kaydet” davet göndermeden D02'yi açar.
- D02'de fotoğraf yerine baş harfler kullanılır. Ders, varsa sınıf ve hedef görünür. Günlük, ilerleme ve ders planı için temsili değer gösterilmez.

## DD-05 · D08 ve D13

[Figma](FIGMA.md) açık ve koyu temada D08 için 4:1284 ve 4:1696, D13 için 4:2043 ve 4:2436. Başlık, mor alt çizgi, mint kart, ok, yuvarlatılmış satırlar ve alttaki eylem korunur. Dar ekran ve büyük metinde içerik kayar.

- D08'de onaydan önce öğrenci bilgisi açılmadığından mint kartta hedef rol ve bağlantı simgesi vardır. Örnek öğretmen adının yerinde gerçek alan adı bulunur. Kod, alan ve hesap kartları onay öncesinde birlikte gösterilir.
- D13'te öğrenci fotoğrafı yerine D02 baş harfleri kullanılır. Tek kullanımlık kod dörderli gruplarla gösterilir. Kopyalama yalnız açık dokunuşla yapılır. Yeni kodun ekranında alıcı ve durum görünür. Yenileme ile listeye dönülür ve ham kod kaybolur.

## DD-06 · Takvim ve ders

[Karar 28](../DECISIONS.md) ile D17–D28 kullanılır. D17'de haftalık gün seçimi, baş harfli ders kartları, talep ve müsaitlik satırları ile alt menü yer alır. D18 içinde D19 tekrar seçenekleri, D25 içinde not ve ek görünürlüğü, D26 ve D28 içinde işlenen konular bulunur. D66, D67 ve D82 ayrı sayfalar değildir. Öğretmen D01'den gerçek takvimi ve sıradaki dersini açar. Öğrenci ve veli D09'dan bağlı programlarına gider.

Figma araç kotasından önce D17 açık tema (4:2693) okundu. [D18 bağlantısından](https://www.figma.com/design/HEhelYN42QVaBDyLn6AS5p?node-id=4-2790) Brave'de takvim ve ders günlüğü gruplarındaki 24 çerçeve %25 ölçekte incelendi. Kota sürerse [ekran dizinindeki](FIGMA.md) bağlantıları tarayıcıda aç. İki temada el çizimi vurgu, yuvarlatılmış formlar, D21 ve D23'te lavanta kart, D24'te büyük sayaç, D28'de nane yeşili özet kullanılır. D27, ders detayında önceki derslerin kaydedilmiş konularını gösterir. Müfredat ve örnek ilerleme yüzdeleri eklenmez. Birebir ölçü karşılaştırması ve prototip bağlantıları doğrulanmadı.

## DD-07 · Grup, yoklama ve ödevler

[Çerçeve dizininde](FIGMA.md) D14–D16 ve D29–D34 için her iki temanın bağlantıları var. Figma MCP kotası doldu ve tarayıcı bağlantısı zaman aşımına uğradı. Uygulama mevcut tema ve yerel bileşenlerden yararlanıyor. Canlı çerçevelerle görsel karşılaştırma bekliyor.

- D11'de Gruplar ve ödevler, D02'de Öğrenci dosyası bulunur. D14 ve D15 grup üyelerini gösterir. D18 grup seçimini, D23–D24 seçili kişinin not ve ücretini, D16 ders sonunda her öğrenci için ayrı katılımı gösterir.
- D29 durum süzgeçleri, D30 kişi veya grup seçimi ve D31 işlem geçmişi öğretmen akışıdır. D32 ve D33 üzerinden kaynak veya şablon yeniden kullanılabilir. D34'te yalnız seçilmiş öğrencinin özel kayıtları ve ödevleri listelenir.
- 390 × 844 ve 320 × 568 boyutlarında açık ve koyu temalar, dar ekranda iki kat metin ölçeği ile widget testine dahildir.

## DD-08 · Öğrenci ve veli

Figma MCP kotası dolu olduğundan canlı çerçeveler okunamadı. Ekranlar D01 ve D09'daki başlık, kapsül menü, organik kart ve satır bileşenlerini kullanır. [Ekran yerleşimi](../DD-08-TEKNIK-PLAN.md#mobil).

- Kapsül menü beş hedef taşır: ana sayfa, program, ödevler, rapor ve hesap. Öğrencide program takvimi, velide ders geçmişini açar.
- Birden fazla bağlı kayıt varsa seçim başlığın altında durur. Geçişte önceki çocuğun bilgisi ekrandan kalkar.
- 390 × 844 ile 320 × 568 ve iki kat yazı iki temada widget testine dahildir.

## DD-10C · D70, D78 ve D80

Altı çerçeve [bağlantılarından](FIGMA.md) tarayıcıda açıldı. Üç nokta menüsü ve örnek yüzdeler yer almaz.

- D70'te başlık “Gelişim raporu”dur, öğrencinin adı üstte yazar. Ay seçimi, D40'ın hafta grafiği ve akademik özet kullanılır.
- D78'de PDF veya Excel seçilir, “Dosyalarıma kaydet” seçileni saklar. D80'de dosya adı ve boyutu gerçektir, alt menü korunur.

## DD-10B · D10

İki çerçeve [bağlantılarından](FIGMA.md) tarayıcıda açıldı. Başlık, sarı kart, dört satır ve alt düğme tasarımı izler. Ürün kuralı gereği farklar:

- “Plan seç” yerine üyeliğin gerçek durumu yazar. Düğme “Satın alma yakında” olarak kapalıdır.
- “Üyeliğe dahil” raporları saymaz, çünkü raporlar ücretsizdir. Üç nokta menüsü yer almaz.

## DD-10J · D77

İki çerçeve [bağlantılarından](FIGMA.md) tarayıcıda açıldı. Mor kart, not defteri çizimi, satırlar ve alt düğme tasarımı izler. Farklar:

- Ses kaydı satırı ve üç nokta menüsü yoktur ([karar 39](../DECISIONS.md)).
- Üstte “Öğretmen” yerine öğrencinin adı yazar. Alıcı önceden seçili gelmez.
- Paylaşılan özet için yeşil “Paylaşıldı” kartı ve “Paylaşımı geri al” düğmesi eklendi. Üyelik yoksa Plus satırı görünür.

## DD-10H · D61, D62

İki temanın çerçeveleri [bağlantılarından](FIGMA.md) tarayıcıda görüldü. Liste, etiketler, mesaj kartları, mor yazma alanı ve alt düğme tasarımı izler. Farklar:

- Grup sohbeti, “Elif'e mesaj yaz” düğmesi ve üç nokta menüsü yoktur ([karar 40](../DECISIONS.md)). Sohbet satırdan açılır.
- D62'deki ders kartı ve “Ders sohbeti” başlığı yerine ders adı ve yazışmayı kimin gördüğü yazar. Başlık en eski mesajla birlikte kayar, ad üst çubukta kalır.
- Gönderen “Sen” olarak yazar. Gün ayırıcıları, geri çekme simgesi ve “Görsel ekle” düğmesi eklendi.

## DD-10I · D63, D81

İki temanın çerçeveleri [bağlantılarından](FIGMA.md) tarayıcıda görüldü. Başlık, satırlar, sarı kart ve alt düğme tasarımı izler. Farklar:

- “Çevrim dışı kullanım” ve “Yedekleme” satırları, üstteki iki etiket ve üç nokta menüsü yoktur ([karar 41](../DECISIONS.md)).
- “Google Takvim” ve “Apple Takvim” yerine telefonun kendi takvimi veya telefondaki bir hesabın takvimi seçilir. “Takvimde gösterme” ve “Öğrenci adları” eklendi.
- D81'de seçenekler anahtarla açılıp kapanır. Gizlilik satırı adı yalnız kilit ekranında değil, araçta tamamen gizler. Sarı kartta konu yerine ders adı yazar.
- Araçlarda Fraunces yerine sistemin serif yazı tipi kullanılır.
