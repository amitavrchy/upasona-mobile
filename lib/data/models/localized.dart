/// Localized content `{ bn, en?, hi?, sa? }` (bn is always present).
class LocalizedText {
  const LocalizedText(this.values);

  final Map<String, String> values;

  static LocalizedText? maybe(Object? json) => json == null ? null : LocalizedText.fromJson(json);

  factory LocalizedText.fromJson(Object? json) {
    if (json is String) return LocalizedText({'bn': json});
    final m = (json as Map?) ?? const {};
    return LocalizedText({for (final e in m.entries) if (e.value is String && (e.value as String).isNotEmpty) '${e.key}': e.value as String});
  }

  /// The text in [locale], falling back to English then Bangla.
  String pick(String locale) => values[locale] ?? values['en'] ?? values['bn'] ?? values.values.firstOrNull ?? '';

  Map<String, String> toJson() => values;
}
