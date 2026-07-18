import 'package:flutter/material.dart';

/// Bọc quanh 1 màn hình để show loading overlay khi đang gọi API,
/// mà không làm mất state của widget con bên dưới (vẫn giữ trong tree).
///
/// Cách dùng:
/// ```dart
/// LoadingOverlay(
///   isLoading: state.isLoading,
///   child: YourScreenContent(),
/// )
/// ```
class LoadingOverlay extends StatelessWidget {
  const LoadingOverlay({
    super.key,
    required this.isLoading,
    required this.child,
    this.message,
  });

  final bool isLoading;
  final Widget child;
  final String? message;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (isLoading)
          Positioned.fill(
            child: ColoredBox(
              color: Colors.black.withValues(alpha: 0.25),
              child: Center(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(),
                        if (message != null) ...[
                          const SizedBox(height: 12),
                          Text(message!),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Loading nhỏ gọn để đặt giữa 1 vùng (VD: giữa ListView khi load more).
class InlineLoading extends StatelessWidget {
  const InlineLoading({super.key, this.size = 24});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: size,
        height: size,
        child: const CircularProgressIndicator(strokeWidth: 2.5),
      ),
    );
  }
}