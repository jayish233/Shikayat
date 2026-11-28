import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/l10n/app_localizations.dart';
import 'core/router/app_router.dart';
import 'core/theme/sh_theme.dart';
import 'features/onboarding/controller/settings_controller.dart';
import 'services/supabase_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LucideIcons.forceCompileTimeTreeShaking();
  final ready = await initSupabase();
  runApp(ProviderScope(
    overrides: [supabaseReadyProvider.overrideWithValue(ready)],
    child: const ShikayatApp(),
  ));
}

class ShikayatApp extends ConsumerWidget {
  const ShikayatApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    return settings.when(
      loading: () => MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(body: Center(child: Text('Shikayat', style: ShText.h1.copyWith(color: ShColors.primary)))),
      ),
      error: (error, _) => MaterialApp(home: Scaffold(body: Center(child: Text('$error')))),
      data: (value) {
        final router = ref.watch(routerProvider);
        return MaterialApp.router(
          debugShowCheckedModeBanner: false,
          title: 'Shikayat',
          theme: shTheme(value.locale),
          locale: Locale(value.locale),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          routerConfig: router,
          // Phone-first UI: in a wide browser window (judges open the web build), keep a
          // phone-width column instead of stretching cards across the screen. No-op on phones.
          builder: (context, child) => ColoredBox(
            color: ShColors.muted,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: child,
              ),
            ),
          ),
        );
      },
    );
  }
}
