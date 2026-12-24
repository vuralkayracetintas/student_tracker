# DD-10B · Ders Defteri Plus üyeliği

[Karar 38](DECISIONS.md#dd-10b--karar-38--ders-defteri-plus-üyeliği--24-aralık-2026) ve [kabul](ROADMAP.md) uyarınca D10. Bu teslim mağaza bağlantısı olmadan üyelik kaydını, durumunu ve ekranını kurar. Fiyat, satın alma, geri yükleme ve yönetim paneli kapsam dışıdır.

## Sunucu

- **Kayıt** · [Subscription](../apps/backend/prisma/schema.prisma) hesap başına tek satırdır: plan (aylık, yıllık), dönem başlangıcı, dönem sonu, yenilenme. Migration `202612240004_dd10b`. Dönem sonu başlangıçtan sonra olmalıdır.
- **Okuma** · `GET /subscription` yalnız öğretmen rolü seçiliyken çalışır ve yalnız o hesabın üyeliğini döndürür. Kayıt yoksa `membership` boştur.
- **Durum** · Etkinlik saklanmaz, her okumada dönem sonundan hesaplanır. Yenilemesi kapatılan üyelik dönem sonuna kadar etkindir.
- **Yazma yok** · Hiçbir uç üyelik oluşturmaz veya değiştirmez. Mağaza bağlantısı eklendiğinde kaydı yalnız sunucunun doğruladığı satın alma yazar.
- **Finans ayrımı** · Üyelik tablosunun öğrenci, ders ve ödeme kayıtlarıyla ilişkisi yoktur.

## Mobil

- Öğretmen D10'u Hesabım'daki “Ders Defteri Plus” satırından açar. Öğrenci ve veli satırı görmez.
- Üyelik yoksa “Yakında”, etkinse plan adı, bittiyse “Süresi doldu” görünür. Kayıtlı üyelikte yenilenme veya bitiş tarihi yazar.
- Satın alma düğmesi ve “Satın alımları geri yükle” kapalıdır. Uygulamaya dönünce durum yeniden okunur.

## Mağaza bağlantısından önce gerekenler

Kalıcı uygulama kimliği, App Store ve Google Play hesapları, aylık ve yıllık ürünler, fiyatlar, doğrudan bağlantı veya RevenueCat seçimi. İade, ödeme sorunu ve ek süre durumları o görevde modele eklenir.
