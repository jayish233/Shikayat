import '../models/analysis_result.dart';
import '../models/enums.dart';
import '../models/routing_rule.dart';
import 'text_match.dart';

class LocalComplaintAnalyzer {
  const LocalComplaintAnalyzer(this.routing);

  final RoutingTable routing;

  // Whole words only: "aage"/"आगे" (ahead) must not read as "aag"/"आग" (fire).
  static const _emergency = [
    'fire', 'aag', 'आग', 'murder', 'हत्या', 'rape', 'बलात्कार', 'heart attack',
    'दिल का दौरा', 'bleeding', 'खून', 'bomb', 'suicide', 'आत्महत्या',
    'electrocution', 'hamla', 'हमला', 'firing', 'गोली',
  ];

  AnalysisResult analyze({
    required String transcript,
    required String language,
    List<String> answers = const [],
    Set<String> skipped = const {},
  }) {
    final combined = [transcript, ...answers].where((s) => s.trim().isNotEmpty).join(' ');
    final text = combined.toLowerCase();
    final words = Words(combined);
    if (words.hasAny(_emergency)) {
      return _emergencyResult(language);
    }

    final category = _category(words);
    final location = _location(combined);
    final since = _since(text, language);
    final scope = category == 'water_supply' ? _scope(words) : null;
    final route = routing.resolve(category, location);
    final missing = <String>[];
    if (location == null && !skipped.contains('location_text')) {
      missing.add('location_text');
    }
    if (since == null && !skipped.contains('since_when')) missing.add('since_when');
    if (category == 'water_supply' && scope == null && !skipped.contains('scope')) {
      missing.add('scope');
    }

    final sub = _subIssue(category, words, language);
    final subEn = _subIssue(category, words, 'en');
    final followUp = missing.isEmpty ? null : _question(missing.first, language, category);
    final formalEn = _formal(
      language: 'en',
      transcript: transcript,
      subIssue: subEn,
      location: location,
      since: since,
      scope: scope,
      answers: answers,
    );
    final formalLocal = _formal(
      language: language,
      transcript: transcript,
      subIssue: sub,
      location: location,
      since: since,
      scope: scope,
      answers: answers,
    );
    final spoken = _spoken(
      language: language,
      department: route.departmentFor(language),
      subIssue: sub,
      location: location,
      since: since,
    );

    return AnalysisResult(
      language: language,
      category: category,
      subIssue: sub,
      subIssueEn: subEn,
      locationText: location,
      sinceWhen: since,
      urgency: UrgencyLevel.medium,
      missingFields: missing,
      followUpQuestionLocal: followUp,
      department: route.departmentFor(language),
      departmentEn: route.departmentEn,
      portal: route.portal,
      portalUrl: route.portalUrl,
      portalName: route.portalName,
      formalComplaintEn: formalEn,
      formalComplaintLocal: formalLocal,
      spokenSummaryLocal: spoken,
    );
  }

  AnalysisResult _emergencyResult(String language) {
    const spoken = {
      'hi': 'यह आपातकाल लगता है। शिकायत का इंतज़ार मत कीजिए। 112 पर कॉल करें।',
      'ta': 'இது அவசரமாகத் தெரிகிறது. 112-க்கு அழைக்கவும்.',
      'bn': 'এটা জরুরি মনে হচ্ছে। 112-এ কল করুন।',
      'mr': 'हे आपत्कालीन वाटते. 112 वर कॉल करा.',
      'te': 'ఇది అత్యవసరంలా ఉంది. 112 కి కాల్ చేయండి.',
      'en': 'This looks like an emergency. Call 112 now.',
    };
    return AnalysisResult(
      language: language,
      category: 'other',
      subIssue: null,
      subIssueEn: null,
      locationText: null,
      sinceWhen: null,
      urgency: UrgencyLevel.emergency,
      missingFields: const [],
      followUpQuestionLocal: null,
      department: '',
      departmentEn: '',
      portal: 'CPGRAMS',
      portalUrl: 'https://pgportal.gov.in/',
      portalName: 'CPGRAMS',
      formalComplaintEn: '',
      formalComplaintLocal: '',
      spokenSummaryLocal: spoken[language] ?? spoken['en']!,
    );
  }

  /// First match wins, so the more specific categories come first. `*` marks stems (see [Words]).
  static const _categories = <String, List<String>>{
    'streetlights': ['streetlight*', 'street light*', 'स्ट्रीटलाइट*', 'latteen', 'पथदिव*', 'தெருவிளக்*', 'রাস্তার আলো', 'వీధి దీప*'],
    'water_supply': ['paani', 'pani', 'पानी', 'water', 'jal', 'தண்ணீ*', 'জল*', 'पाणी', 'पाण्या*', 'నీళ*'],
    'sanitation': ['kachra', 'garbage', 'कचरा', 'कचरे', 'sanitation', 'kuda', 'குப்பை*', 'আবর্জনা*', 'చెత్త*'],
    'roads': ['sadak', 'road*', 'gaddha', 'gaddhe', 'सड़क*', 'pothole*', 'சாலை*', 'রাস্তা*', 'रस्त*', 'రోడ్డ*'],
    'drainage': ['naala', 'नाला', 'नाले', 'drain*', 'sewer*', 'নর্দমা*', 'డ్రైనేజీ*'],
    'electricity': ['bijli', 'electricity', 'current', 'बिजली', 'மின்சார*', 'বিদ্যুৎ*', 'वीज', 'కరెంటు*'],
    'ration': ['ration', 'rashan', 'राशन', 'ரேஷன்*', 'রেশন*', 'రేషన్*'],
    'aadhaar': ['aadhaar', 'aadhar', 'आधार', 'ஆதார்*', 'আধার*', 'ఆధార్*'],
    'pension': ['pension*', 'पेंशन', 'ஓய்வூதிய*', 'পেনশন*', 'पेन्शन*', 'పెన్షన్*'],
    'police': ['police', 'pulis', 'पुलिस', 'chori', 'चोरी', 'காவல்*', 'পুলিশ*', 'पोलीस*', 'పోలీసు*'],
  };

  String _category(Words words) {
    for (final entry in _categories.entries) {
      if (words.hasAny(entry.value)) return entry.key;
    }
    return 'other';
  }

  String? _location(String original) {
    final match = RegExp(
      r'((?:[\p{L}]+\s+){0,3}(?:sector|सेक्टर)\s*\d+)',
      caseSensitive: false,
      unicode: true,
    ).firstMatch(original);
    if (match == null) return null;
    final words = match.group(1)!.trim().split(RegExp(r'\s+'));
    final sectorAt = words.indexWhere((w) => w.toLowerCase() == 'sector' || w == 'सेक्टर');
    final start = sectorAt <= 0 ? 0 : sectorAt - 1;
    return words.sublist(start).join(' ');
  }

  static const _numbers = {
    'ek': 1, 'one': 1, 'एक': 1,
    'do': 2, 'two': 2, 'दो': 2,
    'teen': 3, 'three': 3, 'तीन': 3,
    'char': 4, 'four': 4, 'चार': 4,
    'paanch': 5, 'panch': 5, 'five': 5, 'पांच': 5, 'पाँच': 5,
    'cheh': 6, 'six': 6, 'छह': 6,
    'saat': 7, 'seven': 7, 'सात': 7,
    'aath': 8, 'eight': 8, 'आठ': 8,
    'nine': 9, 'नौ': 9,
    'das': 10, 'ten': 10, 'दस': 10,
  };

  // The lookbehind stops "fifteen days" reading as "teen days" and "anek din" as "ek din".
  // Units are prefixes so plural/oblique forms match (days, dino, दिनों, महीने, हफ्ते, आठवडे).
  static final _sinceRe = RegExp(
    '(?<![\\p{L}\\p{M}\\p{N}])(\\d+|${_numbers.keys.join('|')})\\s*'
    r'(din|day|hafta|hafte|week|mahin|month|दिन|दिवस|हफ्त|आठवड|मह[िी]न)',
    caseSensitive: false,
    unicode: true,
  );

  static const _localUnits = {
    'hi': {'day': 'दिन', 'week': 'हफ्ते', 'month': 'महीने'},
    'mr': {'day': 'दिवस', 'week': 'आठवडे', 'month': 'महिने'},
  };

  String? _since(String text, String language) {
    final match = _sinceRe.firstMatch(text);
    if (match == null) return null;
    final raw = match.group(1)!.toLowerCase();
    final n = _numbers[raw] ?? int.tryParse(raw);
    if (n == null || n <= 0) return null;
    final unit = match.group(2)!.toLowerCase();
    final kind = const ['mah', 'month', 'मह'].any(unit.startsWith)
        ? 'month'
        : const ['haf', 'week', 'हफ्त', 'आठवड'].any(unit.startsWith)
            ? 'week'
            : 'day';
    final local = _localUnits[language];
    if (local != null) return '$n ${local[kind]}';
    // shortcut: ta/bn/te get English units in their local complaint; add their unit words when the local analyzer is localized.
    return n == 1 ? '1 $kind' : '$n ${kind}s';
  }

  String? _scope(Words words) {
    if (words.hasAny(['पूरी गली', 'poori gali', 'pure gali', 'entire lane', 'whole lane', 'முழு தெரு*', 'পুরো গলি*', 'संपूर्ण गल्ली*', 'వీధంతా*'])) {
      return 'lane';
    }
    if (words.hasAny(['सिर्फ*', 'sirf', 'mere ghar', 'only my house', 'only my home', 'என் வீடு*', 'শুধু আমার', 'फक्त माझ्या', 'నా ఇల్లు*', 'నా ఇంటి*'])) {
      return 'home';
    }
    return null;
  }

  String _subIssue(String category, Words words, String language) {
    final hi = language == 'hi' || language == 'mr';
    switch (category) {
      case 'water_supply':
        // Tamil/Telugu fuse the negation onto the verb (வரவில்லை, రాలేదు), hence the suffix keywords.
        final out = words.hasAny(['nahi', 'nahin', 'not', 'band', 'नहीं', 'नही', 'இல்லை', '*ில்லை', 'না', '*లేదు']);
        if (hi) return out ? 'पानी नहीं आ रहा' : 'पानी की समस्या';
        return out ? 'No water supply' : 'Water supply problem';
      case 'sanitation':
        return hi ? 'कचरा नहीं उठा' : 'Garbage not collected';
      case 'roads':
        return hi ? 'सड़क खराब है' : 'Damaged road';
      case 'streetlights':
        return hi ? 'स्ट्रीटलाइट खराब' : 'Streetlight not working';
      case 'drainage':
        return hi ? 'नाला जाम है' : 'Blocked drain';
      case 'electricity':
        return hi ? 'बिजली नहीं आ रही' : 'No electricity';
      case 'ration':
        return hi ? 'राशन कार्ड अटका है' : 'Ration card is stuck';
      case 'aadhaar':
        return hi ? 'आधार अपडेट अटका है' : 'Aadhaar update is pending';
      case 'pension':
        return hi ? 'पेंशन अटकी है' : 'Pension is stuck';
      case 'police':
        return hi ? 'गैर-आपातकालीन पुलिस शिकायत' : 'Non-emergency police complaint';
      default:
        return hi ? 'नागरिक शिकायत' : 'Civic complaint';
    }
  }

  String _question(String field, String language, String category) {
    const copy = {
      'hi': {
        'location_text': 'यह कहाँ हो रहा है? मोहल्ला या सेक्टर बताइए।',
        'since_when': 'यह कब से हो रहा है?',
        'scope': 'क्या पूरी गली में पानी नहीं आ रहा, या सिर्फ़ आपके घर में?',
      },
      'en': {
        'location_text': 'Where is this happening? Tell me the area or sector.',
        'since_when': 'Since when has this been happening?',
        'scope': 'Is the water out for the whole lane, or only your home?',
      },
      'ta': {
        'location_text': 'இது எங்கே நடக்கிறது? பகுதி அல்லது செக்டரைச் சொல்லுங்கள்.',
        'since_when': 'இது எப்போதிலிருந்து?',
        'scope': 'தெரு முழுவதும் தண்ணீர் இல்லையா, அல்லது உங்கள் வீட்டில் மட்டும்தானா?',
      },
      'bn': {
        'location_text': 'এটা কোথায় হচ্ছে? এলাকা বা সেক্টর বলুন।',
        'since_when': 'এটা কবে থেকে হচ্ছে?',
        'scope': 'পুরো গলিতে জল নেই, না শুধু আপনার বাড়িতে?',
      },
      'mr': {
        'location_text': 'हे कुठे होत आहे? परिसर किंवा सेक्टर सांगा.',
        'since_when': 'हे कधीपासून होत आहे?',
        'scope': 'संपूर्ण गल्लीत पाणी नाही, की फक्त तुमच्या घरात?',
      },
      'te': {
        'location_text': 'ఇది ఎక్కడ జరుగుతోంది? ప్రాంతం లేదా సెక్టార్ చెప్పండి.',
        'since_when': 'ఇది ఎప్పటి నుంచి?',
        'scope': 'వీధంతా నీళ్లు లేవా, లేక మీ ఇంటికేనా?',
      },
    };
    final table = copy[language] ?? copy['en']!;
    if (field == 'scope' && category != 'water_supply') return table['since_when']!;
    return table[field] ?? table['location_text']!;
  }

  String _formal({
    required String language,
    required String transcript,
    required String subIssue,
    required String? location,
    required String? since,
    required String? scope,
    required List<String> answers,
  }) {
    final en = language == 'en';
    final subject = [subIssue, ?location, ?since].join(' — ');
    final scopeLine = switch (scope) {
      'lane' => en ? 'The whole lane is affected.' : 'पूरी गली प्रभावित है।',
      'home' => en ? 'Only my home is affected.' : 'सिर्फ़ मेरा घर प्रभावित है।',
      _ => null,
    };
    final extra = answers.where((a) => a.trim().isNotEmpty).join(' ');
    if (en) {
      return [
        'Subject: $subject.',
        '',
        'The complainant said: ${transcript.trim()}.',
        ?scopeLine,
        if (extra.isNotEmpty) 'Additional detail from the complainant: $extra',
        'Kindly take action on these facts.',
      ].join('\n');
    }
    return [
      'विषय: $subject.',
      '',
      'शिकायतकर्ता ने बताया: ${transcript.trim()}',
      ?scopeLine,
      if (extra.isNotEmpty) 'शिकायतकर्ता ने यह भी कहा: $extra',
      'कृपया इन्हीं बातों पर कार्रवाई करें।',
    ].join('\n');
  }

  String _spoken({
    required String language,
    required String department,
    required String subIssue,
    required String? location,
    required String? since,
  }) {
    final bits = [subIssue, ?location, ?since].join(', ');
    switch (language) {
      case 'hi':
      case 'mr':
        return 'आपकी शिकायत $department को जाएगी। $bits। भेज दूँ?';
      case 'ta':
        return 'உங்கள் புகார் $department-க்குச் செல்லும். $bits. அனுப்பவா?';
      case 'bn':
        return 'আপনার অভিযোগ $department-এ যাবে। $bits। পাঠাব?';
      case 'te':
        return 'మీ ఫిర్యాదు $department కి వెళ్తుంది. $bits. పంపాలా?';
      default:
        return 'Your complaint will go to $department. $bits. Shall I send it?';
    }
  }
}
