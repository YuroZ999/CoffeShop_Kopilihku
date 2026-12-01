import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../providers/app_providers.dart';
import '../../providers/menu_provider.dart';
import '../../services/local_storage_service.dart';
import '../order/order_history_screen.dart';
import '../welcome_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        content: const Text(
          'Favorit, keranjang, dan riwayat pesanan tetap tersimpan di perangkat.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (confirm != true || !context.mounted) return;
    await context.read<AuthProvider>().logout();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const WelcomeScreen()),
      (route) => false,
    );
  }

  Future<void> _resetData(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus semua data?'),
        content: const Text(
          'Favorit, keranjang, riwayat, dan sesi login akan dihapus permanen.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm != true || !context.mounted) return;
    final storage = context.read<LocalStorageService>();
    final cart = context.read<CartProvider>();
    final favorites = context.read<FavoriteProvider>();
    final orders = context.read<OrderProvider>();
    final menu = context.read<MenuProvider>();
    final auth = context.read<AuthProvider>();
    final theme = context.read<ThemeProvider>();

    await storage.clearAll();
    await cart.clear();
    await favorites.clear();
    await orders.clear();
    await menu.clearCache();
    await auth.logout();
    await theme.setMode(ThemeMode.light);
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const WelcomeScreen()),
      (route) => false,
    );
  }

  void _showAbout(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'Kopilihku',
      applicationVersion: '1.0.0',
      applicationIcon: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.caramel.withValues(alpha: 0.15),
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.coffee_rounded,
          color: AppColors.caramel,
          size: 30,
        ),
      ),
      children: [
        const SizedBox(height: 10),
        const Text(
          'Aplikasi coffee shop dengan konsep mood-based picker. Dibuat untuk '
          'UTP Praktikum Mobile Programming oleh Abdurrohman Arrozi '
          '(065124066) - Kelas C.',
        ),
        const SizedBox(height: 10),
        Text(
          'Sumber data menu: TheCocktailDB. Harga dan status pesanan adalah '
          'simulasi untuk keperluan pembelajaran.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final orders = context.watch<OrderProvider>();
    final favorites = context.watch<FavoriteProvider>();
    final theme = context.watch<ThemeProvider>();
    final session = auth.session;
    final username = session?.username ?? 'Kopi Lover';
    final email = session?.email ?? '-';
    final initial = username.isNotEmpty ? username[0].toUpperCase() : 'K';

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        children: [
          Text(
            'Profil',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 62,
                        height: 62,
                        decoration: BoxDecoration(
                          color: AppColors.caramel.withValues(alpha: 0.18),
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          initial,
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(color: AppColors.caramel),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              username,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              email,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const Divider(height: 1),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _Stat(
                          value: '${orders.count}',
                          label: 'Pesanan',
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 34,
                        color: const Color(0xFFE9DED1),
                      ),
                      Expanded(
                        child: _Stat(
                          value: '${favorites.count}',
                          label: 'Favorit',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Card(
            child: Column(
              children: [
                _MenuTile(
                  icon: Icons.receipt_long_outlined,
                  title: 'Riwayat Pesanan',
                  subtitle: '${orders.count} pesanan tersimpan',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const OrderHistoryScreen(),
                      ),
                    );
                  },
                ),
                const Divider(height: 1, indent: 58),
                SwitchListTile(
                  value: theme.isDark,
                  onChanged: (value) =>
                      context.read<ThemeProvider>().toggleDark(value),
                  activeThumbColor: AppColors.caramel,
                  secondary: const Icon(
                    Icons.dark_mode_outlined,
                    color: AppColors.caramel,
                  ),
                  title: Text(
                    'Mode Gelap',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  subtitle: Text(
                    'Sesuaikan tampilan aplikasi',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                ),
                const Divider(height: 1, indent: 58),
                _MenuTile(
                  icon: Icons.info_outline_rounded,
                  title: 'Tentang Aplikasi',
                  subtitle: 'Kopilihku v1.0.0',
                  onTap: () => _showAbout(context),
                ),
                const Divider(height: 1, indent: 58),
                _MenuTile(
                  icon: Icons.delete_outline_rounded,
                  title: 'Hapus Semua Data',
                  subtitle: 'Reset aplikasi ke kondisi awal',
                  onTap: () => _resetData(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => _logout(context),
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Keluar'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.error,
              side: const BorderSide(color: AppColors.error),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Kopilihku • UTP Mobile Programming\nAbdurrohman Arrozi - 065124066 - Kelas C',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String value;
  final String label;

  const _Stat({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context)
              .textTheme
              .headlineSmall
              ?.copyWith(color: AppColors.caramel),
        ),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MenuTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Icon(icon, color: AppColors.caramel),
      title: Text(title, style: Theme.of(context).textTheme.titleMedium),
      subtitle: Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: AppColors.muted,
      ),
    );
  }
}
