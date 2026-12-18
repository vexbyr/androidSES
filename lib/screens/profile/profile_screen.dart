import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';
import '../../providers/theme_provider.dart';
import '../../utils/constants.dart';

/// Профиль: аккаунт, мои заказы, тема, о приложении.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _showAbout(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'Narxoz Store',
      applicationVersion: 'Версия $kAppVersion',
      applicationLegalese: 'Мерч и услуги университета Нархоз',
      children: [
        const SizedBox(height: 16),
        const Text('Исходный код:'),
        const SelectableText(kRepoUrl),
        const SizedBox(height: 8),
        TextButton.icon(
          icon: const Icon(Icons.copy_rounded),
          label: const Text('Скопировать ссылку'),
          onPressed: () =>
              Clipboard.setData(const ClipboardData(text: kRepoUrl)),
        ),
        const Text('Фото: Unsplash (Unsplash License)'),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.select<ThemeProvider, bool>((t) => t.isDark);
    final ordersCount = context.select<OrderProvider, int>(
      (o) => o.orders.length,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Профиль')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          const _AccountCard(),
          const SizedBox(height: 16),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.receipt_long_outlined),
                  title: const Text('Мои заказы'),
                  subtitle: Text(
                    ordersCount == 0 ? 'Пока нет' : 'Всего: $ordersCount',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/orders'),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                SwitchListTile(
                  secondary: const Icon(Icons.dark_mode_outlined),
                  title: const Text('Тёмная тема'),
                  subtitle: const Text('Запоминается после перезапуска'),
                  value: isDark,
                  onChanged: (value) =>
                      context.read<ThemeProvider>().setDark(value),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                ListTile(
                  leading: const Icon(Icons.info_outline_rounded),
                  title: const Text('О приложении'),
                  subtitle: const Text('Версия $kAppVersion'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _showAbout(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Аватар с инициалами и email, либо приглашение войти.
class _AccountCard extends StatelessWidget {
  const _AccountCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final auth = context.watch<AuthProvider>();
    final email = auth.email;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: theme.colorScheme.primary,
              foregroundColor: theme.colorScheme.onPrimary,
              child: email == null
                  ? const Icon(Icons.person_rounded, size: 30)
                  : Text(
                      initials(email),
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: theme.colorScheme.onPrimary,
                      ),
                    ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    email ?? 'Гость',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium,
                  ),
                  Text(
                    email == null ? 'Войдите, чтобы видеть имя' : 'Вы вошли',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            email == null
                ? FilledButton(
                    onPressed: () => context.push('/login'),
                    child: const Text('Войти'),
                  )
                : OutlinedButton(
                    onPressed: () => context.read<AuthProvider>().signOut(),
                    child: const Text('Выйти'),
                  ),
          ],
        ),
      ),
    );
  }
}

/// «aigerim.k@narxoz.kz» → «AK». Берём часть до @ и делим по точке/подчёркиванию.
String initials(String email) {
  final name = email.split('@').first;
  final parts = name
      .split(RegExp(r'[._\-]+'))
      .where((p) => p.isNotEmpty)
      .toList();
  if (parts.isEmpty) return '?';
  if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
  return (parts[0][0] + parts[1][0]).toUpperCase();
}
