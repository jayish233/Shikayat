// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Marathi (`mr`).
class AppLocalizationsMr extends AppLocalizations {
  AppLocalizationsMr([String locale = 'mr']) : super(locale);

  @override
  String get appTitle => 'Bolseva';

  @override
  String get chooseLanguageTitle => 'तुमची भाषा निवडा';

  @override
  String get chooseLanguageHint => 'टॅप करा किंवा बोला';

  @override
  String get orJustSay => 'किंवा बोला: “मला मराठी हवी”';

  @override
  String get continueLabel => 'पुढे चला';

  @override
  String get greeting =>
      'नमस्कार! तुमची तक्रार बोला, आम्ही योग्य ठिकाणी पोहोचवू.';

  @override
  String get homeTitle => 'तुमची तक्रार बोला';

  @override
  String get homeSubtitle => 'कोणत्याही भाषेत, फक्त बोला';

  @override
  String get exampleHint =>
      'टॅप करून बोला, जसे “गल्लीत तीन दिवसांपासून पाणी नाही”';

  @override
  String get myComplaints => 'माझ्या तक्रारी';

  @override
  String get emergencyShortcut => 'आपत्कालीन? लगेच 112 वर कॉल करा';

  @override
  String get listeningTitle => 'ऐकत आहे…';

  @override
  String get listeningHint => 'हळू बोला. थांबल्यावर आपोआप थांबेल.';

  @override
  String get youSaid => 'तुम्ही म्हणालात';

  @override
  String get again => 'पुन्हा';

  @override
  String get doneSpeaking => 'झाले';

  @override
  String get thinkingTitle => 'समजत आहे…';

  @override
  String questionProgress(int current, int total) {
    return 'प्रश्न $current / $total';
  }

  @override
  String get understood => 'समजले';

  @override
  String get skipAnswer => 'माहीत नाही, पुढे चला';

  @override
  String get sayAnswer => 'उत्तर बोला';

  @override
  String get summaryEyebrow => 'एकदा ऐकून घ्या';

  @override
  String get departmentLabel => 'विभाग';

  @override
  String get placeLabel => 'जागा';

  @override
  String get sinceLabel => 'कधीपासून';

  @override
  String get formalLabel => 'औपचारिक तक्रार';

  @override
  String get noLabel => 'नाही';

  @override
  String get yesSend => 'होय, पाठवा';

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
  String get orSayYesNo => 'किंवा बोला “होय” / “नाही”';

  @override
  String get savedTitle => 'तक्रार तयार आहे!';

  @override
  String get savedBody =>
      'या फोनवर सेव्ह झाली. पोर्टलवर तुम्ही पाठवा. Bolseva तुमच्यावतीने दाखल करत नाही.';

  @override
  String get numberLabel => 'क्रमांक';

  @override
  String get portalLabel => 'पोर्टल';

  @override
  String remindOn(String date) {
    return '$date पर्यंत आठवण करू';
  }

  @override
  String get copyLabel => 'कॉपी करा';

  @override
  String get openPortal => 'पोर्टल उघडा';

  @override
  String get doneLabel => 'झाले';

  @override
  String get filterAll => 'सर्व';

  @override
  String get filterOpen => 'खुल्या';

  @override
  String get filterResolved => 'सोडवलेल्या';

  @override
  String get askStatus => 'विचारा: “माझ्या तक्रारीचे काय झाले?”';

  @override
  String get appeal => 'अपील';

  @override
  String get notNow => 'आता नको';

  @override
  String get yesAppeal => 'होय, अपील';

  @override
  String get appealQuestion => 'वरिष्ठ अधिकाऱ्याकडे अपील करू?';

  @override
  String get emergencyTitle => 'हे आपत्कालीन वाटते';

  @override
  String get emergencyBody => 'तक्रारीची वाट पाहू नका. आत्ता मदतीसाठी फोन करा.';

  @override
  String get call112 => '112 वर कॉल';

  @override
  String get fire101 => '101 आग';

  @override
  String get ambulance108 => '108 रुग्णवाहिका';

  @override
  String get women1091 => '1091 महिला';

  @override
  String get notEmergency => 'हे आपत्कालीन नाही, परत जा';

  @override
  String get demoTitle => 'डेमो';

  @override
  String get demoBody =>
      'नमुना तक्रारी या फोनवर राहतात. +21 दिवस उशीर आणि अपील दाखवतो.';

  @override
  String get advanceClock => '+21 दिवस';

  @override
  String clockNow(int days) {
    return 'डेमो घड्याळ: +$days दिवस';
  }

  @override
  String get pleaseRepeat => 'कृपया पुन्हा बोला';

  @override
  String get copied => 'कॉपी झाली';

  @override
  String get statusFiled => 'दाखल';

  @override
  String get statusInProgress => 'काम सुरू';

  @override
  String get statusOverdue => 'उशीर';

  @override
  String get statusAppealed => 'अपील';

  @override
  String get statusResolved => 'सोडवली';

  @override
  String get today => 'आज';

  @override
  String daysAgo(int count) {
    return '$count दिवसांपूर्वी';
  }

  @override
  String get waitingReply => 'उत्तराची वाट';

  @override
  String get sentToEngineer => 'अभियंत्याकडे पाठवले';

  @override
  String noReplyDays(int count) {
    return '$count दिवसांपासून उत्तर नाही';
  }

  @override
  String get appealDraft => 'अपील मसुदा';

  @override
  String get timelineFiled => 'तक्रार दाखल झाली';

  @override
  String get timelineNoUpdate => 'विभागाकडून अपडेट नाही';

  @override
  String get timelineOverdue => 'मुदत संपली';

  @override
  String get replay => 'पुन्हा ऐका';

  @override
  String get sample => 'नमुना';

  @override
  String get categoryWater => 'पाणी येत नाही';

  @override
  String get categorySanitation => 'कचरा';

  @override
  String get categoryRoads => 'रस्ता';

  @override
  String get categoryStreetlights => 'पथदिवा';

  @override
  String get categoryDrainage => 'नाली';

  @override
  String get categoryElectricity => 'वीज';

  @override
  String get categoryRation => 'रेशन कार्ड';

  @override
  String get categoryAadhaar => 'आधार';

  @override
  String get categoryPension => 'पेन्शन';

  @override
  String get categoryPolice => 'पोलीस';

  @override
  String get categoryOther => 'इतर';

  @override
  String get notSaid => 'अजून सांगितले नाही';

  @override
  String statusAnswer(String title, String status, String detail) {
    return '$title. स्थिती: $status. $detail';
  }

  @override
  String get noComplaints => 'अजून तक्रार नाही.';

  @override
  String languageSpoken(String name) {
    return '$name';
  }
}
