import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/pricing.dart';
import '../../providers/app_providers.dart';
import '../../widgets/cart_widgets.dart';
import '../../widgets/network_coffee_image.dart';
import '../../widgets/section_header.dart';
import '../../widgets/states.dart';
import '../checkout/checkout_screen.dart';

class CartScreen extends StatelessWidget {
  final VoidCallback onBrowse;

  const CartScreen({super.key, required this.onBrowse});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 6),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Keranjangmu',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        cart.isEmpty
                            ? 'Belum ada minuman yang dipilih.'
                            : '${cart.totalQty} item siap dipesan.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                if (!cart.isEmpty)
                  TextButton(
                    onPressed: () async {
                      await context.read<CartProvider>().clear();
                    },
                    child: const Text('Kosongkan'),
                  ),
              ],
            ),
          ),
          Expanded(
            child: cart.isEmpty
                ? EmptyState(
                    icon: Icons.shopping_bag_outlined,
                    title: 'Keranjang masih kosong',
                    subtitle:
                        'Yuk pilih kopi favoritmu dulu, lalu kembali ke sini.',
                    actionLabel: 'Cari Kopi',
                    onAction: onBrowse,
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                    itemCount: cart.items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final item = cart.items[index];
                      return CartItemTile(
                        image: NetworkCoffeeImage(
                          imageUrl: item.product.imageUrl,
                          category: item.product.category,
                          width: 76,
                          height: 76,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        name: item.product.name,
                        options: item.optionSummary,
                        note: item.note,
                        unitPrice: item.unitPrice,
                        qty: item.qty,
                        onRemove: () =>
                            context.read<CartProvider>().removeAt(index),
                        onQtyChanged: (value) =>
                            context.read<CartProvider>().updateQty(index, value),
                      );
                    },
                  ),
          ),
          if (!cart.isEmpty)
            SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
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
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SummaryRow(
                      label: 'Subtotal',
                      value: formatRupiah(cart.subtotal),
                    ),
                    const SummaryRow(
                      label: 'Ongkir',
                      value: 'Dihitung saat checkout',
                    ),
                    const Divider(height: 18),
                    SummaryRow(
                      label: 'Total',
                      value: formatRupiah(cart.subtotal),
                      emphasize: true,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const CheckoutScreen(),
                          ),
                        );
                      },
                      child: const Text('Lanjut ke Pembayaran'),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
