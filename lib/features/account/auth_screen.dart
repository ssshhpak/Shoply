import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:price_compare/data/datasources/account_database.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool isLogin = true;
  bool obscurePassword = true;
  bool processing = false;
  String error = '';

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmController = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmController.dispose();
    super.dispose();
  }

  String _passwordHash(String value) =>
      sha256.convert(utf8.encode('price_compare:$value')).toString();

  Future<void> _submit() async {
    setState(() {
      processing = true;
      error = '';
    });

    final email = emailController.text.trim().toLowerCase();
    final password = passwordController.text;
    final box = Hive.box('settings');

    if (email.isEmpty || !email.contains('@') || password.length < 6) {
      setState(() {
        processing = false;
        error = 'Введите корректный email и пароль не короче 6 символов.';
      });
      return;
    }

    if (isLogin) {
      Map<String, Object?>? account;
      try {
        account = await AccountDatabase.findAccount(email).timeout(const Duration(seconds: 5));
      } catch (e) {
        if (!mounted) return;
        setState(() {
          processing = false;
          error = 'База данных недоступна: ${e.toString()}';
        });
        return;
      }
      if (account == null || account['password_hash'] != _passwordHash(password)) {
        setState(() {
          processing = false;
          error = 'Неверный email или пароль.';
        });
        return;
      }
    } else {
      if (nameController.text.trim().isEmpty) {
        setState(() {
          processing = false;
          error = 'Введите имя.';
        });
        return;
      }
      final phone = phoneController.text.trim();
      if (phone.length < 10) {
        setState(() {
          processing = false;
          error = 'Введите номер телефона.';
        });
        return;
      }
      if (password != confirmController.text) {
        setState(() {
          processing = false;
          error = 'Пароли не совпадают.';
        });
        return;
      }
      try {
        await AccountDatabase.createAccount(
          name: nameController.text.trim(),
          email: email,
          phone: phone,
          passwordHash: _passwordHash(password),
        ).timeout(const Duration(seconds: 5));
      } catch (e) {
        if (!mounted) return;
        setState(() {
          processing = false;
          error = 'Не удалось сохранить аккаунт: ${e.toString()}';
        });
        return;
      }
      await box.put('accountName', nameController.text.trim());
      await box.put('accountEmail', email);
      await box.put('accountPhone', phone);
    }

    Map<String, Object?>? account;
    try {
      account = await AccountDatabase.findAccount(email).timeout(const Duration(seconds: 5));
    } catch (e) {
      if (!mounted) return;
      setState(() {
        processing = false;
        error = 'Не удалось открыть профиль: ${e.toString()}';
      });
      return;
    }
    if (account != null) {
      await box.put('accountName', account['name'] as String);
      await box.put('accountEmail', account['email'] as String);
      await box.put('accountPhone', account['phone'] as String);
    }
    await box.put('loggedIn', true);
    if (!mounted) return;
    setState(() => processing = false);
    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.compare_arrows_rounded, size: 72),
                  const SizedBox(height: 12),
                  Text(
                    'PriceCompare',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isLogin ? 'Войдите в локальный аккаунт' : 'Создайте локальный аккаунт',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(value: true, label: Text('Вход')),
                      ButtonSegment(value: false, label: Text('Регистрация')),
                    ],
                    selected: {isLogin},
                    onSelectionChanged: (value) => setState(() {
                      isLogin = value.first;
                      error = '';
                    }),
                  ),
                  const SizedBox(height: 20),
                  if (!isLogin) ...[
                    TextField(controller: nameController, textInputAction: TextInputAction.next, decoration: const InputDecoration(labelText: 'Имя')),
                    const SizedBox(height: 12),
                  ],
                  TextField(controller: emailController, keyboardType: TextInputType.emailAddress, textInputAction: TextInputAction.next, decoration: const InputDecoration(labelText: 'Email')),
                  const SizedBox(height: 12),
                  if (!isLogin) ...[
                    TextField(controller: phoneController, keyboardType: TextInputType.phone, textInputAction: TextInputAction.next, decoration: const InputDecoration(labelText: 'Номер телефона')),
                    const SizedBox(height: 12),
                  ],
                  TextField(
                    controller: passwordController,
                    obscureText: obscurePassword,
                    textInputAction: isLogin ? TextInputAction.done : TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: 'Пароль',
                      suffixIcon: IconButton(onPressed: () => setState(() => obscurePassword = !obscurePassword), icon: Icon(obscurePassword ? Icons.visibility_off : Icons.visibility)),
                    ),
                  ),
                  if (!isLogin) ...[
                    const SizedBox(height: 12),
                    TextField(controller: confirmController, obscureText: obscurePassword, decoration: const InputDecoration(labelText: 'Повторите пароль')),
                  ],
                  if (error.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(error, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                  ],
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: processing ? null : _submit,
                    child: Padding(padding: const EdgeInsets.all(14), child: processing ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2)) : Text(isLogin ? 'Войти' : 'Зарегистрироваться')),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Учебная локальная авторизация. Данные аккаунта не отправляются на сервер.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
