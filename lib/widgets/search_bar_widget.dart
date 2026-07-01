// ============================================================
// widgets/search_bar_widget.dart
// Animated expandable search bar for the AppBar.
// ============================================================

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/constants.dart';

class SearchBarWidget extends StatefulWidget {
  const SearchBarWidget({
    super.key,
    required this.onChanged,
    required this.onClear,
    this.initialValue = '',
  });

  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final String initialValue;

  @override
  State<SearchBarWidget> createState() => _SearchBarWidgetState();
}

class _SearchBarWidgetState extends State<SearchBarWidget>
    with SingleTickerProviderStateMixin {
  late TextEditingController _controller;
  late AnimationController _animController;
  late Animation<double> _widthAnim;

  bool _hasFocus = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
    _animController = AnimationController(
      vsync: this,
      duration: AppDuration.normal,
    );
    _widthAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeInOut,
    );
    if (widget.initialValue.isNotEmpty) _animController.value = 1;
  }

  @override
  void dispose() {
    _controller.dispose();
    _animController.dispose();
    super.dispose();
  }

  void _onFocusChange(bool focused) {
    setState(() => _hasFocus = focused);
    if (focused) {
      _animController.forward();
    } else if (_controller.text.isEmpty) {
      _animController.reverse();
    }
  }

  void _clear() {
    _controller.clear();
    widget.onChanged('');
    widget.onClear();
    if (!_hasFocus) _animController.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Focus(
      onFocusChange: _onFocusChange,
      child: AnimatedContainer(
        duration: AppDuration.normal,
        curve: Curves.easeInOut,
        height: 46,
        decoration: BoxDecoration(
          color: _hasFocus
              ? colorScheme.primaryContainer.withValues(alpha: 0.5)
              : colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(AppRadius.full),
          border: Border.all(
            color: _hasFocus
                ? colorScheme.primary.withValues(alpha: 0.5)
                : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            const SizedBox(width: AppSpacing.md),
            Icon(
              Icons.search_rounded,
              size: 20,
              color: _hasFocus
                  ? colorScheme.primary
                  : colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: TextField(
                controller: _controller,
                onChanged: widget.onChanged,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: colorScheme.onSurface,
                ),
                decoration: InputDecoration(
                  hintText: 'Search products…',
                  hintStyle: GoogleFonts.poppins(
                    fontSize: 14,
                    color: colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  isDense: true,
                  filled: false,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
            // ── Clear button ────────────────────────
            AnimatedBuilder(
              animation: _widthAnim,
              builder: (context, child) {
                return SizeTransition(
                  axis: Axis.horizontal,
                  sizeFactor: _widthAnim,
                  child: child,
                );
              },
              child: IconButton(
                icon: const Icon(Icons.close_rounded, size: 18),
                onPressed: _clear,
                color: colorScheme.onSurfaceVariant,
                splashRadius: 16,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(
                  minWidth: 36,
                  minHeight: 36,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
          ],
        ),
      ),
    );
  }
}
