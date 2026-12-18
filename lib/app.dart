import 'package:flutter/material.dart';

import 'utils/constants.dart';

class NarxozStoreApp extends StatelessWidget {
  const NarxozStoreApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Narxoz Store',
      theme: ThemeData(colorSchemeSeed: kBrandColor, useMaterial3: true),
      home: const Scaffold(body: Center(child: Text('Narxoz Store'))),
    );
  }
}
