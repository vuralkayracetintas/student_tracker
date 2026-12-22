// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Ders Defteri';

  @override
  String get hello => 'Merhaba';

  @override
  String helloTeacher(String teacher) {
    return 'Merhaba, $teacher';
  }

  @override
  String get notifications => 'Bildirimler';

  @override
  String get dayTitle => 'Bugün\nneler var?';

  @override
  String dayLabel(DateTime day) {
    final intl.DateFormat dayDateFormat = intl.DateFormat.MMMMd(localeName);
    final String dayString = dayDateFormat.format(day);

    return '$dayString';
  }

  @override
  String get loading => 'Program yükleniyor…';

  @override
  String get loadFailed => 'Program yüklenemedi.';

  @override
  String get retry => 'Yeniden dene';

  @override
  String get noLessons => 'Bugün planlanmış ders yok.';

  @override
  String get noMoreLessons => 'Bugün başka ders yok.';

  @override
  String get todaysSchedule => 'Bugünkü program';

  @override
  String lessonCount(int count) {
    return '$count ders';
  }

  @override
  String get students => 'Öğrenciler';

  @override
  String get myStudents => 'Öğrencilerim';

  @override
  String get findStudent => 'Öğrenci ara';

  @override
  String get clearSearch => 'Aramayı temizle';

  @override
  String get newStudent => 'Yeni öğrenci';

  @override
  String get studentProfile => 'Öğrenci profili';

  @override
  String studentCount(int count) {
    return '$count öğrenci';
  }

  @override
  String get noStudents => 'Henüz öğrencin yok. İlk öğrencini ekleyerek başla.';

  @override
  String get noMatches => 'Bu isimle eşleşen öğrenci yok.';

  @override
  String get fullName => 'Ad ve soyad';

  @override
  String get subject => 'Ders';

  @override
  String get grade => 'Sınıf';

  @override
  String get goal => 'Hedef';

  @override
  String optionalField(String label) {
    return '$label (isteğe bağlı)';
  }

  @override
  String get requiredField => 'Bu alanı doldur.';

  @override
  String get saveStudent => 'Öğrenciyi kaydet';

  @override
  String get studentDetails => 'Öğrenci bilgileri';

  @override
  String get previousPage => 'Önceki sayfa';

  @override
  String get nextPage => 'Sonraki sayfa';

  @override
  String get studentMissing => 'Öğrenci kaydı bulunamadı.';

  @override
  String get backToStudents => 'Öğrencilerime dön';

  @override
  String get saveConflict =>
      'Bu işlem daha önce kaydedilmiş. Öğrenci listesini kontrol et.';

  @override
  String get weeklyLessons => 'Haftalık ders';

  @override
  String get nextLesson => 'Sıradaki ders';

  @override
  String lessonTitle(DateTime time, String participant) {
    final intl.DateFormat timeDateFormat = intl.DateFormat('HH.mm', localeName);
    final String timeString = timeDateFormat.format(time);

    return '$timeString · $participant';
  }

  @override
  String lessonDetails(String subject, String topic) {
    return '$subject  ·  $topic';
  }

  @override
  String get home => 'Ana sayfa';

  @override
  String get add => 'Ekle';

  @override
  String get calendar => 'Takvim';

  @override
  String get wallet => 'Cüzdan';

  @override
  String get welcome => 'Hoş geldin!';

  @override
  String get again => 'Tekrar merhaba!';

  @override
  String get tagline => 'Özel ders takibi';

  @override
  String get begin => 'Nasıl başlayalım?';

  @override
  String get newAccount => 'Yeni hesap oluştur';

  @override
  String get audience => 'Öğretmen, öğrenci veya veli';

  @override
  String get haveCode => 'Davet kodum var';

  @override
  String get joinHint => 'Hesabını bir öğrenciyle eşleştir';

  @override
  String get member => 'Zaten üyeyim';

  @override
  String get useEmail => 'E-postamla devam et';

  @override
  String get signIn => 'Giriş yap';

  @override
  String get signUp => 'Kaydol';

  @override
  String get forgot => 'Şifremi unuttum';

  @override
  String get sendReset => 'Yenileme kodu iste';

  @override
  String get resetPassword => 'Şifreyi yenile';

  @override
  String get verified => 'E-posta doğrulandı. Giriş yapabilirsin.';

  @override
  String get changed => 'Şifren yenilendi. Tekrar giriş yap.';

  @override
  String get verify => 'E-postanı doğrula';

  @override
  String get registrationPassword => 'Kayıtta belirlediğin şifre';

  @override
  String get invalidVerification =>
      'Kodu ve kayıt şifreni kontrol et. Kodun süresi dolmuş olabilir.';

  @override
  String get incompleteLogout =>
      'Oturum bilgisi cihazdan silinemedi. Uygulama yeniden açıldığında oturumun devam edebilir. Güvenli depolamayı kontrol et.';

  @override
  String get verifyAction => 'Doğrula';

  @override
  String get codeHint =>
      'E-postana gelen tek kullanımlık kodu gir. Kod 15 dakika geçerlidir.';

  @override
  String get code => 'Doğrulama kodu';

  @override
  String get accountDetails => 'Hesap bilgileri';

  @override
  String get email => 'E-posta adresi';

  @override
  String get password => 'Şifre';

  @override
  String get newPassword => 'Yeni şifre';

  @override
  String get passwordHint => '12–128 karakter kullan.';

  @override
  String get invalidEmail => 'Geçerli bir e-posta adresi gir.';

  @override
  String get invalidName => 'Çalışma alanına bir ad ver.';

  @override
  String get showPassword => 'Şifreyi göster';

  @override
  String get hidePassword => 'Şifreyi gizle';

  @override
  String get invite => 'Davetle katıl';

  @override
  String get inviteInfo =>
      'Kodunu kullanmak için önce giriş yap. Hesabın yoksa kaydol ve e-postanı doğrula.';

  @override
  String get invitations => 'Davetler';

  @override
  String get links => 'Hesap bağlantıları';

  @override
  String get linkedStudents => 'Bağlı öğrenciler';

  @override
  String get inviteUnconfirmed =>
      'Bağlantının kurulup kurulmadığını doğrulayamadık. Önce bağlantılarını yenile. Yeni bağlantı görünmüyorsa aynı kodu tekrar kontrol edebilirsin.';

  @override
  String get linksChanged =>
      'Bağlantı bilgileri değişmiş olabilir. Devam etmek için listeyi yenile.';

  @override
  String get refreshLinks => 'Bağlantıları yenile';

  @override
  String get inviteCode => 'Davet kodu';

  @override
  String get connectingAccount => 'Bağlanacak hesap';

  @override
  String get connectionDetails => 'Bağlantı bilgileri';

  @override
  String get checkInvite => 'Kodu kontrol et';

  @override
  String get connectAccount => 'Hesabımı bağla';

  @override
  String get teacherArea => 'Öğretmen alanı';

  @override
  String get unusableInvite =>
      'Bu kod kullanılamıyor. Kodu ve giriş yaptığın hesabı kontrol et veya öğretmeninden yeni bir kod iste.';

  @override
  String get backProfile => 'Profile dön';

  @override
  String get inviteStudent => 'Öğrenci hesabı';

  @override
  String get inviteGuardian => 'Veli hesabı';

  @override
  String get pendingInvite => 'Davet bekliyor';

  @override
  String get connected => 'Bağlandı';

  @override
  String get issueCode => 'Kod oluştur';

  @override
  String get singleCode => 'Tek kullanımlık kod';

  @override
  String get inviteConflict =>
      'Bu hesap veya rol zaten bağlı. Bağlantıları yenile.';

  @override
  String get cancelInvite => 'Daveti iptal et';

  @override
  String get disconnect => 'Bağlantıyı kaldır';

  @override
  String get cancelAction => 'Vazgeç';

  @override
  String get newInvitation => 'Yeni davet';

  @override
  String get inviteHint =>
      'Yalnız bu e-postayla doğrulanmış hesap katılabilir. Kod 24 saat geçerlidir. Aynı adrese aynı rol için yeni kod oluşturursan eski kod iptal edilir.';

  @override
  String get shareHint =>
      'Kodu yalnız davet ettiğin kişiye ilet. Bu ekrandan ayrıldığında kodu tekrar göremezsin.';

  @override
  String get disconnectHint =>
      'Bu hesabın öğrenciye erişimi sona erecek. Devam etmek istiyor musun?';

  @override
  String get cancelHint =>
      'Bu kod artık kullanılamayacak. Devam etmek istiyor musun?';

  @override
  String get copyCode => 'Kodu kopyala';

  @override
  String get codeCopied => 'Kod kopyalandı';

  @override
  String get noLinks => 'Henüz bağlı hesap veya bekleyen davet yok.';

  @override
  String get useInvite => 'Davet kodu kullan';

  @override
  String get goBack => 'Geri dön';

  @override
  String get roles => 'Rolünü seç';

  @override
  String get chooseArea => 'Alanını seç';

  @override
  String get oneAccount => 'Tek hesap';

  @override
  String get profiles => 'Profiller';

  @override
  String get next => 'Devam et';

  @override
  String get teacher => 'Öğretmen';

  @override
  String get guardian => 'Veli';

  @override
  String get student => 'Öğrenci';

  @override
  String get teacherInfo => 'Öğrencilerimi ve derslerimi yönet';

  @override
  String get studentInfo => 'Ödevlerimi ve gelişimimi takip et';

  @override
  String get guardianInfo => 'Çocuğumun haftasını incele';

  @override
  String get createArea => 'Öğretmen alanı aç';

  @override
  String get privateArea => 'Sana özel bir çalışma alanı oluştur';

  @override
  String get areaName => 'Çalışma alanının adı';

  @override
  String get areaStart => 'Alan oluştur';

  @override
  String get unassigned => 'Henüz bağlı bir rolün yok.';

  @override
  String get account => 'Hesabım';

  @override
  String get settings => 'Ayarlar';

  @override
  String get changeRole => 'Rol veya alan değiştir';

  @override
  String get signOut => 'Çıkış yap';

  @override
  String get logoutInfo => 'Bu cihazdaki oturumu kapat';

  @override
  String get dashboardSample => 'Örnek program';

  @override
  String get appearance => 'Görünüm';

  @override
  String get system => 'Sistem';

  @override
  String get light => 'Açık';

  @override
  String get dark => 'Koyu';

  @override
  String get invalidLogin =>
      'E-posta veya şifre hatalı ya da hesap doğrulanmadı.';

  @override
  String get invalidCode => 'Kod geçersiz veya süresi dolmuş.';

  @override
  String get badRequest => 'Bilgilerini kontrol et.';

  @override
  String get denied => 'Bu alana erişilemiyor. Üyeliklerini yenile.';

  @override
  String get expired => 'Oturum sona erdi. Tekrar giriş yap.';

  @override
  String get offline => 'Sunucuya ulaşılamadı. Bağlantını kontrol et.';

  @override
  String get limited => 'İstek sınırına ulaşıldı. Biraz bekleyip tekrar dene.';

  @override
  String get alreadyExists => 'Öğretmen alanın zaten var. Bilgilerini yenile.';

  @override
  String get storageError => 'Cihazın güvenli depolama alanına erişilemedi.';

  @override
  String get serviceError => 'İşlem tamamlanamadı. Lütfen tekrar dene.';

  @override
  String get partialLogout =>
      'Bu cihazdan çıkış yapıldı. Sunucuda oturumun kapatıldığı doğrulanamadı.';

  @override
  String get waiting => 'İşlem sürüyor…';

  @override
  String get registeredHint => 'Yeni hesap için e-posta doğrulaması gerekir.';

  @override
  String get resetHint =>
      'Bu adres kayıtlıysa şifre yenileme kodu gönderilecek.';

  @override
  String get verifyExisting => 'Doğrulama kodum var';
}
