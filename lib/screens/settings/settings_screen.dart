import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/theme_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.select<ThemeProvider, bool>((t) => t.isDark);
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
