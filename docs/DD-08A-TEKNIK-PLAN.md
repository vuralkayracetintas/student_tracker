# DD-08A · Odak, yanlış defteri, denemeler ve rozetler

[Karar 33](DECISIONS.md#dd-08a--karar-33--odak-yanlış-defteri-denemeler-ve-rozetler--24-aralık-2026) ve [kabul](ROADMAP.md) uyarınca kritik kapsam. Çocuk verisi ve migration içerir. Bildirim, harici depolama ve DD-09 kapsam dışı.

## Sunucu

[Learning modülüne](../apps/backend/src/learning/practice.service.ts) eklendi. Yetki, alan kilidi ve işlem anahtarı [DD-08](DD-08-TEKNIK-PLAN.md) ile aynıdır. Bütün işlemler yalnız öğrenci rolüne açıktır ve kaydı yazan hesapla sınırlıdır.

| İşlem | Davranış |
|---|---|
| GET /learning/students/{id} | `practice` alanı yalnız öğrenciye döner. |
| POST /learning/focus/plan | Çalışma, mola ve günlük hedef süresi. |
| POST /learning/focus | Oturum başlatır, isteğe bağlı olarak ödeve bağlar. Açık oturum varken 409. |
| POST /learning/focus/{id} | Duraklat, devam et, bitir. |
| POST /learning/mistakes, /learning/mistakes/{id} | Soru ekle, çözüldü işaretle, sil. |
| GET /learning/mistakes/{id}/image | Kendi sorusunun görseli. |
| POST /learning/exams, /learning/exams/{id} | Deneme ekle, sil. |

- **Süre** · Sunucu ölçer. Uygulama kapanırsa oturum sürer, planlanan süreden fazlası yazılmaz. Bitmiş oturumu yeniden bitirmek yeni kayıt oluşturmaz. 1 dakikadan kısa oturum silinir. Bitirme isteğinde 5 saniyelik gecikme payı vardır, duraklatma ve okumada yoktur.
- **Veri modeli** · `202612240001_dd08a` yalnız dört yeni tablo ekler: FocusPlan, FocusSession, Mistake ve PracticeExam. Süre, sayı ve net kuralı sınırları veritabanında da denetlenir.

## Mobil

[Net, günlük süre ve rozet hesapları](../apps/mobile/lib/features/learning/domain/practice.dart) domain katmanındadır. Geri sayım, sunucudan gelen süreyi yanıtın geldiği andan sürdürür. Süre dolunca bitiş bir kez gönderilir, bağlantı yoksa öğrenci yeniden dener. Mola yalnız cihazda sayılır.

| Ekran | Yer |
|---|---|
| D46, D76 | Menüdeki Odaklan. Açık oturum varsa sayaç görünür. Ödev ayrıntısından da açılır. |
| D75 | 25/5, 50/10 veya özel süre ve günlük hedef. |
| D48, D49 | Gelişimim içinden yanlış defteri ve soru ekleme. |
| D50, D51 | Gelişimim içinden denemeler ve net önizlemeli form. |
| D52 | Gelişimim içinden rozetler. |

Öğrenci menüsü D46'daki sıraya uyar. Hesap simgesi sağ üste taşındı. Veli menüsü değişmedi.

## Uygulama yorumları

Ürün sahibi değiştirebilir.

- Süre başlangıç gününe yazılır. Günler cihazın yerel saatine göredir.
- Rozetler kayıtlardan hesaplanır. Bir deneme veya çözülmüş soru silinirse ilgili rozet geri gidebilir. Seri rozeti en uzun seriye bakar.
- Üst üste çalışma, en az 1 dakikalık kayıt olan günleri sayar.
- Deneme tek toplam sonuçla kaydedilir, ders kırılımı yoktur. Düzeltmek için silip yeniden eklenir.
- Aynı hesap iki öğretmen alanında ayrı oturum açabilir. Kayıtlar alana özeldir.

## Sınırlar

Figma MCP kotası D46 açık temadan sonra doldu. D48–D52, D75 ve D76 mevcut tema ve bileşenlerle yapıldı, canlı tasarımla karşılaştırılmadı. Süre dolunca bildirim gelmez (DD-10A). Kayıtlar DD-08'deki gibi tek okumada gelir.
