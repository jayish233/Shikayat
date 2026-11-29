// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Telugu (`te`).
class AppLocalizationsTe extends AppLocalizations {
  AppLocalizationsTe([String locale = 'te']) : super(locale);

  @override
  String get appTitle => 'Bolseva';

  @override
  String get chooseLanguageTitle => 'మీ భాషను ఎంచుకోండి';

  @override
  String get chooseLanguageHint => 'నొక్కండి లేదా మాట్లాడండి';

  @override
  String get orJustSay => 'లేదా చెప్పండి: “నాకు తెలుగు కావాలి”';

  @override
  String get continueLabel => 'కొనసాగించండి';

  @override
  String get greeting =>
      'నమస్కారం! మీ ఫిర్యాదు చెప్పండి, సరైన చోటికి చేరుస్తాం.';

  @override
  String get homeTitle => 'మీ ఫిర్యాదు చెప్పండి';

  @override
  String get homeSubtitle => 'ఏ భాషలోనైనా, మాట్లాడితే చాలు';

  @override
  String get exampleHint =>
      'నొక్కి మాట్లాడండి, ఉదాహరణ: “వీధిలో మూడు రోజులుగా నీళ్లు రావడం లేదు”';

  @override
  String get myComplaints => 'నా ఫిర్యాదులు';

  @override
  String get emergencyShortcut => 'అత్యవసరమా? వెంటనే 112 కి కాల్ చేయండి';

  @override
  String get listeningTitle => 'వింటున్నాను…';

  @override
  String get listeningHint => 'ప్రశాంతంగా చెప్పండి. ఆపితే అదే ఆగుతుంది.';

  @override
  String get youSaid => 'మీరు చెప్పింది';

  @override
  String get again => 'మళ్లీ';

  @override
  String get doneSpeaking => 'అయింది';

  @override
  String get thinkingTitle => 'అర్థం చేసుకుంటున్నాను…';

  @override
  String questionProgress(int current, int total) {
    return 'ప్రశ్న $current / $total';
  }

  @override
  String get understood => 'అర్థమైంది';

  @override
  String get skipAnswer => 'తెలియదు, కొనసాగించండి';

  @override
  String get sayAnswer => 'సమాధానం చెప్పండి';

  @override
  String get summaryEyebrow => 'ఒకసారి వినండి';

  @override
  String get departmentLabel => 'విభాగం';

  @override
  String get placeLabel => 'చోటు';

  @override
  String get sinceLabel => 'ఎప్పటి నుంచి';

  @override
  String get formalLabel => 'అధికారిక ఫిర్యాదు';

  @override
  String get noLabel => 'వద్దు';

  @override
  String get yesSend => 'అవును, పంపండి';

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
  String get orSayYesNo => 'లేదా “అవును” / “వద్దు” అని చెప్పండి';

  @override
  String get savedTitle => 'ఫిర్యాదు సిద్ధం!';

  @override
  String get savedBody =>
      'ఈ ఫోన్‌లో సేవ్ అయింది. పోర్టల్‌లో మీరే పంపండి. Bolseva మీ తరపున దాఖలు చేయదు.';

  @override
  String get numberLabel => 'నంబర్';

  @override
  String get portalLabel => 'పోర్టల్';

  @override
  String remindOn(String date) {
    return '$date లోగా గుర్తు చేస్తాం';
  }

  @override
  String get copyLabel => 'కాపీ చేయండి';

  @override
  String get openPortal => 'పోర్టల్ తెరవండి';

  @override
  String get doneLabel => 'అయింది';

  @override
  String get filterAll => 'అన్నీ';

  @override
  String get filterOpen => 'తెరిచినవి';

  @override
  String get filterResolved => 'పరిష్కారం';

  @override
  String get askStatus => 'అడగండి: “నా ఫిర్యాదుకు ఏమైంది?”';

  @override
  String get appeal => 'అప్పీల్';

  @override
  String get notNow => 'ఇప్పుడు వద్దు';

  @override
  String get yesAppeal => 'అవును, అప్పీల్';

  @override
  String get appealQuestion => 'పెద్ద అధికారికి అప్పీల్ చేయాలా?';

  @override
  String get emergencyTitle => 'ఇది అత్యవసరంలా ఉంది';

  @override
  String get emergencyBody =>
      'ఫిర్యాదు కోసం వేచి ఉండకండి. ఇప్పుడే సహాయం కోసం కాల్ చేయండి.';

  @override
  String get call112 => '112 కి కాల్ చేయండి';

  @override
  String get fire101 => '101 అగ్నిమాపక';

  @override
  String get ambulance108 => '108 అంబులెన్స్';

  @override
  String get women1091 => '1091 మహిళలు';

  @override
  String get notEmergency => 'ఇది అత్యవసరం కాదు, వెనక్కి వెళ్లండి';

  @override
  String get demoTitle => 'డెమో';

  @override
  String get demoBody =>
      'నమూనా ఫిర్యాదులు ఈ ఫోన్‌లో ఉంటాయి. +21 రోజులు ఆలస్య అప్పీల్‌ను చూపిస్తుంది.';

  @override
  String get advanceClock => '+21 రోజులు';

  @override
  String clockNow(int days) {
    return 'డెమో గడియారం: +$days రోజులు';
  }

  @override
  String get pleaseRepeat => 'దయచేసి మళ్లీ చెప్పండి';

  @override
  String get copied => 'కాపీ అయింది';

  @override
  String get statusFiled => 'నమోదు';

  @override
  String get statusInProgress => 'జరుగుతోంది';

  @override
  String get statusOverdue => 'ఆలస్యం';

  @override
  String get statusAppealed => 'అప్పీల్';

  @override
  String get statusResolved => 'పరిష్కారం';

  @override
  String get today => 'ఈరోజు';

  @override
  String daysAgo(int count) {
    return '$count రోజుల క్రితం';
  }

  @override
  String get waitingReply => 'సమాధానం కోసం వేచి ఉంది';

  @override
  String get sentToEngineer => 'ఇంజనీర్‌కు పంపారు';

  @override
  String noReplyDays(int count) {
    return '$count రోజులుగా సమాధానం లేదు';
  }

  @override
  String get appealDraft => 'అప్పీల్ చిత్తు';

  @override
  String get timelineFiled => 'ఫిర్యాదు నమోదైంది';

  @override
  String get timelineNoUpdate => 'విభాగం నుంచి అప్‌డేట్ లేదు';

  @override
  String get timelineOverdue => 'గడువు దాటింది';

  @override
  String get replay => 'మళ్లీ వినండి';

  @override
  String get sample => 'నమూనా';

  @override
  String get categoryWater => 'నీళ్లు రావడం లేదు';

  @override
  String get categorySanitation => 'చెత్త';

  @override
  String get categoryRoads => 'రోడ్డు';

  @override
  String get categoryStreetlights => 'వీధి దీపం';

  @override
  String get categoryDrainage => 'డ్రైనేజీ';

  @override
  String get categoryElectricity => 'కరెంటు';

  @override
  String get categoryRation => 'రేషన్ కార్డు';

  @override
  String get categoryAadhaar => 'ఆధార్';

  @override
  String get categoryPension => 'పెన్షన్';

  @override
  String get categoryPolice => 'పోలీసు';

  @override
  String get categoryOther => 'ఇతర';

  @override
  String get notSaid => 'ఇంకా చెప్పలేదు';

  @override
  String statusAnswer(String title, String status, String detail) {
    return '$title. స్థితి: $status. $detail';
  }

  @override
  String get noComplaints => 'ఇంకా ఫిర్యాదులు లేవు.';

  @override
  String languageSpoken(String name) {
    return '$name';
  }
}
