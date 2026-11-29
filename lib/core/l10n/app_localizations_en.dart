// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Bolseva';

  @override
  String get chooseLanguageTitle => 'Choose your language';

  @override
  String get chooseLanguageHint =>
      'Choose your language · tap, and you\'ll hear the name';

  @override
  String get orJustSay => 'Or choose by speaking';

  @override
  String get continueLabel => 'Continue';

  @override
  String get greeting => 'Hello';

  @override
  String get homeTitle => 'Say your complaint';

  @override
  String get homeSubtitle => 'Any language, just speak';

  @override
  String get exampleHint =>
      'Tap and speak, like “no water in the lane for three days”';

  @override
  String get myComplaints => 'My complaints';

  @override
  String get emergencyShortcut => 'Emergency? Call 112 now';

  @override
  String get listeningTitle => 'Listening…';

  @override
  String get listeningHint => 'Speak calmly. It stops when you pause.';

  @override
  String get youSaid => 'You said';

  @override
  String get again => 'Again';

  @override
  String get doneSpeaking => 'I\'m done';

  @override
  String get thinkingTitle => 'Understanding…';

  @override
  String questionProgress(int current, int total) {
    return 'Question $current / $total';
  }

  @override
  String get understood => 'Understood';

  @override
  String get skipAnswer => 'I don\'t know, continue';

  @override
  String get sayAnswer => 'Say your answer';

  @override
  String get summaryEyebrow => 'Listen once';

  @override
  String get departmentLabel => 'Department';

  @override
  String get placeLabel => 'Place';

  @override
  String get sinceLabel => 'Since';

  @override
  String get formalLabel => 'Formal complaint';

  @override
  String get noLabel => 'No';

  @override
  String get yesSend => 'Yes, send';

  @override
  String get startSpeaking => 'Start speaking';

  @override
  String get recentComplaints => 'Recent complaints';

  @override
  String get seeAll => 'See all';

  @override
  String get tabHome => 'Home';

  @override
  String get tabComplaints => 'Complaints';

  @override
  String get tabHelp => 'Help';

  @override
  String get securityCheck => 'Safety check';

  @override
  String get copyNumber => 'Copy number';

  @override
  String get sendOnPortal => 'Send on the portal';

  @override
  String get wholeLane => 'Whole lane';

  @override
  String get onlyHome => 'Only my home';

  @override
  String get listenStatus => 'Hear the update';

  @override
  String get cancelLabel => 'Cancel';

  @override
  String get recordingLabel => 'Recording';

  @override
  String get orSayYesNo => 'Or say “yes” / “no”';

  @override
  String get savedTitle => 'Your complaint is ready!';

  @override
  String get savedBody =>
      'Saved on this phone. Send it on the portal yourself — we will keep you posted. Bolseva does not file it for you.';

  @override
  String get numberLabel => 'Number';

  @override
  String get portalLabel => 'Portal';

  @override
  String remindOn(String date) {
    return 'We will remind you by $date';
  }

  @override
  String get copyLabel => 'Copy';

  @override
  String get openPortal => 'Open portal';

  @override
  String get doneLabel => 'Done';

  @override
  String get filterAll => 'All';

  @override
  String get filterOpen => 'Open';

  @override
  String get filterResolved => 'Resolved';

  @override
  String get askStatus => 'Ask: “What happened to my complaint?”';

  @override
  String get appeal => 'Appeal';

  @override
  String get notNow => 'Not now';

  @override
  String get yesAppeal => 'Yes, appeal';

  @override
  String get appealQuestion => 'Appeal to a senior officer?';

  @override
  String get emergencyTitle => 'This looks like an emergency';

  @override
  String get emergencyBody => 'Do not wait on a complaint. Call for help now.';

  @override
  String get call112 => 'Call 112';

  @override
  String get fire101 => '101 Fire';

  @override
  String get ambulance108 => '108 Ambulance';

  @override
  String get women1091 => '1091 Women';

  @override
  String get notEmergency => 'This is not an emergency. Go back';

  @override
  String get demoTitle => 'Demo';

  @override
  String get demoBody =>
      'Sample complaints stay on this phone. +21 days shows the overdue appeal.';

  @override
  String get advanceClock => '+21 days';

  @override
  String clockNow(int days) {
    return 'Demo clock: +$days days';
  }

  @override
  String get pleaseRepeat => 'Please say that again';

  @override
  String get copied => 'Copied';

  @override
  String get statusFiled => 'Filed';

  @override
  String get statusInProgress => 'In progress';

  @override
  String get statusOverdue => 'Overdue';

  @override
  String get statusAppealed => 'Appealed';

  @override
  String get statusResolved => 'Resolved';

  @override
  String get today => 'Today';

  @override
  String daysAgo(int count) {
    return '$count days ago';
  }

  @override
  String get waitingReply => 'Waiting for a response';

  @override
  String get sentToEngineer => 'Sent to the engineer';

  @override
  String noReplyDays(int count) {
    return 'No reply for $count days';
  }

  @override
  String get appealDraft => 'Appeal draft';

  @override
  String get timelineFiled => 'Complaint filed';

  @override
  String get timelineNoUpdate => 'No update from the department';

  @override
  String get timelineOverdue => 'Deadline passed';

  @override
  String get replay => 'Play again';

  @override
  String get sample => 'Sample';

  @override
  String get categoryWater => 'No water';

  @override
  String get categorySanitation => 'Garbage';

  @override
  String get categoryRoads => 'Road';

  @override
  String get categoryStreetlights => 'Streetlight';

  @override
  String get categoryDrainage => 'Drainage';

  @override
  String get categoryElectricity => 'Electricity';

  @override
  String get categoryRation => 'Ration card';

  @override
  String get categoryAadhaar => 'Aadhaar';

  @override
  String get categoryPension => 'Pension';

  @override
  String get categoryPolice => 'Police';

  @override
  String get categoryOther => 'Other';

  @override
  String get notSaid => 'Not said yet';

  @override
  String statusAnswer(String title, String status, String detail) {
    return '$title. Status: $status. $detail';
  }

  @override
  String get noComplaints => 'You have no complaints yet.';

  @override
  String languageSpoken(String name) {
    return '$name';
  }
}
