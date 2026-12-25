import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('tr')];

  /// No description provided for @appTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ders Defteri'**
  String get appTitle;

  /// No description provided for @hello.
  ///
  /// In tr, this message translates to:
  /// **'Merhaba'**
  String get hello;

  /// No description provided for @helloTeacher.
  ///
  /// In tr, this message translates to:
  /// **'Merhaba, {teacher}'**
  String helloTeacher(String teacher);

  /// No description provided for @notifications.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimler'**
  String get notifications;

  /// No description provided for @dayTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bugün\nneler var?'**
  String get dayTitle;

  /// No description provided for @dayLabel.
  ///
  /// In tr, this message translates to:
  /// **'{day}'**
  String dayLabel(DateTime day);

  /// No description provided for @loading.
  ///
  /// In tr, this message translates to:
  /// **'Program yükleniyor…'**
  String get loading;

  /// No description provided for @loadFailed.
  ///
  /// In tr, this message translates to:
  /// **'Program yüklenemedi.'**
  String get loadFailed;

  /// No description provided for @retry.
  ///
  /// In tr, this message translates to:
  /// **'Yeniden dene'**
  String get retry;

  /// No description provided for @noLessons.
  ///
  /// In tr, this message translates to:
  /// **'Bugün planlanmış ders yok.'**
  String get noLessons;

  /// No description provided for @noMoreLessons.
  ///
  /// In tr, this message translates to:
  /// **'Bugün başka ders yok.'**
  String get noMoreLessons;

  /// No description provided for @todaysSchedule.
  ///
  /// In tr, this message translates to:
  /// **'Bugünkü program'**
  String get todaysSchedule;

  /// No description provided for @lessonCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} ders'**
  String lessonCount(int count);

  /// No description provided for @students.
  ///
  /// In tr, this message translates to:
  /// **'Öğrenciler'**
  String get students;

  /// No description provided for @myStudents.
  ///
  /// In tr, this message translates to:
  /// **'Öğrencilerim'**
  String get myStudents;

  /// No description provided for @findStudent.
  ///
  /// In tr, this message translates to:
  /// **'Öğrenci ara'**
  String get findStudent;

  /// No description provided for @clearSearch.
  ///
  /// In tr, this message translates to:
  /// **'Aramayı temizle'**
  String get clearSearch;

  /// No description provided for @newStudent.
  ///
  /// In tr, this message translates to:
  /// **'Yeni öğrenci'**
  String get newStudent;

  /// No description provided for @studentProfile.
  ///
  /// In tr, this message translates to:
  /// **'Öğrenci profili'**
  String get studentProfile;

  /// No description provided for @studentCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} öğrenci'**
  String studentCount(int count);

  /// No description provided for @noStudents.
  ///
  /// In tr, this message translates to:
  /// **'Henüz öğrencin yok. İlk öğrencini ekleyerek başla.'**
  String get noStudents;

  /// No description provided for @noMatches.
  ///
  /// In tr, this message translates to:
  /// **'Bu isimle eşleşen öğrenci yok.'**
  String get noMatches;

  /// No description provided for @fullName.
  ///
  /// In tr, this message translates to:
  /// **'Ad ve soyad'**
  String get fullName;

  /// No description provided for @subject.
  ///
  /// In tr, this message translates to:
  /// **'Ders'**
  String get subject;

  /// No description provided for @grade.
  ///
  /// In tr, this message translates to:
  /// **'Sınıf'**
  String get grade;

  /// No description provided for @goal.
  ///
  /// In tr, this message translates to:
  /// **'Hedef'**
  String get goal;

  /// No description provided for @optionalField.
  ///
  /// In tr, this message translates to:
  /// **'{label} (isteğe bağlı)'**
  String optionalField(String label);

  /// No description provided for @requiredField.
  ///
  /// In tr, this message translates to:
  /// **'Bu alanı doldur.'**
  String get requiredField;

  /// No description provided for @saveStudent.
  ///
  /// In tr, this message translates to:
  /// **'Öğrenciyi kaydet'**
  String get saveStudent;

  /// No description provided for @studentDetails.
  ///
  /// In tr, this message translates to:
  /// **'Öğrenci bilgileri'**
  String get studentDetails;

  /// No description provided for @previousPage.
  ///
  /// In tr, this message translates to:
  /// **'Önceki sayfa'**
  String get previousPage;

  /// No description provided for @nextPage.
  ///
  /// In tr, this message translates to:
  /// **'Sonraki sayfa'**
  String get nextPage;

  /// No description provided for @studentMissing.
  ///
  /// In tr, this message translates to:
  /// **'Öğrenci kaydı bulunamadı.'**
  String get studentMissing;

  /// No description provided for @backToStudents.
  ///
  /// In tr, this message translates to:
  /// **'Öğrencilerime dön'**
  String get backToStudents;

  /// No description provided for @saveConflict.
  ///
  /// In tr, this message translates to:
  /// **'Bu işlem daha önce kaydedilmiş. Öğrenci listesini kontrol et.'**
  String get saveConflict;

  /// No description provided for @weeklyLessons.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık ders'**
  String get weeklyLessons;

  /// No description provided for @nextLesson.
  ///
  /// In tr, this message translates to:
  /// **'Sıradaki ders'**
  String get nextLesson;

  /// No description provided for @lessonTitle.
  ///
  /// In tr, this message translates to:
  /// **'{time} · {participant}'**
  String lessonTitle(DateTime time, String participant);

  /// No description provided for @lessonDetails.
  ///
  /// In tr, this message translates to:
  /// **'{subject}  ·  {topic}'**
  String lessonDetails(String subject, String topic);

  /// No description provided for @home.
  ///
  /// In tr, this message translates to:
  /// **'Ana sayfa'**
  String get home;

  /// No description provided for @add.
  ///
  /// In tr, this message translates to:
  /// **'Ekle'**
  String get add;

  /// No description provided for @calendar.
  ///
  /// In tr, this message translates to:
  /// **'Takvim'**
  String get calendar;

  /// No description provided for @wallet.
  ///
  /// In tr, this message translates to:
  /// **'Cüzdan'**
  String get wallet;

  /// No description provided for @welcome.
  ///
  /// In tr, this message translates to:
  /// **'Hoş geldin!'**
  String get welcome;

  /// No description provided for @again.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar merhaba!'**
  String get again;

  /// No description provided for @tagline.
  ///
  /// In tr, this message translates to:
  /// **'Özel ders takibi'**
  String get tagline;

  /// No description provided for @begin.
  ///
  /// In tr, this message translates to:
  /// **'Nasıl başlayalım?'**
  String get begin;

  /// No description provided for @newAccount.
  ///
  /// In tr, this message translates to:
  /// **'Yeni hesap oluştur'**
  String get newAccount;

  /// No description provided for @audience.
  ///
  /// In tr, this message translates to:
  /// **'Öğretmen, öğrenci veya veli'**
  String get audience;

  /// No description provided for @haveCode.
  ///
  /// In tr, this message translates to:
  /// **'Davet kodum var'**
  String get haveCode;

  /// No description provided for @joinHint.
  ///
  /// In tr, this message translates to:
  /// **'Hesabını bir öğrenciyle eşleştir'**
  String get joinHint;

  /// No description provided for @member.
  ///
  /// In tr, this message translates to:
  /// **'Zaten üyeyim'**
  String get member;

  /// No description provided for @useEmail.
  ///
  /// In tr, this message translates to:
  /// **'E-postamla devam et'**
  String get useEmail;

  /// No description provided for @signIn.
  ///
  /// In tr, this message translates to:
  /// **'Giriş yap'**
  String get signIn;

  /// No description provided for @signUp.
  ///
  /// In tr, this message translates to:
  /// **'Kaydol'**
  String get signUp;

  /// No description provided for @forgot.
  ///
  /// In tr, this message translates to:
  /// **'Şifremi unuttum'**
  String get forgot;

  /// No description provided for @sendReset.
  ///
  /// In tr, this message translates to:
  /// **'Yenileme kodu iste'**
  String get sendReset;

  /// No description provided for @resetPassword.
  ///
  /// In tr, this message translates to:
  /// **'Şifreyi yenile'**
  String get resetPassword;

  /// No description provided for @verified.
  ///
  /// In tr, this message translates to:
  /// **'E-posta doğrulandı. Giriş yapabilirsin.'**
  String get verified;

  /// No description provided for @changed.
  ///
  /// In tr, this message translates to:
  /// **'Şifren yenilendi. Tekrar giriş yap.'**
  String get changed;

  /// No description provided for @verify.
  ///
  /// In tr, this message translates to:
  /// **'E-postanı doğrula'**
  String get verify;

  /// No description provided for @registrationPassword.
  ///
  /// In tr, this message translates to:
  /// **'Kayıtta belirlediğin şifre'**
  String get registrationPassword;

  /// No description provided for @invalidVerification.
  ///
  /// In tr, this message translates to:
  /// **'Kodu ve kayıt şifreni kontrol et. Kodun süresi dolmuş olabilir.'**
  String get invalidVerification;

  /// No description provided for @incompleteLogout.
  ///
  /// In tr, this message translates to:
  /// **'Oturum bilgisi cihazdan silinemedi. Uygulama yeniden açıldığında oturumun devam edebilir. Güvenli depolamayı kontrol et.'**
  String get incompleteLogout;

  /// No description provided for @verifyAction.
  ///
  /// In tr, this message translates to:
  /// **'Doğrula'**
  String get verifyAction;

  /// No description provided for @codeHint.
  ///
  /// In tr, this message translates to:
  /// **'E-postana gelen tek kullanımlık kodu gir. Kod 15 dakika geçerlidir.'**
  String get codeHint;

  /// No description provided for @code.
  ///
  /// In tr, this message translates to:
  /// **'Doğrulama kodu'**
  String get code;

  /// No description provided for @accountDetails.
  ///
  /// In tr, this message translates to:
  /// **'Hesap bilgileri'**
  String get accountDetails;

  /// No description provided for @email.
  ///
  /// In tr, this message translates to:
  /// **'E-posta adresi'**
  String get email;

  /// No description provided for @password.
  ///
  /// In tr, this message translates to:
  /// **'Şifre'**
  String get password;

  /// No description provided for @newPassword.
  ///
  /// In tr, this message translates to:
  /// **'Yeni şifre'**
  String get newPassword;

  /// No description provided for @passwordHint.
  ///
  /// In tr, this message translates to:
  /// **'12–128 karakter kullan.'**
  String get passwordHint;

  /// No description provided for @invalidEmail.
  ///
  /// In tr, this message translates to:
  /// **'Geçerli bir e-posta adresi gir.'**
  String get invalidEmail;

  /// No description provided for @invalidName.
  ///
  /// In tr, this message translates to:
  /// **'Çalışma alanına bir ad ver.'**
  String get invalidName;

  /// No description provided for @showPassword.
  ///
  /// In tr, this message translates to:
  /// **'Şifreyi göster'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In tr, this message translates to:
  /// **'Şifreyi gizle'**
  String get hidePassword;

  /// No description provided for @invite.
  ///
  /// In tr, this message translates to:
  /// **'Davetle katıl'**
  String get invite;

  /// No description provided for @inviteInfo.
  ///
  /// In tr, this message translates to:
  /// **'Kodunu kullanmak için önce giriş yap. Hesabın yoksa kaydol ve e-postanı doğrula.'**
  String get inviteInfo;

  /// No description provided for @invitations.
  ///
  /// In tr, this message translates to:
  /// **'Davetler'**
  String get invitations;

  /// No description provided for @links.
  ///
  /// In tr, this message translates to:
  /// **'Hesap bağlantıları'**
  String get links;

  /// No description provided for @linkedStudents.
  ///
  /// In tr, this message translates to:
  /// **'Bağlı öğrenciler'**
  String get linkedStudents;

  /// No description provided for @inviteUnconfirmed.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantının kurulup kurulmadığını doğrulayamadık. Önce bağlantılarını yenile. Yeni bağlantı görünmüyorsa aynı kodu tekrar kontrol edebilirsin.'**
  String get inviteUnconfirmed;

  /// No description provided for @linksChanged.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantı bilgileri değişmiş olabilir. Devam etmek için listeyi yenile.'**
  String get linksChanged;

  /// No description provided for @refreshLinks.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantıları yenile'**
  String get refreshLinks;

  /// No description provided for @inviteCode.
  ///
  /// In tr, this message translates to:
  /// **'Davet kodu'**
  String get inviteCode;

  /// No description provided for @connectingAccount.
  ///
  /// In tr, this message translates to:
  /// **'Bağlanacak hesap'**
  String get connectingAccount;

  /// No description provided for @connectionDetails.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantı bilgileri'**
  String get connectionDetails;

  /// No description provided for @checkInvite.
  ///
  /// In tr, this message translates to:
  /// **'Kodu kontrol et'**
  String get checkInvite;

  /// No description provided for @connectAccount.
  ///
  /// In tr, this message translates to:
  /// **'Hesabımı bağla'**
  String get connectAccount;

  /// No description provided for @teacherArea.
  ///
  /// In tr, this message translates to:
  /// **'Öğretmen alanı'**
  String get teacherArea;

  /// No description provided for @unusableInvite.
  ///
  /// In tr, this message translates to:
  /// **'Bu kod kullanılamıyor. Kodu ve giriş yaptığın hesabı kontrol et veya öğretmeninden yeni bir kod iste.'**
  String get unusableInvite;

  /// No description provided for @backProfile.
  ///
  /// In tr, this message translates to:
  /// **'Profile dön'**
  String get backProfile;

  /// No description provided for @inviteStudent.
  ///
  /// In tr, this message translates to:
  /// **'Öğrenci hesabı'**
  String get inviteStudent;

  /// No description provided for @inviteGuardian.
  ///
  /// In tr, this message translates to:
  /// **'Veli hesabı'**
  String get inviteGuardian;

  /// No description provided for @pendingInvite.
  ///
  /// In tr, this message translates to:
  /// **'Davet bekliyor'**
  String get pendingInvite;

  /// No description provided for @connected.
  ///
  /// In tr, this message translates to:
  /// **'Bağlandı'**
  String get connected;

  /// No description provided for @issueCode.
  ///
  /// In tr, this message translates to:
  /// **'Kod oluştur'**
  String get issueCode;

  /// No description provided for @singleCode.
  ///
  /// In tr, this message translates to:
  /// **'Tek kullanımlık kod'**
  String get singleCode;

  /// No description provided for @inviteConflict.
  ///
  /// In tr, this message translates to:
  /// **'Bu hesap veya rol zaten bağlı. Bağlantıları yenile.'**
  String get inviteConflict;

  /// No description provided for @cancelInvite.
  ///
  /// In tr, this message translates to:
  /// **'Daveti iptal et'**
  String get cancelInvite;

  /// No description provided for @disconnect.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantıyı kaldır'**
  String get disconnect;

  /// No description provided for @cancelAction.
  ///
  /// In tr, this message translates to:
  /// **'Vazgeç'**
  String get cancelAction;

  /// No description provided for @newInvitation.
  ///
  /// In tr, this message translates to:
  /// **'Yeni davet'**
  String get newInvitation;

  /// No description provided for @inviteHint.
  ///
  /// In tr, this message translates to:
  /// **'Yalnız bu e-postayla doğrulanmış hesap katılabilir. Kod 24 saat geçerlidir. Aynı adrese aynı rol için yeni kod oluşturursan eski kod iptal edilir.'**
  String get inviteHint;

  /// No description provided for @shareHint.
  ///
  /// In tr, this message translates to:
  /// **'Kodu yalnız davet ettiğin kişiye ilet. Bu ekrandan ayrıldığında kodu tekrar göremezsin.'**
  String get shareHint;

  /// No description provided for @disconnectHint.
  ///
  /// In tr, this message translates to:
  /// **'Bu hesabın öğrenciye erişimi sona erecek. Devam etmek istiyor musun?'**
  String get disconnectHint;

  /// No description provided for @cancelHint.
  ///
  /// In tr, this message translates to:
  /// **'Bu kod artık kullanılamayacak. Devam etmek istiyor musun?'**
  String get cancelHint;

  /// No description provided for @copyCode.
  ///
  /// In tr, this message translates to:
  /// **'Kodu kopyala'**
  String get copyCode;

  /// No description provided for @codeCopied.
  ///
  /// In tr, this message translates to:
  /// **'Kod kopyalandı'**
  String get codeCopied;

  /// No description provided for @noLinks.
  ///
  /// In tr, this message translates to:
  /// **'Henüz bağlı hesap veya bekleyen davet yok.'**
  String get noLinks;

  /// No description provided for @useInvite.
  ///
  /// In tr, this message translates to:
  /// **'Davet kodu kullan'**
  String get useInvite;

  /// No description provided for @goBack.
  ///
  /// In tr, this message translates to:
  /// **'Geri dön'**
  String get goBack;

  /// No description provided for @roles.
  ///
  /// In tr, this message translates to:
  /// **'Rolünü seç'**
  String get roles;

  /// No description provided for @chooseArea.
  ///
  /// In tr, this message translates to:
  /// **'Alanını seç'**
  String get chooseArea;

  /// No description provided for @oneAccount.
  ///
  /// In tr, this message translates to:
  /// **'Tek hesap'**
  String get oneAccount;

  /// No description provided for @profiles.
  ///
  /// In tr, this message translates to:
  /// **'Profiller'**
  String get profiles;

  /// No description provided for @next.
  ///
  /// In tr, this message translates to:
  /// **'Devam et'**
  String get next;

  /// No description provided for @teacher.
  ///
  /// In tr, this message translates to:
  /// **'Öğretmen'**
  String get teacher;

  /// No description provided for @guardian.
  ///
  /// In tr, this message translates to:
  /// **'Veli'**
  String get guardian;

  /// No description provided for @student.
  ///
  /// In tr, this message translates to:
  /// **'Öğrenci'**
  String get student;

  /// No description provided for @teacherInfo.
  ///
  /// In tr, this message translates to:
  /// **'Öğrencilerimi ve derslerimi yönet'**
  String get teacherInfo;

  /// No description provided for @studentInfo.
  ///
  /// In tr, this message translates to:
  /// **'Ödevlerimi ve gelişimimi takip et'**
  String get studentInfo;

  /// No description provided for @guardianInfo.
  ///
  /// In tr, this message translates to:
  /// **'Çocuğumun haftasını incele'**
  String get guardianInfo;

  /// No description provided for @createArea.
  ///
  /// In tr, this message translates to:
  /// **'Öğretmen alanı aç'**
  String get createArea;

  /// No description provided for @privateArea.
  ///
  /// In tr, this message translates to:
  /// **'Sana özel bir çalışma alanı oluştur'**
  String get privateArea;

  /// No description provided for @areaName.
  ///
  /// In tr, this message translates to:
  /// **'Çalışma alanının adı'**
  String get areaName;

  /// No description provided for @areaStart.
  ///
  /// In tr, this message translates to:
  /// **'Alan oluştur'**
  String get areaStart;

  /// No description provided for @unassigned.
  ///
  /// In tr, this message translates to:
  /// **'Henüz bağlı bir rolün yok.'**
  String get unassigned;

  /// No description provided for @account.
  ///
  /// In tr, this message translates to:
  /// **'Hesabım'**
  String get account;

  /// No description provided for @settings.
  ///
  /// In tr, this message translates to:
  /// **'Ayarlar'**
  String get settings;

  /// No description provided for @changeRole.
  ///
  /// In tr, this message translates to:
  /// **'Rol veya alan değiştir'**
  String get changeRole;

  /// No description provided for @signOut.
  ///
  /// In tr, this message translates to:
  /// **'Çıkış yap'**
  String get signOut;

  /// No description provided for @logoutInfo.
  ///
  /// In tr, this message translates to:
  /// **'Bu cihazdaki oturumu kapat'**
  String get logoutInfo;

  /// No description provided for @dashboardSample.
  ///
  /// In tr, this message translates to:
  /// **'Örnek program'**
  String get dashboardSample;

  /// No description provided for @appearance.
  ///
  /// In tr, this message translates to:
  /// **'Görünüm'**
  String get appearance;

  /// No description provided for @system.
  ///
  /// In tr, this message translates to:
  /// **'Sistem'**
  String get system;

  /// No description provided for @light.
  ///
  /// In tr, this message translates to:
  /// **'Açık'**
  String get light;

  /// No description provided for @dark.
  ///
  /// In tr, this message translates to:
  /// **'Koyu'**
  String get dark;

  /// No description provided for @invalidLogin.
  ///
  /// In tr, this message translates to:
  /// **'E-posta veya şifre hatalı ya da hesap doğrulanmadı.'**
  String get invalidLogin;

  /// No description provided for @invalidCode.
  ///
  /// In tr, this message translates to:
  /// **'Kod geçersiz veya süresi dolmuş.'**
  String get invalidCode;

  /// No description provided for @badRequest.
  ///
  /// In tr, this message translates to:
  /// **'Bilgilerini kontrol et.'**
  String get badRequest;

  /// No description provided for @denied.
  ///
  /// In tr, this message translates to:
  /// **'Bu alana erişilemiyor. Üyeliklerini yenile.'**
  String get denied;

  /// No description provided for @expired.
  ///
  /// In tr, this message translates to:
  /// **'Oturum sona erdi. Tekrar giriş yap.'**
  String get expired;

  /// No description provided for @offline.
  ///
  /// In tr, this message translates to:
  /// **'Sunucuya ulaşılamadı. Bağlantını kontrol et.'**
  String get offline;

  /// No description provided for @limited.
  ///
  /// In tr, this message translates to:
  /// **'İstek sınırına ulaşıldı. Biraz bekleyip tekrar dene.'**
  String get limited;

  /// No description provided for @alreadyExists.
  ///
  /// In tr, this message translates to:
  /// **'Öğretmen alanın zaten var. Bilgilerini yenile.'**
  String get alreadyExists;

  /// No description provided for @storageError.
  ///
  /// In tr, this message translates to:
  /// **'Cihazın güvenli depolama alanına erişilemedi.'**
  String get storageError;

  /// No description provided for @serviceError.
  ///
  /// In tr, this message translates to:
  /// **'İşlem tamamlanamadı. Lütfen tekrar dene.'**
  String get serviceError;

  /// No description provided for @partialLogout.
  ///
  /// In tr, this message translates to:
  /// **'Bu cihazdan çıkış yapıldı. Sunucuda oturumun kapatıldığı doğrulanamadı.'**
  String get partialLogout;

  /// No description provided for @waiting.
  ///
  /// In tr, this message translates to:
  /// **'İşlem sürüyor…'**
  String get waiting;

  /// No description provided for @registeredHint.
  ///
  /// In tr, this message translates to:
  /// **'Yeni hesap için e-posta doğrulaması gerekir.'**
  String get registeredHint;

  /// No description provided for @resetHint.
  ///
  /// In tr, this message translates to:
  /// **'Bu adres kayıtlıysa şifre yenileme kodu gönderilecek.'**
  String get resetHint;

  /// No description provided for @verifyExisting.
  ///
  /// In tr, this message translates to:
  /// **'Doğrulama kodum var'**
  String get verifyExisting;

  /// No description provided for @ddPlan.
  ///
  /// In tr, this message translates to:
  /// **'Yeni ders'**
  String get ddPlan;

  /// No description provided for @ddRequest.
  ///
  /// In tr, this message translates to:
  /// **'Ders talep et'**
  String get ddRequest;

  /// No description provided for @ddHours.
  ///
  /// In tr, this message translates to:
  /// **'Müsait saatlerim'**
  String get ddHours;

  /// No description provided for @ddRequests.
  ///
  /// In tr, this message translates to:
  /// **'Ders talepleri'**
  String get ddRequests;

  /// No description provided for @ddPropose.
  ///
  /// In tr, this message translates to:
  /// **'Saat önerisi gönder'**
  String get ddPropose;

  /// No description provided for @ddActive.
  ///
  /// In tr, this message translates to:
  /// **'Aktif ders'**
  String get ddActive;

  /// No description provided for @ddSummary.
  ///
  /// In tr, this message translates to:
  /// **'Ders özeti'**
  String get ddSummary;

  /// No description provided for @ddDetail.
  ///
  /// In tr, this message translates to:
  /// **'Ders detayı'**
  String get ddDetail;

  /// No description provided for @ddNote.
  ///
  /// In tr, this message translates to:
  /// **'Yeni not'**
  String get ddNote;

  /// No description provided for @ddCorrect.
  ///
  /// In tr, this message translates to:
  /// **'Dersi düzelt'**
  String get ddCorrect;

  /// No description provided for @ddFinish.
  ///
  /// In tr, this message translates to:
  /// **'Ders sonu'**
  String get ddFinish;

  /// No description provided for @ddMakeup.
  ///
  /// In tr, this message translates to:
  /// **'Telafi planla'**
  String get ddMakeup;

  /// No description provided for @ddMove.
  ///
  /// In tr, this message translates to:
  /// **'Saati değiştir'**
  String get ddMove;

  /// No description provided for @ddRefreshed.
  ///
  /// In tr, this message translates to:
  /// **'Saat uygun değil veya kayıt başka yerde değişti. Bilgiler yenilendi. Kontrol edip yeniden kaydet.'**
  String get ddRefreshed;

  /// No description provided for @ddConflict.
  ///
  /// In tr, this message translates to:
  /// **'Saat, ders durumu veya paket hakkı uygun değil. Programı yenileyip kontrol et.'**
  String get ddConflict;

  /// No description provided for @ddMin.
  ///
  /// In tr, this message translates to:
  /// **'dk'**
  String get ddMin;

  /// No description provided for @ddPrev.
  ///
  /// In tr, this message translates to:
  /// **'Önceki'**
  String get ddPrev;

  /// No description provided for @ddNext.
  ///
  /// In tr, this message translates to:
  /// **'Sonraki'**
  String get ddNext;

  /// No description provided for @ddWaiting.
  ///
  /// In tr, this message translates to:
  /// **'Yanıt bekliyor'**
  String get ddWaiting;

  /// No description provided for @ddEditWeek.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık düzeni değiştir'**
  String get ddEditWeek;

  /// No description provided for @ddPending.
  ///
  /// In tr, this message translates to:
  /// **'İşlem bekleyen dersler'**
  String get ddPending;

  /// No description provided for @ddEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Bekleyen talep yok.'**
  String get ddEmpty;

  /// No description provided for @ddAccept.
  ///
  /// In tr, this message translates to:
  /// **'Onayla'**
  String get ddAccept;

  /// No description provided for @ddReject.
  ///
  /// In tr, this message translates to:
  /// **'Reddet'**
  String get ddReject;

  /// No description provided for @ddSearch.
  ///
  /// In tr, this message translates to:
  /// **'Öğrenci ara'**
  String get ddSearch;

  /// No description provided for @ddNoStudent.
  ///
  /// In tr, this message translates to:
  /// **'Öğrenci bulunamadı.'**
  String get ddNoStudent;

  /// No description provided for @ddMinutes.
  ///
  /// In tr, this message translates to:
  /// **'Süre (dakika)'**
  String get ddMinutes;

  /// No description provided for @ddOnline.
  ///
  /// In tr, this message translates to:
  /// **'Çevrim içi'**
  String get ddOnline;

  /// No description provided for @ddPlace.
  ///
  /// In tr, this message translates to:
  /// **'Yüz yüze'**
  String get ddPlace;

  /// No description provided for @ddLocation.
  ///
  /// In tr, this message translates to:
  /// **'Yer veya bağlantı'**
  String get ddLocation;

  /// No description provided for @ddRepeat.
  ///
  /// In tr, this message translates to:
  /// **'Ders tekrarı'**
  String get ddRepeat;

  /// No description provided for @ddCount.
  ///
  /// In tr, this message translates to:
  /// **'Toplam ders sayısı (1–52)'**
  String get ddCount;

  /// No description provided for @ddInterval.
  ///
  /// In tr, this message translates to:
  /// **'Kaç haftada bir (1–4)'**
  String get ddInterval;

  /// No description provided for @ddFree.
  ///
  /// In tr, this message translates to:
  /// **'Ücretsiz'**
  String get ddFree;

  /// No description provided for @ddPackage.
  ///
  /// In tr, this message translates to:
  /// **'Paket'**
  String get ddPackage;

  /// No description provided for @ddFixed.
  ///
  /// In tr, this message translates to:
  /// **'Ders başına'**
  String get ddFixed;

  /// No description provided for @ddHourly.
  ///
  /// In tr, this message translates to:
  /// **'Saatlik'**
  String get ddHourly;

  /// No description provided for @ddRate.
  ///
  /// In tr, this message translates to:
  /// **'Ücret (TL)'**
  String get ddRate;

  /// No description provided for @ddSave.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get ddSave;

  /// No description provided for @ddStartAt.
  ///
  /// In tr, this message translates to:
  /// **'Başlangıç'**
  String get ddStartAt;

  /// No description provided for @ddEndAt.
  ///
  /// In tr, this message translates to:
  /// **'Bitiş'**
  String get ddEndAt;

  /// No description provided for @ddGap.
  ///
  /// In tr, this message translates to:
  /// **'Ders arası (dakika)'**
  String get ddGap;

  /// No description provided for @ddHoliday.
  ///
  /// In tr, this message translates to:
  /// **'Tatil günü ekle'**
  String get ddHoliday;

  /// No description provided for @ddOne.
  ///
  /// In tr, this message translates to:
  /// **'Yalnız bu ders'**
  String get ddOne;

  /// No description provided for @ddFollowing.
  ///
  /// In tr, this message translates to:
  /// **'Bu ve sonrası'**
  String get ddFollowing;

  /// No description provided for @ddSeries.
  ///
  /// In tr, this message translates to:
  /// **'Serideki gelecek dersler'**
  String get ddSeries;

  /// No description provided for @ddPrivate.
  ///
  /// In tr, this message translates to:
  /// **'Yalnız ben'**
  String get ddPrivate;

  /// No description provided for @ddBoth.
  ///
  /// In tr, this message translates to:
  /// **'Öğrenci ve veli'**
  String get ddBoth;

  /// No description provided for @ddPlanned.
  ///
  /// In tr, this message translates to:
  /// **'Planlandı'**
  String get ddPlanned;

  /// No description provided for @ddCompleted.
  ///
  /// In tr, this message translates to:
  /// **'Tamamlandı'**
  String get ddCompleted;

  /// No description provided for @ddCancelled.
  ///
  /// In tr, this message translates to:
  /// **'İptal edildi'**
  String get ddCancelled;

  /// No description provided for @ddPostponed.
  ///
  /// In tr, this message translates to:
  /// **'Ertelendi'**
  String get ddPostponed;

  /// No description provided for @ddStart.
  ///
  /// In tr, this message translates to:
  /// **'Dersi başlat'**
  String get ddStart;

  /// No description provided for @ddPause.
  ///
  /// In tr, this message translates to:
  /// **'Duraklat'**
  String get ddPause;

  /// No description provided for @ddResume.
  ///
  /// In tr, this message translates to:
  /// **'Devam et'**
  String get ddResume;

  /// No description provided for @ddDebited.
  ///
  /// In tr, this message translates to:
  /// **'Paketten 1 ders düşüldü.'**
  String get ddDebited;

  /// No description provided for @ddTopics.
  ///
  /// In tr, this message translates to:
  /// **'İşlenen konular'**
  String get ddTopics;

  /// No description provided for @ddAttended.
  ///
  /// In tr, this message translates to:
  /// **'Katıldı'**
  String get ddAttended;

  /// No description provided for @ddAbsent.
  ///
  /// In tr, this message translates to:
  /// **'Katılmadı'**
  String get ddAbsent;

  /// No description provided for @ddNotes.
  ///
  /// In tr, this message translates to:
  /// **'Ders notları'**
  String get ddNotes;

  /// No description provided for @ddOpenImage.
  ///
  /// In tr, this message translates to:
  /// **'Görseli aç'**
  String get ddOpenImage;

  /// No description provided for @ddPrevious.
  ///
  /// In tr, this message translates to:
  /// **'Önceki derslerden notlar'**
  String get ddPrevious;

  /// No description provided for @ddChange.
  ///
  /// In tr, this message translates to:
  /// **'Ertele veya iptal et'**
  String get ddChange;

  /// No description provided for @ddNoCharge.
  ///
  /// In tr, this message translates to:
  /// **'Ücret yazılmaz, paket hakkı düşmez.'**
  String get ddNoCharge;

  /// No description provided for @ddPostpone.
  ///
  /// In tr, this message translates to:
  /// **'Dersi ertele'**
  String get ddPostpone;

  /// No description provided for @ddCancel.
  ///
  /// In tr, this message translates to:
  /// **'Dersi iptal et'**
  String get ddCancel;

  /// No description provided for @ddVisibility.
  ///
  /// In tr, this message translates to:
  /// **'Notu ve ekini kim görebilir?'**
  String get ddVisibility;

  /// No description provided for @ddImage.
  ///
  /// In tr, this message translates to:
  /// **'Görsel ekle'**
  String get ddImage;

  /// No description provided for @ddImageError.
  ///
  /// In tr, this message translates to:
  /// **'Görsel eklenemedi. Daha küçük bir görsel seç (en fazla 60 KB).'**
  String get ddImageError;

  /// No description provided for @ddRemove.
  ///
  /// In tr, this message translates to:
  /// **'Görseli kaldır'**
  String get ddRemove;

  /// No description provided for @ddCharge.
  ///
  /// In tr, this message translates to:
  /// **'Ücret yaz veya paket hakkını düş'**
  String get ddCharge;

  /// No description provided for @ddEvaluation.
  ///
  /// In tr, this message translates to:
  /// **'Değerlendirme'**
  String get ddEvaluation;

  /// No description provided for @ddGoal.
  ///
  /// In tr, this message translates to:
  /// **'Sonraki hedef'**
  String get ddGoal;

  /// No description provided for @ddTopicHistory.
  ///
  /// In tr, this message translates to:
  /// **'Önceki derslerde işlenen konular'**
  String get ddTopicHistory;

  /// No description provided for @ddWhat.
  ///
  /// In tr, this message translates to:
  /// **'Bugün neler yaptık?'**
  String get ddWhat;

  /// No description provided for @ddCorrectionPackageEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Bu düzeltme için yeterli paket hakkı yok. Önceki kayıt korundu.'**
  String get ddCorrectionPackageEmpty;

  /// No description provided for @ddUndoStart.
  ///
  /// In tr, this message translates to:
  /// **'Başlatmayı geri al'**
  String get ddUndoStart;

  /// No description provided for @ddUndoTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ders planlandı durumuna dönsün mü?'**
  String get ddUndoTitle;

  /// No description provided for @ddUndoHint.
  ///
  /// In tr, this message translates to:
  /// **'Sayaç sıfırlanır ve notlar korunur. Katılım, ücret veya paket hareketi kaydedilmez.'**
  String get ddUndoHint;

  /// No description provided for @ddRevokeNote.
  ///
  /// In tr, this message translates to:
  /// **'Paylaşımı geri al'**
  String get ddRevokeNote;

  /// No description provided for @ddRevokeTitle.
  ///
  /// In tr, this message translates to:
  /// **'Not tekrar özel olsun mu?'**
  String get ddRevokeTitle;

  /// No description provided for @ddRevokeHint.
  ///
  /// In tr, this message translates to:
  /// **'Not ve varsa eki artık yalnızca sana görünür. Önceden alınmış kopyalar silinmez.'**
  String get ddRevokeHint;

  /// No description provided for @ddShareNote.
  ///
  /// In tr, this message translates to:
  /// **'Notu paylaş'**
  String get ddShareNote;

  /// No description provided for @ddShareAction.
  ///
  /// In tr, this message translates to:
  /// **'Paylaş'**
  String get ddShareAction;

  /// No description provided for @ddPriceType.
  ///
  /// In tr, this message translates to:
  /// **'Ücret türü'**
  String get ddPriceType;

  /// No description provided for @ddPackageEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Paket hakkı kalmadı. Ders detayına dönüp ücret türünü değiştirebilirsin.'**
  String get ddPackageEmpty;

  /// No description provided for @ddDurationRequired.
  ///
  /// In tr, this message translates to:
  /// **'Net süreyi saniye olarak gir. En fazla 86.400 saniye kaydedebilirsin.'**
  String get ddDurationRequired;

  /// No description provided for @ddRecordedTime.
  ///
  /// In tr, this message translates to:
  /// **'Sayaç süresi'**
  String get ddRecordedTime;

  /// No description provided for @ddSeconds.
  ///
  /// In tr, this message translates to:
  /// **'Net süre (saniye)'**
  String get ddSeconds;

  /// No description provided for @ddReason.
  ///
  /// In tr, this message translates to:
  /// **'Düzeltme gerekçesi'**
  String get ddReason;

  /// No description provided for @ddComplete.
  ///
  /// In tr, this message translates to:
  /// **'Dersi tamamla'**
  String get ddComplete;

  /// No description provided for @classGroups.
  ///
  /// In tr, this message translates to:
  /// **'Gruplarım'**
  String get classGroups;

  /// No description provided for @classNew.
  ///
  /// In tr, this message translates to:
  /// **'Yeni grup'**
  String get classNew;

  /// No description provided for @classEdit.
  ///
  /// In tr, this message translates to:
  /// **'Grubu düzenle'**
  String get classEdit;

  /// No description provided for @className.
  ///
  /// In tr, this message translates to:
  /// **'Grup adı'**
  String get className;

  /// No description provided for @classMembers.
  ///
  /// In tr, this message translates to:
  /// **'Grup üyeleri'**
  String get classMembers;

  /// No description provided for @classSnapshot.
  ///
  /// In tr, this message translates to:
  /// **'Üye değişiklikleri yalnızca yeni ders ve ödevleri etkiler.'**
  String get classSnapshot;

  /// No description provided for @classAttendance.
  ///
  /// In tr, this message translates to:
  /// **'Yoklama'**
  String get classAttendance;

  /// No description provided for @classPersonal.
  ///
  /// In tr, this message translates to:
  /// **'Notlar ve ücret seçili öğrenciye aittir. Sayaç ve program tüm grup için ortaktır.'**
  String get classPersonal;

  /// No description provided for @classDefault.
  ///
  /// In tr, this message translates to:
  /// **'Ortak ücret türünü ders detayında öğrenciye göre değiştirebilirsin.'**
  String get classDefault;

  /// No description provided for @classWork.
  ///
  /// In tr, this message translates to:
  /// **'Ödev takibi'**
  String get classWork;

  /// No description provided for @classAssign.
  ///
  /// In tr, this message translates to:
  /// **'Ödev ata'**
  String get classAssign;

  /// No description provided for @classReview.
  ///
  /// In tr, this message translates to:
  /// **'Ödev kontrolü'**
  String get classReview;

  /// No description provided for @classLibrary.
  ///
  /// In tr, this message translates to:
  /// **'Kütüphane'**
  String get classLibrary;

  /// No description provided for @classTemplates.
  ///
  /// In tr, this message translates to:
  /// **'Şablonlar'**
  String get classTemplates;

  /// No description provided for @classFile.
  ///
  /// In tr, this message translates to:
  /// **'Öğrenci dosyası'**
  String get classFile;

  /// No description provided for @classTitle.
  ///
  /// In tr, this message translates to:
  /// **'Başlık'**
  String get classTitle;

  /// No description provided for @classText.
  ///
  /// In tr, this message translates to:
  /// **'Açıklama'**
  String get classText;

  /// No description provided for @classUrl.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantı (https)'**
  String get classUrl;

  /// No description provided for @classDue.
  ///
  /// In tr, this message translates to:
  /// **'Son teslim'**
  String get classDue;

  /// No description provided for @classTarget.
  ///
  /// In tr, this message translates to:
  /// **'Kime atanacak?'**
  String get classTarget;

  /// No description provided for @classType.
  ///
  /// In tr, this message translates to:
  /// **'Ödev türü'**
  String get classType;

  /// No description provided for @classQuestions.
  ///
  /// In tr, this message translates to:
  /// **'Soru'**
  String get classQuestions;

  /// No description provided for @classPages.
  ///
  /// In tr, this message translates to:
  /// **'Sayfa'**
  String get classPages;

  /// No description provided for @classPhoto.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraf'**
  String get classPhoto;

  /// No description provided for @classDocument.
  ///
  /// In tr, this message translates to:
  /// **'Dosya'**
  String get classDocument;

  /// No description provided for @classVideo.
  ///
  /// In tr, this message translates to:
  /// **'Video'**
  String get classVideo;

  /// No description provided for @classRevision.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar'**
  String get classRevision;

  /// No description provided for @classExam.
  ///
  /// In tr, this message translates to:
  /// **'Deneme'**
  String get classExam;

  /// No description provided for @classAssigned.
  ///
  /// In tr, this message translates to:
  /// **'Teslim bekliyor'**
  String get classAssigned;

  /// No description provided for @classSubmitted.
  ///
  /// In tr, this message translates to:
  /// **'Kontrol bekliyor'**
  String get classSubmitted;

  /// No description provided for @classRevise.
  ///
  /// In tr, this message translates to:
  /// **'Düzeltme bekliyor'**
  String get classRevise;

  /// No description provided for @classDone.
  ///
  /// In tr, this message translates to:
  /// **'Tamamlandı'**
  String get classDone;

  /// No description provided for @classLate.
  ///
  /// In tr, this message translates to:
  /// **'Gecikti'**
  String get classLate;

  /// No description provided for @classHandIn.
  ///
  /// In tr, this message translates to:
  /// **'Elden teslim al'**
  String get classHandIn;

  /// No description provided for @classReturn.
  ///
  /// In tr, this message translates to:
  /// **'Düzeltme iste'**
  String get classReturn;

  /// No description provided for @classConfirm.
  ///
  /// In tr, this message translates to:
  /// **'Kontrolü kaydet'**
  String get classConfirm;

  /// No description provided for @classCorrect.
  ///
  /// In tr, this message translates to:
  /// **'Doğru'**
  String get classCorrect;

  /// No description provided for @classWrong.
  ///
  /// In tr, this message translates to:
  /// **'Yanlış'**
  String get classWrong;

  /// No description provided for @classBlank.
  ///
  /// In tr, this message translates to:
  /// **'Boş'**
  String get classBlank;

  /// No description provided for @classFeedback.
  ///
  /// In tr, this message translates to:
  /// **'Geri bildirim'**
  String get classFeedback;

  /// No description provided for @classHistory.
  ///
  /// In tr, this message translates to:
  /// **'İşlem geçmişi'**
  String get classHistory;

  /// No description provided for @classEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Henüz kayıt yok.'**
  String get classEmpty;

  /// No description provided for @classResource.
  ///
  /// In tr, this message translates to:
  /// **'Kaynak ekle'**
  String get classResource;

  /// No description provided for @classTemplate.
  ///
  /// In tr, this message translates to:
  /// **'Şablon oluştur'**
  String get classTemplate;

  /// No description provided for @classAddFile.
  ///
  /// In tr, this message translates to:
  /// **'Özel kayıt ekle'**
  String get classAddFile;

  /// No description provided for @classPrivate.
  ///
  /// In tr, this message translates to:
  /// **'Yalnızca sana görünür.'**
  String get classPrivate;

  /// No description provided for @classUse.
  ///
  /// In tr, this message translates to:
  /// **'Ödevde kullan'**
  String get classUse;

  /// No description provided for @classChoose.
  ///
  /// In tr, this message translates to:
  /// **'Kaynak veya şablon seç'**
  String get classChoose;

  /// No description provided for @classRefresh.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt değişti. Güncel bilgileri yükleyip yeniden dene.'**
  String get classRefresh;

  /// No description provided for @classReload.
  ///
  /// In tr, this message translates to:
  /// **'Yenile'**
  String get classReload;

  /// No description provided for @classRecheck.
  ///
  /// In tr, this message translates to:
  /// **'Önceki kayıt sunucuya ulaşmış olabilir. Liste yenilendi. Kontrol ettikten sonra kaydet.'**
  String get classRecheck;

  /// No description provided for @classOpen.
  ///
  /// In tr, this message translates to:
  /// **'Gruplar ve ödevler'**
  String get classOpen;

  /// No description provided for @classImageError.
  ///
  /// In tr, this message translates to:
  /// **'En fazla 60 KB boyutunda JPEG veya PNG seç.'**
  String get classImageError;

  /// No description provided for @classInvalid.
  ///
  /// In tr, this message translates to:
  /// **'Başlığı, bağlantıyı ve sayıları kontrol et.'**
  String get classInvalid;

  /// No description provided for @classAll.
  ///
  /// In tr, this message translates to:
  /// **'Tümü'**
  String get classAll;

  /// No description provided for @learnPending.
  ///
  /// In tr, this message translates to:
  /// **'Sonuç bekleniyor'**
  String get learnPending;

  /// No description provided for @learnToday.
  ///
  /// In tr, this message translates to:
  /// **'Bugün'**
  String get learnToday;

  /// No description provided for @learnNext.
  ///
  /// In tr, this message translates to:
  /// **'Sıradaki ders'**
  String get learnNext;

  /// No description provided for @learnNoNext.
  ///
  /// In tr, this message translates to:
  /// **'Planlanmış ders yok'**
  String get learnNoNext;

  /// No description provided for @learnOffer.
  ///
  /// In tr, this message translates to:
  /// **'Öğretmenin yeni bir saat önerdi'**
  String get learnOffer;

  /// No description provided for @learnMyLessons.
  ///
  /// In tr, this message translates to:
  /// **'Derslerim'**
  String get learnMyLessons;

  /// No description provided for @learnMyWork.
  ///
  /// In tr, this message translates to:
  /// **'Ödevlerim'**
  String get learnMyWork;

  /// No description provided for @learnWork.
  ///
  /// In tr, this message translates to:
  /// **'Ödevler'**
  String get learnWork;

  /// No description provided for @learnWorkStatus.
  ///
  /// In tr, this message translates to:
  /// **'Ödev durumu'**
  String get learnWorkStatus;

  /// No description provided for @learnWorkDetail.
  ///
  /// In tr, this message translates to:
  /// **'Ödev'**
  String get learnWorkDetail;

  /// No description provided for @learnProgress.
  ///
  /// In tr, this message translates to:
  /// **'Gelişimim'**
  String get learnProgress;

  /// No description provided for @learnGrowth.
  ///
  /// In tr, this message translates to:
  /// **'Gelişim raporu'**
  String get learnGrowth;

  /// No description provided for @learnTopics.
  ///
  /// In tr, this message translates to:
  /// **'Konularım'**
  String get learnTopics;

  /// No description provided for @learnPlan.
  ///
  /// In tr, this message translates to:
  /// **'Çalışma planı'**
  String get learnPlan;

  /// No description provided for @learnPlanPrivate.
  ///
  /// In tr, this message translates to:
  /// **'Planını yalnızca sen görürsün.'**
  String get learnPlanPrivate;

  /// No description provided for @learnPlanTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ne çalışacaksın?'**
  String get learnPlanTitle;

  /// No description provided for @learnPlanAdd.
  ///
  /// In tr, this message translates to:
  /// **'Plana ekle'**
  String get learnPlanAdd;

  /// No description provided for @learnPlanLink.
  ///
  /// In tr, this message translates to:
  /// **'Ödeve bağla'**
  String get learnPlanLink;

  /// No description provided for @learnPlanRemove.
  ///
  /// In tr, this message translates to:
  /// **'Plandan çıkar'**
  String get learnPlanRemove;

  /// No description provided for @learnPlanEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Bu gün için plan yok.'**
  String get learnPlanEmpty;

  /// No description provided for @learnPlanOverdue.
  ///
  /// In tr, this message translates to:
  /// **'Kalanlar'**
  String get learnPlanOverdue;

  /// No description provided for @learnPlanPast.
  ///
  /// In tr, this message translates to:
  /// **'Tamamlanan eski maddeler'**
  String get learnPlanPast;

  /// No description provided for @learnChildren.
  ///
  /// In tr, this message translates to:
  /// **'Çocuklarım'**
  String get learnChildren;

  /// No description provided for @learnChildrenInfo.
  ///
  /// In tr, this message translates to:
  /// **'Bilgilerini görmek istediğin çocuğu seç.'**
  String get learnChildrenInfo;

  /// No description provided for @learnHistory.
  ///
  /// In tr, this message translates to:
  /// **'Ders geçmişi'**
  String get learnHistory;

  /// No description provided for @learnUpcoming.
  ///
  /// In tr, this message translates to:
  /// **'Yaklaşan dersler'**
  String get learnUpcoming;

  /// No description provided for @learnPast.
  ///
  /// In tr, this message translates to:
  /// **'Geçmiş dersler'**
  String get learnPast;

  /// No description provided for @learnWeek.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık rapor'**
  String get learnWeek;

  /// No description provided for @learnThisWeek.
  ///
  /// In tr, this message translates to:
  /// **'Bu hafta'**
  String get learnThisWeek;

  /// No description provided for @learnReport.
  ///
  /// In tr, this message translates to:
  /// **'Rapor'**
  String get learnReport;

  /// No description provided for @learnAttendance.
  ///
  /// In tr, this message translates to:
  /// **'Katılım'**
  String get learnAttendance;

  /// No description provided for @learnExercises.
  ///
  /// In tr, this message translates to:
  /// **'Alıştırma sonuçları'**
  String get learnExercises;

  /// No description provided for @learnExams.
  ///
  /// In tr, this message translates to:
  /// **'Deneme sonuçları'**
  String get learnExams;

  /// No description provided for @learnFeedback.
  ///
  /// In tr, this message translates to:
  /// **'Öğretmenin geri bildirimi'**
  String get learnFeedback;

  /// No description provided for @learnShared.
  ///
  /// In tr, this message translates to:
  /// **'Paylaşılan notlar'**
  String get learnShared;

  /// No description provided for @learnNoRecords.
  ///
  /// In tr, this message translates to:
  /// **'Bu dönemde kayıt yok.'**
  String get learnNoRecords;

  /// No description provided for @learnNoWork.
  ///
  /// In tr, this message translates to:
  /// **'Henüz ödev yok.'**
  String get learnNoWork;

  /// No description provided for @learnNoOpenWork.
  ///
  /// In tr, this message translates to:
  /// **'Bekleyen ödev yok.'**
  String get learnNoOpenWork;

  /// No description provided for @learnNoTopics.
  ///
  /// In tr, this message translates to:
  /// **'Henüz işlenen konu kaydedilmedi.'**
  String get learnNoTopics;

  /// No description provided for @learnNoHistory.
  ///
  /// In tr, this message translates to:
  /// **'Henüz ders kaydı yok.'**
  String get learnNoHistory;

  /// No description provided for @learnHandIn.
  ///
  /// In tr, this message translates to:
  /// **'Ödevi teslim et'**
  String get learnHandIn;

  /// No description provided for @learnHandInAgain.
  ///
  /// In tr, this message translates to:
  /// **'Yeniden teslim et'**
  String get learnHandInAgain;

  /// No description provided for @learnHandInNote.
  ///
  /// In tr, this message translates to:
  /// **'Teslim notu (isteğe bağlı)'**
  String get learnHandInNote;

  /// No description provided for @learnHandInInfo.
  ///
  /// In tr, this message translates to:
  /// **'Notu ve görseli öğretmenin görür.'**
  String get learnHandInInfo;

  /// No description provided for @learnFromApp.
  ///
  /// In tr, this message translates to:
  /// **'Uygulamadan'**
  String get learnFromApp;

  /// No description provided for @learnResource.
  ///
  /// In tr, this message translates to:
  /// **'Kaynak'**
  String get learnResource;

  /// No description provided for @learnOpen.
  ///
  /// In tr, this message translates to:
  /// **'Bekleyenler'**
  String get learnOpen;

  /// No description provided for @learnUnlinked.
  ///
  /// In tr, this message translates to:
  /// **'Bu bağlantı artık kullanılamıyor. Listeyi yenile.'**
  String get learnUnlinked;

  /// No description provided for @learnSent.
  ///
  /// In tr, this message translates to:
  /// **'Talep gönderildi'**
  String get learnSent;

  /// No description provided for @learnSentInfo.
  ///
  /// In tr, this message translates to:
  /// **'Öğretmenin onayladığında ders programına eklenir. Başka bir saat önerirse onayın beklenir.'**
  String get learnSentInfo;

  /// No description provided for @learnAttended.
  ///
  /// In tr, this message translates to:
  /// **'{attended} derse katıldı · {missed} derse katılmadı'**
  String learnAttended(int attended, int missed);

  /// No description provided for @learnWorkCounts.
  ///
  /// In tr, this message translates to:
  /// **'{assigned} ödev · {completed} tamamlandı · {waiting} kontrol bekliyor · {late} gecikti'**
  String learnWorkCounts(int assigned, int completed, int waiting, int late);

  /// No description provided for @learnScore.
  ///
  /// In tr, this message translates to:
  /// **'{correct} doğru · {wrong} yanlış · {blank} boş'**
  String learnScore(int correct, int wrong, int blank);

  /// No description provided for @learnOpenCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} ödev bekliyor'**
  String learnOpenCount(int count);

  /// No description provided for @focus.
  ///
  /// In tr, this message translates to:
  /// **'Odaklan'**
  String get focus;

  /// No description provided for @focusSession.
  ///
  /// In tr, this message translates to:
  /// **'Odak oturumu'**
  String get focusSession;

  /// No description provided for @focusTime.
  ///
  /// In tr, this message translates to:
  /// **'Odak süresi'**
  String get focusTime;

  /// No description provided for @focusFree.
  ///
  /// In tr, this message translates to:
  /// **'Serbest çalışma'**
  String get focusFree;

  /// No description provided for @focusRunning.
  ///
  /// In tr, this message translates to:
  /// **'Oturum sürüyor'**
  String get focusRunning;

  /// No description provided for @focusPaused.
  ///
  /// In tr, this message translates to:
  /// **'Duraklatıldı'**
  String get focusPaused;

  /// No description provided for @focusOpen.
  ///
  /// In tr, this message translates to:
  /// **'Oturumun sürüyor'**
  String get focusOpen;

  /// No description provided for @focusFinish.
  ///
  /// In tr, this message translates to:
  /// **'Oturumu bitir'**
  String get focusFinish;

  /// No description provided for @focusFinishInfo.
  ///
  /// In tr, this message translates to:
  /// **'Erken bitirirsen çalıştığın süre kaydedilir. Bir dakikadan kısa oturum kaydedilmez.'**
  String get focusFinishInfo;

  /// No description provided for @focusDone.
  ///
  /// In tr, this message translates to:
  /// **'Oturum tamamlandı'**
  String get focusDone;

  /// No description provided for @focusBreak.
  ///
  /// In tr, this message translates to:
  /// **'Mola'**
  String get focusBreak;

  /// No description provided for @focusBreakEnd.
  ///
  /// In tr, this message translates to:
  /// **'Molayı bitir'**
  String get focusBreakEnd;

  /// No description provided for @focusSetup.
  ///
  /// In tr, this message translates to:
  /// **'Çalışma düzeni'**
  String get focusSetup;

  /// No description provided for @focusOther.
  ///
  /// In tr, this message translates to:
  /// **'50 / 10 veya özel süre seç'**
  String get focusOther;

  /// No description provided for @focusGoal.
  ///
  /// In tr, this message translates to:
  /// **'Günlük hedef'**
  String get focusGoal;

  /// No description provided for @focusStart.
  ///
  /// In tr, this message translates to:
  /// **'Oturumu başlat'**
  String get focusStart;

  /// No description provided for @focusPrivate.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık toplam süreni öğretmenin de görür. Oturumlarını, molalarını ve hedefini yalnızca sen görürsün.'**
  String get focusPrivate;

  /// No description provided for @focusRecent.
  ///
  /// In tr, this message translates to:
  /// **'Son oturumlar'**
  String get focusRecent;

  /// No description provided for @focusEarly.
  ///
  /// In tr, this message translates to:
  /// **'Erken bitti'**
  String get focusEarly;

  /// No description provided for @focusCustom.
  ///
  /// In tr, this message translates to:
  /// **'Özel süre'**
  String get focusCustom;

  /// No description provided for @focusWorkLength.
  ///
  /// In tr, this message translates to:
  /// **'Çalışma (dakika)'**
  String get focusWorkLength;

  /// No description provided for @focusBreakLength.
  ///
  /// In tr, this message translates to:
  /// **'Mola (dakika)'**
  String get focusBreakLength;

  /// No description provided for @focusGoalLength.
  ///
  /// In tr, this message translates to:
  /// **'Günlük hedef (dakika)'**
  String get focusGoalLength;

  /// No description provided for @mistakes.
  ///
  /// In tr, this message translates to:
  /// **'Yanlış defteri'**
  String get mistakes;

  /// No description provided for @mistakeAdd.
  ///
  /// In tr, this message translates to:
  /// **'Soru ekle'**
  String get mistakeAdd;

  /// No description provided for @mistakePrivate.
  ///
  /// In tr, this message translates to:
  /// **'Defterini yalnızca sen görürsün.'**
  String get mistakePrivate;

  /// No description provided for @mistakeEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Henüz soru eklemedin.'**
  String get mistakeEmpty;

  /// No description provided for @mistakeOpen.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar çözülecekler'**
  String get mistakeOpen;

  /// No description provided for @mistakeSolved.
  ///
  /// In tr, this message translates to:
  /// **'Çözülenler'**
  String get mistakeSolved;

  /// No description provided for @mistakeTitle.
  ///
  /// In tr, this message translates to:
  /// **'Konu veya soru'**
  String get mistakeTitle;

  /// No description provided for @mistakeNote.
  ///
  /// In tr, this message translates to:
  /// **'Notun (isteğe bağlı)'**
  String get mistakeNote;

  /// No description provided for @exams.
  ///
  /// In tr, this message translates to:
  /// **'Denemelerim'**
  String get exams;

  /// No description provided for @examAdd.
  ///
  /// In tr, this message translates to:
  /// **'Yeni deneme'**
  String get examAdd;

  /// No description provided for @examPrivate.
  ///
  /// In tr, this message translates to:
  /// **'Denemelerini yalnızca sen görürsün.'**
  String get examPrivate;

  /// No description provided for @examEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Henüz deneme eklemedin.'**
  String get examEmpty;

  /// No description provided for @examLast.
  ///
  /// In tr, this message translates to:
  /// **'Son deneme'**
  String get examLast;

  /// No description provided for @examTitle.
  ///
  /// In tr, this message translates to:
  /// **'Deneme adı'**
  String get examTitle;

  /// No description provided for @examRule.
  ///
  /// In tr, this message translates to:
  /// **'Yanlışlar neti nasıl etkilesin?'**
  String get examRule;

  /// No description provided for @examNoPenalty.
  ///
  /// In tr, this message translates to:
  /// **'Yanlış götürmez'**
  String get examNoPenalty;

  /// No description provided for @badges.
  ///
  /// In tr, this message translates to:
  /// **'Rozetler'**
  String get badges;

  /// No description provided for @badgeInfo.
  ///
  /// In tr, this message translates to:
  /// **'Rozetler emeğini gösterir. Netlerin rozet kazandırmaz.'**
  String get badgeInfo;

  /// No description provided for @badgeEarned.
  ///
  /// In tr, this message translates to:
  /// **'Kazandın'**
  String get badgeEarned;

  /// No description provided for @badgeFirstFocus.
  ///
  /// In tr, this message translates to:
  /// **'İlk odak oturumu'**
  String get badgeFirstFocus;

  /// No description provided for @badgeTenFocus.
  ///
  /// In tr, this message translates to:
  /// **'10 tamamlanan oturum'**
  String get badgeTenFocus;

  /// No description provided for @badgeTenHours.
  ///
  /// In tr, this message translates to:
  /// **'10 saat çalışma'**
  String get badgeTenHours;

  /// No description provided for @badgeWeek.
  ///
  /// In tr, this message translates to:
  /// **'7 gün üst üste'**
  String get badgeWeek;

  /// No description provided for @badgeFirstExam.
  ///
  /// In tr, this message translates to:
  /// **'İlk deneme'**
  String get badgeFirstExam;

  /// No description provided for @badgeTenSolved.
  ///
  /// In tr, this message translates to:
  /// **'10 çözülen yanlış'**
  String get badgeTenSolved;

  /// No description provided for @practiceRemove.
  ///
  /// In tr, this message translates to:
  /// **'Sil'**
  String get practiceRemove;

  /// No description provided for @practiceKeep.
  ///
  /// In tr, this message translates to:
  /// **'Vazgeç'**
  String get practiceKeep;

  /// No description provided for @practiceRemoveAsk.
  ///
  /// In tr, this message translates to:
  /// **'Bu kayıt silinsin mi?'**
  String get practiceRemoveAsk;

  /// No description provided for @focusPair.
  ///
  /// In tr, this message translates to:
  /// **'{work} / {rest} dakika'**
  String focusPair(int work, int rest);

  /// No description provided for @focusRound.
  ///
  /// In tr, this message translates to:
  /// **'{round}. oturum · {rest} dk mola'**
  String focusRound(int round, int rest);

  /// No description provided for @focusToday.
  ///
  /// In tr, this message translates to:
  /// **'Bugün {done} / {goal} dakika'**
  String focusToday(int done, int goal);

  /// No description provided for @focusMinutes.
  ///
  /// In tr, this message translates to:
  /// **'{count} dakika'**
  String focusMinutes(int count);

  /// No description provided for @focusOnWork.
  ///
  /// In tr, this message translates to:
  /// **'Bu ödevde {count} dakika çalıştın'**
  String focusOnWork(int count);

  /// No description provided for @focusRange.
  ///
  /// In tr, this message translates to:
  /// **'{min} ile {max} arasında'**
  String focusRange(int min, int max);

  /// No description provided for @mistakeCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} soru tekrar bekliyor'**
  String mistakeCount(int count);

  /// No description provided for @examCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} deneme'**
  String examCount(int count);

  /// No description provided for @badgeCount.
  ///
  /// In tr, this message translates to:
  /// **'{earned} / {total} rozet'**
  String badgeCount(int earned, int total);

  /// No description provided for @badgeStep.
  ///
  /// In tr, this message translates to:
  /// **'{value} / {target}'**
  String badgeStep(int value, int target);

  /// No description provided for @examPenalty.
  ///
  /// In tr, this message translates to:
  /// **'{count} yanlış 1 doğruyu götürür'**
  String examPenalty(int count);

  /// No description provided for @examNet.
  ///
  /// In tr, this message translates to:
  /// **'{net} net'**
  String examNet(String net);

  /// No description provided for @finHome.
  ///
  /// In tr, this message translates to:
  /// **'Gelir ve gider'**
  String get finHome;

  /// No description provided for @finTracking.
  ///
  /// In tr, this message translates to:
  /// **'Ödeme takibi'**
  String get finTracking;

  /// No description provided for @finStudent.
  ///
  /// In tr, this message translates to:
  /// **'Ödeme durumu'**
  String get finStudent;

  /// No description provided for @finStudentInfo.
  ///
  /// In tr, this message translates to:
  /// **'Borç, tahsilat ve paketler'**
  String get finStudentInfo;

  /// No description provided for @finAddPayment.
  ///
  /// In tr, this message translates to:
  /// **'Tahsilat kaydı'**
  String get finAddPayment;

  /// No description provided for @finAddPaymentInfo.
  ///
  /// In tr, this message translates to:
  /// **'Dışarıda aldığın ödemeyi yaz'**
  String get finAddPaymentInfo;

  /// No description provided for @finPackage.
  ///
  /// In tr, this message translates to:
  /// **'Ders paketi'**
  String get finPackage;

  /// No description provided for @finPackageInfo.
  ///
  /// In tr, this message translates to:
  /// **'Paket tutarı hemen borç yazılır, ders hakkı eklenir.'**
  String get finPackageInfo;

  /// No description provided for @finAddPeriod.
  ///
  /// In tr, this message translates to:
  /// **'Dönem ücreti'**
  String get finAddPeriod;

  /// No description provided for @finPeriodInfo.
  ///
  /// In tr, this message translates to:
  /// **'Aylık veya haftalık ücreti elle yaz. O dönemin derslerini ücretsiz planla.'**
  String get finPeriodInfo;

  /// No description provided for @finPeriodTitle.
  ///
  /// In tr, this message translates to:
  /// **'Dönem (örneğin Aralık)'**
  String get finPeriodTitle;

  /// No description provided for @finPricing.
  ///
  /// In tr, this message translates to:
  /// **'Ücretlendirme'**
  String get finPricing;

  /// No description provided for @finPricingInfo.
  ///
  /// In tr, this message translates to:
  /// **'Bu öğrenciye yeni ders planlarken önerilir. Planlanmış dersler değişmez.'**
  String get finPricingInfo;

  /// No description provided for @finExpenses.
  ///
  /// In tr, this message translates to:
  /// **'Giderler'**
  String get finExpenses;

  /// No description provided for @finAddExpense.
  ///
  /// In tr, this message translates to:
  /// **'Gider ekle'**
  String get finAddExpense;

  /// No description provided for @finExpenseTitle.
  ///
  /// In tr, this message translates to:
  /// **'Açıklama (isteğe bağlı)'**
  String get finExpenseTitle;

  /// No description provided for @finNoExpenses.
  ///
  /// In tr, this message translates to:
  /// **'Henüz gider eklemedin.'**
  String get finNoExpenses;

  /// No description provided for @finDeviceOnly.
  ///
  /// In tr, this message translates to:
  /// **'Giderlerin yalnızca bu cihazda saklanır. Başka cihazda görünmez.'**
  String get finDeviceOnly;

  /// No description provided for @finStorage.
  ///
  /// In tr, this message translates to:
  /// **'Bu cihazdaki giderler okunamadı veya kaydedilemedi.'**
  String get finStorage;

  /// No description provided for @finReports.
  ///
  /// In tr, this message translates to:
  /// **'Raporlar'**
  String get finReports;

  /// No description provided for @finNet.
  ///
  /// In tr, this message translates to:
  /// **'Net nakit'**
  String get finNet;

  /// No description provided for @finNetInfo.
  ///
  /// In tr, this message translates to:
  /// **'Net nakit, tahsilattan giderlerin çıkarılmasıyla bulunur.'**
  String get finNetInfo;

  /// No description provided for @finIncome.
  ///
  /// In tr, this message translates to:
  /// **'Tahsilat'**
  String get finIncome;

  /// No description provided for @finCharged.
  ///
  /// In tr, this message translates to:
  /// **'Yazılan borç'**
  String get finCharged;

  /// No description provided for @finByKind.
  ///
  /// In tr, this message translates to:
  /// **'Gider türleri'**
  String get finByKind;

  /// No description provided for @finOutside.
  ///
  /// In tr, this message translates to:
  /// **'Ders ücreti uygulama içinden alınmaz. Burada yalnız dışarıda yapılan ödemeler kaydedilir.'**
  String get finOutside;

  /// No description provided for @finLateRule.
  ///
  /// In tr, this message translates to:
  /// **'7 gün içinde ödenmeyen borç gecikmiş sayılır. Tahsilat en eski borçtan düşülür.'**
  String get finLateRule;

  /// No description provided for @finBalance.
  ///
  /// In tr, this message translates to:
  /// **'Kalan borç'**
  String get finBalance;

  /// No description provided for @finAdvance.
  ///
  /// In tr, this message translates to:
  /// **'Peşin ödenen'**
  String get finAdvance;

  /// No description provided for @finOverdue.
  ///
  /// In tr, this message translates to:
  /// **'Gecikmiş ödeme'**
  String get finOverdue;

  /// No description provided for @finMoves.
  ///
  /// In tr, this message translates to:
  /// **'Hareketler'**
  String get finMoves;

  /// No description provided for @finNoMoves.
  ///
  /// In tr, this message translates to:
  /// **'Henüz hareket yok.'**
  String get finNoMoves;

  /// No description provided for @finNoDebt.
  ///
  /// In tr, this message translates to:
  /// **'Borç yok'**
  String get finNoDebt;

  /// No description provided for @finPayment.
  ///
  /// In tr, this message translates to:
  /// **'Tahsilat'**
  String get finPayment;

  /// No description provided for @finFromPackage.
  ///
  /// In tr, this message translates to:
  /// **'Paketten düşüldü'**
  String get finFromPackage;

  /// No description provided for @finPayments.
  ///
  /// In tr, this message translates to:
  /// **'Ödemeler'**
  String get finPayments;

  /// No description provided for @finPaymentsInfo.
  ///
  /// In tr, this message translates to:
  /// **'Kalan borç ve hareketler'**
  String get finPaymentsInfo;

  /// No description provided for @finVoid.
  ///
  /// In tr, this message translates to:
  /// **'İptal et'**
  String get finVoid;

  /// No description provided for @finVoidAsk.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt iptal edilsin mi?'**
  String get finVoidAsk;

  /// No description provided for @finVoidReason.
  ///
  /// In tr, this message translates to:
  /// **'Gerekçe'**
  String get finVoidReason;

  /// No description provided for @finVoidInfo.
  ///
  /// In tr, this message translates to:
  /// **'Yanlış kaydı üzerine dokunarak gerekçeyle iptal edebilirsin. Geçmişte görünmeye devam eder.'**
  String get finVoidInfo;

  /// No description provided for @finAmount.
  ///
  /// In tr, this message translates to:
  /// **'Tutar'**
  String get finAmount;

  /// No description provided for @finAmountHint.
  ///
  /// In tr, this message translates to:
  /// **'Örneğin 1.250,50'**
  String get finAmountHint;

  /// No description provided for @finNote.
  ///
  /// In tr, this message translates to:
  /// **'Not (yalnızca sen görürsün)'**
  String get finNote;

  /// No description provided for @finPackageCount.
  ///
  /// In tr, this message translates to:
  /// **'Ders sayısı'**
  String get finPackageCount;

  /// No description provided for @finRent.
  ///
  /// In tr, this message translates to:
  /// **'Kira'**
  String get finRent;

  /// No description provided for @finMaterial.
  ///
  /// In tr, this message translates to:
  /// **'Materyal'**
  String get finMaterial;

  /// No description provided for @finTravel.
  ///
  /// In tr, this message translates to:
  /// **'Ulaşım'**
  String get finTravel;

  /// No description provided for @finOther.
  ///
  /// In tr, this message translates to:
  /// **'Diğer'**
  String get finOther;

  /// No description provided for @finConflict.
  ///
  /// In tr, this message translates to:
  /// **'Bu işlem şu an yapılamıyor. Kullanılmış paket veya daha önce iptal edilmiş kayıt olabilir. Listeyi yenile.'**
  String get finConflict;

  /// No description provided for @finOverdueInfo.
  ///
  /// In tr, this message translates to:
  /// **'{amount} gecikti'**
  String finOverdueInfo(String amount);

  /// No description provided for @finPackageOf.
  ///
  /// In tr, this message translates to:
  /// **'{count} derslik paket'**
  String finPackageOf(int count);

  /// No description provided for @finMove.
  ///
  /// In tr, this message translates to:
  /// **'{count} ders'**
  String finMove(String count);

  /// No description provided for @finPaid.
  ///
  /// In tr, this message translates to:
  /// **'{amount} alındı'**
  String finPaid(String amount);

  /// No description provided for @finDebt.
  ///
  /// In tr, this message translates to:
  /// **'{amount} borç'**
  String finDebt(String amount);

  /// No description provided for @finVoided.
  ///
  /// In tr, this message translates to:
  /// **'İptal edildi: {reason}'**
  String finVoided(String reason);

  /// No description provided for @finCash.
  ///
  /// In tr, this message translates to:
  /// **'Nakit'**
  String get finCash;

  /// No description provided for @finTransfer.
  ///
  /// In tr, this message translates to:
  /// **'Banka havalesi'**
  String get finTransfer;

  /// No description provided for @finCard.
  ///
  /// In tr, this message translates to:
  /// **'Kart'**
  String get finCard;

  /// No description provided for @finLateToday.
  ///
  /// In tr, this message translates to:
  /// **'bugün gecikti'**
  String get finLateToday;

  /// No description provided for @finSettled.
  ///
  /// In tr, this message translates to:
  /// **'Ödendi'**
  String get finSettled;

  /// No description provided for @finOpenBalance.
  ///
  /// In tr, this message translates to:
  /// **'Açık bakiye'**
  String get finOpenBalance;

  /// No description provided for @finAfter.
  ///
  /// In tr, this message translates to:
  /// **'Tahsilattan sonra'**
  String get finAfter;

  /// No description provided for @finLessonMoves.
  ///
  /// In tr, this message translates to:
  /// **'Ders hareketleri'**
  String get finLessonMoves;

  /// No description provided for @finNewPackage.
  ///
  /// In tr, this message translates to:
  /// **'Yeni paket tanımla'**
  String get finNewPackage;

  /// No description provided for @finPackageUse.
  ///
  /// In tr, this message translates to:
  /// **'Paket kullanımı'**
  String get finPackageUse;

  /// No description provided for @finUsedInfo.
  ///
  /// In tr, this message translates to:
  /// **'Tamamlanan derslerde düşülür'**
  String get finUsedInfo;

  /// No description provided for @finLastPackage.
  ///
  /// In tr, this message translates to:
  /// **'Son paket'**
  String get finLastPackage;

  /// No description provided for @finPending.
  ///
  /// In tr, this message translates to:
  /// **'Bekleyen'**
  String get finPending;

  /// No description provided for @finPendingTotal.
  ///
  /// In tr, this message translates to:
  /// **'Bekleyen toplam'**
  String get finPendingTotal;

  /// No description provided for @finAccounts.
  ///
  /// In tr, this message translates to:
  /// **'Öğrenci hesapları'**
  String get finAccounts;

  /// No description provided for @finExpense.
  ///
  /// In tr, this message translates to:
  /// **'Gider'**
  String get finExpense;

  /// No description provided for @finExpenseInfo.
  ///
  /// In tr, this message translates to:
  /// **'Yalnızca bu cihazda'**
  String get finExpenseInfo;

  /// No description provided for @finOpenReport.
  ///
  /// In tr, this message translates to:
  /// **'Aylık raporu aç'**
  String get finOpenReport;

  /// No description provided for @finAddPaymentTile.
  ///
  /// In tr, this message translates to:
  /// **'Tahsilat kaydı ekle'**
  String get finAddPaymentTile;

  /// No description provided for @finWeekly.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık tahsilat'**
  String get finWeekly;

  /// No description provided for @finDue.
  ///
  /// In tr, this message translates to:
  /// **'son gün {day}'**
  String finDue(String day);

  /// No description provided for @finLate.
  ///
  /// In tr, this message translates to:
  /// **'{days} gün gecikti'**
  String finLate(int days);

  /// No description provided for @finLeft.
  ///
  /// In tr, this message translates to:
  /// **'Kalan {count}'**
  String finLeft(int count);

  /// No description provided for @finCreditsLeft.
  ///
  /// In tr, this message translates to:
  /// **'Kalan hak · {count} ders'**
  String finCreditsLeft(int count);

  /// No description provided for @finUsed.
  ///
  /// In tr, this message translates to:
  /// **'{count} ders kullanıldı'**
  String finUsed(int count);

  /// No description provided for @finUsedOf.
  ///
  /// In tr, this message translates to:
  /// **'{used} / {total} ders kullanıldı'**
  String finUsedOf(int used, int total);

  /// No description provided for @finLessonsLeft.
  ///
  /// In tr, this message translates to:
  /// **'{count} ders kaldı'**
  String finLessonsLeft(int count);

  /// No description provided for @finPackageOfSubject.
  ///
  /// In tr, this message translates to:
  /// **'{subject} paketi'**
  String finPackageOfSubject(String subject);

  /// No description provided for @finSummary.
  ///
  /// In tr, this message translates to:
  /// **'{month} özeti'**
  String finSummary(String month);

  /// No description provided for @finChargedTotal.
  ///
  /// In tr, this message translates to:
  /// **'Bu ay yazılan borç {amount}'**
  String finChargedTotal(String amount);

  /// No description provided for @finWeek.
  ///
  /// In tr, this message translates to:
  /// **'{number}. hafta'**
  String finWeek(int number);

  /// No description provided for @alertToday.
  ///
  /// In tr, this message translates to:
  /// **'Bugün'**
  String get alertToday;

  /// No description provided for @alertWeek.
  ///
  /// In tr, this message translates to:
  /// **'Bu hafta'**
  String get alertWeek;

  /// No description provided for @alertNews.
  ///
  /// In tr, this message translates to:
  /// **'Son haberler'**
  String get alertNews;

  /// No description provided for @alertEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Yeni haber yok.'**
  String get alertEmpty;

  /// No description provided for @alertUnread.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimler, okunmamış var'**
  String get alertUnread;

  /// No description provided for @alertPreferences.
  ///
  /// In tr, this message translates to:
  /// **'Bildirim tercihleri'**
  String get alertPreferences;

  /// No description provided for @alertReminders.
  ///
  /// In tr, this message translates to:
  /// **'Hatırlatmalar'**
  String get alertReminders;

  /// No description provided for @alertWhen.
  ///
  /// In tr, this message translates to:
  /// **'Ne zaman haber verelim?'**
  String get alertWhen;

  /// No description provided for @alertInfo.
  ///
  /// In tr, this message translates to:
  /// **'Dersler, ödevler ve hatırlatmalar'**
  String get alertInfo;

  /// No description provided for @alertLesson.
  ///
  /// In tr, this message translates to:
  /// **'Ders başlangıcı'**
  String get alertLesson;

  /// No description provided for @alertHomework.
  ///
  /// In tr, this message translates to:
  /// **'Ödev teslimi'**
  String get alertHomework;

  /// No description provided for @alertHomeworkHint.
  ///
  /// In tr, this message translates to:
  /// **'Kapatırsan yeni ödev, teslim ve değerlendirme haberleri de gelmez.'**
  String get alertHomeworkHint;

  /// No description provided for @alertPayments.
  ///
  /// In tr, this message translates to:
  /// **'Ödeme takibi'**
  String get alertPayments;

  /// No description provided for @alertRequests.
  ///
  /// In tr, this message translates to:
  /// **'Ders talepleri'**
  String get alertRequests;

  /// No description provided for @alertQuiet.
  ///
  /// In tr, this message translates to:
  /// **'Sessiz saatler'**
  String get alertQuiet;

  /// No description provided for @alertQuietHint.
  ///
  /// In tr, this message translates to:
  /// **'Bu saatlerde telefonda hatırlatma çıkmaz. Haberler listede görünür.'**
  String get alertQuietHint;

  /// No description provided for @alertQuietStart.
  ///
  /// In tr, this message translates to:
  /// **'Başlangıç'**
  String get alertQuietStart;

  /// No description provided for @alertQuietEnd.
  ///
  /// In tr, this message translates to:
  /// **'Bitiş'**
  String get alertQuietEnd;

  /// No description provided for @alertOff.
  ///
  /// In tr, this message translates to:
  /// **'Kapalı'**
  String get alertOff;

  /// No description provided for @alertOnDue.
  ///
  /// In tr, this message translates to:
  /// **'Vade gününde'**
  String get alertOnDue;

  /// No description provided for @alertInstant.
  ///
  /// In tr, this message translates to:
  /// **'Hemen'**
  String get alertInstant;

  /// No description provided for @alertBefore.
  ///
  /// In tr, this message translates to:
  /// **'{span} önce'**
  String alertBefore(String span);

  /// No description provided for @alertMinutes.
  ///
  /// In tr, this message translates to:
  /// **'{count} dakika'**
  String alertMinutes(int count);

  /// No description provided for @alertHours.
  ///
  /// In tr, this message translates to:
  /// **'{count} saat'**
  String alertHours(int count);

  /// No description provided for @alertDays.
  ///
  /// In tr, this message translates to:
  /// **'{count} gün'**
  String alertDays(int count);

  /// No description provided for @alertDone.
  ///
  /// In tr, this message translates to:
  /// **'Tamam'**
  String get alertDone;

  /// No description provided for @alertSaved.
  ///
  /// In tr, this message translates to:
  /// **'Tercihlerin kaydedildi.'**
  String get alertSaved;

  /// No description provided for @alertBlocked.
  ///
  /// In tr, this message translates to:
  /// **'Telefon hatırlatmaları kapalı'**
  String get alertBlocked;

  /// No description provided for @alertBlockedInfo.
  ///
  /// In tr, this message translates to:
  /// **'İzin vermek için dokun. Daha önce reddettiysen telefonunun ayarlarından açabilirsin.'**
  String get alertBlockedInfo;

  /// No description provided for @alertPhoneInfo.
  ///
  /// In tr, this message translates to:
  /// **'Ders ve ödev hatırlatmaları telefonda çıkar. Diğer haberleri uygulamayı açınca görürsün.'**
  String get alertPhoneInfo;

  /// No description provided for @alertLessonLeft.
  ///
  /// In tr, this message translates to:
  /// **'Derse {span} kaldı'**
  String alertLessonLeft(String span);

  /// No description provided for @alertDueLeft.
  ///
  /// In tr, this message translates to:
  /// **'Ödev teslimine {span} kaldı'**
  String alertDueLeft(String span);

  /// No description provided for @alertLessonNow.
  ///
  /// In tr, this message translates to:
  /// **'Ders saati geldi'**
  String get alertLessonNow;

  /// No description provided for @alertDueNow.
  ///
  /// In tr, this message translates to:
  /// **'Ödev teslim zamanı geldi'**
  String get alertDueNow;

  /// No description provided for @alertRequest.
  ///
  /// In tr, this message translates to:
  /// **'Yeni ders talebi'**
  String get alertRequest;

  /// No description provided for @alertOffer.
  ///
  /// In tr, this message translates to:
  /// **'Yeni saat önerisi'**
  String get alertOffer;

  /// No description provided for @alertAccepted.
  ///
  /// In tr, this message translates to:
  /// **'Ders saati onaylandı'**
  String get alertAccepted;

  /// No description provided for @alertRejected.
  ///
  /// In tr, this message translates to:
  /// **'Ders saati kabul edilmedi'**
  String get alertRejected;

  /// No description provided for @alertAssigned.
  ///
  /// In tr, this message translates to:
  /// **'Yeni ödev'**
  String get alertAssigned;

  /// No description provided for @alertHandedIn.
  ///
  /// In tr, this message translates to:
  /// **'Ödev teslim edildi'**
  String get alertHandedIn;

  /// No description provided for @alertReviewed.
  ///
  /// In tr, this message translates to:
  /// **'Ödev değerlendirildi'**
  String get alertReviewed;

  /// No description provided for @alertOverdue.
  ///
  /// In tr, this message translates to:
  /// **'Ödeme hatırlatması'**
  String get alertOverdue;

  /// No description provided for @repProfileInfo.
  ///
  /// In tr, this message translates to:
  /// **'Aylık özet, PDF ve Excel'**
  String get repProfileInfo;

  /// No description provided for @repFocus.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık çalışma'**
  String get repFocus;

  /// No description provided for @repFocusInfo.
  ///
  /// In tr, this message translates to:
  /// **'Öğrencinin odak oturumlarının haftalık toplamı. PDF\'e eklenmez.'**
  String get repFocusInfo;

  /// No description provided for @repNoAccount.
  ///
  /// In tr, this message translates to:
  /// **'Çalışma süresi, öğrenci kendi hesabıyla bağlandığında görünür.'**
  String get repNoAccount;

  /// No description provided for @repHours.
  ///
  /// In tr, this message translates to:
  /// **'{count} sa'**
  String repHours(int count);

  /// No description provided for @repMinutes.
  ///
  /// In tr, this message translates to:
  /// **'{count} dk'**
  String repMinutes(int count);

  /// No description provided for @repAcademic.
  ///
  /// In tr, this message translates to:
  /// **'Akademik özet'**
  String get repAcademic;

  /// No description provided for @repLessonCount.
  ///
  /// In tr, this message translates to:
  /// **'{lessons} ders · {topics} konu'**
  String repLessonCount(int lessons, int topics);

  /// No description provided for @repGoal.
  ///
  /// In tr, this message translates to:
  /// **'Sonraki hedef: {goal}'**
  String repGoal(String goal);

  /// No description provided for @repWorkRate.
  ///
  /// In tr, this message translates to:
  /// **'%{rate} ödev tamamlama'**
  String repWorkRate(int rate);

  /// No description provided for @repWorkDone.
  ///
  /// In tr, this message translates to:
  /// **'{done} / {total} ödev'**
  String repWorkDone(int done, int total);

  /// No description provided for @repNoWorkDue.
  ///
  /// In tr, this message translates to:
  /// **'Teslim tarihi gelen ödev yok'**
  String get repNoWorkDue;

  /// No description provided for @repBefore.
  ///
  /// In tr, this message translates to:
  /// **'Geçen ay %{rate}'**
  String repBefore(int rate);

  /// No description provided for @repNoBefore.
  ///
  /// In tr, this message translates to:
  /// **'Geçen ay kayıt yok'**
  String get repNoBefore;

  /// No description provided for @repAnswers.
  ///
  /// In tr, this message translates to:
  /// **'{count} soru · %{rate} doğru'**
  String repAnswers(int count, int rate);

  /// No description provided for @repGuardian.
  ///
  /// In tr, this message translates to:
  /// **'Veli raporu'**
  String get repGuardian;

  /// No description provided for @repGuardianCheck.
  ///
  /// In tr, this message translates to:
  /// **'Paylaşmadan önce incele'**
  String get repGuardianCheck;

  /// No description provided for @repGuardianInfo.
  ///
  /// In tr, this message translates to:
  /// **'PDF yalnızca bu bilgileri içerir. Özel notların, değerlendirmelerin, çalışma süresi ve ödemeler eklenmez.'**
  String get repGuardianInfo;

  /// No description provided for @repLessons.
  ///
  /// In tr, this message translates to:
  /// **'Dersler ve konular'**
  String get repLessons;

  /// No description provided for @repRemarks.
  ///
  /// In tr, this message translates to:
  /// **'Değerlendirmelerin'**
  String get repRemarks;

  /// No description provided for @repRemarksInfo.
  ///
  /// In tr, this message translates to:
  /// **'Yalnızca sana görünür. PDF\'e eklenmez.'**
  String get repRemarksInfo;

  /// No description provided for @repPrepare.
  ///
  /// In tr, this message translates to:
  /// **'PDF hazırla'**
  String get repPrepare;

  /// No description provided for @repBack.
  ///
  /// In tr, this message translates to:
  /// **'Rapora dön'**
  String get repBack;

  /// No description provided for @repReady.
  ///
  /// In tr, this message translates to:
  /// **'Rapor hazır'**
  String get repReady;

  /// No description provided for @repLessonSummary.
  ///
  /// In tr, this message translates to:
  /// **'Ders özeti'**
  String get repLessonSummary;

  /// No description provided for @repOptions.
  ///
  /// In tr, this message translates to:
  /// **'Dosya seçenekleri'**
  String get repOptions;

  /// No description provided for @repPdf.
  ///
  /// In tr, this message translates to:
  /// **'PDF belgesi'**
  String get repPdf;

  /// No description provided for @repPdfInfo.
  ///
  /// In tr, this message translates to:
  /// **'Ders ve gelişim özeti'**
  String get repPdfInfo;

  /// No description provided for @repExcel.
  ///
  /// In tr, this message translates to:
  /// **'Excel çalışma kitabı'**
  String get repExcel;

  /// No description provided for @repExcelInfo.
  ///
  /// In tr, this message translates to:
  /// **'Tüm ödeme dökümü · Yalnızca sana özel'**
  String get repExcelInfo;

  /// No description provided for @repSave.
  ///
  /// In tr, this message translates to:
  /// **'Dosyalarıma kaydet'**
  String get repSave;

  /// No description provided for @repSaveInfo.
  ///
  /// In tr, this message translates to:
  /// **'Cihazda sakla'**
  String get repSaveInfo;

  /// No description provided for @repSaved.
  ///
  /// In tr, this message translates to:
  /// **'Dosya kaydedildi.'**
  String get repSaved;

  /// No description provided for @repNotSaved.
  ///
  /// In tr, this message translates to:
  /// **'Dosya kaydedilemedi. Yeniden dene.'**
  String get repNotSaved;

  /// No description provided for @repNotPrepared.
  ///
  /// In tr, this message translates to:
  /// **'Dosya hazırlanamadı.'**
  String get repNotPrepared;

  /// No description provided for @repPreparing.
  ///
  /// In tr, this message translates to:
  /// **'Hazırlanıyor'**
  String get repPreparing;

  /// No description provided for @repPages.
  ///
  /// In tr, this message translates to:
  /// **'{count} sayfa'**
  String repPages(int count);

  /// No description provided for @repSize.
  ///
  /// In tr, this message translates to:
  /// **'{count} KB'**
  String repSize(int count);

  /// No description provided for @repWeekly.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık özet'**
  String get repWeekly;

  /// No description provided for @repPreview.
  ///
  /// In tr, this message translates to:
  /// **'Rapor önizlemesi'**
  String get repPreview;

  /// No description provided for @repContents.
  ///
  /// In tr, this message translates to:
  /// **'Raporda yer alanlar'**
  String get repContents;

  /// No description provided for @repContentsInfo.
  ///
  /// In tr, this message translates to:
  /// **'Katılım, konular, ödevler, paylaşılan notlar ve geri bildirim'**
  String get repContentsInfo;

  /// No description provided for @repLedger.
  ///
  /// In tr, this message translates to:
  /// **'Ödeme dökümü'**
  String get repLedger;

  /// No description provided for @repDate.
  ///
  /// In tr, this message translates to:
  /// **'Tarih'**
  String get repDate;

  /// No description provided for @repKind.
  ///
  /// In tr, this message translates to:
  /// **'Tür'**
  String get repKind;

  /// No description provided for @repDetail.
  ///
  /// In tr, this message translates to:
  /// **'Açıklama'**
  String get repDetail;

  /// No description provided for @repDebt.
  ///
  /// In tr, this message translates to:
  /// **'Borç (TL)'**
  String get repDebt;

  /// No description provided for @repPaid.
  ///
  /// In tr, this message translates to:
  /// **'Tahsilat (TL)'**
  String get repPaid;

  /// No description provided for @repCredits.
  ///
  /// In tr, this message translates to:
  /// **'Ders hakkı'**
  String get repCredits;

  /// No description provided for @repMethod.
  ///
  /// In tr, this message translates to:
  /// **'Yöntem'**
  String get repMethod;

  /// No description provided for @repNote.
  ///
  /// In tr, this message translates to:
  /// **'Not'**
  String get repNote;

  /// No description provided for @repLesson.
  ///
  /// In tr, this message translates to:
  /// **'Ders'**
  String get repLesson;

  /// No description provided for @repTotal.
  ///
  /// In tr, this message translates to:
  /// **'Toplam'**
  String get repTotal;

  /// No description provided for @plusTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ders Defteri Plus'**
  String get plusTitle;

  /// No description provided for @plusExplore.
  ///
  /// In tr, this message translates to:
  /// **'Üyeliği incele'**
  String get plusExplore;

  /// No description provided for @plusMembership.
  ///
  /// In tr, this message translates to:
  /// **'Uygulama üyeliği'**
  String get plusMembership;

  /// No description provided for @plusNone.
  ///
  /// In tr, this message translates to:
  /// **'Yakında'**
  String get plusNone;

  /// No description provided for @plusEnded.
  ///
  /// In tr, this message translates to:
  /// **'Süresi doldu'**
  String get plusEnded;

  /// No description provided for @plusMine.
  ///
  /// In tr, this message translates to:
  /// **'Üyeliğin'**
  String get plusMine;

  /// No description provided for @plusRenewsOn.
  ///
  /// In tr, this message translates to:
  /// **'{day} tarihinde yenilenir'**
  String plusRenewsOn(DateTime day);

  /// No description provided for @plusEndsOn.
  ///
  /// In tr, this message translates to:
  /// **'{day} tarihinde sona erer, yenilenmez'**
  String plusEndsOn(DateTime day);

  /// No description provided for @plusEndedOn.
  ///
  /// In tr, this message translates to:
  /// **'{day} tarihinde sona erdi'**
  String plusEndedOn(DateTime day);

  /// No description provided for @plusOptions.
  ///
  /// In tr, this message translates to:
  /// **'Abonelik seçenekleri'**
  String get plusOptions;

  /// No description provided for @plusMonthly.
  ///
  /// In tr, this message translates to:
  /// **'Aylık plan'**
  String get plusMonthly;

  /// No description provided for @plusMonthlyInfo.
  ///
  /// In tr, this message translates to:
  /// **'Her ay yenilenir'**
  String get plusMonthlyInfo;

  /// No description provided for @plusYearly.
  ///
  /// In tr, this message translates to:
  /// **'Yıllık plan'**
  String get plusYearly;

  /// No description provided for @plusGift.
  ///
  /// In tr, this message translates to:
  /// **'Hediye üyelik'**
  String get plusGift;

  /// No description provided for @plusYearlyInfo.
  ///
  /// In tr, this message translates to:
  /// **'Her yıl yenilenir'**
  String get plusYearlyInfo;

  /// No description provided for @plusIncluded.
  ///
  /// In tr, this message translates to:
  /// **'Üyeliğe dahil'**
  String get plusIncluded;

  /// No description provided for @plusIncludedInfo.
  ///
  /// In tr, this message translates to:
  /// **'Ders sonunda akıllı özet'**
  String get plusIncludedInfo;

  /// No description provided for @plusRestore.
  ///
  /// In tr, this message translates to:
  /// **'Satın alımları geri yükle'**
  String get plusRestore;

  /// No description provided for @plusRestoreInfo.
  ///
  /// In tr, this message translates to:
  /// **'Satın alma açıldığında kullanılabilir'**
  String get plusRestoreInfo;

  /// No description provided for @plusSoon.
  ///
  /// In tr, this message translates to:
  /// **'Satın alma yakında'**
  String get plusSoon;

  /// No description provided for @plusFree.
  ///
  /// In tr, this message translates to:
  /// **'Raporlar dahil diğer bütün özellikler ücretsiz. Üyelik, öğrencilerinden aldığın ders ücretlerinden ayrıdır.'**
  String get plusFree;

  /// No description provided for @sumTitle.
  ///
  /// In tr, this message translates to:
  /// **'Akıllı özet'**
  String get sumTitle;

  /// No description provided for @sumEntry.
  ///
  /// In tr, this message translates to:
  /// **'Değerlendirmeyi öğrenci veya veliyle paylaş'**
  String get sumEntry;

  /// No description provided for @sumApproval.
  ///
  /// In tr, this message translates to:
  /// **'Öğretmen onayı'**
  String get sumApproval;

  /// No description provided for @sumDraft.
  ///
  /// In tr, this message translates to:
  /// **'Taslak'**
  String get sumDraft;

  /// No description provided for @sumShared.
  ///
  /// In tr, this message translates to:
  /// **'Paylaşıldı'**
  String get sumShared;

  /// No description provided for @sumBefore.
  ///
  /// In tr, this message translates to:
  /// **'Paylaşmadan önce'**
  String get sumBefore;

  /// No description provided for @sumContent.
  ///
  /// In tr, this message translates to:
  /// **'Paylaşılan özet'**
  String get sumContent;

  /// No description provided for @sumEvaluation.
  ///
  /// In tr, this message translates to:
  /// **'Ders değerlendirmesi'**
  String get sumEvaluation;

  /// No description provided for @sumPractice.
  ///
  /// In tr, this message translates to:
  /// **'Önerilen çalışma'**
  String get sumPractice;

  /// No description provided for @sumEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Eklemek için dokun'**
  String get sumEmpty;

  /// No description provided for @sumAudience.
  ///
  /// In tr, this message translates to:
  /// **'Kimler görebilir?'**
  String get sumAudience;

  /// No description provided for @sumChoose.
  ///
  /// In tr, this message translates to:
  /// **'Paylaşmak için seç'**
  String get sumChoose;

  /// No description provided for @sumDraftInfo.
  ///
  /// In tr, this message translates to:
  /// **'Bu metinleri sen onaylayana kadar yalnız sen görürsün.'**
  String get sumDraftInfo;

  /// No description provided for @sumSharedInfo.
  ///
  /// In tr, this message translates to:
  /// **'Değiştirmek için önce paylaşımı geri al. Daha önce okunan metin geri alınamaz.'**
  String get sumSharedInfo;

  /// No description provided for @sumShare.
  ///
  /// In tr, this message translates to:
  /// **'Onayla ve paylaş'**
  String get sumShare;

  /// No description provided for @sumPlus.
  ///
  /// In tr, this message translates to:
  /// **'Ders Defteri Plus gerekir'**
  String get sumPlus;

  /// No description provided for @sumPlusInfo.
  ///
  /// In tr, this message translates to:
  /// **'Yeni özet hazırlamak ve paylaşmak üyeliğe dahildir.'**
  String get sumPlusInfo;

  /// No description provided for @sumConflict.
  ///
  /// In tr, this message translates to:
  /// **'Özet, ders veya üyelik bu sırada değişti. Yenileyip kontrol et.'**
  String get sumConflict;

  /// No description provided for @sumMissing.
  ///
  /// In tr, this message translates to:
  /// **'Bu ders artık bulunamıyor.'**
  String get sumMissing;

  /// No description provided for @sumFromTeacher.
  ///
  /// In tr, this message translates to:
  /// **'Öğretmenin özeti'**
  String get sumFromTeacher;

  /// No description provided for @alertMessage.
  ///
  /// In tr, this message translates to:
  /// **'Yeni mesaj'**
  String get alertMessage;

  /// No description provided for @msgTitle.
  ///
  /// In tr, this message translates to:
  /// **'Mesajlar'**
  String get msgTitle;

  /// No description provided for @msgInfo.
  ///
  /// In tr, this message translates to:
  /// **'Öğretmenle yazış'**
  String get msgInfo;

  /// No description provided for @msgTeacherInfo.
  ///
  /// In tr, this message translates to:
  /// **'Öğrenci ve velilerle yazış'**
  String get msgTeacherInfo;

  /// No description provided for @msgInbox.
  ///
  /// In tr, this message translates to:
  /// **'Gelen kutusu'**
  String get msgInbox;

  /// No description provided for @msgUnread.
  ///
  /// In tr, this message translates to:
  /// **'Okunmamış'**
  String get msgUnread;

  /// No description provided for @msgThreads.
  ///
  /// In tr, this message translates to:
  /// **'Sohbetler'**
  String get msgThreads;

  /// No description provided for @msgNoLink.
  ///
  /// In tr, this message translates to:
  /// **'Bağlı hesap yok. Davet kabul edilince sohbet burada görünür.'**
  String get msgNoLink;

  /// No description provided for @msgNoUnread.
  ///
  /// In tr, this message translates to:
  /// **'Okunmamış mesajın yok.'**
  String get msgNoUnread;

  /// No description provided for @msgNone.
  ///
  /// In tr, this message translates to:
  /// **'Henüz mesaj yok'**
  String get msgNone;

  /// No description provided for @msgPhoto.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraf'**
  String get msgPhoto;

  /// No description provided for @msgWithdrawn.
  ///
  /// In tr, this message translates to:
  /// **'Mesaj geri çekildi'**
  String get msgWithdrawn;

  /// No description provided for @msgGuardianOf.
  ///
  /// In tr, this message translates to:
  /// **'{student} velisi'**
  String msgGuardianOf(String student);

  /// No description provided for @msgCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} yeni'**
  String msgCount(int count);

  /// No description provided for @msgYou.
  ///
  /// In tr, this message translates to:
  /// **'Sen'**
  String get msgYou;

  /// No description provided for @msgWrite.
  ///
  /// In tr, this message translates to:
  /// **'Mesaj yaz'**
  String get msgWrite;

  /// No description provided for @msgSend.
  ///
  /// In tr, this message translates to:
  /// **'Gönder'**
  String get msgSend;

  /// No description provided for @msgOlder.
  ///
  /// In tr, this message translates to:
  /// **'Önceki mesajlar'**
  String get msgOlder;

  /// No description provided for @msgWithdraw.
  ///
  /// In tr, this message translates to:
  /// **'Geri çek'**
  String get msgWithdraw;

  /// No description provided for @msgWithdrawTitle.
  ///
  /// In tr, this message translates to:
  /// **'Mesaj geri çekilsin mi?'**
  String get msgWithdrawTitle;

  /// No description provided for @msgWithdrawHint.
  ///
  /// In tr, this message translates to:
  /// **'Metin ve fotoğraf iki taraftan da silinir. Karşı taraf mesajı daha önce okumuş olabilir.'**
  String get msgWithdrawHint;

  /// No description provided for @msgPrivate.
  ///
  /// In tr, this message translates to:
  /// **'Bu yazışmayı yalnız ikiniz görürsünüz.'**
  String get msgPrivate;

  /// No description provided for @msgClosed.
  ///
  /// In tr, this message translates to:
  /// **'Bu sohbet artık açık değil. Bağlantı kaldırılmış olabilir.'**
  String get msgClosed;

  /// No description provided for @linkTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantılar'**
  String get linkTitle;

  /// No description provided for @linkInfo.
  ///
  /// In tr, this message translates to:
  /// **'Takvim ve ana ekran araçları'**
  String get linkInfo;

  /// No description provided for @linkSync.
  ///
  /// In tr, this message translates to:
  /// **'Takvim ve eşitleme'**
  String get linkSync;

  /// No description provided for @linkOwn.
  ///
  /// In tr, this message translates to:
  /// **'Telefon takvimi'**
  String get linkOwn;

  /// No description provided for @linkOwnInfo.
  ///
  /// In tr, this message translates to:
  /// **'Ayrı bir Ders Defteri takvimi ekle'**
  String get linkOwnInfo;

  /// No description provided for @linkAccount.
  ///
  /// In tr, this message translates to:
  /// **'Google veya başka hesap'**
  String get linkAccount;

  /// No description provided for @linkAccountInfo.
  ///
  /// In tr, this message translates to:
  /// **'Telefondaki takvimlerden seç'**
  String get linkAccountInfo;

  /// No description provided for @linkOff.
  ///
  /// In tr, this message translates to:
  /// **'Takvimde gösterme'**
  String get linkOff;

  /// No description provided for @linkOffInfo.
  ///
  /// In tr, this message translates to:
  /// **'Eklenen dersler takvimden silinir'**
  String get linkOffInfo;

  /// No description provided for @linkNames.
  ///
  /// In tr, this message translates to:
  /// **'Öğrenci adları'**
  String get linkNames;

  /// No description provided for @linkNamesInfo.
  ///
  /// In tr, this message translates to:
  /// **'Kapalıyken yalnız ders adı ve saat yazılır'**
  String get linkNamesInfo;

  /// No description provided for @linkNote.
  ///
  /// In tr, this message translates to:
  /// **'Takvim, uygulamayı açtıkça güncellenir. Çıkış yapınca veya rol değiştirince dersler silinir.'**
  String get linkNote;

  /// No description provided for @linkSave.
  ///
  /// In tr, this message translates to:
  /// **'Ayarları kaydet'**
  String get linkSave;

  /// No description provided for @linkSaved.
  ///
  /// In tr, this message translates to:
  /// **'Kaydedildi'**
  String get linkSaved;

  /// No description provided for @linkBlocked.
  ///
  /// In tr, this message translates to:
  /// **'Takvim izni kapalı'**
  String get linkBlocked;

  /// No description provided for @linkBlockedInfo.
  ///
  /// In tr, this message translates to:
  /// **'Telefon ayarlarından aç'**
  String get linkBlockedInfo;

  /// No description provided for @linkGone.
  ///
  /// In tr, this message translates to:
  /// **'Seçilen takvim bulunamadı'**
  String get linkGone;

  /// No description provided for @linkGoneInfo.
  ///
  /// In tr, this message translates to:
  /// **'Takvimi yeniden seç'**
  String get linkGoneInfo;

  /// No description provided for @linkFailed.
  ///
  /// In tr, this message translates to:
  /// **'Takvim güncellenemedi'**
  String get linkFailed;

  /// No description provided for @linkFailedInfo.
  ///
  /// In tr, this message translates to:
  /// **'Yeniden denemek için dokun'**
  String get linkFailedInfo;

  /// No description provided for @linkChoose.
  ///
  /// In tr, this message translates to:
  /// **'Takvim seç'**
  String get linkChoose;

  /// No description provided for @linkChooseInfo.
  ///
  /// In tr, this message translates to:
  /// **'Bu takvimi paylaştığın kişiler dersleri de görür.'**
  String get linkChooseInfo;

  /// No description provided for @linkEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Yazılabilir takvim yok. Hesabını önce telefon ayarlarından ekle.'**
  String get linkEmpty;

  /// No description provided for @toolsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ana ekran araçları'**
  String get toolsTitle;

  /// No description provided for @toolsInfo.
  ///
  /// In tr, this message translates to:
  /// **'Sıradaki ders ve görevler'**
  String get toolsInfo;

  /// No description provided for @toolsScreen.
  ///
  /// In tr, this message translates to:
  /// **'Ana ekran'**
  String get toolsScreen;

  /// No description provided for @toolsNext.
  ///
  /// In tr, this message translates to:
  /// **'Sıradaki ders'**
  String get toolsNext;

  /// No description provided for @toolsNone.
  ///
  /// In tr, this message translates to:
  /// **'Ders yok'**
  String get toolsNone;

  /// No description provided for @toolsFailed.
  ///
  /// In tr, this message translates to:
  /// **'Ana ekran aracı güncellenemedi'**
  String get toolsFailed;

  /// No description provided for @toolsOptions.
  ///
  /// In tr, this message translates to:
  /// **'Araç seçenekleri'**
  String get toolsOptions;

  /// No description provided for @toolsSmall.
  ///
  /// In tr, this message translates to:
  /// **'Küçük'**
  String get toolsSmall;

  /// No description provided for @toolsSmallInfo.
  ///
  /// In tr, this message translates to:
  /// **'Sıradaki ders ve geri sayım'**
  String get toolsSmallInfo;

  /// No description provided for @toolsMedium.
  ///
  /// In tr, this message translates to:
  /// **'Orta'**
  String get toolsMedium;

  /// No description provided for @toolsMediumInfo.
  ///
  /// In tr, this message translates to:
  /// **'Günlük dersler ve görevler'**
  String get toolsMediumInfo;

  /// No description provided for @toolsPrivacy.
  ///
  /// In tr, this message translates to:
  /// **'Gizlilik'**
  String get toolsPrivacy;

  /// No description provided for @toolsPrivacyInfo.
  ///
  /// In tr, this message translates to:
  /// **'Araçta öğrenci adlarını gizle'**
  String get toolsPrivacyInfo;

  /// No description provided for @toolsNote.
  ///
  /// In tr, this message translates to:
  /// **'Aracı eklemek için telefonun ana ekranında boş bir yere basılı tut.'**
  String get toolsNote;

  /// No description provided for @toolsSave.
  ///
  /// In tr, this message translates to:
  /// **'Tercihleri kaydet'**
  String get toolsSave;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
