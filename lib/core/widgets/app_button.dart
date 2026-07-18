import 'package:flutter/material.dart';

enum AppButtonVariant { primary, secondary, outline, text }

/// Nút bấm dùng chung cho toàn app.
///
/// Best practices áp dụng:
/// - Dùng `Theme.of(context).colorScheme` thay vì hard-code màu
///   => tự đổi theo light/dark theme.
/// - const constructor khi có thể để giảm rebuild.
/// - Có sẵn trạng thái `loading` và `disabled` (onPressed == null).
/// - Tách `_buildChild` riêng để dễ đọc, dễ test.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.isLoading = false,
    this.icon,
    this.fullWidth = true,
    this.height = 48,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool isLoading;
  final IconData? icon;
  final bool fullWidth;
  final double height;

  bool get _disabled => onPressed == null || isLoading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final child = _buildChild(theme);

    final Widget button = switch (variant) {
      AppButtonVariant.primary => FilledButton(
        onPressed: _disabled ? null : onPressed,
        style: FilledButton.styleFrom(
          minimumSize: Size(fullWidth ? double.infinity : 0, height),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: child,
      ),
      AppButtonVariant.secondary => FilledButton.tonal(
        onPressed: _disabled ? null : onPressed,
        style: FilledButton.styleFrom(
          minimumSize: Size(fullWidth ? double.infinity : 0, height),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: child,
      ),
      AppButtonVariant.outline => OutlinedButton(
        onPressed: _disabled ? null : onPressed,
        style: OutlinedButton.styleFrom(
          minimumSize: Size(fullWidth ? double.infinity : 0, height),
          side: BorderSide(color: theme.colorScheme.outline),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: child,
      ),
      AppButtonVariant.text => TextButton(
        onPressed: _disabled ? null : onPressed,
        style: TextButton.styleFrom(
          minimumSize: Size(fullWidth ? double.infinity : 0, height),
        ),
        child: child,
      ),
    };

    return button;
  }

  Widget _buildChild(ThemeData theme) {
    if (isLoading) {
      final color = variant == AppButtonVariant.primary
          ? theme.colorScheme.onPrimary
          : theme.colorScheme.primary;
      return SizedBox(
        height: 20,
        width: 20,
        child: CircularProgressIndicator(strokeWidth: 2.4, color: color),
      );
    }

    if (icon != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 8),
          Text(label),
        ],
      );
    }

    return Text(label);
  }
}