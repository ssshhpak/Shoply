import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:price_compare/core/providers/app_providers.dart';
import 'package:price_compare/core/router/app_router.dart';
import 'package:price_compare/core/theme/app_theme.dart';

class PriceCompareApp extends ConsumerWidget {
  const PriceCompareApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Shoply',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ref.watch(themeModeProvider),
      routerConfig: appRouter,
    );
  }
}
