import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.select<ThemeProvider, bool>((t) => t.isDark);
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Настройки')),
      body: SafeArea(
        child: ListView(
          children: [
            SwitchListTile(
              secondary: const Icon(Icons.dark_mode_outlined),
              title: const Text('Тёмная тема'),
              subtitle: const Text('Запоминается после перезапуска'),
              value: isDark,
              onChanged: (value) =>
                  context.read<ThemeProvider>().setDark(value),
            ),
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: Text(auth.isLoggedIn ? (auth.email ?? '') : 'Аккаунт'),
              subtitle: Text(
                auth.isLoggedIn ? 'Вы вошли' : 'Вы не вошли в аккаунт',
              ),
              trailing: auth.isLoggedIn
                  ? TextButton(
                      onPressed: () => context.read<AuthProvider>().signOut(),
                      child: const Text('Выйти'),
                    )
                  : FilledButton.tonal(
                      onPressed: () => context.push('/login'),
                      child: const Text('Войти'),
                    ),
            ),
            const ListTile(
              leading: Icon(Icons.info_outline),
              title: Text('Narxoz Store'),
              subtitle: Text('Мерч и услуги университета Нархоз'),
            ),
          ],
        ),
      ),
    );
  }
}
