import 'package:flutter/foundation.dart';

/// Whether the server can be reached, as seen by the API calls themselves (a phone can be
/// "connected" with no internet, so the radio's own state is not used).
class Connection extends ChangeNotifier {
  Connection({DateTime Function()? now}) : _now = now ?? DateTime.now;
  final DateTime Function() _now;

  bool _offline = false;
  DateTime? _since, _trouble, _lastOnline;

  bool get offline => _offline;

  /// When the current offline spell began; data loaded after this may be a saved copy.
  DateTime? get since => _since;

  /// When the server last answered (kept across restarts by the app shell).
  DateTime? get lastOnline => _lastOnline;
  void restoreLastOnline(DateTime? at) => _lastOnline ??= at;

  /// Set by the app shell: asks the server right away whether it is there.
  VoidCallback? onCheck;

  /// Set by the app shell: remembers [lastOnline] across restarts.
  ValueChanged<DateTime>? onReached;

  /// A call could not reach the server at all.
  void lost() {
    if (_offline) return;
    _offline = true;
    _since = _trouble ?? _now();
    notifyListeners();
  }

  /// The server answered.
  void reached() {
    final at = _lastOnline = _now();
    onReached?.call(at);
    if (!_offline) return;
    _offline = false;
    _trouble = null;
    notifyListeners();
  }

  /// Something looked wrong (a gateway error, an answer that never came) but it may be one
  /// endpoint only: find out before telling anyone.
  void check() {
    _trouble ??= _now();
    onCheck?.call();
  }

  /// A check found the server well.
  void cleared() => _trouble = null;
}
