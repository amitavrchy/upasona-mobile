import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/config/providers.dart';
import '../core/settings/settings.dart';
import '../core/tenant/tenant.dart';
import 'api_client.dart';
import 'cache/connection.dart';
import 'cache/response_cache.dart';
import 'token_store.dart';

/// Token storage; the app overrides this with secure storage at startup.
final tokenStoreProvider = Provider<TokenStore>((ref) => MemoryTokenStore());

/// A plain settable value (Riverpod 3 replacement for StateProvider).
class ValueNotifierOf<T> extends Notifier<T> {
  ValueNotifierOf(this._initial);
  final T _initial;

  @override
  T build() => _initial;

  void set(T value) => state = value;
}

/// UI language sent as Accept-Language (kept in step by the i18n layer).
final apiLocaleProvider = Provider<String>((ref) => ref.watch(settingsProvider).languageCode);

/// IANA timezone sent as X-Timezone once known (null = server uses the profile's timezone).
final apiTimezoneProvider = Provider<String?>((ref) => ref.watch(settingsProvider).timezone);

/// Bumped when the server rejects the refresh token, so auth state can react.
final sessionEndedProvider = NotifierProvider<ValueNotifierOf<int>, int>(() => ValueNotifierOf(0));

/// Saved server answers for offline use; main() overrides this with the one on disk.
final responseCacheProvider = Provider<ResponseCache>((ref) => MemoryResponseCache());

/// Whether the server can be reached; the app shell shows it and refreshes when it is back.
final connectionProvider = Provider<Connection>((ref) {
  final c = Connection();
  ref.onDispose(c.dispose);
  return c;
});

final apiClientProvider = Provider<ApiClient>((ref) {
  final config = ref.watch(appConfigProvider);
  return ApiClient(
    baseUrl: config.apiBaseUrl,
    tokens: ref.watch(tokenStoreProvider),
    locale: () => ref.read(apiLocaleProvider),
    timezone: () => ref.read(apiTimezoneProvider),
    tenant: () => ref.read(tenantCodeProvider),
    cache: ref.watch(responseCacheProvider),
    connection: ref.watch(connectionProvider),
    onSessionEnded: () {
      final n = ref.read(sessionEndedProvider.notifier);
      n.set(ref.read(sessionEndedProvider) + 1);
    },
  );
});
