import type { AuditEvent, Membership } from './api';

export const text = {
  brand: 'Ders Defteri',
  panel: 'Yönetim',
  overview: 'Özet',
  accounts: 'Öğretmenler',
  audit: 'Denetim',
  logout: 'Çıkış yap',
  menu: 'Ana menü',

  loginTitle: 'Yönetici girişi',
  loginInfo: 'Yönetici hesabın öğretmen hesabından ayrıdır.',
  email: 'E-posta',
  password: 'Şifre',
  code: 'Doğrulama kodu',
  codeInfo: 'Doğrulama uygulamandaki 6 haneli kod',
  login: 'Giriş yap',
  ended: 'Oturumun sona erdi. Yeniden giriş yap.',

  teachers: 'Öğretmen',
  recent: 'Son 30 günde katılan',
  suspendedCount: 'Dondurulan',
  plusTitle: 'Ders Defteri Plus',
  plusInfo: 'Uygulama üyeliği. Öğretmenlerin ders gelirleri bu panelde yer almaz.',
  gifted: 'Hediye',
  linkedTitle: 'Bağlı hesaplar',
  linkedInfo: 'Öğrenci ve veli hesapları yalnız sayı olarak görünür.',
  students: 'Öğrenci hesabı',
  guardians: 'Veli hesabı',

  search: 'E-postada ara',
  status: 'Durum',
  find: 'Ara',
  all: 'Tümü',
  active: 'Açık',
  suspended: 'Dondurulmuş',
  plusOnly: 'Plus üyesi',
  registered: 'Kayıt',
  membership: 'Üyelik',
  noAccounts: 'Bu aramaya uyan öğretmen yok.',
  previous: 'Önceki',
  next: 'Sonraki',
  pages: 'Sayfalar',

  back: 'Öğretmenlere dön',
  reason: 'Gerekçe',
  reasonInfo: 'Denetim kaydına yazılır ve silinemez. Öğrenci adı veya özel bilgi yazma.',
  suspend: 'Hesabı dondur',
  suspendInfo:
    'Öğretmen bütün cihazlardan çıkar ve giriş yapamaz. Bağlı öğrenci ve veliler de bu öğretmenin derslerini göremez. Kayıtlar silinmez.',
  restore: 'Hesabı aç',
  restoreInfo: 'Öğretmen yeniden giriş yapabilir. Bağlı öğrenci ve velilerin erişimi geri gelir.',
  gift: 'Hediye Plus ver',
  giftChange: 'Hediye süresini değiştir',
  giftInfo: 'Seçilen günün sonunda kendiliğinden biter. En çok bir yıl verilebilir.',
  giftUntil: 'Son gün',
  giftNow: 'Hediye üyelik',
  revoke: 'Hediyeyi geri al',
  revokeInfo: 'Hediye hemen biter. Satın alınmış üyelik değişmez.',
  history: 'Bu hesapta yapılanlar',
  noHistory: 'Bu hesapta henüz işlem yapılmadı.',

  auditInfo: 'Yöneticilerin bütün işlemleri ve girişleri. Kayıtlar değiştirilemez ve silinemez.',
  noAudit: 'Henüz kayıt yok.',
  when: 'Zaman',
  who: 'Yönetici',
  what: 'İşlem',
  whom: 'Hesap',

  done: 'Kaydedildi.',
  failedTitle: 'Bir şey ters gitti',
  failed: 'Sunucuya ulaşılamadı. Biraz sonra yeniden dene.',
  retry: 'Yeniden dene',
  missingTitle: 'Sayfa bulunamadı',
  missing: 'Bu adreste bir kayıt yok.',
  home: 'Özete dön',
} as const;

export const actions: Record<AuditEvent['action'], string> = {
  admin_created: 'Yönetici oluşturuldu',
  admin_reset: 'Yönetici girişi yenilendi',
  admin_disabled: 'Yönetici kapatıldı',
  login: 'Giriş yapıldı',
  login_failed: 'Başarısız giriş',
  suspend: 'Hesap donduruldu',
  restore: 'Hesap açıldı',
  gift: 'Hediye Plus verildi',
  gift_revoked: 'Hediye geri alındı',
};
export const plans: Record<Membership['plan'], string> = {
  monthly: 'Aylık',
  yearly: 'Yıllık',
  gift: 'Hediye',
};

/** What to tell when the API refuses, by status. */
export const failures: Record<number, string> = {
  400: 'Bilgileri kontrol et. Gerekçe en az 3 karakter, tarih bugünden sonra ve en çok bir yıl içinde olmalı.',
  404: 'Bu hesap bulunamadı.',
  409: 'Hesabın durumu bu arada değişmiş. Sayfayı yenile.',
  429: 'Çok sık denendi. Bir dakika sonra yeniden dene.',
};
export const loginFailures: Record<number, string> = {
  400: 'E-posta, en az 12 karakterlik şifre ve 6 haneli kod gerekli.',
  401: 'Bilgiler doğrulanamadı. Kod yalnız bir kez kullanılır, yeni kodu bekle.',
  429: 'Çok sık denendi. Bir dakika sonra yeniden dene.',
};

const timeZone = 'Europe/Istanbul';
export const day = (value: string) =>
  new Date(value).toLocaleDateString('tr-TR', { timeZone, day: 'numeric', month: 'long', year: 'numeric' });
export const moment = (value: string) =>
  new Date(value).toLocaleString('tr-TR', { timeZone, dateStyle: 'medium', timeStyle: 'short' });
/** YYYY-MM-DD in Türkiye. */
export const isoDay = (value: Date) => value.toLocaleDateString('sv-SE', { timeZone });

export function membershipText(value: Membership | null) {
  if (!value) return 'Yok';
  const end = day(value.endsAt);
  if (!value.active) return `${plans[value.plan]}, ${end} tarihinde bitti`;
  return `${plans[value.plan]}, ${end} tarihinde ${value.renews ? 'yenilenir' : 'biter'}`;
}
