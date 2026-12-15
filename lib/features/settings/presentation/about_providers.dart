import 'package:flutter/services.dart';
import 'package:nurani/features/settings/data/audio_storage_cleaner.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'about_providers.g.dart';

@Riverpod(keepAlive: true)
AudioStorageCleaner audioStorageCleaner(Ref ref) => AudioStorageCleaner();

@Riverpod(keepAlive: true)
Future<String> appVersionLabel(Ref ref) async {
  try {
    final info = await PackageInfo.fromPlatform();
    return '${info.version} (${info.buildNumber})';
  } on MissingPluginException {
    return '1.0.0 (1)';
  } catch (_) {
    return '1.0.0 (1)';
  }
}
