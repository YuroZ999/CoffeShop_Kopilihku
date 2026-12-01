import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/app_snackbar.dart';
import '../../core/utils/pricing.dart';
import '../../core/utils/validators.dart';
import '../../providers/app_providers.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/section_header.dart';
import '../order/order_success_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _noteController = TextEditingController();

  String _method = 'Pickup';
  String _payment = 'Cash';
  bool _loading = false;

  int get _deliveryFee => _method == 'Delivery' ? deliveryFee : 0;

  @override
  void initState() {
    super.initState();
    final session = context.read<AuthProvider>().session;
    _nameController.text = session?.username ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final cart = context.read<CartProvider>();
    if (cart.isEmpty) {
      showAppSnackBar(context, 'Keranjang kosong.', isError: true);
      return;
    }

    setState(() => _loading = true);
    try {
      final order = await context.read<OrderProvider>().createOrder(
            items: cart.items,
            subtotal: cart.subtotal,
            deliveryFee: _deliveryFee,
            method: _method,
            note: _noteController.text.trim(),
            customerName: _nameController.text.trim(),
            phone: _phoneController.text.trim(),
            address: _method == 'Delivery'
                ? _addressController.text.trim()
                : '',
            paymentMethod: _payment,
          );

      await cart.clear();
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => OrderSuccessScreen(order: order)),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
      showAppSnackBar(context, 'Pesanan gagal dibuat. Coba lagi.', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final total = cart.subtotal + _deliveryFee;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Konfirmasi Pesanan'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            Text(
              'Data Pemesan',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: _nameController,
              label: 'Nama',
              hint: 'Nama pemesan',
              icon: Icons.person_outline_rounded,
              validator: (value) => Validators.required(value, label: 'Nama'),
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: _phoneController,
              label: 'Nomor HP',
              hint: '08xxxxxxxxxx',
              icon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              validator: Validators.phone,
            ),
            const SizedBox(height: 20),
            Text(
              'Metode Pengambilan',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _MethodCard(
                    icon: Icons.storefront_rounded,
                    title: 'Pickup',
                    subtitle: 'Ambil di kedai',
                    selected: _method == 'Pickup',
                    onTap: () => setState(() => _method = 'Pickup'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MethodCard(
                    icon: Icons.delivery_dining_rounded,
                    title: 'Delivery',
                    subtitle: 'Diantar ke rumah',
                    selected: _method == 'Delivery',
                    onTap: () => setState(() => _method = 'Delivery'),
                  ),
                ),
              ],
            ),
            if (_method == 'Delivery') ...[
              const SizedBox(height: 12),
              AppTextField(
                controller: _addressController,
                label: 'Alamat',
                hint: 'Alamat lengkap pengantaran',
                icon: Icons.location_on_outlined,
                maxLines: 2,
                validator: (value) {
                  if (_method != 'Delivery') return null;
                  return Validators.required(value, label: 'Alamat');
                },
              ),
            ],
            const SizedBox(height: 20),
            Text(
              'Metode Pembayaran',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _MethodCard(
                    icon: Icons.payments_outlined,
                    title: 'Cash',
                    subtitle: 'Bayar di tempat',
                    selected: _payment == 'Cash',
                    onTap: () => setState(() => _payment = 'Cash'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MethodCard(
                    icon: Icons.qr_code_2_rounded,
                    title: 'QRIS',
                    subtitle: 'Simulasi',
                    selected: _payment == 'QRIS',
                    onTap: () => setState(() => _payment = 'QRIS'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'Catatan Pesanan',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _noteController,
              maxLines: 2,
              decoration: const InputDecoration(
                hintText: 'Contoh: tolong pisahkan es...',
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Ringkasan',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    ...cart.items.map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${item.qty}x ${item.product.name}',
                                style: Theme.of(context).textTheme.bodyMedium,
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
                    const Divider(height: 20),
                    SummaryRow(
                      label: 'Subtotal',
                      value: formatRupiah(cart.subtotal),
                    ),
                    SummaryRow(
                      label: 'Ongkir',
                      value: formatRupiah(_deliveryFee),
                    ),
                    SummaryRow(
                      label: 'Total',
                      value: formatRupiah(total),
                      emphasize: true,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            PrimaryButton(
              label: 'Buat Pesanan',
              icon: Icons.check_circle_outline_rounded,
              loading: _loading,
              onPressed: _submit,
            ),
            const SizedBox(height: 8),
            Text(
              'Pembayaran dan pengantaran hanya simulasi untuk UTP.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _MethodCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _MethodCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.caramel.withValues(alpha: 0.14)
              : Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppColors.caramel : Colors.transparent,
            width: 1.4,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 22,
              color: selected ? AppColors.caramel : AppColors.muted,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleMedium),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
