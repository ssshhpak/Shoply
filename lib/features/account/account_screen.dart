import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:price_compare/data/datasources/account_database.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});
  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  bool editing = false;
  String _passwordHash(String value) =>
      sha256.convert(utf8.encode('price_compare:$value')).toString();

  @override
  void initState() {
    super.initState();
    final box = Hive.box('settings');
    nameController.text = box.get('accountName', defaultValue: '') as String;
    emailController.text = box.get('accountEmail', defaultValue: '') as String;
    phoneController.text = box.get('accountPhone', defaultValue: '') as String;
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  Future<void> save() async {
    final name = nameController.text.trim();
    final email = emailController.text.trim().toLowerCase();
    final phone = phoneController.text.trim();
    await AccountDatabase.updateAccount(email: email, name: name, phone: phone);
    final box = Hive.box('settings');
    await box.put('accountName', name);
    await box.put('accountEmail', email);
    await box.put('accountPhone', phone);
    setState(() => editing = false);
  }

  Future<void> logout() async {
    final box = Hive.box('settings');
    await box.put('loggedIn', false);
    if (!mounted) return;
    context.go('/auth');
  }

  Future<void> _changeEmail() async {
    final currentEmail = emailController.text.trim().toLowerCase();
    final newEmailController = TextEditingController();
    final passwordController = TextEditingController();
    final confirmed = await showDialog<bool>(context: context, builder: (dialogContext) => AlertDialog(
      title: const Text('Сменить почту'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: newEmailController, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Новая почта')),
        const SizedBox(height: 12),
        TextField(controller: passwordController, obscureText: true, decoration: const InputDecoration(labelText: 'Текущий пароль')),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Отмена')),
        FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Сохранить')),
      ],
    ));
    if (confirmed != true) return;
    final account = await AccountDatabase.findAccount(currentEmail);
    final newEmail = newEmailController.text.trim().toLowerCase();
    if (!newEmail.contains('@') || account?['password_hash'] != _passwordHash(passwordController.text)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Проверьте почту и пароль')));
      return;
    }
    final changed = await AccountDatabase.changeEmail(currentEmail: currentEmail, newEmail: newEmail);
    if (!changed) return;
    await Hive.box('settings').put('accountEmail', newEmail);
    setState(() => emailController.text = newEmail);
  }

  Future<void> _changePassword() async {
    final currentPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmed = await showDialog<bool>(context: context, builder: (dialogContext) => AlertDialog(
      title: const Text('Сменить пароль'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: currentPasswordController, obscureText: true, decoration: const InputDecoration(labelText: 'Текущий пароль')),
        const SizedBox(height: 12),
        TextField(controller: newPasswordController, obscureText: true, decoration: const InputDecoration(labelText: 'Новый пароль')),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Отмена')),
        FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Сохранить')),
      ],
    ));
    if (confirmed != true) return;
    final email = emailController.text.trim().toLowerCase();
    final account = await AccountDatabase.findAccount(email);
    if (account?['password_hash'] != _passwordHash(currentPasswordController.text) || newPasswordController.text.length < 6) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Пароль неверный или новый короче 6 символов')));
      return;
    }
    await AccountDatabase.changePassword(email: email, passwordHash: _passwordHash(newPasswordController.text));
  }

  Future<void> _deleteProfile() async {
    final confirmed = await showDialog<bool>(context: context, builder: (dialogContext) => AlertDialog(
      title: const Text('Удалить аккаунт?'),
      content: const Text('Локальный профиль будет удалён с устройства.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Отмена')),
        FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Удалить')),
      ],
    ));
    if (confirmed != true) return;
    final email = (Hive.box('settings').get('accountEmail', defaultValue: '') as String).toLowerCase();
    await AccountDatabase.deleteAccount(email);
    await Hive.box('settings').clear();
    if (!mounted) return;
    context.go('/auth');
  }

  @override
  Widget build(BuildContext context) {
    final hasAccount = nameController.text.isNotEmpty || emailController.text.isNotEmpty;
    return Scaffold(
      appBar: AppBar(title: const Text('Аккаунт')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        const CircleAvatar(radius: 42, child: Icon(Icons.person, size: 42)),
        const SizedBox(height: 16),
        Text(hasAccount ? (nameController.text.isEmpty ? 'Локальный профиль' : nameController.text) : 'Локальный аккаунт', textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8),
        const Text('Аккаунт хранится в локальной базе SQLite на этом устройстве. Firebase и облачная авторизация не используются.', textAlign: TextAlign.center),
        const SizedBox(height: 24),
        if (editing || !hasAccount) ...[
          TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Имя')),
          const SizedBox(height: 12),
          TextField(controller: emailController, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email')),
          const SizedBox(height: 12),
          TextField(controller: phoneController, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Номер телефона')),
          const SizedBox(height: 16),
          FilledButton(onPressed: save, child: const Text('Сохранить профиль')),
        ] else ...[
          ListTile(leading: const Icon(Icons.email_outlined), title: const Text('Email'), subtitle: Text(emailController.text.isEmpty ? 'Не указан' : emailController.text)),
          ListTile(leading: const Icon(Icons.phone_outlined), title: const Text('Телефон'), subtitle: Text(phoneController.text.isEmpty ? 'Не указан' : phoneController.text)),
          FilledButton(onPressed: () => setState(() => editing = true), child: const Text('Редактировать')),
          const SizedBox(height: 8),
          OutlinedButton(onPressed: _changeEmail, child: const Text('Сменить почту')),
          const SizedBox(height: 8),
          OutlinedButton(onPressed: _changePassword, child: const Text('Сменить пароль')),
          const SizedBox(height: 8),
          FilledButton(onPressed: logout, child: const Text('Выйти из аккаунта')),
          const SizedBox(height: 8),
          TextButton(onPressed: _deleteProfile, child: const Text('Удалить локальный профиль')),
        ],
      ]),
    );
  }
}
