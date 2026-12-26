# DD-10F · Operasyon

[Karar 43](DECISIONS.md) ve [kabul](ROADMAP.md) uyarınca yedekleme, geri yükleme ve yönetici doğrulama anahtarının şifrelenmesi. Çocuk verisi veritabanının dışına çıktığı için kritik kapsam. Barındırma seçimi, zamanlayıcı, yedeğin başka bir yere kopyalanması ve canlı ortam kapsam dışıdır.

## Yedek

[Yedek modülü](../apps/backend/src/operations/backup.ts), [komut](../apps/backend/src/operations/cli.ts). Kullanımı [yerel rehberde](../BASLA.md).

- **Tek dosya** · `dd-<UTC zamanı>.age`. İçinde tablo sayıları ve parmak izleri, ardından `pg_dump` arşivi vardır. Diske şifresiz veri yazılmaz.
- **Tek an** · Sayılar ve arşiv aynı veritabanı anını okur. Yedek sırasında yazılan kayıtlar sonucu bozmaz.
- **Ayrı anahtar** · Sunucu yalnız açık anahtarı bilir (`DD_BACKUP_RECIPIENT`). Dosya yaygın [age](https://age-encryption.org) biçimindedir. Uygulama çalışmasa da `age` ve `pg_restore` ile açılır.
- **Yarım yedek** · Dosya bitene kadar `.partial` adını taşır. Hata olursa silinir.
- **Saklama** · Başarılı her yedekten sonra 30 takvim günü (UTC) dolan yedekler silinir. Klasördeki diğer dosyalara dokunulmaz.

## Geri yükleme

- Önce dosyanın tamamı okunup doğrulanır. Eksik, değişmiş veya başka anahtarla şifrelenmiş dosya hedefe hiçbir şey yazmaz.
- Yalnız boş veritabanına yazar. Hedef, `DATABASE_URL` yerine ayrı `DD_RESTORE_DATABASE_URL` ayarından okunur.
- Tek işlemde yüklenir, yarıda kesilirse hedef boş kalır.
- Ardından her tablonun satır sayısı ve içeriği yedekle karşılaştırılır. Fark varsa tabloların adıyla hata verir. Sıra sayaçları, indeksler ve tetikleyiciler karşılaştırılmaz, kurulum hataları yüklemeyi durdurur.

## Yönetici doğrulama anahtarı

Anahtar [AES-256-GCM ile](../apps/backend/src/admin/secret-box.ts) şifreli saklanır ve yöneticinin e-postasına bağlıdır. Başka hesaba kopyalanınca açılmaz. Şifreleme anahtarı `DD_ADMIN_KEY` ayarındadır, veritabanında ve yedekte yoktur.

- Ayar yoksa API çalışır, yönetici girişi 503 `ADMIN_UNAVAILABLE` verir. Biçimi bozuksa API başlamaz.
- Eski düz metin kayıtlarla veya başka bir anahtarla giriş 401 verir. `npm run admin -- reset <e-posta>` düzeltir. Migration yoktur.

## Sınırlar

- **Geri yükleme zamanı geri alır** · Yedekten sonraki silme, mesaj geri çekme, davet iptali, dondurma ve şifre değişikliği kaybolur. O gün açık olan oturumlar yeniden geçerli olur. Canlı kullanımdan önce bunları yeniden uygulama adımı gerekir.
- **Saklama yedeğe bağlıdır** · Yedek alınmazsa eski dosyalar da silinmez.
- **Yedeği kimin aldığı doğrulanmaz** · Açık anahtarı bilen biri geçerli görünen bir dosya üretebilir. Yedek klasörüne yazma yetkisi sınırlı tutulmalıdır.
- **Anahtar kaybı** · Açma anahtarı kaybolursa yedekler açılamaz. `DD_ADMIN_KEY` kaybolursa yöneticiler `reset` ile yenilenir.
- **Araç sürümü** · `pg_dump` ve `pg_restore`, sunucunun ana sürümünde (17) olmalıdır. `DD_PG_CONTAINER` verilirse adı geçen Docker kapsayıcısındakiler kullanılır.
- Telefonda saklanan giderler sunucuda olmadığı için yedeğe girmez.
