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
