// ============================================================
// screens/add_edit_screen.dart
// Modal bottom sheet for adding and editing a product.
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/product_model.dart';
import '../services/firestore_service.dart';
import '../utils/constants.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_dialog.dart';

/// Opens the add/edit bottom sheet.  Pass [product] to pre-fill for editing.
Future<void> showAddEditSheet(
  BuildContext context, {
  ProductModel? product,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => AddEditScreen(product: product),
  );
}

class AddEditScreen extends StatefulWidget {
  const AddEditScreen({super.key, this.product});

  final ProductModel? product;

  @override
  State<AddEditScreen> createState() => _AddEditScreenState();
}

class _AddEditScreenState extends State<AddEditScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameCtrl;
  late TextEditingController _quantityCtrl;
  late TextEditingController _descCtrl;

  String _selectedCategory = AppCategories.list.first;
  bool _isFavorite = false;
  bool _isSaving = false;

  bool get _isEditing => widget.product != null;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _nameCtrl = TextEditingController(text: p?.name ?? '');
    _quantityCtrl = TextEditingController(
      text: p != null ? p.quantity.toString() : '',
    );
    _descCtrl = TextEditingController(text: p?.description ?? '');
    _selectedCategory = p?.category ?? AppCategories.list.first;
    _isFavorite = p?.favorite ?? false;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _quantityCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  // ── Save ────────────────────────────────────────────────
  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    try {
      final service = FirestoreService.instance;
      final quantity = int.parse(_quantityCtrl.text.trim());

      if (_isEditing) {
        await service.updateProduct(
          id: widget.product!.id,
          name: _nameCtrl.text,
          quantity: quantity,
          category: _selectedCategory,
          description: _descCtrl.text,
          favorite: _isFavorite,
          createdAt: widget.product!.createdAt,
        );
      } else {
        await service.addProduct(
          name: _nameCtrl.text,
          quantity: quantity,
          category: _selectedCategory,
          description: _descCtrl.text,
          favorite: _isFavorite,
        );
      }

      if (mounted) {
        Navigator.of(context).pop();
        showAppSnackBar(
          context,
          _isEditing
              ? '${_nameCtrl.text.trim()} updated successfully!'
              : '${_nameCtrl.text.trim()} added to inventory!',
          type: SnackBarType.success,
        );
      }
    } catch (e) {
      if (mounted) {
        showAppSnackBar(
          context,
          'Error: ${e.toString()}',
          type: SnackBarType.error,
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom;

    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.98,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            children: [
              // ── Drag handle ───────────────────────
              _buildDragHandle(colorScheme),

              // ── Header ────────────────────────────
              _buildHeader(colorScheme, textTheme),

              // ── Form ──────────────────────────────
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    0,
                    AppSpacing.lg,
                    bottomPadding + AppSpacing.md,
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: AppSpacing.md),
                        _buildNameField(colorScheme),
                        const SizedBox(height: AppSpacing.md),
                        _buildQuantityField(colorScheme),
                        const SizedBox(height: AppSpacing.md),
                        _buildCategorySelector(colorScheme, textTheme),
                        const SizedBox(height: AppSpacing.md),
                        _buildDescriptionField(),
                        const SizedBox(height: AppSpacing.md),
                        _buildFavoriteToggle(colorScheme, textTheme),
                        const SizedBox(height: AppSpacing.xl),
                        _buildButtons(context),
                        const SizedBox(height: AppSpacing.md),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ── UI sub-builders ─────────────────────────────────────

  Widget _buildDragHandle(ColorScheme scheme) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Center(
        child: Container(
          width: 40,
          height: 4,
          decoration: BoxDecoration(
            color: scheme.outlineVariant,
            borderRadius: BorderRadius.circular(AppRadius.full),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(ColorScheme scheme, TextTheme textTheme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.xs,
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(
              _isEditing ? Icons.edit_rounded : Icons.add_rounded,
              color: scheme.primary,
              size: 22,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isEditing ? 'Edit Product' : 'Add New Product',
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  _isEditing
                      ? 'Update the details below'
                      : 'Fill in the details to add to inventory',
                  style: textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close_rounded),
            style: IconButton.styleFrom(
              backgroundColor:
                  scheme.surfaceContainerHighest.withValues(alpha: 0.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNameField(ColorScheme scheme) {
    return _FieldLabel(
      label: 'Product Name',
      required: true,
      child: TextFormField(
        controller: _nameCtrl,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(
          hintText: 'e.g. Wireless Headphones',
          prefixIcon: Icon(Icons.inventory_2_outlined),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Product name is required';
          }
          if (value.trim().length < 2) {
            return 'Name must be at least 2 characters';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildQuantityField(ColorScheme scheme) {
    return _FieldLabel(
      label: 'Quantity',
      required: true,
      child: TextFormField(
        controller: _quantityCtrl,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: const InputDecoration(
          hintText: 'e.g. 100',
          prefixIcon: Icon(Icons.numbers_rounded),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Quantity is required';
          }
          final qty = int.tryParse(value.trim());
          if (qty == null) return 'Enter a valid number';
          if (qty < 0) return 'Quantity cannot be negative';
          return null;
        },
      ),
    );
  }

  Widget _buildCategorySelector(ColorScheme scheme, TextTheme textTheme) {
    return _FieldLabel(
      label: 'Category',
      required: true,
      child: DropdownButtonFormField<String>(
        initialValue: _selectedCategory,
        isExpanded: true,
        icon: const Icon(Icons.keyboard_arrow_down_rounded),
        decoration: const InputDecoration(
          prefixIcon: Icon(Icons.category_outlined),
        ),
        items: AppCategories.list.map((cat) {
          final color = AppCategories.colorFor(cat);
          return DropdownMenuItem<String>(
            value: cat,
            child: Row(
              children: [
                Icon(
                  AppCategories.iconFor(cat),
                  size: 18,
                  color: color,
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  cat,
                  style: GoogleFonts.poppins(fontSize: 14),
                ),
              ],
            ),
          );
        }).toList(),
        onChanged: (val) {
          if (val != null) setState(() => _selectedCategory = val);
        },
      ),
    );
  }

  Widget _buildDescriptionField() {
    return _FieldLabel(
      label: 'Description',
      child: TextFormField(
        controller: _descCtrl,
        maxLines: 3,
        maxLength: 300,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(
          hintText: 'Optional product description…',
          prefixIcon: Padding(
            padding: EdgeInsets.only(bottom: 48),
            child: Icon(Icons.notes_rounded),
          ),
          alignLabelWithHint: true,
        ),
      ),
    );
  }

  Widget _buildFavoriteToggle(ColorScheme scheme, TextTheme textTheme) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        children: [
          AnimatedSwitcher(
            duration: AppDuration.fast,
            child: Icon(
              _isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              key: ValueKey(_isFavorite),
              color: _isFavorite ? Colors.red : scheme.onSurfaceVariant,
              size: 24,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Mark as Favorite',
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'Add this product to your favorites list',
                  style: textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Switch(
            value: _isFavorite,
            onChanged: (val) => setState(() => _isFavorite = val),
          ),
        ],
      ),
    );
  }

  Widget _buildButtons(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: SecondaryButton(
            label: 'Cancel',
            onPressed: () => Navigator.of(context).pop(),
            icon: Icons.close_rounded,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          flex: 2,
          child: PrimaryButton(
            label: _isEditing ? 'Update Product' : 'Save Product',
            onPressed: _save,
            icon: _isEditing ? Icons.check_rounded : Icons.add_rounded,
            loading: _isSaving,
          ),
        ),
      ],
    );
  }
}

// ── Helper: labelled field wrapper ────────────────────────

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({
    required this.label,
    required this.child,
    this.required = false,
  });

  final String label;
  final Widget child;
  final bool required;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: label,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurface,
            ),
            children: required
                ? [
                    TextSpan(
                      text: ' *',
                      style: TextStyle(color: colorScheme.error),
                    ),
                  ]
                : [],
          ),
        ),
        const SizedBox(height: 6),
        child,
      ],
    );
  }
}
