import 'dart:io';
import 'dart:convert';

import 'package:hupier/features/account/domain/entities/account.dart';
import 'package:hupier/features/category/domain/entities/category.dart';
import 'package:hupier/features/category/domain/enums/category_type.dart';
import 'package:hupier/features/export/domain/entities/export_params.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class ExportService {
  String _accountName(int accountId, List<Account> accounts) {
    return accounts.firstWhere(
      (a) => a.id == accountId,
      orElse: () => Account(
        id: accountId,
        name: 'Ví #$accountId',
        type: null,
        initialBalance: 0,
        createdAt: null,
      ),
    ).name ?? 'Ví #$accountId';
  }

  String _categoryName(int categoryId, List<Category> categories) {
    return categories.firstWhere(
      (c) => c.id == categoryId,
      orElse: () => Category(
        id: categoryId,
        name: 'Danh mục #$categoryId',
        type: CategoryType.expense,
        icon: 'category',
        color: '#000000',
      ),
    ).name;
  }

  String _fileName(String extension, {String? suffix}) {
    final now = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    return 'hupier_${suffix ?? 'report'}_$now.$extension';
  }

  Future<String> exportCsv(ExportParams params) async {
    final buffer = StringBuffer();
    final currencyFormat = NumberFormat.currency(
      symbol: '₫',
      locale: 'vi_VN',
      decimalDigits: 0,
    );

    // Headers with UTF-8 BOM for proper Vietnamese character support
    buffer.write('﻿'); // UTF-8 BOM
    buffer.writeln('Ngày,Loại,Tài khoản,Danh mục,Số tiền,Ghi chú');

    double totalIncome = 0;
    double totalExpense = 0;

    for (final tx in params.transactions) {
      final row = [
        DateFormat('dd/MM/yyyy').format(tx.date),
        tx.type.displayName,
        _accountName(tx.accountId, params.accounts),
        _categoryName(tx.categoryId, params.categories),
        currencyFormat.format(tx.amount),
        tx.note ?? '',
      ];
      buffer.writeln(row.join(','));
      if (tx.type.name == 'income') {
        totalIncome += tx.amount;
      } else {
        totalExpense += tx.amount;
      }
    }

    // Summary
    buffer.writeln('');
    buffer.writeln('Tổng thu nhập,,,${currencyFormat.format(totalIncome)},');
    buffer.writeln('Tổng chi tiêu,,,${currencyFormat.format(totalExpense)},');
    buffer.writeln('Số dư,,,${currencyFormat.format(totalIncome - totalExpense)},');

    final dir = await getApplicationDocumentsDirectory();
    final path = '${dir.path}/${_fileName('csv')}';
    final file = File(path);

    // Try both UTF-8 and Windows-1258 encoding for better Excel compatibility
    try {
      await file.writeAsString(buffer.toString(), encoding: utf8);
    } catch (e) {
      // Fallback to latin1 if UTF-8 fails
      await file.writeAsString(buffer.toString(), encoding: latin1);
    }

    return path;
  }

  Future<String> exportPdf(ExportParams params) async {
    final pdf = pw.Document();
    final currency = NumberFormat.currency(symbol: '₫', locale: 'vi_VN');

    final rows = params.transactions.map((tx) {
      return {
        'date': DateFormat('dd/MM/yyyy').format(tx.date),
        'type': tx.type.displayName,
        'account': _accountName(tx.accountId, params.accounts),
        'category': _categoryName(tx.categoryId, params.categories),
        'amount': currency.format(tx.amount),
        'note': tx.note ?? '',
      };
    }).toList();

    double totalIncome = 0;
    double totalExpense = 0;
    for (final tx in params.transactions) {
      if (tx.type.name == 'income') {
        totalIncome += tx.amount;
      } else {
        totalExpense += tx.amount;
      }
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          pw.Text('Báo cáo giao dịch', style: pw.Theme.of(context).header0),
          pw.SizedBox(height: 8),
          pw.Text('Từ: ${params.startDate != null ? DateFormat('dd/MM/yyyy').format(params.startDate!) : "Tất cả"}'),
          pw.Text('Đến: ${params.endDate != null ? DateFormat('dd/MM/yyyy').format(params.endDate!) : "Tất cả"}'),
          pw.SizedBox(height: 16),
          pw.TableHelper.fromTextArray(
            headers: ['Ngày', 'Loại', 'Tài khoản', 'Danh mục', 'Số tiền', 'Ghi chú'],
            data: rows.map((r) => [r['date']!, r['type']!, r['account']!, r['category']!, r['amount']!, r['note']!]).toList(),
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
            cellAlignment: pw.Alignment.centerLeft,
          ),
          pw.SizedBox(height: 16),
          pw.Text('Tổng thu nhập: ${currency.format(totalIncome)}'),
          pw.Text('Tổng chi tiêu: ${currency.format(totalExpense)}'),
          pw.Text('Số dư: ${currency.format(totalIncome - totalExpense)}'),
        ],
      ),
    );

    final dir = await getApplicationDocumentsDirectory();
    final path = '${dir.path}/${_fileName('pdf')}';
    final file = File(path);
    await file.writeAsBytes(await pdf.save());

    return path;
  }
}
