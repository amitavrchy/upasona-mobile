import 'media_cache.dart';
import 'response_cache.dart';

/// Web builds keep saved data in memory (the PWA is the persistent web client).
Future<ResponseCache> openResponseCache() async => MemoryResponseCache();
Future<MediaCache> openMediaCache() async => MemoryMediaCache();
