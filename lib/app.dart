import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import 'core/app_theme.dart';
import 'core/router/app_router.dart';
import 'core/sync/sync_service.dart';

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(syncServiceProvider);

    final base = AppTheme.lightTheme;
    final nunitoTheme = base.copyWith(
      textTheme: GoogleFonts.nunitoTextTheme(base.textTheme),
      primaryTextTheme: GoogleFonts.nunitoTextTheme(base.primaryTextTheme),
    );

    return MaterialApp.router(
      title: 'Hariya Vidyalaya',
      theme: nunitoTheme,
      debugShowCheckedModeBanner: false,
      routerConfig: ref.watch(appRouterProvider),
    );
  }
}
