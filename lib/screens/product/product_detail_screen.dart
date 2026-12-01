import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/app_snackbar.dart';
import '../../core/utils/pricing.dart';
import '../../models/cart_item.dart';
import '../../models/product.dart';
import '../../providers/app_providers.dart';
import '../../widgets/cart_widgets.dart';
import '../../widgets/network_coffee_image.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final _noteController = TextEditingController();
  String _size = 'M';
  String _sugar = 'Normal';
  String _ice = 'Normal';
  int _qty = 1;

  int get _unitPrice =>
      unitPriceFor(widget.product.basePrice, _size);

  int get _totalPrice => _unitPrice * _qty;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _addToCart() async {
    final cart = context.read<CartProvider>();
    await cart.add(
      CartItem(
        product: widget.product,
        size: _size,
        sugar: _sugar,
        ice: _ice,
        qty: _qty,
        note: _noteController.text.trim(),
        unitPrice: _unitPrice,
      ),
    );

    if (!mounted) return;
    showAppSnackBar(
      context,
      '${widget.product.name} ditambahkan ke keranjang.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final favorites = context.watch<FavoriteProvider>();
    final isFavorite = favorites.isFavorite(product.id);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 330,
            pinned: true,
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            surfaceTintColor: Colors.transparent,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: _CircleButton(
                icon: Icons.arrow_back_rounded,
                onTap: () => Navigator.of(context).pop(),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.all(8),
                child: _CircleButton(
                  icon: isFavorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: isFavorite ? AppColors.error : AppColors.coffee,
                  onTap: () => favorites.toggle(product),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  NetworkCoffeeImage(
                    imageUrl: product.imageUrl,
                    category: product.category,
                    borderRadius: BorderRadius.zero,
                  ),
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    height: 100,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Theme.of(context).scaffoldBackgroundColor.withValues(alpha: 0.9),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          product.name,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.caramel.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          product.category == 'Hot'
                              ? 'Hot Coffee'
                              : product.category == 'Cold'
                                  ? 'Cold Coffee'
                                  : 'Others',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: AppColors.caramel,
                                    fontWeight: FontWeight.w600,
                                  ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        size: 18,
                        color: AppColors.gold,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        product.rating.toStringAsFixed(1),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(width: 14),
                      Text(
                        formatRupiah(product.basePrice),
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(color: AppColors.caramel),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Deskripsi',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    product.description,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.muted,
                        ),
                  ),
                  if (product.ingredients.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text(
                      'Bahan',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: product.ingredients
                          .map(
                            (e) => Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Theme.of(context).cardTheme.color,
                                borderRadius: BorderRadius.circular(30),
                              ),
                              child: Text(
                                e,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                  const SizedBox(height: 22),
                  OptionSelector(
                    title: 'Ukuran',
                    options: const ['S', 'M', 'L'],
                    selected: _size,
                    onSelected: (value) => setState(() => _size = value),
                  ),
                  const SizedBox(height: 18),
                  OptionSelector(
                    title: 'Gula',
                    options: const ['Normal', 'Less', 'No Sugar'],
                    selected: _sugar,
                    onSelected: (value) => setState(() => _sugar = value),
                  ),
                  const SizedBox(height: 18),
                  OptionSelector(
                    title: 'Es',
                    options: const ['Normal', 'Less', 'No Ice'],
                    selected: _ice,
                    onSelected: (value) => setState(() => _ice = value),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Catatan (opsional)',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _noteController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      hintText: 'Contoh: tanpa gula, es dipisah...',
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Text(
                        'Jumlah',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const Spacer(),
                      QuantityStepper(
                        value: _qty,
                        onChanged: (value) => setState(() => _qty = value),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Total: ${formatRupiah(_totalPrice)}',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppColors.caramel,
                        ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          decoration: BoxDecoration(
            color: Theme.of(context).cardTheme.color,
            boxShadow: [
              BoxShadow(
                color: AppColors.espresso.withValues(alpha: 0.08),
                blurRadius: 24,
                offset: const Offset(0, -6),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total Harga',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    Text(
                      formatRupiah(_totalPrice),
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(color: AppColors.caramel),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 190,
                child: ElevatedButton(
                  onPressed: _addToCart,
                  child: const Text('Tambah ke Keranjang'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color color;

  const _CircleButton({
    required this.icon,
    required this.onTap,
    this.color = AppColors.coffee,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.92),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Padding(
          padding: const EdgeInsets.all(9),
          child: Icon(icon, size: 21, color: color),
        ),
      ),
    );
  }
}
