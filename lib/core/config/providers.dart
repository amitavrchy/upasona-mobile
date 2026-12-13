import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_config.dart';

/// App configuration; override in tests with `appConfigProvider.overrideWithValue(...)`.
final appConfigProvider = Provider<AppConfig>((ref) => AppConfig.current);
