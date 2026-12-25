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

  @override
  String get ddPlan => 'Yeni ders';

  @override
  String get ddRequest => 'Ders talep et';

  @override
  String get ddHours => 'Müsait saatlerim';

  @override
  String get ddRequests => 'Ders talepleri';

  @override
  String get ddPropose => 'Saat önerisi gönder';

  @override
  String get ddActive => 'Aktif ders';

  @override
  String get ddSummary => 'Ders özeti';

  @override
  String get ddDetail => 'Ders detayı';

  @override
  String get ddNote => 'Yeni not';

  @override
  String get ddCorrect => 'Dersi düzelt';

  @override
  String get ddFinish => 'Ders sonu';

  @override
  String get ddMakeup => 'Telafi planla';

  @override
  String get ddMove => 'Saati değiştir';

  @override
  String get ddRefreshed =>
      'Saat uygun değil veya kayıt başka yerde değişti. Bilgiler yenilendi. Kontrol edip yeniden kaydet.';

  @override
  String get ddConflict =>
      'Saat, ders durumu veya paket hakkı uygun değil. Programı yenileyip kontrol et.';

  @override
  String get ddMin => 'dk';

  @override
  String get ddPrev => 'Önceki';

  @override
  String get ddNext => 'Sonraki';

  @override
  String get ddWaiting => 'Yanıt bekliyor';

  @override
  String get ddEditWeek => 'Haftalık düzeni değiştir';

  @override
  String get ddPending => 'İşlem bekleyen dersler';

  @override
  String get ddEmpty => 'Bekleyen talep yok.';

  @override
  String get ddAccept => 'Onayla';

  @override
  String get ddReject => 'Reddet';

  @override
  String get ddSearch => 'Öğrenci ara';

  @override
  String get ddNoStudent => 'Öğrenci bulunamadı.';

  @override
  String get ddMinutes => 'Süre (dakika)';

  @override
  String get ddOnline => 'Çevrim içi';

  @override
  String get ddPlace => 'Yüz yüze';

  @override
  String get ddLocation => 'Yer veya bağlantı';

  @override
  String get ddRepeat => 'Ders tekrarı';

  @override
  String get ddCount => 'Toplam ders sayısı (1–52)';

  @override
  String get ddInterval => 'Kaç haftada bir (1–4)';

  @override
  String get ddFree => 'Ücretsiz';

  @override
  String get ddPackage => 'Paket';

  @override
  String get ddFixed => 'Ders başına';

  @override
  String get ddHourly => 'Saatlik';

  @override
  String get ddRate => 'Ücret (TL)';

  @override
  String get ddSave => 'Kaydet';

  @override
  String get ddStartAt => 'Başlangıç';

  @override
  String get ddEndAt => 'Bitiş';

  @override
  String get ddGap => 'Ders arası (dakika)';

  @override
  String get ddHoliday => 'Tatil günü ekle';

  @override
  String get ddOne => 'Yalnız bu ders';

  @override
  String get ddFollowing => 'Bu ve sonrası';

  @override
  String get ddSeries => 'Serideki gelecek dersler';

  @override
  String get ddPrivate => 'Yalnız ben';

  @override
  String get ddBoth => 'Öğrenci ve veli';

  @override
  String get ddPlanned => 'Planlandı';

  @override
  String get ddCompleted => 'Tamamlandı';

  @override
  String get ddCancelled => 'İptal edildi';

  @override
  String get ddPostponed => 'Ertelendi';

  @override
  String get ddStart => 'Dersi başlat';

  @override
  String get ddPause => 'Duraklat';

  @override
  String get ddResume => 'Devam et';

  @override
  String get ddDebited => 'Paketten 1 ders düşüldü.';

  @override
  String get ddTopics => 'İşlenen konular';

  @override
  String get ddAttended => 'Katıldı';

  @override
  String get ddAbsent => 'Katılmadı';

  @override
  String get ddNotes => 'Ders notları';

  @override
  String get ddOpenImage => 'Görseli aç';

  @override
  String get ddPrevious => 'Önceki derslerden notlar';

  @override
  String get ddChange => 'Ertele veya iptal et';

  @override
  String get ddNoCharge => 'Ücret yazılmaz, paket hakkı düşmez.';

  @override
  String get ddPostpone => 'Dersi ertele';

  @override
  String get ddCancel => 'Dersi iptal et';

  @override
  String get ddVisibility => 'Notu ve ekini kim görebilir?';

  @override
  String get ddImage => 'Görsel ekle';

  @override
  String get ddImageError =>
      'Görsel eklenemedi. Daha küçük bir görsel seç (en fazla 60 KB).';

  @override
  String get ddRemove => 'Görseli kaldır';

  @override
  String get ddCharge => 'Ücret yaz veya paket hakkını düş';

  @override
  String get ddEvaluation => 'Değerlendirme';

  @override
  String get ddGoal => 'Sonraki hedef';

  @override
  String get ddTopicHistory => 'Önceki derslerde işlenen konular';

  @override
  String get ddWhat => 'Bugün neler yaptık?';

  @override
  String get ddCorrectionPackageEmpty =>
      'Bu düzeltme için yeterli paket hakkı yok. Önceki kayıt korundu.';

  @override
  String get ddUndoStart => 'Başlatmayı geri al';

  @override
  String get ddUndoTitle => 'Ders planlandı durumuna dönsün mü?';

  @override
  String get ddUndoHint =>
      'Sayaç sıfırlanır ve notlar korunur. Katılım, ücret veya paket hareketi kaydedilmez.';

  @override
  String get ddRevokeNote => 'Paylaşımı geri al';

  @override
  String get ddRevokeTitle => 'Not tekrar özel olsun mu?';

  @override
  String get ddRevokeHint =>
      'Not ve varsa eki artık yalnızca sana görünür. Önceden alınmış kopyalar silinmez.';

  @override
  String get ddShareNote => 'Notu paylaş';

  @override
  String get ddShareAction => 'Paylaş';

  @override
  String get ddPriceType => 'Ücret türü';

  @override
  String get ddPackageEmpty =>
      'Paket hakkı kalmadı. Ders detayına dönüp ücret türünü değiştirebilirsin.';

  @override
  String get ddDurationRequired =>
      'Net süreyi saniye olarak gir. En fazla 86.400 saniye kaydedebilirsin.';

  @override
  String get ddRecordedTime => 'Sayaç süresi';

  @override
  String get ddSeconds => 'Net süre (saniye)';

  @override
  String get ddReason => 'Düzeltme gerekçesi';

  @override
  String get ddComplete => 'Dersi tamamla';

  @override
  String get classGroups => 'Gruplarım';

  @override
  String get classNew => 'Yeni grup';

  @override
  String get classEdit => 'Grubu düzenle';

  @override
  String get className => 'Grup adı';

  @override
  String get classMembers => 'Grup üyeleri';

  @override
  String get classSnapshot =>
      'Üye değişiklikleri yalnızca yeni ders ve ödevleri etkiler.';

  @override
  String get classAttendance => 'Yoklama';

  @override
  String get classPersonal =>
      'Notlar ve ücret seçili öğrenciye aittir. Sayaç ve program tüm grup için ortaktır.';

  @override
  String get classDefault =>
      'Ortak ücret türünü ders detayında öğrenciye göre değiştirebilirsin.';

  @override
  String get classWork => 'Ödev takibi';

  @override
  String get classAssign => 'Ödev ata';

  @override
  String get classReview => 'Ödev kontrolü';

  @override
  String get classLibrary => 'Kütüphane';

  @override
  String get classTemplates => 'Şablonlar';

  @override
  String get classFile => 'Öğrenci dosyası';

  @override
  String get classTitle => 'Başlık';

  @override
  String get classText => 'Açıklama';

  @override
  String get classUrl => 'Bağlantı (https)';

  @override
  String get classDue => 'Son teslim';

  @override
  String get classTarget => 'Kime atanacak?';

  @override
  String get classType => 'Ödev türü';

  @override
  String get classQuestions => 'Soru';

  @override
  String get classPages => 'Sayfa';

  @override
  String get classPhoto => 'Fotoğraf';

  @override
  String get classDocument => 'Dosya';

  @override
  String get classVideo => 'Video';

  @override
  String get classRevision => 'Tekrar';

  @override
  String get classExam => 'Deneme';

  @override
  String get classAssigned => 'Teslim bekliyor';

  @override
  String get classSubmitted => 'Kontrol bekliyor';

  @override
  String get classRevise => 'Düzeltme bekliyor';

  @override
  String get classDone => 'Tamamlandı';

  @override
  String get classLate => 'Gecikti';

  @override
  String get classHandIn => 'Elden teslim al';

  @override
  String get classReturn => 'Düzeltme iste';

  @override
  String get classConfirm => 'Kontrolü kaydet';

  @override
  String get classCorrect => 'Doğru';

  @override
  String get classWrong => 'Yanlış';

  @override
  String get classBlank => 'Boş';

  @override
  String get classFeedback => 'Geri bildirim';

  @override
  String get classHistory => 'İşlem geçmişi';

  @override
  String get classEmpty => 'Henüz kayıt yok.';

  @override
  String get classResource => 'Kaynak ekle';

  @override
  String get classTemplate => 'Şablon oluştur';

  @override
  String get classAddFile => 'Özel kayıt ekle';

  @override
  String get classPrivate => 'Yalnızca sana görünür.';

  @override
  String get classUse => 'Ödevde kullan';

  @override
  String get classChoose => 'Kaynak veya şablon seç';

  @override
  String get classRefresh =>
      'Kayıt değişti. Güncel bilgileri yükleyip yeniden dene.';

  @override
  String get classReload => 'Yenile';

  @override
  String get classRecheck =>
      'Önceki kayıt sunucuya ulaşmış olabilir. Liste yenilendi. Kontrol ettikten sonra kaydet.';

  @override
  String get classOpen => 'Gruplar ve ödevler';

  @override
  String get classImageError => 'En fazla 60 KB boyutunda JPEG veya PNG seç.';

  @override
  String get classInvalid => 'Başlığı, bağlantıyı ve sayıları kontrol et.';

  @override
  String get classAll => 'Tümü';

  @override
  String get learnPending => 'Sonuç bekleniyor';

  @override
  String get learnToday => 'Bugün';

  @override
  String get learnNext => 'Sıradaki ders';

  @override
  String get learnNoNext => 'Planlanmış ders yok';

  @override
  String get learnOffer => 'Öğretmenin yeni bir saat önerdi';

  @override
  String get learnMyLessons => 'Derslerim';

  @override
  String get learnMyWork => 'Ödevlerim';

  @override
  String get learnWork => 'Ödevler';

  @override
  String get learnWorkStatus => 'Ödev durumu';

  @override
  String get learnWorkDetail => 'Ödev';

  @override
  String get learnProgress => 'Gelişimim';

  @override
  String get learnGrowth => 'Gelişim raporu';

  @override
  String get learnTopics => 'Konularım';

  @override
  String get learnPlan => 'Çalışma planı';

  @override
  String get learnPlanPrivate => 'Planını yalnızca sen görürsün.';

  @override
  String get learnPlanTitle => 'Ne çalışacaksın?';

  @override
  String get learnPlanAdd => 'Plana ekle';

  @override
  String get learnPlanLink => 'Ödeve bağla';

  @override
  String get learnPlanRemove => 'Plandan çıkar';

  @override
  String get learnPlanEmpty => 'Bu gün için plan yok.';

  @override
  String get learnPlanOverdue => 'Kalanlar';

  @override
  String get learnPlanPast => 'Tamamlanan eski maddeler';

  @override
  String get learnChildren => 'Çocuklarım';

  @override
  String get learnChildrenInfo => 'Bilgilerini görmek istediğin çocuğu seç.';

  @override
  String get learnHistory => 'Ders geçmişi';

  @override
  String get learnUpcoming => 'Yaklaşan dersler';

  @override
  String get learnPast => 'Geçmiş dersler';

  @override
  String get learnWeek => 'Haftalık rapor';

  @override
  String get learnThisWeek => 'Bu hafta';

  @override
  String get learnReport => 'Rapor';

  @override
  String get learnAttendance => 'Katılım';

  @override
  String get learnExercises => 'Alıştırma sonuçları';

  @override
  String get learnExams => 'Deneme sonuçları';

  @override
  String get learnFeedback => 'Öğretmenin geri bildirimi';

  @override
  String get learnShared => 'Paylaşılan notlar';

  @override
  String get learnNoRecords => 'Bu dönemde kayıt yok.';

  @override
  String get learnNoWork => 'Henüz ödev yok.';

  @override
  String get learnNoOpenWork => 'Bekleyen ödev yok.';

  @override
  String get learnNoTopics => 'Henüz işlenen konu kaydedilmedi.';

  @override
  String get learnNoHistory => 'Henüz ders kaydı yok.';

  @override
  String get learnHandIn => 'Ödevi teslim et';

  @override
  String get learnHandInAgain => 'Yeniden teslim et';

  @override
  String get learnHandInNote => 'Teslim notu (isteğe bağlı)';

  @override
  String get learnHandInInfo => 'Notu ve görseli öğretmenin görür.';

  @override
  String get learnFromApp => 'Uygulamadan';

  @override
  String get learnResource => 'Kaynak';

  @override
  String get learnOpen => 'Bekleyenler';

  @override
  String get learnUnlinked =>
      'Bu bağlantı artık kullanılamıyor. Listeyi yenile.';

  @override
  String get learnSent => 'Talep gönderildi';

  @override
  String get learnSentInfo =>
      'Öğretmenin onayladığında ders programına eklenir. Başka bir saat önerirse onayın beklenir.';

  @override
  String learnAttended(int attended, int missed) {
    return '$attended derse katıldı · $missed derse katılmadı';
  }

  @override
  String learnWorkCounts(int assigned, int completed, int waiting, int late) {
    return '$assigned ödev · $completed tamamlandı · $waiting kontrol bekliyor · $late gecikti';
  }

  @override
  String learnScore(int correct, int wrong, int blank) {
    return '$correct doğru · $wrong yanlış · $blank boş';
  }

  @override
  String learnOpenCount(int count) {
    return '$count ödev bekliyor';
  }

  @override
  String get focus => 'Odaklan';

  @override
  String get focusSession => 'Odak oturumu';

  @override
  String get focusTime => 'Odak süresi';

  @override
  String get focusFree => 'Serbest çalışma';

  @override
  String get focusRunning => 'Oturum sürüyor';

  @override
  String get focusPaused => 'Duraklatıldı';

  @override
  String get focusOpen => 'Oturumun sürüyor';

  @override
  String get focusFinish => 'Oturumu bitir';

  @override
  String get focusFinishInfo =>
      'Erken bitirirsen çalıştığın süre kaydedilir. Bir dakikadan kısa oturum kaydedilmez.';

  @override
  String get focusDone => 'Oturum tamamlandı';

  @override
  String get focusBreak => 'Mola';

  @override
  String get focusBreakEnd => 'Molayı bitir';

  @override
  String get focusSetup => 'Çalışma düzeni';

  @override
  String get focusOther => '50 / 10 veya özel süre seç';

  @override
  String get focusGoal => 'Günlük hedef';

  @override
  String get focusStart => 'Oturumu başlat';

  @override
  String get focusPrivate =>
      'Haftalık toplam süreni öğretmenin de görür. Oturumlarını, molalarını ve hedefini yalnızca sen görürsün.';

  @override
  String get focusRecent => 'Son oturumlar';

  @override
  String get focusEarly => 'Erken bitti';

  @override
  String get focusCustom => 'Özel süre';

  @override
  String get focusWorkLength => 'Çalışma (dakika)';

  @override
  String get focusBreakLength => 'Mola (dakika)';

  @override
  String get focusGoalLength => 'Günlük hedef (dakika)';

  @override
  String get mistakes => 'Yanlış defteri';

  @override
  String get mistakeAdd => 'Soru ekle';

  @override
  String get mistakePrivate => 'Defterini yalnızca sen görürsün.';

  @override
  String get mistakeEmpty => 'Henüz soru eklemedin.';

  @override
  String get mistakeOpen => 'Tekrar çözülecekler';

  @override
  String get mistakeSolved => 'Çözülenler';

  @override
  String get mistakeTitle => 'Konu veya soru';

  @override
  String get mistakeNote => 'Notun (isteğe bağlı)';

  @override
  String get exams => 'Denemelerim';

  @override
  String get examAdd => 'Yeni deneme';

  @override
  String get examPrivate => 'Denemelerini yalnızca sen görürsün.';

  @override
  String get examEmpty => 'Henüz deneme eklemedin.';

  @override
  String get examLast => 'Son deneme';

  @override
  String get examTitle => 'Deneme adı';

  @override
  String get examRule => 'Yanlışlar neti nasıl etkilesin?';

  @override
  String get examNoPenalty => 'Yanlış götürmez';

  @override
  String get badges => 'Rozetler';

  @override
  String get badgeInfo =>
      'Rozetler emeğini gösterir. Netlerin rozet kazandırmaz.';

  @override
  String get badgeEarned => 'Kazandın';

  @override
  String get badgeFirstFocus => 'İlk odak oturumu';

  @override
  String get badgeTenFocus => '10 tamamlanan oturum';

  @override
  String get badgeTenHours => '10 saat çalışma';

  @override
  String get badgeWeek => '7 gün üst üste';

  @override
  String get badgeFirstExam => 'İlk deneme';

  @override
  String get badgeTenSolved => '10 çözülen yanlış';

  @override
  String get practiceRemove => 'Sil';

  @override
  String get practiceKeep => 'Vazgeç';

  @override
  String get practiceRemoveAsk => 'Bu kayıt silinsin mi?';

  @override
  String focusPair(int work, int rest) {
    return '$work / $rest dakika';
  }

  @override
  String focusRound(int round, int rest) {
    return '$round. oturum · $rest dk mola';
  }

  @override
  String focusToday(int done, int goal) {
    return 'Bugün $done / $goal dakika';
  }

  @override
  String focusMinutes(int count) {
    return '$count dakika';
  }

  @override
  String focusOnWork(int count) {
    return 'Bu ödevde $count dakika çalıştın';
  }

  @override
  String focusRange(int min, int max) {
    return '$min ile $max arasında';
  }

  @override
  String mistakeCount(int count) {
    return '$count soru tekrar bekliyor';
  }

  @override
  String examCount(int count) {
    return '$count deneme';
  }

  @override
  String badgeCount(int earned, int total) {
    return '$earned / $total rozet';
  }

  @override
  String badgeStep(int value, int target) {
    return '$value / $target';
  }

  @override
  String examPenalty(int count) {
    return '$count yanlış 1 doğruyu götürür';
  }

  @override
  String examNet(String net) {
    return '$net net';
  }

  @override
  String get finHome => 'Gelir ve gider';

  @override
  String get finTracking => 'Ödeme takibi';

  @override
  String get finStudent => 'Ödeme durumu';

  @override
  String get finStudentInfo => 'Borç, tahsilat ve paketler';

  @override
  String get finAddPayment => 'Tahsilat kaydı';

  @override
  String get finAddPaymentInfo => 'Dışarıda aldığın ödemeyi yaz';

  @override
  String get finPackage => 'Ders paketi';

  @override
  String get finPackageInfo =>
      'Paket tutarı hemen borç yazılır, ders hakkı eklenir.';

  @override
  String get finAddPeriod => 'Dönem ücreti';

  @override
  String get finPeriodInfo =>
      'Aylık veya haftalık ücreti elle yaz. O dönemin derslerini ücretsiz planla.';

  @override
  String get finPeriodTitle => 'Dönem (örneğin Aralık)';

  @override
  String get finPricing => 'Ücretlendirme';

  @override
  String get finPricingInfo =>
      'Bu öğrenciye yeni ders planlarken önerilir. Planlanmış dersler değişmez.';

  @override
  String get finExpenses => 'Giderler';

  @override
  String get finAddExpense => 'Gider ekle';

  @override
  String get finExpenseTitle => 'Açıklama (isteğe bağlı)';

  @override
  String get finNoExpenses => 'Henüz gider eklemedin.';

  @override
  String get finDeviceOnly =>
      'Giderlerin yalnızca bu cihazda saklanır. Başka cihazda görünmez.';

  @override
  String get finStorage =>
      'Bu cihazdaki giderler okunamadı veya kaydedilemedi.';

  @override
  String get finReports => 'Raporlar';

  @override
  String get finNet => 'Net nakit';

  @override
  String get finNetInfo =>
      'Net nakit, tahsilattan giderlerin çıkarılmasıyla bulunur.';

  @override
  String get finIncome => 'Tahsilat';

  @override
  String get finCharged => 'Yazılan borç';

  @override
  String get finByKind => 'Gider türleri';

  @override
  String get finOutside =>
      'Ders ücreti uygulama içinden alınmaz. Burada yalnız dışarıda yapılan ödemeler kaydedilir.';

  @override
  String get finLateRule =>
      '7 gün içinde ödenmeyen borç gecikmiş sayılır. Tahsilat en eski borçtan düşülür.';

  @override
  String get finBalance => 'Kalan borç';

  @override
  String get finAdvance => 'Peşin ödenen';

  @override
  String get finOverdue => 'Gecikmiş ödeme';

  @override
  String get finMoves => 'Hareketler';

  @override
  String get finNoMoves => 'Henüz hareket yok.';

  @override
  String get finNoDebt => 'Borç yok';

  @override
  String get finPayment => 'Tahsilat';

  @override
  String get finFromPackage => 'Paketten düşüldü';

  @override
  String get finPayments => 'Ödemeler';

  @override
  String get finPaymentsInfo => 'Kalan borç ve hareketler';

  @override
  String get finVoid => 'İptal et';

  @override
  String get finVoidAsk => 'Kayıt iptal edilsin mi?';

  @override
  String get finVoidReason => 'Gerekçe';

  @override
  String get finVoidInfo =>
      'Yanlış kaydı üzerine dokunarak gerekçeyle iptal edebilirsin. Geçmişte görünmeye devam eder.';

  @override
  String get finAmount => 'Tutar';

  @override
  String get finAmountHint => 'Örneğin 1.250,50';

  @override
  String get finNote => 'Not (yalnızca sen görürsün)';

  @override
  String get finPackageCount => 'Ders sayısı';

  @override
  String get finRent => 'Kira';

  @override
  String get finMaterial => 'Materyal';

  @override
  String get finTravel => 'Ulaşım';

  @override
  String get finOther => 'Diğer';

  @override
  String get finConflict =>
      'Bu işlem şu an yapılamıyor. Kullanılmış paket veya daha önce iptal edilmiş kayıt olabilir. Listeyi yenile.';

  @override
  String finOverdueInfo(String amount) {
    return '$amount gecikti';
  }

  @override
  String finPackageOf(int count) {
    return '$count derslik paket';
  }

  @override
  String finMove(String count) {
    return '$count ders';
  }

  @override
  String finPaid(String amount) {
    return '$amount alındı';
  }

  @override
  String finDebt(String amount) {
    return '$amount borç';
  }

  @override
  String finVoided(String reason) {
    return 'İptal edildi: $reason';
  }

  @override
  String get finCash => 'Nakit';

  @override
  String get finTransfer => 'Banka havalesi';

  @override
  String get finCard => 'Kart';

  @override
  String get finLateToday => 'bugün gecikti';

  @override
  String get finSettled => 'Ödendi';

  @override
  String get finOpenBalance => 'Açık bakiye';

  @override
  String get finAfter => 'Tahsilattan sonra';

  @override
  String get finLessonMoves => 'Ders hareketleri';

  @override
  String get finNewPackage => 'Yeni paket tanımla';

  @override
  String get finPackageUse => 'Paket kullanımı';

  @override
  String get finUsedInfo => 'Tamamlanan derslerde düşülür';

  @override
  String get finLastPackage => 'Son paket';

  @override
  String get finPending => 'Bekleyen';

  @override
  String get finPendingTotal => 'Bekleyen toplam';

  @override
  String get finAccounts => 'Öğrenci hesapları';

  @override
  String get finExpense => 'Gider';

  @override
  String get finExpenseInfo => 'Yalnızca bu cihazda';

  @override
  String get finOpenReport => 'Aylık raporu aç';

  @override
  String get finAddPaymentTile => 'Tahsilat kaydı ekle';

  @override
  String get finWeekly => 'Haftalık tahsilat';

  @override
  String finDue(String day) {
    return 'son gün $day';
  }

  @override
  String finLate(int days) {
    return '$days gün gecikti';
  }

  @override
  String finLeft(int count) {
    return 'Kalan $count';
  }

  @override
  String finCreditsLeft(int count) {
    return 'Kalan hak · $count ders';
  }

  @override
  String finUsed(int count) {
    return '$count ders kullanıldı';
  }

  @override
  String finUsedOf(int used, int total) {
    return '$used / $total ders kullanıldı';
  }

  @override
  String finLessonsLeft(int count) {
    return '$count ders kaldı';
  }

  @override
  String finPackageOfSubject(String subject) {
    return '$subject paketi';
  }

  @override
  String finSummary(String month) {
    return '$month özeti';
  }

  @override
  String finChargedTotal(String amount) {
    return 'Bu ay yazılan borç $amount';
  }

  @override
  String finWeek(int number) {
    return '$number. hafta';
  }

  @override
  String get alertToday => 'Bugün';

  @override
  String get alertWeek => 'Bu hafta';

  @override
  String get alertNews => 'Son haberler';

  @override
  String get alertEmpty => 'Yeni haber yok.';

  @override
  String get alertUnread => 'Bildirimler, okunmamış var';

  @override
  String get alertPreferences => 'Bildirim tercihleri';

  @override
  String get alertReminders => 'Hatırlatmalar';

  @override
  String get alertWhen => 'Ne zaman haber verelim?';

  @override
  String get alertInfo => 'Dersler, ödevler ve hatırlatmalar';

  @override
  String get alertLesson => 'Ders başlangıcı';

  @override
  String get alertHomework => 'Ödev teslimi';

  @override
  String get alertHomeworkHint =>
      'Kapatırsan yeni ödev, teslim ve değerlendirme haberleri de gelmez.';

  @override
  String get alertPayments => 'Ödeme takibi';

  @override
  String get alertRequests => 'Ders talepleri';

  @override
  String get alertQuiet => 'Sessiz saatler';

  @override
  String get alertQuietHint =>
      'Bu saatlerde telefonda hatırlatma çıkmaz. Haberler listede görünür.';

  @override
  String get alertQuietStart => 'Başlangıç';

  @override
  String get alertQuietEnd => 'Bitiş';

  @override
  String get alertOff => 'Kapalı';

  @override
  String get alertOnDue => 'Vade gününde';

  @override
  String get alertInstant => 'Hemen';

  @override
  String alertBefore(String span) {
    return '$span önce';
  }

  @override
  String alertMinutes(int count) {
    return '$count dakika';
  }

  @override
  String alertHours(int count) {
    return '$count saat';
  }

  @override
  String alertDays(int count) {
    return '$count gün';
  }

  @override
  String get alertDone => 'Tamam';

  @override
  String get alertSaved => 'Tercihlerin kaydedildi.';

  @override
  String get alertBlocked => 'Telefon hatırlatmaları kapalı';

  @override
  String get alertBlockedInfo =>
      'İzin vermek için dokun. Daha önce reddettiysen telefonunun ayarlarından açabilirsin.';

  @override
  String get alertPhoneInfo =>
      'Ders ve ödev hatırlatmaları telefonda çıkar. Diğer haberleri uygulamayı açınca görürsün.';

  @override
  String alertLessonLeft(String span) {
    return 'Derse $span kaldı';
  }

  @override
  String alertDueLeft(String span) {
    return 'Ödev teslimine $span kaldı';
  }

  @override
  String get alertLessonNow => 'Ders saati geldi';

  @override
  String get alertDueNow => 'Ödev teslim zamanı geldi';

  @override
  String get alertRequest => 'Yeni ders talebi';

  @override
  String get alertOffer => 'Yeni saat önerisi';

  @override
  String get alertAccepted => 'Ders saati onaylandı';

  @override
  String get alertRejected => 'Ders saati kabul edilmedi';

  @override
  String get alertAssigned => 'Yeni ödev';

  @override
  String get alertHandedIn => 'Ödev teslim edildi';

  @override
  String get alertReviewed => 'Ödev değerlendirildi';

  @override
  String get alertOverdue => 'Ödeme hatırlatması';

  @override
  String get repProfileInfo => 'Aylık özet, PDF ve Excel';

  @override
  String get repFocus => 'Haftalık çalışma';

  @override
  String get repFocusInfo =>
      'Öğrencinin odak oturumlarının haftalık toplamı. PDF\'e eklenmez.';

  @override
  String get repNoAccount =>
      'Çalışma süresi, öğrenci kendi hesabıyla bağlandığında görünür.';

  @override
  String repHours(int count) {
    return '$count sa';
  }

  @override
  String repMinutes(int count) {
    return '$count dk';
  }

  @override
  String get repAcademic => 'Akademik özet';

  @override
  String repLessonCount(int lessons, int topics) {
    return '$lessons ders · $topics konu';
  }

  @override
  String repGoal(String goal) {
    return 'Sonraki hedef: $goal';
  }

  @override
  String repWorkRate(int rate) {
    return '%$rate ödev tamamlama';
  }

  @override
  String repWorkDone(int done, int total) {
    return '$done / $total ödev';
  }

  @override
  String get repNoWorkDue => 'Teslim tarihi gelen ödev yok';

  @override
  String repBefore(int rate) {
    return 'Geçen ay %$rate';
  }

  @override
  String get repNoBefore => 'Geçen ay kayıt yok';

  @override
  String repAnswers(int count, int rate) {
    return '$count soru · %$rate doğru';
  }

  @override
  String get repGuardian => 'Veli raporu';

  @override
  String get repGuardianCheck => 'Paylaşmadan önce incele';

  @override
  String get repGuardianInfo =>
      'PDF yalnızca bu bilgileri içerir. Özel notların, değerlendirmelerin, çalışma süresi ve ödemeler eklenmez.';

  @override
  String get repLessons => 'Dersler ve konular';

  @override
  String get repRemarks => 'Değerlendirmelerin';

  @override
  String get repRemarksInfo => 'Yalnızca sana görünür. PDF\'e eklenmez.';

  @override
  String get repPrepare => 'PDF hazırla';

  @override
  String get repBack => 'Rapora dön';

  @override
  String get repReady => 'Rapor hazır';

  @override
  String get repLessonSummary => 'Ders özeti';

  @override
  String get repOptions => 'Dosya seçenekleri';

  @override
  String get repPdf => 'PDF belgesi';

  @override
  String get repPdfInfo => 'Ders ve gelişim özeti';

  @override
  String get repExcel => 'Excel çalışma kitabı';

  @override
  String get repExcelInfo => 'Tüm ödeme dökümü · Yalnızca sana özel';

  @override
  String get repSave => 'Dosyalarıma kaydet';

  @override
  String get repSaveInfo => 'Cihazda sakla';

  @override
  String get repSaved => 'Dosya kaydedildi.';

  @override
  String get repNotSaved => 'Dosya kaydedilemedi. Yeniden dene.';

  @override
  String get repNotPrepared => 'Dosya hazırlanamadı.';

  @override
  String get repPreparing => 'Hazırlanıyor';

  @override
  String repPages(int count) {
    return '$count sayfa';
  }

  @override
  String repSize(int count) {
    return '$count KB';
  }

  @override
  String get repWeekly => 'Haftalık özet';

  @override
  String get repPreview => 'Rapor önizlemesi';

  @override
  String get repContents => 'Raporda yer alanlar';

  @override
  String get repContentsInfo =>
      'Katılım, konular, ödevler, paylaşılan notlar ve geri bildirim';

  @override
  String get repLedger => 'Ödeme dökümü';

  @override
  String get repDate => 'Tarih';

  @override
  String get repKind => 'Tür';

  @override
  String get repDetail => 'Açıklama';

  @override
  String get repDebt => 'Borç (TL)';

  @override
  String get repPaid => 'Tahsilat (TL)';

  @override
  String get repCredits => 'Ders hakkı';

  @override
  String get repMethod => 'Yöntem';

  @override
  String get repNote => 'Not';

  @override
  String get repLesson => 'Ders';

  @override
  String get repTotal => 'Toplam';

  @override
  String get plusTitle => 'Ders Defteri Plus';

  @override
  String get plusExplore => 'Üyeliği incele';

  @override
  String get plusMembership => 'Uygulama üyeliği';

  @override
  String get plusNone => 'Yakında';

  @override
  String get plusEnded => 'Süresi doldu';

  @override
  String get plusMine => 'Üyeliğin';

  @override
  String plusRenewsOn(DateTime day) {
    final intl.DateFormat dayDateFormat = intl.DateFormat(
      'd MMMM y',
      localeName,
    );
    final String dayString = dayDateFormat.format(day);

    return '$dayString tarihinde yenilenir';
  }

  @override
  String plusEndsOn(DateTime day) {
    final intl.DateFormat dayDateFormat = intl.DateFormat(
      'd MMMM y',
      localeName,
    );
    final String dayString = dayDateFormat.format(day);

    return '$dayString tarihinde sona erer, yenilenmez';
  }

  @override
  String plusEndedOn(DateTime day) {
    final intl.DateFormat dayDateFormat = intl.DateFormat(
      'd MMMM y',
      localeName,
    );
    final String dayString = dayDateFormat.format(day);

    return '$dayString tarihinde sona erdi';
  }

  @override
  String get plusOptions => 'Abonelik seçenekleri';

  @override
  String get plusMonthly => 'Aylık plan';

  @override
  String get plusMonthlyInfo => 'Her ay yenilenir';

  @override
  String get plusYearly => 'Yıllık plan';

  @override
  String get plusGift => 'Hediye üyelik';

  @override
  String get plusYearlyInfo => 'Her yıl yenilenir';

  @override
  String get plusIncluded => 'Üyeliğe dahil';

  @override
  String get plusIncludedInfo => 'Ders sonunda akıllı özet';

  @override
  String get plusRestore => 'Satın alımları geri yükle';

  @override
  String get plusRestoreInfo => 'Satın alma açıldığında kullanılabilir';

  @override
  String get plusSoon => 'Satın alma yakında';

  @override
  String get plusFree =>
      'Raporlar dahil diğer bütün özellikler ücretsiz. Üyelik, öğrencilerinden aldığın ders ücretlerinden ayrıdır.';

  @override
  String get sumTitle => 'Akıllı özet';

  @override
  String get sumEntry => 'Değerlendirmeyi öğrenci veya veliyle paylaş';

  @override
  String get sumApproval => 'Öğretmen onayı';

  @override
  String get sumDraft => 'Taslak';

  @override
  String get sumShared => 'Paylaşıldı';

  @override
  String get sumBefore => 'Paylaşmadan önce';

  @override
  String get sumContent => 'Paylaşılan özet';

  @override
  String get sumEvaluation => 'Ders değerlendirmesi';

  @override
  String get sumPractice => 'Önerilen çalışma';

  @override
  String get sumEmpty => 'Eklemek için dokun';

  @override
  String get sumAudience => 'Kimler görebilir?';

  @override
  String get sumChoose => 'Paylaşmak için seç';

  @override
  String get sumDraftInfo =>
      'Bu metinleri sen onaylayana kadar yalnız sen görürsün.';

  @override
  String get sumSharedInfo =>
      'Değiştirmek için önce paylaşımı geri al. Daha önce okunan metin geri alınamaz.';

  @override
  String get sumShare => 'Onayla ve paylaş';

  @override
  String get sumPlus => 'Ders Defteri Plus gerekir';

  @override
  String get sumPlusInfo =>
      'Yeni özet hazırlamak ve paylaşmak üyeliğe dahildir.';

  @override
  String get sumConflict =>
      'Özet, ders veya üyelik bu sırada değişti. Yenileyip kontrol et.';

  @override
  String get sumMissing => 'Bu ders artık bulunamıyor.';

  @override
  String get sumFromTeacher => 'Öğretmenin özeti';

  @override
  String get alertMessage => 'Yeni mesaj';

  @override
  String get msgTitle => 'Mesajlar';

  @override
  String get msgInfo => 'Öğretmenle yazış';

  @override
  String get msgTeacherInfo => 'Öğrenci ve velilerle yazış';

  @override
  String get msgInbox => 'Gelen kutusu';

  @override
  String get msgUnread => 'Okunmamış';

  @override
  String get msgThreads => 'Sohbetler';

  @override
  String get msgNoLink =>
      'Bağlı hesap yok. Davet kabul edilince sohbet burada görünür.';

  @override
  String get msgNoUnread => 'Okunmamış mesajın yok.';

  @override
  String get msgNone => 'Henüz mesaj yok';

  @override
  String get msgPhoto => 'Fotoğraf';

  @override
  String get msgWithdrawn => 'Mesaj geri çekildi';

  @override
  String msgGuardianOf(String student) {
    return '$student velisi';
  }

  @override
  String msgCount(int count) {
    return '$count yeni';
  }

  @override
  String get msgYou => 'Sen';

  @override
  String get msgWrite => 'Mesaj yaz';

  @override
  String get msgSend => 'Gönder';

  @override
  String get msgOlder => 'Önceki mesajlar';

  @override
  String get msgWithdraw => 'Geri çek';

  @override
  String get msgWithdrawTitle => 'Mesaj geri çekilsin mi?';

  @override
  String get msgWithdrawHint =>
      'Metin ve fotoğraf iki taraftan da silinir. Karşı taraf mesajı daha önce okumuş olabilir.';

  @override
  String get msgPrivate => 'Bu yazışmayı yalnız ikiniz görürsünüz.';

  @override
  String get msgClosed =>
      'Bu sohbet artık açık değil. Bağlantı kaldırılmış olabilir.';

  @override
  String get linkTitle => 'Bağlantılar';

  @override
  String get linkInfo => 'Takvim ve ana ekran araçları';

  @override
  String get linkSync => 'Takvim ve eşitleme';

  @override
  String get linkOwn => 'Telefon takvimi';

  @override
  String get linkOwnInfo => 'Ayrı bir Ders Defteri takvimi ekle';

  @override
  String get linkAccount => 'Google veya başka hesap';

  @override
  String get linkAccountInfo => 'Telefondaki takvimlerden seç';

  @override
  String get linkOff => 'Takvimde gösterme';

  @override
  String get linkOffInfo => 'Eklenen dersler takvimden silinir';

  @override
  String get linkNames => 'Öğrenci adları';

  @override
  String get linkNamesInfo => 'Kapalıyken yalnız ders adı ve saat yazılır';

  @override
  String get linkNote =>
      'Takvim, uygulamayı açtıkça güncellenir. Çıkış yapınca veya rol değiştirince dersler silinir.';

  @override
  String get linkSave => 'Ayarları kaydet';

  @override
  String get linkSaved => 'Kaydedildi';

  @override
  String get linkBlocked => 'Takvim izni kapalı';

  @override
  String get linkBlockedInfo => 'Telefon ayarlarından aç';

  @override
  String get linkGone => 'Seçilen takvim bulunamadı';

  @override
  String get linkGoneInfo => 'Takvimi yeniden seç';

  @override
  String get linkFailed => 'Takvim güncellenemedi';

  @override
  String get linkFailedInfo => 'Yeniden denemek için dokun';

  @override
  String get linkChoose => 'Takvim seç';

  @override
  String get linkChooseInfo =>
      'Bu takvimi paylaştığın kişiler dersleri de görür.';

  @override
  String get linkEmpty =>
      'Yazılabilir takvim yok. Hesabını önce telefon ayarlarından ekle.';

  @override
  String get toolsTitle => 'Ana ekran araçları';

  @override
  String get toolsInfo => 'Sıradaki ders ve görevler';

  @override
  String get toolsScreen => 'Ana ekran';

  @override
  String get toolsNext => 'Sıradaki ders';

  @override
  String get toolsNone => 'Ders yok';

  @override
  String get toolsFailed => 'Ana ekran aracı güncellenemedi';

  @override
  String get toolsOptions => 'Araç seçenekleri';

  @override
  String get toolsSmall => 'Küçük';

  @override
  String get toolsSmallInfo => 'Sıradaki ders ve geri sayım';

  @override
  String get toolsMedium => 'Orta';

  @override
  String get toolsMediumInfo => 'Günlük dersler ve görevler';

  @override
  String get toolsPrivacy => 'Gizlilik';

  @override
  String get toolsPrivacyInfo => 'Araçta öğrenci adlarını gizle';

  @override
  String get toolsNote =>
      'Aracı eklemek için telefonun ana ekranında boş bir yere basılı tut.';

  @override
  String get toolsSave => 'Tercihleri kaydet';
}
