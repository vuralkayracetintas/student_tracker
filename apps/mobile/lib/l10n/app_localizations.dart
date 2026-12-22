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
