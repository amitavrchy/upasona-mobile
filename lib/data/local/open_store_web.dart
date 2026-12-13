import 'local_store.dart';

/// Web builds keep sync data in memory (the PWA is the persistent web client).
Future<LocalStore> openLocalStore() async => MemoryLocalStore();
