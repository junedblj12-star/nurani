import 'dart:io';

import 'package:nurani/core/db/quran_database.dart';
import 'package:nurani/core/db/quran_db_asset_copier.dart';
import 'package:nurani/core/db/user_database.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'database_providers.g.dart';

@Riverpod(keepAlive: true)
QuranDbAssetCopier quranDbAssetCopier(Ref ref) {
  return QuranDbAssetCopier();
}

@Riverpod(keepAlive: true)
Future<QuranDatabase> quranDatabase(Ref ref) async {
  final copier = ref.watch(quranDbAssetCopierProvider);
  final result = await copier.ensureCopied();
  final db = QuranDatabase.openFile(result.file);
  ref.onDispose(db.close);
  return db;
}

@Riverpod(keepAlive: true)
Future<UserDatabase> userDatabase(Ref ref) async {
  final dir = await getApplicationSupportDirectory();
  final dbDir = Directory(p.join(dir.path, 'databases'));
  if (!await dbDir.exists()) {
    await dbDir.create(recursive: true);
  }
  final dbFile = File(p.join(dbDir.path, 'user.db'));
  final db = UserDatabase.openFile(dbFile);
  ref.onDispose(db.close);
  return db;
}
