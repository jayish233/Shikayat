import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bn.dart';
import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_mr.dart';
import 'app_localizations_ta.dart';
import 'app_localizations_te.dart';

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
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('bn'),
    Locale('en'),
    Locale('hi'),
    Locale('mr'),
    Locale('ta'),
    Locale('te'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Bolseva'**
  String get appTitle;

  /// No description provided for @chooseLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get chooseLanguageTitle;

  /// No description provided for @chooseLanguageHint.
  ///
  /// In en, this message translates to:
  /// **'Choose your language · tap, and you\'ll hear the name'**
  String get chooseLanguageHint;

  /// No description provided for @orJustSay.
  ///
  /// In en, this message translates to:
  /// **'Or choose by speaking'**
  String get orJustSay;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @greeting.
  ///
  /// In en, this message translates to:
  /// **'Hello'**
  String get greeting;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Say your complaint'**
  String get homeTitle;

  /// No description provided for @homeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Any language, just speak'**
  String get homeSubtitle;

  /// No description provided for @exampleHint.
  ///
  /// In en, this message translates to:
  /// **'Tap and speak, like “no water in the lane for three days”'**
  String get exampleHint;

  /// No description provided for @myComplaints.
  ///
  /// In en, this message translates to:
  /// **'My complaints'**
  String get myComplaints;

  /// No description provided for @emergencyShortcut.
  ///
  /// In en, this message translates to:
  /// **'Emergency? Call 112 now'**
  String get emergencyShortcut;

  /// No description provided for @listeningTitle.
  ///
  /// In en, this message translates to:
  /// **'Listening…'**
  String get listeningTitle;

  /// No description provided for @listeningHint.
  ///
  /// In en, this message translates to:
  /// **'Speak calmly. It stops when you pause.'**
  String get listeningHint;

  /// No description provided for @youSaid.
  ///
  /// In en, this message translates to:
  /// **'You said'**
  String get youSaid;

  /// No description provided for @again.
  ///
  /// In en, this message translates to:
  /// **'Again'**
  String get again;

  /// No description provided for @doneSpeaking.
  ///
  /// In en, this message translates to:
  /// **'I\'m done'**
  String get doneSpeaking;

  /// No description provided for @thinkingTitle.
  ///
  /// In en, this message translates to:
  /// **'Understanding…'**
  String get thinkingTitle;

  /// No description provided for @questionProgress.
  ///
  /// In en, this message translates to:
  /// **'Question {current} / {total}'**
  String questionProgress(int current, int total);

  /// No description provided for @understood.
  ///
  /// In en, this message translates to:
  /// **'Understood'**
  String get understood;

  /// No description provided for @skipAnswer.
  ///
  /// In en, this message translates to:
  /// **'I don\'t know, continue'**
  String get skipAnswer;

  /// No description provided for @sayAnswer.
  ///
  /// In en, this message translates to:
  /// **'Say your answer'**
  String get sayAnswer;

  /// No description provided for @summaryEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Listen once'**
  String get summaryEyebrow;

  /// No description provided for @departmentLabel.
  ///
  /// In en, this message translates to:
  /// **'Department'**
  String get departmentLabel;

  /// No description provided for @placeLabel.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get placeLabel;

  /// No description provided for @sinceLabel.
  ///
  /// In en, this message translates to:
  /// **'Since'**
  String get sinceLabel;

  /// No description provided for @formalLabel.
  ///
  /// In en, this message translates to:
  /// **'Formal complaint'**
  String get formalLabel;

  /// No description provided for @noLabel.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get noLabel;

  /// No description provided for @yesSend.
  ///
  /// In en, this message translates to:
  /// **'Yes, send'**
  String get yesSend;

  /// No description provided for @startSpeaking.
  ///
  /// In en, this message translates to:
  /// **'Start speaking'**
  String get startSpeaking;

  /// No description provided for @recentComplaints.
  ///
  /// In en, this message translates to:
  /// **'Recent complaints'**
  String get recentComplaints;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabComplaints.
  ///
  /// In en, this message translates to:
  /// **'Complaints'**
  String get tabComplaints;

  /// No description provided for @tabHelp.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get tabHelp;

  /// No description provided for @securityCheck.
  ///
  /// In en, this message translates to:
  /// **'Safety check'**
  String get securityCheck;

  /// No description provided for @copyNumber.
  ///
  /// In en, this message translates to:
  /// **'Copy number'**
  String get copyNumber;

  /// No description provided for @sendOnPortal.
  ///
  /// In en, this message translates to:
  /// **'Send on the portal'**
  String get sendOnPortal;

  /// No description provided for @wholeLane.
  ///
  /// In en, this message translates to:
  /// **'Whole lane'**
  String get wholeLane;

  /// No description provided for @onlyHome.
  ///
  /// In en, this message translates to:
  /// **'Only my home'**
  String get onlyHome;

  /// No description provided for @listenStatus.
  ///
  /// In en, this message translates to:
  /// **'Hear the update'**
  String get listenStatus;

  /// No description provided for @cancelLabel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelLabel;

  /// No description provided for @recordingLabel.
  ///
  /// In en, this message translates to:
  /// **'Recording'**
  String get recordingLabel;

  /// No description provided for @orSayYesNo.
  ///
  /// In en, this message translates to:
  /// **'Or say “yes” / “no”'**
  String get orSayYesNo;

  /// No description provided for @savedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your complaint is ready!'**
  String get savedTitle;

  /// No description provided for @savedBody.
  ///
  /// In en, this message translates to:
  /// **'Saved on this phone. Send it on the portal yourself — we will keep you posted. Bolseva does not file it for you.'**
  String get savedBody;

  /// No description provided for @numberLabel.
  ///
  /// In en, this message translates to:
  /// **'Number'**
  String get numberLabel;

  /// No description provided for @portalLabel.
  ///
  /// In en, this message translates to:
  /// **'Portal'**
  String get portalLabel;

  /// No description provided for @remindOn.
  ///
  /// In en, this message translates to:
  /// **'We will remind you by {date}'**
  String remindOn(String date);

  /// No description provided for @copyLabel.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copyLabel;

  /// No description provided for @openPortal.
  ///
  /// In en, this message translates to:
  /// **'Open portal'**
  String get openPortal;

  /// No description provided for @doneLabel.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get doneLabel;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get filterOpen;

  /// No description provided for @filterResolved.
  ///
  /// In en, this message translates to:
  /// **'Resolved'**
  String get filterResolved;

  /// No description provided for @askStatus.
  ///
  /// In en, this message translates to:
  /// **'Ask: “What happened to my complaint?”'**
  String get askStatus;

  /// No description provided for @appeal.
  ///
  /// In en, this message translates to:
  /// **'Appeal'**
  String get appeal;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @yesAppeal.
  ///
  /// In en, this message translates to:
  /// **'Yes, appeal'**
  String get yesAppeal;

  /// No description provided for @appealQuestion.
  ///
  /// In en, this message translates to:
  /// **'Appeal to a senior officer?'**
  String get appealQuestion;

  /// No description provided for @emergencyTitle.
  ///
  /// In en, this message translates to:
  /// **'This looks like an emergency'**
  String get emergencyTitle;

  /// No description provided for @emergencyBody.
  ///
  /// In en, this message translates to:
  /// **'Do not wait on a complaint. Call for help now.'**
  String get emergencyBody;

  /// No description provided for @call112.
  ///
  /// In en, this message translates to:
  /// **'Call 112'**
  String get call112;

  /// No description provided for @fire101.
  ///
  /// In en, this message translates to:
  /// **'101 Fire'**
  String get fire101;

  /// No description provided for @ambulance108.
  ///
  /// In en, this message translates to:
  /// **'108 Ambulance'**
  String get ambulance108;

  /// No description provided for @women1091.
  ///
  /// In en, this message translates to:
  /// **'1091 Women'**
  String get women1091;

  /// No description provided for @notEmergency.
  ///
  /// In en, this message translates to:
  /// **'This is not an emergency. Go back'**
  String get notEmergency;

  /// No description provided for @demoTitle.
  ///
  /// In en, this message translates to:
  /// **'Demo'**
  String get demoTitle;

  /// No description provided for @demoBody.
  ///
  /// In en, this message translates to:
  /// **'Sample complaints stay on this phone. +21 days shows the overdue appeal.'**
  String get demoBody;

  /// No description provided for @advanceClock.
  ///
  /// In en, this message translates to:
  /// **'+21 days'**
  String get advanceClock;

  /// No description provided for @clockNow.
  ///
  /// In en, this message translates to:
  /// **'Demo clock: +{days} days'**
  String clockNow(int days);

  /// No description provided for @pleaseRepeat.
  ///
  /// In en, this message translates to:
  /// **'Please say that again'**
  String get pleaseRepeat;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// No description provided for @statusFiled.
  ///
  /// In en, this message translates to:
  /// **'Filed'**
  String get statusFiled;

  /// No description provided for @statusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get statusInProgress;

  /// No description provided for @statusOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get statusOverdue;

  /// No description provided for @statusAppealed.
  ///
  /// In en, this message translates to:
  /// **'Appealed'**
  String get statusAppealed;

  /// No description provided for @statusResolved.
  ///
  /// In en, this message translates to:
  /// **'Resolved'**
  String get statusResolved;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @daysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} days ago'**
  String daysAgo(int count);

  /// No description provided for @waitingReply.
  ///
  /// In en, this message translates to:
  /// **'Waiting for a response'**
  String get waitingReply;

  /// No description provided for @sentToEngineer.
  ///
  /// In en, this message translates to:
  /// **'Sent to the engineer'**
  String get sentToEngineer;

  /// No description provided for @noReplyDays.
  ///
  /// In en, this message translates to:
  /// **'No reply for {count} days'**
  String noReplyDays(int count);

  /// No description provided for @appealDraft.
  ///
  /// In en, this message translates to:
  /// **'Appeal draft'**
  String get appealDraft;

  /// No description provided for @timelineFiled.
  ///
  /// In en, this message translates to:
  /// **'Complaint filed'**
  String get timelineFiled;

  /// No description provided for @timelineNoUpdate.
  ///
  /// In en, this message translates to:
  /// **'No update from the department'**
  String get timelineNoUpdate;

  /// No description provided for @timelineOverdue.
  ///
  /// In en, this message translates to:
  /// **'Deadline passed'**
  String get timelineOverdue;

  /// No description provided for @replay.
  ///
  /// In en, this message translates to:
  /// **'Play again'**
  String get replay;

  /// No description provided for @sample.
  ///
  /// In en, this message translates to:
  /// **'Sample'**
  String get sample;

  /// No description provided for @categoryWater.
  ///
  /// In en, this message translates to:
  /// **'No water'**
  String get categoryWater;

  /// No description provided for @categorySanitation.
  ///
  /// In en, this message translates to:
  /// **'Garbage'**
  String get categorySanitation;

  /// No description provided for @categoryRoads.
  ///
  /// In en, this message translates to:
  /// **'Road'**
  String get categoryRoads;

  /// No description provided for @categoryStreetlights.
  ///
  /// In en, this message translates to:
  /// **'Streetlight'**
  String get categoryStreetlights;

  /// No description provided for @categoryDrainage.
  ///
  /// In en, this message translates to:
  /// **'Drainage'**
  String get categoryDrainage;

  /// No description provided for @categoryElectricity.
  ///
  /// In en, this message translates to:
  /// **'Electricity'**
  String get categoryElectricity;

  /// No description provided for @categoryRation.
  ///
  /// In en, this message translates to:
  /// **'Ration card'**
  String get categoryRation;

  /// No description provided for @categoryAadhaar.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar'**
  String get categoryAadhaar;

  /// No description provided for @categoryPension.
  ///
  /// In en, this message translates to:
  /// **'Pension'**
  String get categoryPension;

  /// No description provided for @categoryPolice.
  ///
  /// In en, this message translates to:
  /// **'Police'**
  String get categoryPolice;

  /// No description provided for @categoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get categoryOther;

  /// No description provided for @notSaid.
  ///
  /// In en, this message translates to:
  /// **'Not said yet'**
  String get notSaid;

  /// No description provided for @statusAnswer.
  ///
  /// In en, this message translates to:
  /// **'{title}. Status: {status}. {detail}'**
  String statusAnswer(String title, String status, String detail);

  /// No description provided for @noComplaints.
  ///
  /// In en, this message translates to:
  /// **'You have no complaints yet.'**
  String get noComplaints;

  /// No description provided for @languageSpoken.
  ///
  /// In en, this message translates to:
  /// **'{name}'**
  String languageSpoken(String name);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'bn',
    'en',
    'hi',
    'mr',
    'ta',
    'te',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bn':
      return AppLocalizationsBn();
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
    case 'mr':
      return AppLocalizationsMr();
    case 'ta':
      return AppLocalizationsTa();
    case 'te':
      return AppLocalizationsTe();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
