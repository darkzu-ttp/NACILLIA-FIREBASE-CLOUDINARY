// ============================================================
// screens/home_screen.dart
// Main inventory screen: real-time list, search, filter, sort.
// ============================================================

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/product_model.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../utils/constants.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_dialog.dart';
import '../widgets/empty_state.dart';
import '../widgets/loading_widget.dart';
import '../widgets/product_card.dart';
import '../widgets/search_bar_widget.dart';
import 'add_edit_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.onToggleTheme,
    required this.isDarkMode,
  });

  final VoidCallback onToggleTheme;
  final bool isDarkMode;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  // ── State ────────────────────────────────────────────────
  String _searchQuery = '';
  FilterOption _filter = FilterOption.all;
  SortOption _sort = SortOption.newest;
  bool _showSearch = false;

  late AnimationController _fabController;
  late Animation<double> _fabScale;

  // ── Init ─────────────────────────────────────────────────
  @override
  void initState() {
    super.initState();
    _fabController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    )..forward();
    _fabScale = CurvedAnimation(parent: _fabController, curve: Curves.elasticOut);
  }

  @override
  void dispose() {
    _fabController.dispose();
    super.dispose();
  }

  // ── Filtering / sorting ──────────────────────────────────
  List<ProductModel> _process(List<ProductModel> raw) {
    var list = raw.where((p) {
      // search
      final q = _searchQuery.toLowerCase();
      if (q.isNotEmpty) {
        if (!p.name.toLowerCase().contains(q) &&
            !p.category.toLowerCase().contains(q) &&
            !p.description.toLowerCase().contains(q)) {
          return false;
        }
      }
      // filter
      if (_filter == FilterOption.favorites && !p.favorite) return false;
      return true;
    }).toList();

    // sort
    switch (_sort) {
      case SortOption.nameAsc:
        list.sort((a, b) => a.name.compareTo(b.name));
        break;
      case SortOption.nameDesc:
        list.sort((a, b) => b.name.compareTo(a.name));
        break;
      case SortOption.quantityAsc:
        list.sort((a, b) => a.quantity.compareTo(b.quantity));
        break;
      case SortOption.quantityDesc:
        list.sort((a, b) => b.quantity.compareTo(a.quantity));
        break;
      case SortOption.newest:
        list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case SortOption.oldest:
        list.sort((a, b) => a.createdAt.compareTo(b.createdAt));
        break;
    }
    return list;
  }

  // ── Actions ──────────────────────────────────────────────
  Future<void> _delete(ProductModel product) async {
    final confirmed = await showConfirmDialog(
      context: context,
      title: 'Delete Product',
      message:
          'Are you sure you want to permanently delete "${product.name}"? This action cannot be undone.',
      confirmLabel: 'Delete',
      isDanger: true,
      icon: Icons.delete_outline_rounded,
    );
    if (!confirmed) return;
    try {
      await FirestoreService.instance.deleteProduct(product.id);
      if (mounted) {
        showAppSnackBar(
          context,
          '"${product.name}" has been deleted.',
          type: SnackBarType.info,
        );
      }
    } catch (e) {
      if (mounted) {
        showAppSnackBar(context, 'Error: $e', type: SnackBarType.error);
      }
    }
  }

  Future<void> _toggleFavorite(ProductModel product) async {
    try {
      await FirestoreService.instance.toggleFavorite(
        product.id,
        current: product.favorite,
      );
    } catch (e) {
      if (mounted) {
        showAppSnackBar(context, 'Error: $e', type: SnackBarType.error);
      }
    }
  }

  // ── Logout ───────────────────────────────────────────────
  Future<void> _logout() async {
    await AuthService().signOut();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
    );
  }

  // ── Build ────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: _buildBody(),
      floatingActionButton: _buildFab(),
    );
  }

  // ── AppBar ───────────────────────────────────────────────
  PreferredSizeWidget _buildAppBar() {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return AppBar(
      titleSpacing: AppSpacing.md,
      title: _showSearch
          ? SearchBarWidget(
              onChanged: (q) => setState(() => _searchQuery = q),
              onClear: () => setState(() => _searchQuery = ''),
              initialValue: _searchQuery,
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Firebase Inventory',
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: colorScheme.primary,
                  ),
                ),
                Text(
                  'Manage your products professionally',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
      actions: [
        // ── Search toggle ─────────────────────
        IconButton(
          tooltip: _showSearch ? 'Close search' : 'Search',
          icon: AnimatedSwitcher(
            duration: AppDuration.fast,
            child: Icon(
              _showSearch ? Icons.close_rounded : Icons.search_rounded,
              key: ValueKey(_showSearch),
            ),
          ),
          onPressed: () {
            setState(() {
              _showSearch = !_showSearch;
              if (!_showSearch) _searchQuery = '';
            });
          },
        ),

        // ── Favorites filter ──────────────────
        IconButton(
          tooltip: _filter == FilterOption.favorites
              ? 'Show all'
              : 'Show favorites only',
          icon: AnimatedSwitcher(
            duration: AppDuration.fast,
            child: Icon(
              _filter == FilterOption.favorites
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              key: ValueKey(_filter),
              color: _filter == FilterOption.favorites
                  ? Colors.red
                  : null,
            ),
          ),
          onPressed: () => setState(() {
            _filter = _filter == FilterOption.favorites
                ? FilterOption.all
                : FilterOption.favorites;
          }),
        ),

        // ── Refresh ───────────────────────────
        IconButton(
          tooltip: 'Refresh',
          icon: const Icon(Icons.refresh_rounded),
          onPressed: () => setState(() {}),
        ),

        // ── Popup menu ────────────────────────
        _buildPopupMenu(colorScheme),

        const SizedBox(width: AppSpacing.xs),
      ],
    );
  }

  Widget _buildPopupMenu(ColorScheme colorScheme) {
    return PopupMenuButton<String>(
      tooltip: 'More options',
      icon: const Icon(Icons.more_vert_rounded),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 4,
      onSelected: (value) {
        switch (value) {
          case 'dark_mode':
            widget.onToggleTheme();
            break;
          case 'sort_name_asc':
            setState(() => _sort = SortOption.nameAsc);
            break;
          case 'sort_name_desc':
            setState(() => _sort = SortOption.nameDesc);
            break;
          case 'sort_qty_asc':
            setState(() => _sort = SortOption.quantityAsc);
            break;
          case 'sort_qty_desc':
            setState(() => _sort = SortOption.quantityDesc);
            break;
          case 'sort_newest':
            setState(() => _sort = SortOption.newest);
            break;
          case 'sort_oldest':
            setState(() => _sort = SortOption.oldest);
            break;
          case 'about':
            _showAboutDialog();
            break;
          case 'logout':
            _logout();
            break;
        }
      },
      itemBuilder: (_) => [
        // ── Theme ──────────────────────────────
        PopupMenuItem(
          value: 'dark_mode',
          child: _MenuRow(
            icon: widget.isDarkMode
                ? Icons.light_mode_rounded
                : Icons.dark_mode_rounded,
            label: widget.isDarkMode ? 'Light Mode' : 'Dark Mode',
          ),
        ),
        const PopupMenuDivider(),

        // ── Sort ───────────────────────────────
        _popupHeader('Sort By'),
        PopupMenuItem(
          value: 'sort_name_asc',
          child: _MenuRow(
            icon: Icons.sort_by_alpha_rounded,
            label: 'Name (A → Z)',
            selected: _sort == SortOption.nameAsc,
          ),
        ),
        PopupMenuItem(
          value: 'sort_name_desc',
          child: _MenuRow(
            icon: Icons.sort_by_alpha_rounded,
            label: 'Name (Z → A)',
            selected: _sort == SortOption.nameDesc,
          ),
        ),
        PopupMenuItem(
          value: 'sort_qty_asc',
          child: _MenuRow(
            icon: Icons.format_list_numbered_rounded,
            label: 'Quantity (Low → High)',
            selected: _sort == SortOption.quantityAsc,
          ),
        ),
        PopupMenuItem(
          value: 'sort_qty_desc',
          child: _MenuRow(
            icon: Icons.format_list_numbered_rounded,
            label: 'Quantity (High → Low)',
            selected: _sort == SortOption.quantityDesc,
          ),
        ),
        PopupMenuItem(
          value: 'sort_newest',
          child: _MenuRow(
            icon: Icons.access_time_rounded,
            label: 'Newest First',
            selected: _sort == SortOption.newest,
          ),
        ),
        PopupMenuItem(
          value: 'sort_oldest',
          child: _MenuRow(
            icon: Icons.access_time_rounded,
            label: 'Oldest First',
            selected: _sort == SortOption.oldest,
          ),
        ),
        const PopupMenuDivider(),

        // ── About ──────────────────────────────
        const PopupMenuItem(
          value: 'about',
          child: _MenuRow(
            icon: Icons.info_outline_rounded,
            label: 'About',
          ),
        ),
        const PopupMenuDivider(),
        // ── Logout ─────────────────────────────
        const PopupMenuItem(
          value: 'logout',
          child: _MenuRow(
            icon: Icons.logout_rounded,
            label: 'Logout',
          ),
        ),
      ],
    );
  }

  PopupMenuItem<String> _popupHeader(String text) {
    return PopupMenuItem<String>(
      enabled: false,
      height: 28,
      child: Text(
        text,
        style: GoogleFonts.poppins(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: Theme.of(context).colorScheme.primary,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  // ── Body ─────────────────────────────────────────────────
  Widget _buildBody() {
    return StreamBuilder<List<ProductModel>>(
      stream: FirestoreService.instance.productsStream(),
      builder: (context, snapshot) {
        // ── Loading ───────────────────────────
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Column(
            children: [
              _buildStatsBar([]),
              const SizedBox(height: AppSpacing.sm),
              const Expanded(child: ShimmerList()),
            ],
          );
        }

        // ── Error ─────────────────────────────
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.cloud_off_rounded,
                    size: 64,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Could not load data',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    snapshot.error.toString(),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  PrimaryButton(
                    label: 'Retry',
                    onPressed: () => setState(() {}),
                    fullWidth: false,
                    icon: Icons.refresh_rounded,
                  ),
                ],
              ),
            ),
          );
        }

        final all = snapshot.data ?? [];
        final processed = _process(all);

        return RefreshIndicator(
          onRefresh: () async => setState(() {}),
          color: Theme.of(context).colorScheme.primary,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              // ── Stats bar ─────────────────────
              SliverToBoxAdapter(child: _buildStatsBar(all)),

              // ── Filter chips ──────────────────
              SliverToBoxAdapter(child: _buildFilterRow()),

              // ── List or empty state ───────────
              if (processed.isEmpty)
                SliverFillRemaining(
                  child: _searchQuery.isNotEmpty
                      ? EmptySearchState(query: _searchQuery)
                      : EmptyStateWidget(
                          title: _filter == FilterOption.favorites
                              ? 'No Favorites Yet'
                              : 'No Products Yet',
                          subtitle: _filter == FilterOption.favorites
                              ? 'Tap the heart icon on any product to add it here.'
                              : 'Tap the + button below to add your first product.',
                          icon: _filter == FilterOption.favorites
                              ? Icons.favorite_border_rounded
                              : Icons.inventory_2_outlined,
                          actionLabel: _filter == FilterOption.favorites
                              ? 'Show All'
                              : 'Add Product',
                          onAction: _filter == FilterOption.favorites
                              ? () => setState(
                                    () => _filter = FilterOption.all,
                                  )
                              : () => showAddEditSheet(context),
                        ),
                )
              else
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (_, index) {
                      final product = processed[index];
                      return ProductCard(
                        key: ValueKey(product.id),
                        product: product,
                        animationDelay: Duration(
                          milliseconds: (index * 60).clamp(0, 400),
                        ),
                        onEdit: () => showAddEditSheet(
                          context,
                          product: product,
                        ),
                        onDelete: () => _delete(product),
                        onToggleFavorite: () => _toggleFavorite(product),
                      );
                    },
                    childCount: processed.length,
                  ),
                ),

              // ── Bottom padding for FAB ─────────
              const SliverToBoxAdapter(
                child: SizedBox(height: 96),
              ),
            ],
          ),
        );
      },
    );
  }

  // ── Stats bar ────────────────────────────────────────────
  Widget _buildStatsBar(List<ProductModel> products) {
    final total = products.length;
    final favorites = products.where((p) => p.favorite).length;
    final outOfStock = products.where((p) => p.isOutOfStock).length;
    final lowStock = products.where((p) => p.isLowStock).length;

    return Container(
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        0,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppColors.primary,
            AppColors.primaryDark,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppRadius.card),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.35),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          _StatItem(label: 'Total', value: total, icon: Icons.inventory_2_rounded),
          _Divider(),
          _StatItem(label: 'Favorites', value: favorites, icon: Icons.favorite_rounded, color: Colors.pink.shade200),
          _Divider(),
          _StatItem(label: 'Low Stock', value: lowStock, icon: Icons.warning_amber_rounded, color: Colors.amber.shade200),
          _Divider(),
          _StatItem(label: 'Out', value: outOfStock, icon: Icons.remove_circle_outline_rounded, color: Colors.red.shade200),
        ],
      ),
    );
  }

  // ── Filter row ───────────────────────────────────────────
  Widget _buildFilterRow() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      child: Row(
        children: [
          FilterChipButton(
            label: 'All Products',
            selected: _filter == FilterOption.all,
            onSelected: (_) => setState(() => _filter = FilterOption.all),
            icon: Icons.grid_view_rounded,
          ),
          const SizedBox(width: AppSpacing.sm),
          FilterChipButton(
            label: 'Favorites',
            selected: _filter == FilterOption.favorites,
            onSelected: (_) =>
                setState(() => _filter = FilterOption.favorites),
            icon: Icons.favorite_rounded,
            selectedColor: Colors.red,
          ),
          const SizedBox(width: AppSpacing.sm),
          // ── Active sort chip ──────────────────
          _SortChip(
            current: _sort,
            onTap: () => _showSortBottomSheet(),
          ),
        ],
      ),
    );
  }

  // ── Sort bottom sheet ────────────────────────────────────
  void _showSortBottomSheet() {
    final colorScheme = Theme.of(context).colorScheme;
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Sort Products',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            ...SortOption.values.map((opt) => _SortTile(
              option: opt,
              isSelected: _sort == opt,
              onTap: () {
                setState(() => _sort = opt);
                Navigator.of(ctx).pop();
              },
            )),
            const SizedBox(height: AppSpacing.sm),
          ],
        ),
      ),
    );
  }

  // ── FAB ──────────────────────────────────────────────────
  Widget _buildFab() {
    return ScaleTransition(
      scale: _fabScale,
      child: FloatingActionButton.extended(
        onPressed: () => showAddEditSheet(context),
        icon: const Icon(Icons.add_rounded),
        label: Text(
          'Add Product',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        elevation: AppElevation.fab,
      ),
    );
  }

  // ── About dialog ─────────────────────────────────────────
  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        icon: Icon(
          Icons.inventory_2_rounded,
          size: 48,
          color: Theme.of(context).colorScheme.primary,
        ),
        title: const Text('Firebase Inventory'),
        content: Text(
          'A production-quality Flutter inventory management system built with Firebase Firestore, Material 3, and clean architecture.\n\nVersion 1.0.0',
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

// ── Stat item widget ─────────────────────────────────────

class _StatItem extends StatelessWidget {
  const _StatItem({
    required this.label,
    required this.value,
    required this.icon,
    this.color,
  });

  final String label;
  final int value;
  final IconData icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? Colors.white;
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: c.withValues(alpha: 0.8), size: 18),
          const SizedBox(height: 4),
          Text(
            value.toString(),
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: Colors.white.withValues(alpha: 0.75),
            ),
          ),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 40,
      color: Colors.white.withValues(alpha: 0.25),
    );
  }
}

// ── Sort chip ────────────────────────────────────────────

class _SortChip extends StatelessWidget {
  const _SortChip({required this.current, required this.onTap});

  final SortOption current;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: colorScheme.secondaryContainer,
          borderRadius: BorderRadius.circular(AppRadius.full),
          border: Border.all(
            color: colorScheme.secondary.withValues(alpha: 0.4),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(current.icon, size: 14, color: colorScheme.secondary),
            const SizedBox(width: 6),
            Text(
              current.label,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: colorScheme.onSecondaryContainer,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 14,
              color: colorScheme.secondary,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Sort tile ────────────────────────────────────────────

class _SortTile extends StatelessWidget {
  const _SortTile({
    required this.option,
    required this.isSelected,
    required this.onTap,
  });

  final SortOption option;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: isSelected
              ? colorScheme.primaryContainer
              : colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        child: Icon(
          option.icon,
          size: 18,
          color: isSelected ? colorScheme.primary : colorScheme.onSurfaceVariant,
        ),
      ),
      title: Text(
        option.label,
        style: GoogleFonts.poppins(
          fontSize: 14,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
          color: isSelected ? colorScheme.primary : colorScheme.onSurface,
        ),
      ),
      trailing: isSelected
          ? Icon(Icons.check_rounded, color: colorScheme.primary)
          : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
    );
  }
}

// ── Menu row helper ──────────────────────────────────────

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.icon, required this.label, this.selected = false});

  final IconData icon;
  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(
          icon,
          size: 18,
          color: selected ? colorScheme.primary : colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: AppSpacing.sm),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            color: selected ? colorScheme.primary : colorScheme.onSurface,
          ),
        ),
        if (selected) ...[
          const Spacer(),
          Icon(Icons.check_rounded, size: 16, color: colorScheme.primary),
        ],
      ],
    );
  }
}
