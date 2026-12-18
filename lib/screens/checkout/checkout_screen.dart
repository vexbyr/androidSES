import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../models/order.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/order_provider.dart';
import '../../utils/constants.dart';
import '../../utils/format.dart';
import '../../utils/validators.dart';
import '../../widgets/product_card.dart';

/// Оформление заказа: имя, телефон, способ получения. Форма с валидацией.
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  // По умолчанию курьер: итог совпадает с корзиной, самовывоз его уменьшает.
  DeliveryMethod _method = DeliveryMethod.courier;

  /// После первой попытки отправки ошибки обновляются прямо во время ввода.
  bool _submitted = false;

  @override
  void initState() {
    super.initState();
    // Если вошёл — подставляем имя из email, чтобы меньше печатать.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final email = context.read<AuthProvider>().email;
      if (email != null && _name.text.isEmpty) {
        _name.text = email.split('@').first;
      }
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_submitted) setState(() => _submitted = true);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final cart = context.read<CartProvider>();
    final order = context.read<OrderProvider>().place(
      items: cart.items,
      name: _name.text,
      phone: _phone.text,
      method: _method,
      address: _address.text,
    );
    cart.clear();
    // go, а не push: «назад» с экрана успеха не должен вернуть в форму.
    context.go('/order/${order.id}');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final subtotal = context.select<CartProvider, double>((c) => c.totalPrice);
    final count = context.select<CartProvider, int>((c) => c.totalCount);
    final unavailable = context.select<CartProvider, bool>(
      (c) => c.hasUnavailable,
    );
    final delivery = Order.deliveryFeeFor(subtotal, _method);
    return Scaffold(
      appBar: AppBar(title: const Text('Оформление')),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton(
            onPressed: count == 0 || unavailable ? null : _submit,
            child: Text(
              unavailable
                  ? 'Часть товаров закончилась'
                  : 'Подтвердить · ${formatPrice(subtotal + delivery)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        autovalidateMode: _submitted
            ? AutovalidateMode.onUserInteraction
            : AutovalidateMode.disabled,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Получатель', style: theme.textTheme.titleMedium),
              const SizedBox(height: 12),
              TextFormField(
                controller: _name,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Имя',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
                validator: Validators.name,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'Телефон',
                  hintText: '+7 707 123 45 67',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
                validator: Validators.phone,
              ),
              const SizedBox(height: 24),
              Text('Способ получения', style: theme.textTheme.titleMedium),
              const SizedBox(height: 12),
              RadioGroup<DeliveryMethod>(
                groupValue: _method,
                onChanged: (m) {
                  if (m != null) setState(() => _method = m);
                },
                child: const Column(
                  children: [
                    _MethodTile(
                      value: DeliveryMethod.courier,
                      icon: Icons.local_shipping_outlined,
                      title: 'Доставка',
                      subtitle: 'По Алматы · 1–2 дня',
                    ),
                    SizedBox(height: 10),
                    _MethodTile(
                      value: DeliveryMethod.pickup,
                      icon: Icons.storefront_outlined,
                      title: kPickupAddress,
                      subtitle: 'Бесплатно · завтра после 12:00',
                    ),
                  ],
                ),
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 250),
                child: _method == DeliveryMethod.courier
                    ? Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: TextFormField(
                          controller: _address,
                          textInputAction: TextInputAction.done,
                          decoration: const InputDecoration(
                            labelText: 'Адрес доставки',
                            prefixIcon: Icon(Icons.place_outlined),
                          ),
                          validator: Validators.address,
                        ),
                      )
                    : const SizedBox(width: double.infinity),
              ),
              const SizedBox(height: 24),
              Card(
                color: theme.colorScheme.surfaceContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _Line('Товары ($count шт.)', formatPrice(subtotal)),
                      _Line(
                        'Доставка',
                        delivery == 0 ? 'Бесплатно' : formatPrice(delivery),
                      ),
                      const Divider(height: 20),
                      _Line(
                        'Итого',
                        formatPrice(subtotal + delivery),
                        style: priceStyle(context),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MethodTile extends StatelessWidget {
  const _MethodTile({
    required this.value,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final DeliveryMethod value;
  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final selected =
        RadioGroup.maybeOf<DeliveryMethod>(context)?.groupValue == value;
    // Фон и рамка у Material, а не у DecoratedBox: ListTile рисует фон
    // и брызги нажатия на ближайшем Material.
    return Material(
      color: colors.surfaceContainerLowest,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: selected ? colors.primary : colors.outlineVariant,
          width: selected ? 2 : 1,
        ),
      ),
      child: RadioListTile<DeliveryMethod>(
        value: value,
        secondary: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value, {this.style});

  final String label;
  final String value;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(flex: 3, child: Text(label, style: text.bodyLarge)),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            // Сумма в одну строку: при нехватке места уменьшается, а не переносится.
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(value, maxLines: 1, style: style ?? text.bodyLarge),
            ),
          ),
        ],
      ),
    );
  }
}
