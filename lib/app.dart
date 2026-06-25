import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import 'core/app_theme.dart';
import 'core/l10n/language_provider.dart';
import 'core/router/app_router.dart';
import 'core/sync/sync_service.dart';
import 'generated/l10n/app_localizations.dart';

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(syncServiceProvider);

    final lang   = ref.watch(languageProvider);
    final locale = Locale(lang);
    final base   = AppTheme.lightTheme;

    final themeWithFont = lang == 'ne'
        ? base.copyWith(
            textTheme: GoogleFonts.notoSansDevanagariTextTheme(base.textTheme),
            primaryTextTheme:
                GoogleFonts.notoSansDevanagariTextTheme(base.primaryTextTheme),
          )
        : base.copyWith(
            textTheme: GoogleFonts.nunitoTextTheme(base.textTheme),
            primaryTextTheme: GoogleFonts.nunitoTextTheme(base.primaryTextTheme),
          );

    return MaterialApp.router(
      onGenerateTitle: (ctx) => AppLocalizations.of(ctx).appName,
      theme: themeWithFont,
      debugShowCheckedModeBanner: false,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: ref.watch(appRouterProvider),
    );
  }
}
