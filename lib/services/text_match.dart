/// Whole-word keyword matching that works in every Indic script.
///
/// RegExp `\b` is ASCII-only and `String.contains` matches inside words
/// ("jaldi" contains "jal", "आगे" contains "आग"), so text is split into words
/// on anything that is not a letter, mark, digit or zero-width joiner.
///
/// Keyword syntax: `word` must equal a word; `stem*` matches a word prefix and
/// `*suffix` a word suffix (for inflected Tamil/Telugu/Marathi/Bengali forms).
/// Multi-word keywords match consecutive words; only the last word may be a stem.
class Words {
  Words(String text) : _words = split(text);

  final List<String> _words;

  static final _separator = RegExp(r'[^\p{L}\p{M}\p{N}‌‍]+', unicode: true);

  static List<String> split(String text) =>
      text.toLowerCase().split(_separator).where((w) => w.isNotEmpty).toList();

  bool hasAny(Iterable<String> keywords) => keywords.any(has);

  bool has(String keyword) {
    final prefix = keyword.endsWith('*');
    final suffix = keyword.startsWith('*');
    final parts = split(keyword);
    if (parts.isEmpty) return false;
    final last = parts.length - 1;
    for (var i = 0; i + parts.length <= _words.length; i++) {
      var ok = true;
      for (var j = 0; ok && j < parts.length; j++) {
        final word = _words[i + j];
        final part = parts[j];
        if (j == last && prefix && suffix) {
          ok = word.contains(part);
        } else if (j == last && prefix) {
          ok = word.startsWith(part);
        } else if (j == 0 && suffix) {
          ok = word.endsWith(part);
        } else {
          ok = word == part;
        }
      }
      if (ok) return true;
    }
    return false;
  }
}
