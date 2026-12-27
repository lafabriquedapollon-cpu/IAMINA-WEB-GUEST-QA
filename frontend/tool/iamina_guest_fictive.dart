import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;
import 'package:amina/core/theme/amina_visual_language.dart';
import 'package:amina/core/theme/app_theme.dart';
import 'package:amina/features/navigation/d2_guest_entry.dart';
import 'package:amina/features/navigation/fictive_demo_screen.dart';
import 'package:amina/l10n/app_localizations.dart';

class BrowserDemoStore implements DemoStore {
  @override
  String? read() => web.window.localStorage.getItem(demoKey);
  @override
  void write(String? value) {
    if (value == null) {
      web.window.localStorage.removeItem(demoKey);
    } else {
      web.window.localStorage.setItem(demoKey, value);
    }
  }
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MaterialApp(
    title: 'IAMINA - QA fictive',
    theme: AminaVisualLanguage.harmonize(AminaTheme.light),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    debugShowCheckedModeBanner: false,
    home: D2GuestEntry(
      demoAction: Builder(builder: (ctx) => OutlinedButton(
        key: const Key('qa-demo-open'),
        onPressed: () => Navigator.of(ctx).push(MaterialPageRoute<void>(
          builder: (_) => FictiveDemoScreen(store: BrowserDemoStore()),
        )),
        child: const Text('Ouvrir la demo fictive non clinique'),
      )),
    ),
  ));
}
