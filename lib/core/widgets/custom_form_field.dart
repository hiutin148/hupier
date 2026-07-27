import 'package:flutter/material.dart';

/// Form field TỔNG QUÁT cho bất kỳ kiểu dữ liệu nào (bool, int, String,
/// enum, object tùy ý...), không chỉ riêng text.
///
/// Bản chất đây là wrapper quanh [FormField]<T> của Flutter — cái mà
/// [TextFormField] cũng được xây dựng từ đó. Bạn tự quyết định UI hiển thị
/// qua [builder], còn widget này lo phần: label, error text, validate,
/// và đồng bộ giá trị với [FormState].
///
/// Ví dụ dùng cho Switch:
/// ```dart
/// CustomFormField<bool>(
///   label: 'Nhận thông báo',
///   initialValue: false,
///   validator: (value) {
///     if (value != true) return 'Bạn phải đồng ý để tiếp tục';
///     return null;
///   },
///   builder: (state) {
///     return Switch(
///       value: state.value ?? false,
///       onChanged: (v) => state.didChange(v),
///     );
///   },
/// )
/// ```
class CustomFormField<T> extends FormField<T> {
  CustomFormField({
    super.key,
    required Widget Function(FormFieldState<T> state) builder,
    super.initialValue,
    super.validator,
    super.onSaved,
    super.autovalidateMode = AutovalidateMode.onUserInteraction,
    this.label,
    this.helperText,
  }) : super(
    builder: (state) {
      return _CustomFormFieldLayout<T>(
        state: state,
        label: label,
        helperText: helperText,
        child: builder(state),
      );
    },
  );

  final String? label;
  final String? helperText;
}

class _CustomFormFieldLayout<T> extends StatelessWidget {
  const _CustomFormFieldLayout({
    required this.state,
    required this.child,
    this.label,
    this.helperText,
  });

  final FormFieldState<T> state;
  final Widget child;
  final String? label;
  final String? helperText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasError = state.hasError;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text(
            label!,
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w600,
              color: hasError
                  ? theme.colorScheme.error
                  : theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 6),
        ],
        child,
        if (hasError || helperText != null) ...[
          const SizedBox(height: 4),
          Text(
            hasError ? state.errorText! : helperText!,
            style: theme.textTheme.bodySmall?.copyWith(
              color: hasError
                  ? theme.colorScheme.error
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}