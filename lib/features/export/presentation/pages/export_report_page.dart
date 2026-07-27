import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hupier/core/widgets/widgets.dart';
import 'package:hupier/features/export/domain/entities/export_format.dart';
import 'package:hupier/features/export/presentation/providers/export_provider.dart';
import 'package:intl/intl.dart';
import 'package:open_file/open_file.dart';
import 'package:share_plus/share_plus.dart';

class ExportReportPage extends ConsumerStatefulWidget {
  const ExportReportPage({super.key});

  @override
  ConsumerState<ExportReportPage> createState() => _ExportReportPageState();
}

class _ExportReportPageState extends ConsumerState<ExportReportPage> {
  ExportFormat _format = ExportFormat.csv;
  DateTime? _startDate;
  DateTime? _endDate;

  Future<void> _pickDate(BuildContext context, bool isStart) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _startDate = picked;
      } else {
        _endDate = picked;
      }
    });
  }

  Future<void> _export() async {
    await ref.read(exportProvider.notifier).export(
          _format,
          startDate: _startDate,
          endDate: _endDate,
        );
  }

  Future<void> _openOrShare(String path) async {
    final file = XFile(path);
    final box = context.findRenderObject() as RenderBox?;
    final origin = box != null
        ? box.localToGlobal(Offset.zero) & box.size
        : Rect.zero;
    await Share.shareXFiles(
      [file],
      sharePositionOrigin: origin,
    );
  }

  Future<void> _openFile(String path) async {
    await OpenFile.open(path);
  }

  @override
  Widget build(BuildContext context) {
    final exportState = ref.watch(exportProvider);

    ref.listen<AsyncValue<String?>>(exportProvider, (previous, next) {
      next.whenOrNull(
        data: (path) {
          if (path != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Đã xuất file: $path'),
                action: SnackBarAction(
                  label: 'Chia sẻ',
                  onPressed: () => _openOrShare(path),
                ),
              ),
            );
          }
        },
        error: (error, stack) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Xuất báo cáo thất bại: $error')),
          );
        },
      );
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Xuất báo cáo')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Định dạng', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            SegmentedButton<ExportFormat>(
              segments: ExportFormat.values
                  .map((f) => ButtonSegment<ExportFormat>(
                        value: f,
                        label: Text(f.displayName),
                      ))
                  .toList(),
              selected: <ExportFormat>{_format},
              onSelectionChanged: (value) => setState(() => _format = value.first),
            ),
            const SizedBox(height: 24),
            Text('Khoảng thời gian', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickDate(context, true),
                    icon: const Icon(Icons.calendar_today),
                    label: Text(_startDate == null
                        ? 'Từ ngày'
                        : DateFormat('dd/MM/yyyy').format(_startDate!)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickDate(context, false),
                    icon: const Icon(Icons.calendar_today),
                    label: Text(_endDate == null
                        ? 'Đến ngày'
                        : DateFormat('dd/MM/yyyy').format(_endDate!)),
                  ),
                ),
              ],
            ),
            if (_startDate != null || _endDate != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: TextButton(
                  onPressed: () => setState(() {
                    _startDate = null;
                    _endDate = null;
                  }),
                  child: const Text('Xóa bộ lọc thời gian'),
                ),
              ),
            const SizedBox(height: 32),
            AppButton(
              label: exportState.isLoading ? 'Đang xuất...' : 'Xuất báo cáo',
              onPressed: exportState.isLoading ? null : _export,
              variant: AppButtonVariant.primary,
              fullWidth: true,
            ),
            if (exportState case AsyncData(:final value) when value != null) ...[
              const SizedBox(height: 16),
              AppButton(
                label: 'Mở file',
                onPressed: () => _openFile(value),
                variant: AppButtonVariant.outline,
                fullWidth: true,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
