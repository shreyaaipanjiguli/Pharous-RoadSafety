import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import 'locale_controller.dart';
import '../../services/auth_service.dart';

class LanguageSelector extends StatelessWidget {
  const LanguageSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return PopupMenuButton<String>(
      tooltip: l10n.language,
      icon: const Icon(Icons.translate, color: Colors.cyanAccent),
      onSelected: (code) async {
        try {
          await LocaleController.setLanguageCode(code);

          if (AuthService.isLoggedIn) {
            await AuthService.updatePreferredLanguage(code);
          }
        } catch (error) {
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${l10n.error}: $error')),
          );
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(value: 'en', child: Text(l10n.english)),
        PopupMenuItem(value: 'kn', child: Text(l10n.kannada)),
        PopupMenuItem(value: 'hi', child: Text(l10n.hindi)),
      ],
    );
  }
}
