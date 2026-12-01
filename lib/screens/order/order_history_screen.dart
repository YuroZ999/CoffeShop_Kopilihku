import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/utils/pricing.dart';
import '../../models/order.dart';
import '../../providers/app_providers.dart';
import '../../widgets/order_card.dart';
import '../../widgets/section_header.dart';
import '../../widgets/states.dart';

class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key});

  void _showDetail(BuildContext context, Order order) {
    final date = DateFormat('dd MMM yyyy • HH:mm', 'id_ID')
        .format(order.createdAt);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Detail Pesanan',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  '${order.code} • $date',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                ...order.items.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${item.qty}x ${item.product.name}',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              Text(
                                item.optionSummary,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              if (item.note.isNotEmpty)
                                Text(
                                  'Catatan: ${item.note}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                            ],
                          ),
                        ),
                        Text(
                          formatRupiah(item.lineTotal),
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ),
                const Divider(height: 24),
                SummaryRow(
                  label: 'Subtotal',
                  value: formatRupiah(order.subtotal),
                ),
                SummaryRow(
                  label: 'Ongkir',
                  value: formatRupiah(order.deliveryFee),
                ),
                SummaryRow(
                  label: 'Total',
                  value: formatRupiah(order.total),
                  emphasize: true,
                ),
                const SizedBox(height: 12),
                SummaryRow(label: 'Metode', value: order.method),
                SummaryRow(
                  label: 'Pembayaran',
                  value: order.paymentMethod,
                ),
                if (order.address.isNotEmpty)
                  SummaryRow(label: 'Alamat', value: order.address),
                if (order.note.isNotEmpty)
                  SummaryRow(label: 'Catatan', value: order.note),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<OrderProvider>().orders;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Pesanan'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: orders.isEmpty
          ? EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'Belum ada pesanan',
              subtitle:
                  'Pesanan yang kamu buat akan muncul di sini secara otomatis.',
              actionLabel: 'Kembali',
              onAction: () => Navigator.of(context).pop(),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              itemCount: orders.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final order = orders[index];
                return OrderCard(
                  order: order,
                  onTap: () => _showDetail(context, order),
                );
              },
            ),
    );
  }
}
