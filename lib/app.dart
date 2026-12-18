import 'package:flutter/material.dart';

import 'router/app_router.dart';
import 'utils/constants.dart';

class NarxozStoreApp extends StatelessWidget {
  const NarxozStoreApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Narxoz Store',
      theme: ThemeData(colorSchemeSeed: kBrandColor, useMaterial3: true),
      routerConfig: appRouter,
    );
  }
}
