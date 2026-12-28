import 'dart:math';

import 'nityakarma_data.dart';

// Search over the mantras for daily acts, typed in Bangla or in Banglish (Bangla in Latin
// letters). People spell Banglish freely ("snan"/"snaan", "mrityu"/"mrittu", "yatra"/"jatra"),
// so both sides become a list of sounds and a small difference is allowed in longer words.

/// Everyday words for an entry that its own text does not use; the key is the entry's number.
const _alsoCalled = <int, String>{
  2: 'ঈশ্বর স্তুতি প্রার্থনা উপাসনা',
  4: 'ঘুম থেকে ওঠা সকাল',
  5: 'জল পানি খাওয়া',
  6: 'হাত মুখ ধোয়া',
  7: 'হাঁটা সকাল',
  8: 'সকাল ভোর',
  9: 'সকাল সূর্য',
  10: 'গোসল',
  11: 'কাপড় জামা পোশাক পরা',
  12: 'ধ্যান',
  13: 'খাবার খাওয়ার আগে ভোজন ভাত',
  14: 'খাবার খাওয়ার পরে ভোজন ভাত',
  15: 'ওষুধ খাওয়া অসুখ রোগ',
  16: 'অফিস দোকান চাকরি',
  17: 'কাজ আরম্ভ',
  18: 'খারাপ চিন্তা',
  20: 'ভ্রমণ গাড়ি রাস্তা',
  21: 'মারা যাওয়া শোক',
  22: 'পড়াশোনা',
  23: 'আদালত কোর্ট মামলা',
  24: 'চাষ জমি ফসল',
  25: 'ভয় সাহস',
  27: 'মন শান্ত',
  28: 'জন্মদিন দীর্ঘায়ু',
  29: 'বুদ্ধি পড়াশোনা',
  31: 'পৈতা উপবীত',
  32: 'ঘুম রাত',
  33: 'দেশ রাষ্ট্র',
  34: 'একতা ঐক্য',
};

/// One sound of a Bangla word. [skip] is what it costs when the typed word leaves it out.
typedef _Sound = ({String c, double skip});

const _consonants = {
  'ক': 'k', 'খ': 'k', 'গ': 'g', 'ঘ': 'g', 'চ': 'c', 'ছ': 'c', 'জ': 'j', 'ঝ': 'j', 'ট': 't', 'ঠ': 't', 'ড': 'd', 'ঢ': 'd', //
  'ণ': 'n', 'ঞ': 'n', 'ত': 't', 'থ': 't', 'দ': 'd', 'ধ': 'd', 'ন': 'n', 'প': 'p', 'ফ': 'p', 'ব': 'b', 'ভ': 'b', 'ম': 'm',
  'য': 'j', 'র': 'r', 'ল': 'l', 'শ': 's', 'ষ': 's', 'স': 's', 'হ': 'h',
};
const _vowels = {
  'অ': 'o', 'আ': 'a', 'ই': 'i', 'ঈ': 'i', 'উ': 'u', 'ঊ': 'u', 'এ': 'e', 'ও': 'o', //
  'া': 'a', 'ি': 'i', 'ী': 'i', 'ু': 'u', 'ূ': 'u', 'ে': 'e', 'ো': 'o',
};
const _virama = '\u09CD', _nukta = '\u09BC';

/// `O` is the unwritten vowel after a consonant: heard as o, a or nothing.
List<_Sound> _sounds(String word) {
  final out = <_Sound>[];
  void add(String c, [double skip = 1]) {
    // A doubled consonant is one sound, as in the typed word.
    if (out.isNotEmpty && out.last.c == c && !'aeiouO'.contains(c)) return;
    out.add((c: c, skip: skip));
  }

  for (var i = 0; i < word.length; i++) {
    final ch = word[i];
    String at(int n) => n >= 0 && n < word.length ? word[n] : '';
    final joined = at(i - 1) == _virama; // second half of a conjunct
    var base = _consonants[ch];
    if (base != null) {
      if (at(i + 1) == _nukta) {
        i++;
        base = ch == 'য' ? 'y' : 'r'; // য়, ড়, ঢ়
        add(base, ch == 'য' ? 0.5 : 1);
      } else if (joined && ch == 'য') {
        add('y', 0); // য-ফলা
      } else if (joined && ch == 'ব') {
        add('b', out.lastOrNull?.c == 'm' ? 1 : 0); // ব-ফলা
      } else if (joined && ch == 'ষ' && at(i - 2) == 'ক') {
        add('s', 0); // ক্ষ
      } else if (joined && ch == 'ঞ' && at(i - 2) == 'জ') {
        out.removeLast(); // জ্ঞ is said "gg"
        add('g');
      } else {
        add(base, ch == 'হ' ? 0.5 : 1);
      }
      final next = at(i + 1);
      if (next != _virama && !(_vowels.containsKey(next) && 'ািীুূেো'.contains(next)) && !'ৃৈৌ'.contains(next) || next.isEmpty) add('O', 0);
      continue;
    }
    if (_vowels[ch] case final v?) {
      add(v);
      continue;
    }
    switch (ch) {
      case 'ঋ' || 'ৃ':
        add('r');
        add('i');
      case 'ঐ' || 'ৈ':
        add('O', 0);
        add('i');
      case 'ঔ' || 'ৌ':
        add('O', 0);
        add('u', 0.5);
      case 'ং' || 'ঙ':
        add('n');
        add('g', 0);
      case 'ৎ':
        add('t');
      case 'ঁ':
        add('n', 0);
      case _ when ch.compareTo('০') >= 0 && ch.compareTo('৯') <= 0:
        out.add((c: String.fromCharCode(ch.codeUnitAt(0) - 0x09E6 + 0x30), skip: 1));
    }
  }
  return out;
}

/// The typed Latin letters as sounds: aspirates, doubled letters and spelling variants fold together.
String _typedSounds(String word) => word
    .replaceAll('x', 'ks')
    .replaceAll(RegExp(r'jn|gg?y|gn(?=[ay])'), 'g')
    .replaceAll(RegExp('c(?=[eiy])'), 's')
    .replaceAll(RegExp('c(?!h)'), 'k')
    .replaceAllMapped(RegExp('([kgcjtdpbsr])h'), (m) => m[1]!)
    .replaceAll('ee', 'i')
    .replaceAll('oo', 'u')
    .replaceAll('f', 'p')
    .replaceAll('v', 'b')
    .replaceAll('z', 'j')
    .replaceAll('q', 'k')
    .replaceAllMapped(RegExp(r'(\D)\1+'), (m) => m[1]!)
    // After a vowel y can only be য় ("bhoy"); elsewhere it may stand for য too ("yatra", "surya").
    .replaceAll(RegExp('(?<=[aeiou])y'), 'Y');

double _swap(String typed, String sound) {
  if (typed == sound) return 0;
  return switch ('$typed$sound') {
    'oO' || 'aO' => 0,
    'Yy' || 'Yi' || 'yj' || 'jy' || 'yi' || 'iy' || 'ey' || 'wb' || 'wy' || 'wo' || 'wu' => 0,
    'ei' || 'ie' || 'uo' || 'ou' || 'eO' || 'ea' || 'ao' => 0.5,
    _ => 1,
  };
}

/// The least it costs to read [typed] at the start of [word] (or, with [inside], anywhere in it).
double _cost(String typed, List<_Sound> word, {required bool inside}) {
  final n = word.length;
  // row[j]: cost of the letters so far, having used the word up to j.
  var row = List<double>.filled(n + 1, 0);
  for (var j = 1; j <= n; j++) {
    row[j] = inside ? 0 : row[j - 1] + word[j - 1].skip;
  }
  for (var i = 0; i < typed.length; i++) {
    final next = List<double>.filled(n + 1, 0);
    // A vowel said between joined consonants is a lesser slip than an extra consonant.
    final extra = 'ao'.contains(typed[i]) ? 0.5 : 1.0;
    next[0] = row[0] + extra;
    for (var j = 1; j <= n; j++) {
      final s = word[j - 1];
      final best = [row[j - 1] + _swap(typed[i], s.c), row[j] + extra, next[j - 1] + s.skip];
      next[j] = best.reduce((a, b) => a < b ? a : b);
    }
    row = next;
  }
  return row.reduce((a, b) => a < b ? a : b);
}

double _allowed(String typed) => typed.length < 5 ? 0 : (typed.length < 8 ? 0.5 : 1);

bool _heard(String typed, List<List<_Sound>> words, {bool inside = false}) => words.any((w) => _cost(typed, w, inside: inside) <= _allowed(typed));

/// Bangla spellings that sound alike, and characters that can be typed in two ways, become one.
String _fold(String s) => s
    .toLowerCase()
    .replaceAll('\u09DF', 'য')
    .replaceAll('\u09DC', 'ড')
    .replaceAll('\u09DD', 'ঢ')
    .replaceAll('ও৩', 'ও')
    .replaceAll(RegExp('[\u09BC\u200B-\u200D]'), '')
    .replaceAll('ঈ', 'ই')
    .replaceAll('ী', 'ি')
    .replaceAll('ঊ', 'উ')
    .replaceAll('ূ', 'ু')
    .replaceAll('ণ', 'ন')
    .replaceAll(RegExp('[শষ]'), 'স');

final _bangla = RegExp('[\u0980-\u09FF]');
final _gap = RegExp('[^\u0980-\u09FF\u200C\u200D]+');

List<List<_Sound>> _words(String text) => [
      for (final w in {...text.replaceAll('ও৩', 'ও').split(_gap)}) if (w.isNotEmpty) _sounds(w),
    ];

class _Entry {
  _Entry(int no, Rite r)
      : this._(
          [r.title, ?_alsoCalled[no]].join(' '),
          [r.note, r.meaning, for (final v in r.verses) ...[v.text, v.ref]].nonNulls.join(' '),
        );
  _Entry._(String title, String body)
      : title = _fold(title),
        body = _fold(body),
        titleWords = _words(title),
        bodyWords = _words(body);
  final String title, body;
  final List<List<_Sound>> titleWords, bodyWords;

  /// Where a typed word is found: 0 begins a word of the title, 1 is inside one, 2 is in the text; null nowhere.
  int? find(String w) {
    if (w.contains(_bangla)) {
      final f = _fold(w);
      return title.contains(f) ? 0 : (body.contains(f) ? 2 : null);
    }
    final typed = _typedSounds(w);
    if (_heard(typed, titleWords)) return 0;
    if (typed.length >= 3 && _heard(typed, titleWords, inside: true)) return 1;
    return _heard(typed, bodyWords, inside: typed.length >= 5) ? 2 : null;
  }
}

final _entries = [for (final (i, r) in nityakarmaRites.indexed) _Entry(i + 1, r)];

/// The daily mantras that have every word of [query] in their title, mantra or meaning, each
/// with its number. The closest to the title come first.
List<(int, Rite)> searchNityakarma(String query) {
  final words = query.toLowerCase().split(RegExp(r'[\s,.।?!-]+')).where((w) => w.isNotEmpty).toList();
  final ranked = [<(int, Rite)>[], <(int, Rite)>[], <(int, Rite)>[]];
  for (final (i, e) in _entries.indexed) {
    final found = [for (final w in words) e.find(w)];
    if (found.contains(null)) continue;
    ranked[found.nonNulls.fold(0, max)].add((i + 1, nityakarmaRites[i]));
  }
  return [for (final r in ranked) ...r];
}
