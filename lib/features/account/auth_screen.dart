import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shoply/data/datasources/account_database.dart';
import 'package:shoply/shared/widgets/product_card.dart';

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
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 470),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(color: colors.primary, borderRadius: BorderRadius.circular(14)),
                        child: ClipRRect(borderRadius: BorderRadius.circular(14), child: Image.asset('assets/images/shoply_logo.png', width: 42, height: 42, fit: BoxFit.cover)),
                      ),
                      const SizedBox(width: 10),
                      const Text('Shoply', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    height: 164,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(25),
                      gradient: const LinearGradient(colors: [Color(0xFF155C42), Color(0xFF287C54)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                    ),
                    child: Stack(
                      children: [
                        Positioned(right: -35, top: -70, child: Container(width: 190, height: 190, decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0x3329A36B)))),
                        Positioned(right: 18, top: 24, child: Transform.rotate(angle: -0.12, child: ProductImage(imageUrl: 'assets/images/products/p1.jpg', width: 91, height: 111))),
                        Positioned(right: 84, bottom: 17, child: Transform.rotate(angle: 0.10, child: ProductImage(imageUrl: 'assets/images/products/p2.jpg', width: 76, height: 79))),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(18, 18, 166, 18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text('SHOP SMART', style: TextStyle(color: Color(0xFFD8F36A), fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 1.2)),
                              const SizedBox(height: 9),
                              const Text('Выгода начинается с выбора', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 19, height: 1.15)),
                              const SizedBox(height: 7),
                              Text('Сравнивай. Выбирай. Экономь.', style: TextStyle(color: Colors.white.withAlpha(220), fontSize: 11)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(isLogin ? 'С возвращением' : 'Создай аккаунт', style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 4),
                  Text(isLogin ? 'Войди, чтобы открыть свои покупки' : 'Сохраним избранное и список покупок', style: TextStyle(color: colors.onSurfaceVariant)),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SegmentedButton<bool>(
                            segments: const [ButtonSegment(value: true, label: Text('Вход')), ButtonSegment(value: false, label: Text('Регистрация'))],
                            selected: {isLogin},
                            onSelectionChanged: (value) => setState(() { isLogin = value.first; error = ''; }),
                          ),
                          const SizedBox(height: 16),
                          if (!isLogin) ...[
                            TextField(controller: nameController, textInputAction: TextInputAction.next, decoration: const InputDecoration(labelText: 'Имя', prefixIcon: Icon(Icons.person_outline_rounded))),
                            const SizedBox(height: 10),
                          ],
                          TextField(
                            controller: emailController,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.alternate_email_rounded)),
                          ),
                          if (!isLogin) ...[
                            const SizedBox(height: 10),
                            TextField(controller: phoneController, keyboardType: TextInputType.phone, textInputAction: TextInputAction.next, decoration: const InputDecoration(labelText: 'Номер телефона', prefixIcon: Icon(Icons.phone_outlined))),
                          ],
                          const SizedBox(height: 10),
                          TextField(
                            controller: passwordController,
                            obscureText: obscurePassword,
                            textInputAction: isLogin ? TextInputAction.done : TextInputAction.next,
                            decoration: InputDecoration(
                              labelText: 'Пароль',
                              prefixIcon: const Icon(Icons.lock_outline_rounded),
                              suffixIcon: IconButton(onPressed: () => setState(() => obscurePassword = !obscurePassword), icon: Icon(obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined)),
                            ),
                          ),
                          if (!isLogin) ...[
                            const SizedBox(height: 10),
                            TextField(controller: confirmController, obscureText: obscurePassword, decoration: const InputDecoration(labelText: 'Повторите пароль', prefixIcon: Icon(Icons.lock_reset_rounded))),
                          ],
                          if (error.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Text(error, style: TextStyle(color: colors.error)),
                          ],
                          const SizedBox(height: 15),
                          FilledButton.icon(
                            onPressed: processing ? null : _submit,
                            icon: processing ? const SizedBox(width: 17, height: 17, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.arrow_forward_rounded),
                            label: Text(isLogin ? 'Войти в Shoply' : 'Создать аккаунт'),
                          ),
                          const SizedBox(height: 10),
                          const Text('Локальный профиль хранится только на этом устройстве.', textAlign: TextAlign.center, style: TextStyle(fontSize: 11)),
                        ],
                      ),
                    ),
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