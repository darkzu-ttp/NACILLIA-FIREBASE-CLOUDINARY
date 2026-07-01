// ============================================================
// widgets/product_card.dart
// Beautiful animated product card with hero transition support.
// ============================================================

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/product_model.dart';
import '../utils/constants.dart';

class ProductCard extends StatefulWidget {
  const ProductCard({
    super.key,
    required this.product,
    required this.onEdit,
    required this.onDelete,
    required this.onToggleFavorite,
    this.animationDelay = Duration.zero,
  });

  final ProductModel product;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onToggleFavorite;
  final Duration animationDelay;

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;
  late Animation<double> _fadeAnim;

  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppDuration.slow,
    );
    _scaleAnim = Tween<double>(begin: 0.92, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );
    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    Future.delayed(widget.animationDelay, () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final categoryColor = AppCategories.colorFor(widget.product.category);
    final categoryIcon = AppCategories.iconFor(widget.product.category);

    return FadeTransition(
      opacity: _fadeAnim,
      child: ScaleTransition(
        scale: _scaleAnim,
        child: GestureDetector(
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          child: AnimatedScale(
            scale: _pressed ? 0.97 : 1.0,
            duration: AppDuration.fast,
            curve: Curves.easeOut,
            child: _buildCard(
              context,
              colorScheme,
              textTheme,
              isDark,
              categoryColor,
              categoryIcon,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCard(
    BuildContext context,
    ColorScheme colorScheme,
    TextTheme textTheme,
    bool isDark,
    Color categoryColor,
    IconData categoryIcon,
  ) {
    final product = widget.product;

    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.card),
        boxShadow: [
          BoxShadow(
            color: categoryColor.withValues(alpha: isDark ? 0.1 : 0.12),
            blurRadius: 16,
            offset: const Offset(0, 6),
            spreadRadius: 0,
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onEdit,
            splashColor: categoryColor.withValues(alpha: 0.08),
            highlightColor: categoryColor.withValues(alpha: 0.04),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Coloured accent strip ──────────────
                _buildAccentStrip(categoryColor),

                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.md,
                    AppSpacing.sm,
                    AppSpacing.md,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Category icon ─────────────────
                      _buildCategoryIcon(categoryColor, categoryIcon),
                      const SizedBox(width: AppSpacing.md),

                      // ── Text content ──────────────────
                      Expanded(
                        child: _buildContent(
                          product,
                          textTheme,
                          colorScheme,
                          categoryColor,
                        ),
                      ),

                      // ── Action buttons ────────────────
                      _buildActions(colorScheme, product),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAccentStrip(Color color) {
    return Container(
      height: 4,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color, color.withValues(alpha: 0.4)],
        ),
      ),
    );
  }

  Widget _buildCategoryIcon(Color color, IconData icon) {
    return Hero(
      tag: 'product-icon-${widget.product.id}',
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Icon(icon, color: color, size: 26),
      ),
    );
  }

  Widget _buildContent(
    ProductModel product,
    TextTheme textTheme,
    ColorScheme colorScheme,
    Color categoryColor,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Product name ───────────────────────
        Text(
          product.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),

        // ── Category chip ──────────────────────
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: categoryColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppRadius.full),
          ),
          child: Text(
            product.category,
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: categoryColor,
            ),
          ),
        ),
        const SizedBox(height: 8),

        // ── Quantity + stock badge ─────────────
        Row(
          children: [
            _buildStockBadge(product, colorScheme),
            const SizedBox(width: AppSpacing.sm),
            Text(
              'Qty: ${product.quantity}',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),

        // ── Last updated ──────────────────────
        Text(
          'Updated ${_formatDate(product.updatedAt)}',
          style: GoogleFonts.poppins(
            fontSize: 11,
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildStockBadge(ProductModel product, ColorScheme colorScheme) {
    Color color;
    String label;
    if (product.isOutOfStock) {
      color = colorScheme.error;
      label = 'Out of stock';
    } else if (product.isLowStock) {
      color = AppColors.warning;
      label = 'Low stock';
    } else {
      color = AppColors.success;
      label = 'In stock';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }

  Widget _buildActions(ColorScheme colorScheme, ProductModel product) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // ── Favorite ──────────────────────────
        _ActionButton(
          icon: product.favorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          color: product.favorite ? Colors.red : colorScheme.onSurfaceVariant,
          onTap: widget.onToggleFavorite,
          tooltip: product.favorite ? 'Remove from favorites' : 'Add to favorites',
        ),

        // ── Edit ──────────────────────────────
        _ActionButton(
          icon: Icons.edit_rounded,
          color: colorScheme.primary,
          onTap: widget.onEdit,
          tooltip: 'Edit product',
        ),

        // ── Delete ────────────────────────────
        _ActionButton(
          icon: Icons.delete_outline_rounded,
          color: colorScheme.error,
          onTap: widget.onDelete,
          tooltip: 'Delete product',
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inDays < 1) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'yesterday';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return DateFormat('MMM d, y').format(date);
  }
}

/// Small icon button used inside product card actions column.
class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.color,
    required this.onTap,
    required this.tooltip,
  });

  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(icon, size: 20, color: color),
        ),
      ),
    );
  }
}
