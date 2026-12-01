import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/pricing.dart';
import '../../providers/app_providers.dart';
import '../../widgets/network_coffee_image.dart';
import '../../widgets/states.dart';
import '../product/product_detail_screen.dart';

class FavoritesScreen extends StatelessWidget {
  final VoidCallback onBrowse;

  const FavoritesScreen({super.key, required this.onBrowse});

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<FavoriteProvider>();

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Favoritmu',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        favorites.count == 0
                            ? 'Simpan kopi yang paling kamu suka.'
                            : '${favorites.count} menu tersimpan.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.favorite_rounded,
                  color: AppColors.error,
                  size: 26,
                ),
              ],
            ),
          ),
          Expanded(
            child: favorites.items.isEmpty
                ? EmptyState(
                    icon: Icons.favorite_border_rounded,
                    title: 'Belum ada kopi favorit',
                    subtitle:
                        'Tap ikon hati pada menu untuk menyimpannya di sini.',
                    actionLabel: 'Jelajahi Menu',
                    onAction: onBrowse,
                  )
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.69,
                    ),
                    itemCount: favorites.items.length,
                    itemBuilder: (context, index) {
                      final product = favorites.items[index];
                      return Card(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    ProductDetailScreen(product: product),
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(9),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Stack(
                                    children: [
                                      NetworkCoffeeImage(
                                        imageUrl: product.imageUrl,
                                        category: product.category,
                                        width: double.infinity,
                                        height: double.infinity,
                                        borderRadius:
                                            BorderRadius.circular(14),
                                      ),
                                      Positioned(
                                        top: 5,
                                        right: 5,
                                        child: InkWell(
                                          onTap: () => context
                                              .read<FavoriteProvider>()
                                              .remove(product.id),
                                          borderRadius:
                                              BorderRadius.circular(30),
                                          child: Container(
                                            padding: const EdgeInsets.all(6),
                                            decoration: BoxDecoration(
                                              color: Colors.white
                                                  .withValues(alpha: 0.92),
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(
                                              Icons.favorite_rounded,
                                              size: 17,
                                              color: AppColors.error,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  product.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style:
                                      Theme.of(context).textTheme.titleMedium,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  product.category == 'Hot'
                                      ? 'Hot Coffee'
                                      : product.category == 'Cold'
                                          ? 'Cold Coffee'
                                          : 'Others',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  formatRupiah(product.basePrice),
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(color: AppColors.caramel),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
