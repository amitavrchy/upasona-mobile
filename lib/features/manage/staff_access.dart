import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/tenant/tenant.dart';
import '../../data/providers.dart';
import '../auth/auth_controller.dart';

/// What a staff member (moderator, editor, admin) may do here, from `GET /admin/rbac/me`:
/// module name to its allowed actions. Empty for everyone else.
final staffPermissionsProvider = FutureProvider<Map<String, Set<String>>>((ref) async {
  final auth = ref.watch(authProvider);
  if (auth is! SignedIn || auth.me.role == 'user') return const {};
  try {
    final j = await ref.read(apiClientProvider).get<Map<String, dynamic>>('/admin/rbac/me');
    final p = (j['permissions'] as Map?)?.cast<String, dynamic>() ?? const {};
    return {for (final e in p.entries) e.key: {for (final a in (e.value as List? ?? const [])) '$a'}};
  } catch (_) {
    // Offline, or the role was turned off in this organisation: show nothing extra.
    return const {};
  }
});

/// The person may message people from this app (the organisation allows it and their role may).
final canMessageProvider = Provider<bool>((ref) {
  if (!ref.watch(featureOnProvider)('messaging')) return false;
  final p = ref.watch(staffPermissionsProvider).value ?? const {};
  return p['messaging']?.contains('read') ?? false;
});

/// The person may check payments people reported (donations, membership dues) against the statement.
final canReviewPaymentsProvider = Provider<bool>((ref) {
  final on = ref.watch(featureOnProvider);
  if (!on('donations') && !on('membership')) return false;
  final p = ref.watch(staffPermissionsProvider).value ?? const {};
  return p['payments']?.contains('review') ?? false;
});
