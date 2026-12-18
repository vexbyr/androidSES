import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/theme_provider.dart';
import 'router/app_router.dart';
import 'utils/constants.dart';

class NarxozStoreApp extends StatelessWidget {
  const NarxozStoreApp({super.key});

  @override
  Widget build(BuildContext context) {
    final mode = context.select<ThemeProvider, ThemeMode>((t) => t.mode);
    return MaterialApp.router(
      title: 'Narxoz Store',
      theme: ThemeData(colorSchemeSeed: kBrandColor, useMaterial3: true),
      darkTheme: ThemeData(
        colorSchemeSeed: kBrandColor,
        brightness: Brightness.dark,
        useMaterial3: true,
      ),
      themeMode: mode,
      routerConfig: appRouter,
    );
  }
}
