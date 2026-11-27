import 'text_match.dart';

enum ConfirmIntent { yes, no, unknown }

const _yesWords = [
  'हाँ',
  'हां',
  'haan',
  'han',
  'yes',
  'ok',
  'okay',
  'theek',
  'ठीक',
  'bhejo',
  'भेजो',
  'sari',
  'சரி*',
  'ஆம்',
  'hoy',
  'হ্যাঁ',
  'हो',
  'होय',
  'అవును',
  'సరే',
];

const _noWords = [
  'नहीं',
  'नही',
  'nahi',
  'nahin',
  'no',
  'illai',
  'இல்லை',
  'না',
  'नाही',
  'కాదు',
  'వద్దు',
];

const _skipPhrases = [
  'पता नहीं',
  'pata nahi',
  'pata nahin',
  "don't know",
  'dont know',
  'i dont know',
  'தெரியாது',
  'জানি না',
  'माहीत नाही',
  'తెలియదు',
];

bool isSkipPhrase(String raw) => Words(raw).hasAny(_skipPhrases);

ConfirmIntent parseConfirm(String raw) {
  final text = raw.trim();
  if (text.isEmpty) return ConfirmIntent.unknown;
  if (text.toLowerCase() == 'ha') return ConfirmIntent.yes;
  final words = Words(text);
  final yes = words.hasAny(_yesWords);
  final no = words.hasAny(_noWords);
  if (yes && no) return ConfirmIntent.unknown;
  if (yes) return ConfirmIntent.yes;
  if (no) return ConfirmIntent.no;
  return ConfirmIntent.unknown;
}

/// Language-pick phrases such as "मुझे हिंदी चाहिए".
String? languageFromSpeech(String raw) {
  final text = raw.toLowerCase();
  const table = {
    'hi': ['हिंदी', 'हिन्दी', 'hindi'],
    'en': ['english', 'अंग्रेजी', 'angrezi'],
    'ta': ['தமிழ்', 'tamil'],
    'bn': ['বাংলা', 'bangla', 'bengali'],
    'mr': ['मराठी', 'marathi'],
    'te': ['తెలుగు', 'telugu'],
  };
  for (final entry in table.entries) {
    if (entry.value.any(text.contains)) return entry.key;
  }
  return null;
}
