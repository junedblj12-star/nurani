import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nurani/app/app.dart';
import 'package:nurani/app/router.dart';
import 'package:nurani/features/settings/presentation/preferences_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        enableFirstRunOnboardingProvider.overrideWithValue(true),
        enableLaunchMotionProvider.overrideWithValue(true),
      ],
      child: const NuraniApp(),
    ),
  );
}
