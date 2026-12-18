import 'dart:async';

import 'package:flutter/material.dart';

import '../utils/constants.dart';
import 'product_image.dart';

/// Один промо-баннер. [category] — какую категорию открыть по нажатию.
class Promo {
  const Promo({
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    required this.category,
  });

  final String title;
  final String subtitle;
  final String imageUrl;
  final String category;
}

const List<Promo> kPromos = [
  Promo(
    title: 'Зимний дроп\n2026',
    subtitle: 'Худи, свитшоты и бини в цветах Нархоза',
    imageUrl: 'https://images.unsplash.com/photo-1620799140188-3b2a02fd9a77?w=900&q=80&fm=jpg&fit=crop',
    category: 'apparel',
  ),
  Promo(
    title: '\u221215%\nна худи',
    subtitle: 'Только до конца сессии',
    imageUrl: 'https://images.unsplash.com/photo-1655141559697-f927ed68170c?w=900&q=80&fm=jpg&fit=crop',
    category: 'apparel',
  ),
  Promo(
    title: 'Мерч к\nвыпускному',
    subtitle: 'Подарки, которые останутся на память',
    imageUrl: 'https://images.unsplash.com/photo-1574365569389-a10d488ca3fb?w=900&q=80&fm=jpg&fit=crop',
    category: 'accessories',
  ),
];

/// Промо-карусель: PageView, автопрокрутка каждые 5 секунд и точки-индикатор.
class PromoCarousel extends StatefulWidget {
  const PromoCarousel({super.key, required this.onOpen});

  final ValueChanged<Promo> onOpen;

  @override
  State<PromoCarousel> createState() => _PromoCarouselState();
}

class _PromoCarouselState extends State<PromoCarousel> {
  final PageController _controller = PageController();
  Timer? _timer;
  int _page = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!_controller.hasClients) return;
      final next = (_page + 1) % kPromos.length;
      _controller.animateToPage(
        next,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    // Таймер обязательно останавливаем, иначе он переживёт экран.
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    // Высота — половина ширины, но не больше 220 (на планшете баннер не
    // занимает весь экран). При крупном шрифте выше, чтобы влез заголовок.
    final width = MediaQuery.sizeOf(context).width;
    final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.6);
    final height = (width / 2).clamp(0.0, 220.0) * scale;
    return Column(
      children: [
        SizedBox(
          height: height,
          child: PageView.builder(
            controller: _controller,
            itemCount: kPromos.length,
            onPageChanged: (i) => setState(() => _page = i),
            itemBuilder: (context, i) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _PromoBanner(
                promo: kPromos[i],
                onTap: () => widget.onOpen(kPromos[i]),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < kPromos.length; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: i == _page ? 20 : 7,
                height: 7,
                decoration: BoxDecoration(
                  color: i == _page ? colors.primary : colors.outlineVariant,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _PromoBanner extends StatelessWidget {
  const _PromoBanner({required this.promo, required this.onTap});

  final Promo promo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Material(
        color: kBrandColor,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ProductImage(url: promo.imageUrl),
              // Градиент слева направо: текст читается на любом фото.
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [kBrandColor, Color(0xCCC8102E), Color(0x00C8102E)],
                    stops: [0, 0.45, 0.9],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(18),
                child: FractionallySizedBox(
                  widthFactor: 0.62,
                  alignment: Alignment.centerLeft,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Переносы в заголовке заданы вручную (\n). Если строка не
                      // влезает (узкий экран, крупный шрифт), текст уменьшается,
                      // а не рвёт слово посередине.
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          promo.title,
                          maxLines: 2,
                          style: text.titleLarge?.copyWith(
                            color: Colors.white,
                            height: 1.15,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Flexible(
                        child: Text(
                          promo.subtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodySmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                        ),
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
