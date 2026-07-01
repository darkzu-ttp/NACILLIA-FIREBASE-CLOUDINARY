// ============================================================
// utils/constants.dart
// App-wide constants: colors, spacing, strings, categories.
// ============================================================

import 'package:flutter/material.dart';

/// ── Brand colors ─────────────────────────────────────────
class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF3F51B5); // Deep Indigo
  static const Color primaryLight = Color(0xFF7986CB);
  static const Color primaryDark = Color(0xFF303F9F);

  static const Color secondary = Color(0xFF26A69A); // Teal
  static const Color secondaryLight = Color(0xFF80CBC4);
  static const Color secondaryDark = Color(0xFF00796B);

  static const Color background = Color(0xFFF5F7FA);
  static const Color surface = Colors.white;

  static const Color error = Color(0xFFE53935);
  static const Color success = Color(0xFF43A047);
  static const Color warning = Color(0xFFFF8F00);

  static const Color textPrimary = Color(0xFF1A1A2E);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textHint = Color(0xFFB0BEC5);

  static const Color divider = Color(0xFFE8EAF6);
  static const Color cardShadow = Color(0x1A3F51B5);

  // Dark theme surfaces
  static const Color darkBackground = Color(0xFF0F0F1A);
  static const Color darkSurface = Color(0xFF1A1A2E);
  static const Color darkCard = Color(0xFF16213E);
}

/// ── Spacing & sizing ─────────────────────────────────────
class AppSpacing {
  AppSpacing._();

  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;
}

/// ── Border radius ────────────────────────────────────────
class AppRadius {
  AppRadius._();

  static const double sm = 8.0;
  static const double md = 12.0;
  static const double card = 20.0;
  static const double button = 14.0;
  static const double fab = 18.0;
  static const double full = 100.0;
}

/// ── Elevation / shadow ───────────────────────────────────
class AppElevation {
  AppElevation._();

  static const double card = 4.0;
  static const double modal = 8.0;
  static const double fab = 6.0;
}

/// ── Durations ────────────────────────────────────────────
class AppDuration {
  AppDuration._();

  static const Duration fast = Duration(milliseconds: 200);
  static const Duration normal = Duration(milliseconds: 350);
  static const Duration slow = Duration(milliseconds: 500);
}

/// ── Firestore ────────────────────────────────────────────
class FirestoreKeys {
  FirestoreKeys._();

  static const String collection = 'products';
  static const String fieldName = 'name';
  static const String fieldQuantity = 'quantity';
  static const String fieldCategory = 'category';
  static const String fieldDescription = 'description';
  static const String fieldFavorite = 'favorite';
  static const String fieldCreatedAt = 'createdAt';
  static const String fieldUpdatedAt = 'updatedAt';
}

/// ── Product categories ───────────────────────────────────
class AppCategories {
  AppCategories._();

  static const List<String> list = [
    'Electronics',
    'Clothing',
    'Food & Beverage',
    'Office Supplies',
    'Furniture',
    'Tools & Hardware',
    'Health & Beauty',
    'Sports',
    'Books',
    'Toys',
    'Other',
  ];

  static IconData iconFor(String category) {
    switch (category) {
      case 'Electronics':
        return Icons.devices_rounded;
      case 'Clothing':
        return Icons.checkroom_rounded;
      case 'Food & Beverage':
        return Icons.fastfood_rounded;
      case 'Office Supplies':
        return Icons.business_center_rounded;
      case 'Furniture':
        return Icons.chair_rounded;
      case 'Tools & Hardware':
        return Icons.construction_rounded;
      case 'Health & Beauty':
        return Icons.spa_rounded;
      case 'Sports':
        return Icons.sports_basketball_rounded;
      case 'Books':
        return Icons.menu_book_rounded;
      case 'Toys':
        return Icons.toys_rounded;
      default:
        return Icons.inventory_2_rounded;
    }
  }

  static Color colorFor(String category) {
    switch (category) {
      case 'Electronics':
        return const Color(0xFF5C6BC0);
      case 'Clothing':
        return const Color(0xFFEC407A);
      case 'Food & Beverage':
        return const Color(0xFFFF7043);
      case 'Office Supplies':
        return const Color(0xFF42A5F5);
      case 'Furniture':
        return const Color(0xFF8D6E63);
      case 'Tools & Hardware':
        return const Color(0xFF78909C);
      case 'Health & Beauty':
        return const Color(0xFFAB47BC);
      case 'Sports':
        return const Color(0xFF26A69A);
      case 'Books':
        return const Color(0xFF66BB6A);
      case 'Toys':
        return const Color(0xFFFFCA28);
      default:
        return AppColors.primary;
    }
  }
}

/// ── Sort options ─────────────────────────────────────────
enum SortOption {
  nameAsc,
  nameDesc,
  quantityAsc,
  quantityDesc,
  newest,
  oldest,
}

extension SortOptionLabel on SortOption {
  String get label {
    switch (this) {
      case SortOption.nameAsc:
        return 'Name (A → Z)';
      case SortOption.nameDesc:
        return 'Name (Z → A)';
      case SortOption.quantityAsc:
        return 'Quantity (Low → High)';
      case SortOption.quantityDesc:
        return 'Quantity (High → Low)';
      case SortOption.newest:
        return 'Newest First';
      case SortOption.oldest:
        return 'Oldest First';
    }
  }

  IconData get icon {
    switch (this) {
      case SortOption.nameAsc:
      case SortOption.nameDesc:
        return Icons.sort_by_alpha_rounded;
      case SortOption.quantityAsc:
      case SortOption.quantityDesc:
        return Icons.format_list_numbered_rounded;
      case SortOption.newest:
      case SortOption.oldest:
        return Icons.access_time_rounded;
    }
  }
}

/// ── Filter options ───────────────────────────────────────
enum FilterOption { all, favorites }
