import 'dart:convert';

/// A saved server answer and when it was fetched.
typedef SavedResponse = ({Object? data, DateTime at});

/// The last good answer of each GET, shown again when there is no internet.
///
/// Entries belong to a scope (organisation + signed in or not), so one organisation's or a
/// guest's copy is never shown to another; everything is dropped on sign-out.
abstract class ResponseCache {
  int _generation = 0;

  /// Changes on every [clear]: an answer asked for before a sign-out is not saved after it.
  int get generation => _generation;

  Future<SavedResponse?> read(String key);

  /// Saves [data] unless the cache was cleared since [generation]. Encodes before the first
  /// await, so callers may change [data] afterwards.
  Future<void> write(String key, Object? data, {required int generation});
  Future<void> remove(String key);

  Future<void> clear() {
    _generation++;
    return wipe();
  }

  /// Delete every entry (called by [clear]).
  Future<void> wipe();
}

/// In-memory cache (tests, web and as a fallback when the database cannot open).
class MemoryResponseCache extends ResponseCache {
  final entries = <String, ({String json, DateTime at})>{};

  @override
  Future<SavedResponse?> read(String key) async {
    final e = entries[key];
    return e == null ? null : (data: jsonDecode(e.json), at: e.at);
  }

  @override
  Future<void> write(String key, Object? data, {required int generation}) async {
    if (generation != this.generation) return;
    entries[key] = (json: jsonEncode(data), at: DateTime.now());
  }

  @override
  Future<void> remove(String key) async => entries.remove(key);
  @override
  Future<void> wipe() async => entries.clear();
}

/// Reads that are never saved: they have their own copy, are for one use only, or are private
/// (the encrypted journal, account exports, other people's details in the staff pages).
bool canSaveResponse(String path) {
  if (path == '/admin/rbac/me') return true;
  if (const {'/sync', '/me', '/tenant', '/settings', '/health'}.contains(path)) return false;
  return !const ['/admin/', '/tenants/', '/me/exports', '/kids/gate/', '/ashtanga/journal', '/names/shared/'].any(path.startsWith);
}

final _dateTime = RegExp(r'^\d{4}-\d{2}-\d{2}T');

/// The key of a GET. Queries are sorted; exact times count by their day and positions by about
/// a kilometre, so asking again a little later or a few steps away still finds the copy.
String responseKey({required String scope, required String locale, required String path, Map<String, dynamic>? query, String? savedAs}) {
  String norm(String k, Object? v) {
    if (v is num && (k == 'lat' || k == 'lng')) return v.toStringAsFixed(2);
    final s = '$v';
    return _dateTime.hasMatch(s) ? s.substring(0, 10) : s;
  }

  final q = savedAs ??
      ([for (final e in (query ?? const <String, dynamic>{}).entries) '${Uri.encodeQueryComponent(e.key)}=${Uri.encodeQueryComponent(norm(e.key, e.value))}']..sort()).join('&');
  return '$scope|$locale|$path?$q';
}
