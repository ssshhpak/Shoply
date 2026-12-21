import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:price_compare/core/providers/app_providers.dart';
import 'package:price_compare/core/router/app_router.dart';
import 'package:go_router/go_router.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeModeProvider);
    final currency = ref.watch(currencyProvider);
    return AppShell(index: 4, child: SafeArea(child: ListView(padding: const EdgeInsets.all(16), children:[
      Text('Настройки', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
      const SizedBox(height: 20),
      const Text('Тема', style: TextStyle(fontWeight: FontWeight.w700)),
      const SizedBox(height: 8),
      SegmentedButton<ThemeMode>(segments: const [ButtonSegment(value: ThemeMode.system,label: Text('Система')),ButtonSegment(value: ThemeMode.light,label: Text('Светлая')),ButtonSegment(value: ThemeMode.dark,label: Text('Тёмная'))], selected: {theme}, onSelectionChanged: (v) => ref.read(themeModeProvider.notifier).set(v.first)),
      const SizedBox(height: 20),
      const Text('Валюта', style: TextStyle(fontWeight: FontWeight.w700)),
      const SizedBox(height: 8),
      SegmentedButton<String>(segments: const [ButtonSegment(value:'₸',label: Text('₸')),ButtonSegment(value:'₽',label: Text('₽')),ButtonSegment(value:'\$',label: Text('\$'))], selected: {currency}, onSelectionChanged: (v) => ref.read(currencyProvider.notifier).set(v.first)),
      const Divider(height: 32),
      ListTile(leading: const Icon(Icons.account_circle_outlined), title: const Text('Аккаунт'), subtitle: const Text('Локальный профиль'), trailing: const Icon(Icons.chevron_right), onTap: () => context.push('/account')),
      ListTile(leading: const Icon(Icons.history), title: const Text('Очистить историю поиска'), onTap: () async { await ref.read(searchHistoryProvider.notifier).clear(); if(context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('История очищена'))); }),
      const ListTile(leading: Icon(Icons.info_outline), title: Text('О приложении'), subtitle: Text('PriceCompare • учебный офлайн-проект')),
    ])));
  }
}
