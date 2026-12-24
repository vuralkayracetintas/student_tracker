# DD-09 · Gelir, gider, tahsilat ve paketler

[Karar 35](DECISIONS.md#dd-09--karar-35--gelir-gider-tahsilat-ve-paketler--24-aralık-2026) ve [kabul](ROADMAP.md) uyarınca kritik kapsam. Finans ve çocuk verisi ile migration içerir. Uygulama içi ödeme, abonelik, bildirim ve otomatik dönem borcu kapsam dışı.

## Sunucu

[Finance modülü](../apps/backend/src/finance/finance.service.ts) mevcut yetki, alan kilidi ve işlem anahtarını kullanır. Öğrenci rolü bütün yollarda 403 alır.

| İşlem | Davranış |
|---|---|
| GET /finance | Öğretmen. Öğrenci bakiyeleri, gecikme ve aylık borç ile tahsilat toplamları. |
| GET /finance/students/{id} | Öğretmen ve bağlı veli. Veliye ücretlendirme, tahsilat notu, ödeme yöntemi ve iptal edilen kayıtlar gönderilmez. |
| POST /finance/students/{id}/price | Yeni ders için önerilen ücret. Planlanmış dersi değiştirmez. |
| POST /finance/entries | Paket, dönem borcu veya yöntemiyle tahsilat. Alanın saat dilimine göre gelecek tarih kabul edilmez. |
| POST /finance/entries/{id}/void | Gerekçeyle iptal. Kayıt silinmez. Hakkı kullanılmış paket 409 alır. |

- **Ders bedeli** · Deftere kopyalanmaz, dersin son sonucundan okunur. Ders düzeltilince bakiye de değişir.
- **Bakiye** · Borçların toplamından tahsilatlar çıkar. Eksi bakiye peşin ödemedir. Tahsilat en eski borcu kapatır, 7 günden eski açık kısım gecikmiştir.
- **Kalan hak** · Her paket hareketinden sonraki hak, ders gününe değil kayıt sırasına göre hesaplanır.
- **Veri modeli** · `202612240002_dd09` öğrenciye `pricing` ve `rate`, ayrıca `LedgerEntry` tablosunu ekler. Tutarlar tam sayı kuruştur. Tür, tutar, ders hakkı ve ödeme yöntemi kuralları veritabanında da denetlenir.

## Mobil

[Finans özelliği](../apps/mobile/lib/features/finance/domain/finance.dart) tutarları kuruş olarak tutar, ekranda lira gösterir. Bakiye ve gecikme sunucudan gelir.

| Ekran | Yer |
|---|---|
| D35, D40 | Menüdeki Cüzdan ve içindeki Raporlar. Net nakit, tahsilat eksi cihazdaki giderdir. |
| D36 | Bekleyen satırından. Gecikenler önce, gün sayısıyla. |
| D37 | Cüzdan, Ödeme takibi veya öğrencinin Ödeme durumu ekranı. Öğrenci formda seçilir. |
| D39, D69, dönem ücreti | Öğrencinin Ödeme durumu ekranı. Öğrenci profilinden de açılır. |
| D68 | Ders paketi içinden, konu ve kalan hakla. |
| D38 | Giderler içinden. |
| D56 | Veli menüsündeki ve ana sayfasındaki Ödemeler. Salt okunur. Veli hesabı sağ üst köşeye taşındı. |

- **Kaybolan yanıt** · Aynı tahsilat yeniden gönderilince aynı işlem anahtarı kullanılır. Tutar değiştirildiyse veya form yeniden açıldıysa önce kayıtlı hareketler taslağın üstünde gösterilir.
- **Giderler** · Alana özel anahtarla cihazın güvenli deposunda tutulur, sunucuya gönderilmez. Okunamayan veri boş listeyle değiştirilmez.
- **Ders formu** · Öğrencinin ücretlendirmesi öneri olarak gelir. Ücret alanı kuruş yerine artık lira alır, sunucuya yine kuruş gider.

## Uygulama yorumları

Ürün sahibi değiştirebilir.

- Yanlış kayıt düzenlenmez, gerekçeyle iptal edilip yeniden yazılır.
- Yazılan borç ve tahsilat, kaydın kendi tarihindeki aya girer.
- Gider türleri kira, materyal, ulaşım ve diğerdir.
- Giderler çıkış yapınca silinmez. Cihaz değişirse taşınmaz, yedeği yoktur.
- Grup dersinde öğrenci ücreti öneri olarak gelmez.

## Sınırlar

MCP kotası dolu olduğundan dokuz ekran [kayıtlı bağlantılarla](design/FIGMA.md) Orca tarayıcısında iki temada karşılaştırıldı ve düzenlendi. Bilinen farklar:

- Fotoğraf yerine baş harfler, D68'de haftalık şerit yerine tek liste, D69'da kart yerine form.
- Tasarımdaki otomatik devamsızlık düşümü [karar 28](DECISIONS.md) ile çeliştiği için uygulanmadı.
- Fiş görseli, Excel ve PDF rapor sonraya bırakıldı.

Hareketler tek okumada gelir. Tamamlanmış paket dersinin yalnız konusu düzeltilirse geçmiş satırlardaki kalan hak kayabilir, eksiye düşmez. Güncel hak doğrudur.
