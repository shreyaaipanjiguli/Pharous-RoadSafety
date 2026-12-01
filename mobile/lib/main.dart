import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'l10n/generated/app_localizations.dart';
import 'core/localization/locale_controller.dart';
import 'screens/portal_gate_screen.dart';
import 'services/auth_service.dart';
import 'theme/pharos_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kIsWeb) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } else if (defaultTargetPlatform == TargetPlatform.android) {
    await Firebase.initializeApp();
  }

  await LocaleController.load();
  await AuthService.restoreSession();

  runApp(const PharosApp());
}

class PharosApp extends StatelessWidget {
  const PharosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: PharosTheme.themeMode,
      builder: (context, mode, child) {
        return ValueListenableBuilder<Locale>(
          valueListenable: LocaleController.localeNotifier,
          builder: (context, locale, child) {
            return MaterialApp(
              title: 'Pharos',
              debugShowCheckedModeBanner: false,
              themeMode: mode,
              theme: PharosTheme.light,
              darkTheme: PharosTheme.dark,
              locale: locale,
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              home: const PortalGate(),
            );
          },
        );
      },
    );
  }
}
