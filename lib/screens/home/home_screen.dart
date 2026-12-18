import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/load_state.dart';
import '../../providers/product_provider.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // read в обработчике, после первого кадра: build ещё не закончен.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductProvider>().loadProducts();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Narxoz Store')),
      body: SafeArea(
        child: switch (provider.state) {
          LoadState.idle || LoadState.loading => const LoadingView(),
          LoadState.error => ErrorView(
            message: provider.error,
            onRetry: () => context.read<ProductProvider>().loadProducts(),
          ),
          LoadState.success => ListView.builder(
            itemCount: provider.products.length,
            itemBuilder: (context, i) => ListTile(
              title: Text(
                provider.products[i].title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        },
      ),
    );
  }
}
