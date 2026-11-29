// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'Bolseva';

  @override
  String get chooseLanguageTitle => 'अपनी भाषा चुनिए';

  @override
  String get chooseLanguageHint =>
      'Choose your language · टैप करें, नाम सुनाई देगा';

  @override
  String get orJustSay => 'बोलकर भाषा चुनें';

  @override
  String get continueLabel => 'आगे बढ़ें';

  @override
  String get greeting => 'नमस्ते';

  @override
  String get homeTitle => 'अपनी शिकायत बोलिए';

  @override
  String get homeSubtitle => 'किसी भी भाषा में, बस बोलिए';

  @override
  String get exampleHint =>
      'टैप करके बोलिए जैसे “गली में तीन दिन से पानी नहीं आ रहा”';

  @override
  String get myComplaints => 'मेरी शिकायतें';

  @override
  String get emergencyShortcut => 'आपातकाल? तुरंत 112 डायल करें';

  @override
  String get listeningTitle => 'सुन रहा हूँ…';

  @override
  String get listeningHint => 'आराम से बोलिए, रुकने पर अपने-आप रुक जाएगा';

  @override
  String get youSaid => 'आपने कहा';

  @override
  String get again => 'फिर से';

  @override
  String get doneSpeaking => 'बस हो गया';

  @override
  String get thinkingTitle => 'समझ रहा हूँ…';

  @override
  String questionProgress(int current, int total) {
    return 'सवाल $current / $total';
  }

  @override
  String get understood => 'समझ लिया';

  @override
  String get skipAnswer => 'पता नहीं, आगे बढ़ें';

  @override
  String get sayAnswer => 'जवाब बोलिए';

  @override
  String get summaryEyebrow => 'एक बार सुन लीजिए';

  @override
  String get departmentLabel => 'विभाग';

  @override
  String get placeLabel => 'जगह';

  @override
  String get sinceLabel => 'कब से';

  @override
  String get formalLabel => 'औपचारिक शिकायत';

  @override
  String get noLabel => 'नहीं';

  @override
  String get yesSend => 'हाँ, भेजें';

  @override
  String get startSpeaking => 'बोलना शुरू करें';

  @override
  String get recentComplaints => 'हाल की शिकायतें';

  @override
  String get seeAll => 'सब देखें';

  @override
  String get tabHome => 'होम';

  @override
  String get tabComplaints => 'शिकायतें';

  @override
  String get tabHelp => 'मदद';

  @override
  String get securityCheck => 'सुरक्षा जाँच';

  @override
  String get copyNumber => 'नंबर कॉपी करें';

  @override
  String get sendOnPortal => 'पोर्टल पर भेजें';

  @override
  String get wholeLane => 'पूरी गली';

  @override
  String get onlyHome => 'सिर्फ़ मेरा घर';

  @override
  String get listenStatus => 'हाल सुनें';

  @override
  String get cancelLabel => 'रद्द करें';

  @override
  String get recordingLabel => 'रिकॉर्ड हो रहा है';

  @override
  String get orSayYesNo => 'या बोलिए “हाँ” / “नहीं”';

  @override
  String get savedTitle => 'शिकायत तैयार है!';

  @override
  String get savedBody =>
      'इस फ़ोन पर सेव हो गई। अब पोर्टल पर आप भेजिए — हम आगे की खबर देते रहेंगे। Bolseva खुद पोर्टल पर दर्ज नहीं करता।';

  @override
  String get numberLabel => 'नंबर';

  @override
  String get portalLabel => 'पोर्टल';

  @override
  String remindOn(String date) {
    return '$date तक याद दिलाएँगे';
  }

  @override
  String get copyLabel => 'कॉपी करें';

  @override
  String get openPortal => 'पोर्टल खोलें';

  @override
  String get doneLabel => 'हो गया';

  @override
  String get filterAll => 'सभी';

  @override
  String get filterOpen => 'खुली';

  @override
  String get filterResolved => 'हल';

  @override
  String get askStatus => 'पूछिए: “मेरी शिकायत का क्या हुआ?”';

  @override
  String get appeal => 'अपील करें';

  @override
  String get notNow => 'अभी नहीं';

  @override
  String get yesAppeal => 'हाँ, अपील';

  @override
  String get appealQuestion => 'बड़े अधिकारी को अपील करें?';

  @override
  String get emergencyTitle => 'यह आपातकाल लगता है';

  @override
  String get emergencyBody =>
      'शिकायत का इंतज़ार मत कीजिए। अभी मदद के लिए फ़ोन करें।';

  @override
  String get call112 => '112 पर कॉल';

  @override
  String get fire101 => '101 आग';

  @override
  String get ambulance108 => '108 एम्बुलेंस';

  @override
  String get women1091 => '1091 महिला';

  @override
  String get notEmergency => 'यह आपातकाल नहीं है, वापस जाएँ';

  @override
  String get demoTitle => 'डेमो';

  @override
  String get demoBody =>
      'नमूना शिकायतें इस फ़ोन पर रहती हैं। +21 दिन दबाने पर देरी और अपील दिखेगी।';

  @override
  String get advanceClock => '+21 दिन';

  @override
  String clockNow(int days) {
    return 'डेमो घड़ी: +$days दिन';
  }

  @override
  String get pleaseRepeat => 'कृपया फिर से बोलिए';

  @override
  String get copied => 'कॉपी हो गई';

  @override
  String get statusFiled => 'दर्ज';

  @override
  String get statusInProgress => 'काम जारी';

  @override
  String get statusOverdue => 'देरी';

  @override
  String get statusAppealed => 'अपील';

  @override
  String get statusResolved => 'हल';

  @override
  String get today => 'आज';

  @override
  String daysAgo(int count) {
    return '$count दिन पहले';
  }

  @override
  String get waitingReply => 'जवाब का इंतज़ार';

  @override
  String get sentToEngineer => 'इंजीनियर को भेजा गया';

  @override
  String noReplyDays(int count) {
    return '$count दिन से कोई जवाब नहीं';
  }

  @override
  String get appealDraft => 'अपील का मसौदा';

  @override
  String get timelineFiled => 'शिकायत दर्ज हुई';

  @override
  String get timelineNoUpdate => 'विभाग से कोई अपडेट नहीं';

  @override
  String get timelineOverdue => 'समय सीमा पार';

  @override
  String get replay => 'फिर से सुनें';

  @override
  String get sample => 'नमूना';

  @override
  String get categoryWater => 'पानी नहीं आ रहा';

  @override
  String get categorySanitation => 'कचरा';

  @override
  String get categoryRoads => 'सड़क';

  @override
  String get categoryStreetlights => 'स्ट्रीटलाइट खराब';

  @override
  String get categoryDrainage => 'नाला';

  @override
  String get categoryElectricity => 'बिजली';

  @override
  String get categoryRation => 'राशन कार्ड अटका है';

  @override
  String get categoryAadhaar => 'आधार';

  @override
  String get categoryPension => 'पेंशन';

  @override
  String get categoryPolice => 'पुलिस';

  @override
  String get categoryOther => 'अन्य';

  @override
  String get notSaid => 'अभी नहीं बताया';

  @override
  String statusAnswer(String title, String status, String detail) {
    return '$title. स्थिति: $status. $detail';
  }

  @override
  String get noComplaints => 'अभी कोई शिकायत नहीं है।';

  @override
  String languageSpoken(String name) {
    return '$name';
  }
}
