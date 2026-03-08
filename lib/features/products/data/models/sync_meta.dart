import 'package:isar/isar.dart';

part 'sync_meta.g.dart';

@collection
class SyncMeta {
  SyncMeta();

  Id id = 1; // singleton row

  late DateTime lastSyncAt;
}
