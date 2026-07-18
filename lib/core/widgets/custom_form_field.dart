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
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            if (label != null)
              Expanded(
                child: Text(
                  label!,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: hasError ? theme.colorScheme.error : null,
                  ),
                ),
              ),
            child,
          ],
        ),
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

/// ----------------------------------------------------------------
/// Ví dụ: form có Switch, Checkbox nhóm, và Rating (int) dùng chung
/// CustomFormField<T>
/// ----------------------------------------------------------------
class PreferencesFormExample extends StatefulWidget {
  const PreferencesFormExample({super.key});

  @override
  State<PreferencesFormExample> createState() =>
      _PreferencesFormExampleState();
}

class _PreferencesFormExampleState extends State<PreferencesFormExample> {
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tuỳ chọn')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Switch — dữ liệu kiểu bool
              CustomFormField<bool>(
                label: 'Đồng ý điều khoản sử dụng',
                initialValue: false,
                validator: (value) {
                  if (value != true) return 'Bạn phải đồng ý để tiếp tục';
                  return null;
                },
                builder: (state) => Switch(
                  value: state.value ?? false,
                  onChanged: (v) => state.didChange(v),
                ),
              ),
              const SizedBox(height: 12),

              // 2. Chip lựa chọn — dữ liệu kiểu enum
              CustomFormField<_Gender>(
                label: 'Giới tính',
                validator: (value) =>
                value == null ? 'Vui lòng chọn giới tính' : null,
                builder: (state) => Wrap(
                  spacing: 8,
                  children: _Gender.values.map((g) {
                    final selected = state.value == g;
                    return ChoiceChip(
                      label: Text(g.label),
                      selected: selected,
                      onSelected: (_) => state.didChange(g),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 12),

              // 3. Slider — dữ liệu kiểu double
              CustomFormField<double>(
                label: 'Mức độ hài lòng',
                initialValue: 5,
                helperText: 'Kéo để đánh giá từ 0-10',
                builder: (state) => SizedBox(
                  width: 200,
                  child: Slider(
                    value: state.value ?? 5,
                    min: 0,
                    max: 10,
                    divisions: 10,
                    label: state.value?.toStringAsFixed(0),
                    onChanged: (v) => state.didChange(v),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              FilledButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    // TODO: xử lý submit
                  }
                },
                child: const Text('Xác nhận'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _Gender {
  male('Nam'),
  female('Nữ'),
  other('Khác');

  const _Gender(this.label);
  final String label;
}