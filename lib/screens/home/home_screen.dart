import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../models/product.dart';
import '../../providers/app_providers.dart';
import '../../providers/menu_provider.dart';
import '../../widgets/chips.dart';
import '../../widgets/coffee_cards.dart';
import '../../widgets/section_header.dart';
import '../../widgets/states.dart';
import '../product/product_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  String _category = 'All';
  String? _mood;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 11) return 'Selamat pagi';
    if (hour < 15) return 'Selamat siang';
    if (hour < 19) return 'Selamat sore';
    return 'Selamat malam';
  }

  List<Product> _filter(List<Product> products) {
    return products.where((p) {
      final matchCategory = _category == 'All' || p.category == _category;
      final matchMood = _mood == null || p.moodTags.contains(_mood);
      final q = _query.toLowerCase();
      final matchQuery = q.isEmpty ||
          p.name.toLowerCase().contains(q) ||
          p.description.toLowerCase().contains(q) ||
          p.ingredients.any((e) => e.toLowerCase().contains(q));
      return matchCategory && matchMood && matchQuery;
    }).toList();
  }

  void _openDetail(Product product) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProductDetailScreen(product: product),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final menu = context.watch<MenuProvider>();
    final auth = context.watch<AuthProvider>();
    final favorites = context.watch<FavoriteProvider>();
    final products = menu.products;
    final filtered = _filter(products);
    final best = products.where((e) => e.isBestSeller).take(6).toList();
    final username = auth.session?.username ?? 'Kopi Lover';
    final initial = username.isNotEmpty ? username[0].toUpperCase() : 'K';

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: menu.loadMenu,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$_greeting,',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.muted,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$username 👋',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: AppColors.caramel.withValues(alpha: 0.18),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    initial,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppColors.caramel,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              'Mau ngopi apa hari ini?',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: 'Cari kopi, bahan, atau rasa...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Pilih suasana hatimu',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 10),
            MoodChips(
              moods: menu.moods,
              selected: _mood,
              onSelected: (value) => setState(() => _mood = value),
            ),
            const SizedBox(height: 18),
            CategoryChips(
              selected: _category,
              onSelected: (value) => setState(() => _category = value),
            ),
            const SizedBox(height: 16),
            if (menu.isFromCache || menu.isOffline || menu.error != null)
              _InfoBanner(
                isError: menu.error != null && !menu.isFromCache,
                text: menu.isOffline
                    ? 'Mode offline: menampilkan menu cadangan.'
                    : menu.isFromCache
                        ? 'Menampilkan menu tersimpan. Tarik untuk memperbarui.'
                        : 'Sebagian menu gagal dimuat. Coba lagi.',
                onRetry: menu.loadMenu,
              ),
            if (menu.status == MenuStatus.loading && products.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: LoadingSkeleton(),
              )
            else if (menu.status == MenuStatus.error && products.isEmpty)
              SizedBox(
                height: 430,
                child: ErrorState(
                  message: menu.error ?? 'Terjadi kesalahan jaringan.',
                  onRetry: menu.loadMenu,
                  onOffline: menu.useOfflineMenu,
                ),
              )
            else ...[
              if (best.isNotEmpty) ...[
                const SectionHeader(title: 'Best Product'),
                const SizedBox(height: 10),
                SizedBox(
                  height: 230,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: best.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final product = best[index];
                      return BestCoffeeCard(
                        product: product,
                        isFavorite: favorites.isFavorite(product.id),
                        onTap: () => _openDetail(product),
                        onFavorite: () => favorites.toggle(product),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 22),
              ],
              SectionHeader(
                title: 'Menu Pilihan',
                actionLabel: '${filtered.length} item',
              ),
              const SizedBox(height: 10),
              if (filtered.isEmpty)
                SizedBox(
                  height: 280,
                  child: EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'Menu tidak ditemukan',
                    subtitle:
                        'Coba kata kunci lain atau ubah filter suasana hatimu.',
                    actionLabel: 'Reset Filter',
                    onAction: () {
                      _searchController.clear();
                      setState(() {
                        _query = '';
                        _category = 'All';
                        _mood = null;
                      });
                    },
                  ),
                )
              else
                ...filtered.map(
                  (product) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: CoffeeCard(
                      product: product,
                      isFavorite: favorites.isFavorite(product.id),
                      onTap: () => _openDetail(product),
                      onFavorite: () => favorites.toggle(product),
                    ),
                  ),
                ),
              if (filtered.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    'Harga adalah simulasi. Data menu dari TheCocktailDB.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _InfoBanner extends StatelessWidget {
  final String text;
  final bool isError;
  final VoidCallback onRetry;

  const _InfoBanner({
    required this.text,
    required this.isError,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: (isError ? AppColors.error : AppColors.caramel)
            .withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(
            isError ? Icons.cloud_off_rounded : Icons.info_outline_rounded,
            size: 18,
            color: isError ? AppColors.error : AppColors.caramel,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          TextButton(
            onPressed: onRetry,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
