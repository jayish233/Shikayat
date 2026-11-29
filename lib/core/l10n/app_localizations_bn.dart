// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class AppLocalizationsBn extends AppLocalizations {
  AppLocalizationsBn([String locale = 'bn']) : super(locale);

  @override
  String get appTitle => 'Bolseva';

  @override
  String get chooseLanguageTitle => 'আপনার ভাষা বাছুন';

  @override
  String get chooseLanguageHint => 'ট্যাপ করুন বা বলুন';

  @override
  String get orJustSay => 'অথবা বলুন: “আমি বাংলা চাই”';

  @override
  String get continueLabel => 'এগিয়ে যান';

  @override
  String get greeting =>
      'নমস্কার! আপনার অভিযোগ বলুন, আমরা সঠিক জায়গায় পৌঁছে দেব।';

  @override
  String get homeTitle => 'আপনার অভিযোগ বলুন';

  @override
  String get homeSubtitle => 'যেকোনো ভাষায়, শুধু বলুন';

  @override
  String get exampleHint =>
      'ট্যাপ করে বলুন, যেমন “গলি তে তিন দিন ধরে জল আসছে না”';

  @override
  String get myComplaints => 'আমার অভিযোগ';

  @override
  String get emergencyShortcut => 'জরুরি? এখনই 112 ডায়াল করুন';

  @override
  String get listeningTitle => 'শুনছি…';

  @override
  String get listeningHint => 'আস্তে বলুন। থামলে আপনিই থেমে যাবে।';

  @override
  String get youSaid => 'আপনি বলেছেন';

  @override
  String get again => 'আবার';

  @override
  String get doneSpeaking => 'হয়ে গেছে';

  @override
  String get thinkingTitle => 'বুঝছি…';

  @override
  String questionProgress(int current, int total) {
    return 'প্রশ্ন $current / $total';
  }

  @override
  String get understood => 'বুঝেছি';

  @override
  String get skipAnswer => 'জানি না, এগিয়ে যান';

  @override
  String get sayAnswer => 'উত্তর বলুন';

  @override
  String get summaryEyebrow => 'একবার শুনে নিন';

  @override
  String get departmentLabel => 'বিভাগ';

  @override
  String get placeLabel => 'জায়গা';

  @override
  String get sinceLabel => 'কবে থেকে';

  @override
  String get formalLabel => 'আনুষ্ঠানিক অভিযোগ';

  @override
  String get noLabel => 'না';

  @override
  String get yesSend => 'হ্যাঁ, পাঠান';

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
  String get orSayYesNo => 'অথবা বলুন “হ্যাঁ” / “না”';

  @override
  String get savedTitle => 'অভিযোগ তৈরি!';

  @override
  String get savedBody =>
      'এই ফোনে সেভ হয়েছে। পোর্টালে আপনি পাঠান। Bolseva নিজে দাখিল করে না।';

  @override
  String get numberLabel => 'নম্বর';

  @override
  String get portalLabel => 'পোর্টাল';

  @override
  String remindOn(String date) {
    return '$date এর মধ্যে মনে করিয়ে দেব';
  }

  @override
  String get copyLabel => 'কপি করুন';

  @override
  String get openPortal => 'পোর্টাল খুলুন';

  @override
  String get doneLabel => 'হয়ে গেছে';

  @override
  String get filterAll => 'সব';

  @override
  String get filterOpen => 'খোলা';

  @override
  String get filterResolved => 'সমাধান';

  @override
  String get askStatus => 'জিজ্ঞেস করুন: “আমার অভিযোগের কী হলো?”';

  @override
  String get appeal => 'আপিল';

  @override
  String get notNow => 'এখন নয়';

  @override
  String get yesAppeal => 'হ্যাঁ, আপিল';

  @override
  String get appealQuestion => 'ঊর্ধ্বতন আধিকারিকের কাছে আপিল করবেন?';

  @override
  String get emergencyTitle => 'এটা জরুরি মনে হচ্ছে';

  @override
  String get emergencyBody =>
      'অভিযোগের জন্য অপেক্ষা করবেন না। এখনই সাহায্যের জন্য ফোন করুন।';

  @override
  String get call112 => '112-এ কল';

  @override
  String get fire101 => '101 আগুন';

  @override
  String get ambulance108 => '108 অ্যাম্বুলেন্স';

  @override
  String get women1091 => '1091 নারী';

  @override
  String get notEmergency => 'এটা জরুরি নয়, ফিরে যান';

  @override
  String get demoTitle => 'ডেমো';

  @override
  String get demoBody =>
      'নমুনা অভিযোগ এই ফোনে থাকে। +21 দিন দেরি আর আপিল দেখায়।';

  @override
  String get advanceClock => '+21 দিন';

  @override
  String clockNow(int days) {
    return 'ডেমো ঘড়ি: +$days দিন';
  }

  @override
  String get pleaseRepeat => 'দয়া করে আবার বলুন';

  @override
  String get copied => 'কপি হয়েছে';

  @override
  String get statusFiled => 'জমা';

  @override
  String get statusInProgress => 'চলছে';

  @override
  String get statusOverdue => 'দেরি';

  @override
  String get statusAppealed => 'আপিল';

  @override
  String get statusResolved => 'সমাধান';

  @override
  String get today => 'আজ';

  @override
  String daysAgo(int count) {
    return '$count দিন আগে';
  }

  @override
  String get waitingReply => 'উত্তরের অপেক্ষায়';

  @override
  String get sentToEngineer => 'ইঞ্জিনিয়ারের কাছে পাঠানো হয়েছে';

  @override
  String noReplyDays(int count) {
    return '$count দিন ধরে কোনো উত্তর নেই';
  }

  @override
  String get appealDraft => 'আপিলের খসড়া';

  @override
  String get timelineFiled => 'অভিযোগ জমা হয়েছে';

  @override
  String get timelineNoUpdate => 'বিভাগ থেকে কোনো খবর নেই';

  @override
  String get timelineOverdue => 'সময়সীমা পার';

  @override
  String get replay => 'আবার শুনুন';

  @override
  String get sample => 'নমুনা';

  @override
  String get categoryWater => 'জল আসছে না';

  @override
  String get categorySanitation => 'আবর্জনা';

  @override
  String get categoryRoads => 'রাস্তা';

  @override
  String get categoryStreetlights => 'রাস্তার আলো';

  @override
  String get categoryDrainage => 'নর্দমা';

  @override
  String get categoryElectricity => 'বিদ্যুৎ';

  @override
  String get categoryRation => 'রেশন কার্ড';

  @override
  String get categoryAadhaar => 'আধার';

  @override
  String get categoryPension => 'পেনশন';

  @override
  String get categoryPolice => 'পুলিশ';

  @override
  String get categoryOther => 'অন্যান্য';

  @override
  String get notSaid => 'এখনও বলা হয়নি';

  @override
  String statusAnswer(String title, String status, String detail) {
    return '$title. অবস্থা: $status. $detail';
  }

  @override
  String get noComplaints => 'এখনও কোনো অভিযোগ নেই।';

  @override
  String languageSpoken(String name) {
    return '$name';
  }
}
