import 'package:material_ui/material_ui.dart';

import '../../app/app.dart';
import '../../data/api_exception.dart';

/// User-facing message for any error (API message, offline, or generic).
String errorMessage(BuildContext context, Object error) {
  if (error is ApiException) return error.isNetwork ? context.l10n.errorOffline : error.message;
  return context.l10n.errorGeneric;
}
