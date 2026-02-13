import 'dart:ui' as ui;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

class InfinityBrandsApp extends ConsumerWidget {
  const InfinityBrandsApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final theme = AppTheme.theme;

    return MaterialApp.router(
      title: 'CUPRA',
      debugShowCheckedModeBanner: false,
      theme: theme,
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: const Locale('en'),
      routerConfig: router,
      builder: (context, child) {
        return Directionality(
          textDirection: ui.TextDirection.ltr,
          child: child!,
        );
      },
    );
  }
}
