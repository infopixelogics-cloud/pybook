import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/transaction.dart';
import '../models/bank_account.dart';
import '../utils/format_utils.dart';

class PdfReportService {
  static final PdfReportService _instance = PdfReportService._internal();
  factory PdfReportService() => _instance;
  PdfReportService._internal();

  // Generate daily report PDF
  Future<Uint8List> generateDailyReport({
    required DateTime date,
    required List<Transaction> transactions,
    required List<BankAccount> accounts,
  }) async {
    final pdf = pw.Document();
    final dayTransactions = transactions.where((t) => 
        t.date.year == date.year && 
        t.date.month == date.month && 
        t.date.day == date.day
    ).toList();

    // Calculate totals
    final totalIncome = dayTransactions
        .where((t) => t.type == TransactionType.income)
        .fold(0.0, (sum, t) => sum + t.amount);
    
    final totalExpense = dayTransactions
        .where((t) => t.type == TransactionType.expense)
        .fold(0.0, (sum, t) => sum + t.amount);

    final netAmount = totalIncome - totalExpense;

    // Load logo
    final logoData = await rootBundle.load('assets/pybook-w.png');
    final logoImage = pw.MemoryImage(logoData.buffer.asUint8List());

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        header: (context) => _buildHeader(logoImage, 'Daily Report', date),
        footer: (context) => _buildFooter(context),
        build: (context) => [
          // Summary section
          _buildSummarySection(totalIncome, totalExpense, netAmount, dayTransactions.length),
          pw.SizedBox(height: 20),
          
          // Account balances
          _buildAccountBalances(accounts),
          pw.SizedBox(height: 20),
          
          // Transactions table
          if (dayTransactions.isNotEmpty) ...[
            _buildTransactionsTable(dayTransactions),
          ] else ...[
            _buildNoTransactionsMessage(),
          ],
          
          pw.SizedBox(height: 20),
          
          // Category breakdown
          if (dayTransactions.isNotEmpty)
            _buildCategoryBreakdown(dayTransactions),
        ],
      ),
    );

    return pdf.save();
  }

  // Generate date range report PDF
  Future<Uint8List> generateDateRangeReport({
    required DateTime startDate,
    required DateTime endDate,
    required List<Transaction> transactions,
    required List<BankAccount> accounts,
  }) async {
    final pdf = pw.Document();
    final rangeTransactions = transactions.where((t) => 
        t.date.isAfter(startDate.subtract(const Duration(days: 1))) &&
        t.date.isBefore(endDate.add(const Duration(days: 1)))
    ).toList();

    // Calculate totals
    final totalIncome = rangeTransactions
        .where((t) => t.type == TransactionType.income)
        .fold(0.0, (sum, t) => sum + t.amount);
    
    final totalExpense = rangeTransactions
        .where((t) => t.type == TransactionType.expense)
        .fold(0.0, (sum, t) => sum + t.amount);

    final netAmount = totalIncome - totalExpense;

    // Load logo
    final logoData = await rootBundle.load('assets/pybook-w.png');
    final logoImage = pw.MemoryImage(logoData.buffer.asUint8List());

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        header: (context) => _buildRangeHeader(logoImage, startDate, endDate),
        footer: (context) => _buildFooter(context),
        build: (context) => [
          // Summary section
          _buildSummarySection(totalIncome, totalExpense, netAmount, rangeTransactions.length),
          pw.SizedBox(height: 20),
          
          // Account balances
          _buildAccountBalances(accounts),
          pw.SizedBox(height: 20),
          
          // Daily breakdown
          _buildDailyBreakdown(rangeTransactions, startDate, endDate),
          pw.SizedBox(height: 20),
          
          // Category breakdown
          if (rangeTransactions.isNotEmpty)
            _buildCategoryBreakdown(rangeTransactions),
          
          pw.SizedBox(height: 20),
          
          // Detailed transactions
          if (rangeTransactions.isNotEmpty)
            _buildTransactionsTable(rangeTransactions),
        ],
      ),
    );

    return pdf.save();
  }

  // Header for daily report
  pw.Widget _buildHeader(pw.MemoryImage logo, String title, DateTime date) {
    return pw.Container(
      padding: const pw.EdgeInsets.only(bottom: 20),
      decoration: const pw.BoxDecoration(
        border: pw.Border(bottom: pw.BorderSide(width: 2)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Row(
            children: [
              pw.Container(
                width: 40,
                height: 40,
                decoration: pw.BoxDecoration(
                  color: PdfColors.black,
                  borderRadius: pw.BorderRadius.circular(8),
                ),
                child: pw.Padding(
                  padding: const pw.EdgeInsets.all(8),
                  child: pw.Image(logo),
                ),
              ),
              pw.SizedBox(width: 12),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'PyBook',
                    style: pw.TextStyle(
                      fontSize: 18,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Text(
                    'Expense Tracker',
                    style: const pw.TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Text(
                title,
                style: pw.TextStyle(
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.Text(
                FormatUtils.formatDate(date),
                style: const pw.TextStyle(fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Header for date range report
  pw.Widget _buildRangeHeader(pw.MemoryImage logo, DateTime startDate, DateTime endDate) {
    return pw.Container(
      padding: const pw.EdgeInsets.only(bottom: 20),
      decoration: const pw.BoxDecoration(
        border: pw.Border(bottom: pw.BorderSide(width: 2)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Row(
            children: [
              pw.Container(
                width: 40,
                height: 40,
                decoration: pw.BoxDecoration(
                  color: PdfColors.black,
                  borderRadius: pw.BorderRadius.circular(8),
                ),
                child: pw.Padding(
                  padding: const pw.EdgeInsets.all(8),
                  child: pw.Image(logo),
                ),
              ),
              pw.SizedBox(width: 12),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'PyBook',
                    style: pw.TextStyle(
                      fontSize: 18,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Text(
                    'Expense Tracker',
                    style: const pw.TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Text(
                'Financial Report',
                style: pw.TextStyle(
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.Text(
                '${FormatUtils.formatDate(startDate)} - ${FormatUtils.formatDate(endDate)}',
                style: const pw.TextStyle(fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Footer
  pw.Widget _buildFooter(pw.Context context) {
    return pw.Container(
      alignment: pw.Alignment.centerRight,
      margin: const pw.EdgeInsets.only(top: 20),
      child: pw.Text(
        'Generated by PyBook - Page ${context.pageNumber}',
        style: const pw.TextStyle(fontSize: 10),
      ),
    );
  }

  // Summary section
  pw.Widget _buildSummarySection(double income, double expense, double net, int transactionCount) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(16),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'Financial Summary',
            style: pw.TextStyle(
              fontSize: 16,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 12),
          pw.Row(
            children: [
              pw.Expanded(
                child: _buildSummaryCard('Total Income', FormatUtils.formatCurrency(income), PdfColors.green),
              ),
              pw.SizedBox(width: 16),
              pw.Expanded(
                child: _buildSummaryCard('Total Expense', FormatUtils.formatCurrency(expense), PdfColors.red),
              ),
            ],
          ),
          pw.SizedBox(height: 12),
          pw.Row(
            children: [
              pw.Expanded(
                child: _buildSummaryCard(
                  'Net Amount', 
                  FormatUtils.formatCurrency(net), 
                  net >= 0 ? PdfColors.green : PdfColors.red
                ),
              ),
              pw.SizedBox(width: 16),
              pw.Expanded(
                child: _buildSummaryCard('Total Transactions', transactionCount.toString(), PdfColors.blue),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Summary card
  pw.Widget _buildSummaryCard(String title, String value, PdfColor color) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        color: color.shade(0.1),
        borderRadius: pw.BorderRadius.circular(6),
        border: pw.Border.all(color: color),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            title,
            style: const pw.TextStyle(fontSize: 10),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: 14,
              fontWeight: pw.FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  // Account balances
  pw.Widget _buildAccountBalances(List<BankAccount> accounts) {
    if (accounts.isEmpty) return pw.SizedBox();

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'Account Balances',
          style: pw.TextStyle(
            fontSize: 16,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.SizedBox(height: 12),
        pw.Table(
          border: pw.TableBorder.all(),
          children: [
            // Header
            pw.TableRow(
              decoration: const pw.BoxDecoration(color: PdfColors.grey100),
              children: [
                _buildTableCell('Account Name', isHeader: true),
                _buildTableCell('Bank', isHeader: true),
                _buildTableCell('Type', isHeader: true),
                _buildTableCell('Balance', isHeader: true),
              ],
            ),
            // Data rows
            ...accounts.map((account) => pw.TableRow(
              children: [
                _buildTableCell(account.name),
                _buildTableCell(account.bankName),
                _buildTableCell(account.accountType.displayName),
                _buildTableCell(
                  FormatUtils.formatCurrency(account.balance),
                  alignment: pw.Alignment.centerRight,
                ),
              ],
            )),
          ],
        ),
      ],
    );
  }

  // Transactions table
  pw.Widget _buildTransactionsTable(List<Transaction> transactions) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'Transaction Details',
          style: pw.TextStyle(
            fontSize: 16,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.SizedBox(height: 12),
        pw.Table(
          border: pw.TableBorder.all(),
          columnWidths: {
            0: const pw.FixedColumnWidth(60),
            1: const pw.FlexColumnWidth(2),
            2: const pw.FlexColumnWidth(1.5),
            3: const pw.FlexColumnWidth(1),
            4: const pw.FixedColumnWidth(80),
          },
          children: [
            // Header
            pw.TableRow(
              decoration: const pw.BoxDecoration(color: PdfColors.grey100),
              children: [
                _buildTableCell('Date', isHeader: true),
                _buildTableCell('Description', isHeader: true),
                _buildTableCell('Category', isHeader: true),
                _buildTableCell('Type', isHeader: true),
                _buildTableCell('Amount', isHeader: true),
              ],
            ),
            // Data rows
            ...transactions.map((transaction) => pw.TableRow(
              children: [
                _buildTableCell(FormatUtils.formatDate(transaction.date)),
                _buildTableCell(transaction.description),
                _buildTableCell(transaction.category.name),
                _buildTableCell(transaction.type.displayName),
                _buildTableCell(
                  FormatUtils.formatCurrency(transaction.amount),
                  alignment: pw.Alignment.centerRight,
                  color: transaction.type == TransactionType.income 
                      ? PdfColors.green 
                      : PdfColors.red,
                ),
              ],
            )),
          ],
        ),
      ],
    );
  }

  // Category breakdown
  pw.Widget _buildCategoryBreakdown(List<Transaction> transactions) {
    final Map<String, double> categoryTotals = {};
    
    for (final transaction in transactions) {
      if (transaction.type == TransactionType.expense) {
        categoryTotals[transaction.category.name] = 
            (categoryTotals[transaction.category.name] ?? 0) + transaction.amount;
      }
    }

    final sortedCategories = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'Expense by Category',
          style: pw.TextStyle(
            fontSize: 16,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.SizedBox(height: 12),
        pw.Table(
          border: pw.TableBorder.all(),
          children: [
            pw.TableRow(
              decoration: const pw.BoxDecoration(color: PdfColors.grey100),
              children: [
                _buildTableCell('Category', isHeader: true),
                _buildTableCell('Amount', isHeader: true),
                _buildTableCell('Percentage', isHeader: true),
              ],
            ),
            ...sortedCategories.map((entry) {
              final percentage = (entry.value / categoryTotals.values.fold(0.0, (a, b) => a + b) * 100);
              return pw.TableRow(
                children: [
                  _buildTableCell(entry.key),
                  _buildTableCell(
                    FormatUtils.formatCurrency(entry.value),
                    alignment: pw.Alignment.centerRight,
                  ),
                  _buildTableCell(
                    '${percentage.toStringAsFixed(1)}%',
                    alignment: pw.Alignment.centerRight,
                  ),
                ],
              );
            }),
          ],
        ),
      ],
    );
  }

  // Daily breakdown for range reports
  pw.Widget _buildDailyBreakdown(List<Transaction> transactions, DateTime startDate, DateTime endDate) {
    final Map<String, Map<String, double>> dailyData = {};
    
    for (DateTime date = startDate; date.isBefore(endDate.add(const Duration(days: 1))); date = date.add(const Duration(days: 1))) {
      final dateKey = FormatUtils.formatDate(date);
      final dayTransactions = transactions.where((t) => 
          t.date.year == date.year && t.date.month == date.month && t.date.day == date.day).toList();
      
      final income = dayTransactions
          .where((t) => t.type == TransactionType.income)
          .fold(0.0, (sum, t) => sum + t.amount);
      
      final expense = dayTransactions
          .where((t) => t.type == TransactionType.expense)
          .fold(0.0, (sum, t) => sum + t.amount);
      
      dailyData[dateKey] = {'income': income, 'expense': expense};
    }

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'Daily Breakdown',
          style: pw.TextStyle(
            fontSize: 16,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.SizedBox(height: 12),
        pw.Table(
          border: pw.TableBorder.all(),
          children: [
            pw.TableRow(
              decoration: const pw.BoxDecoration(color: PdfColors.grey100),
              children: [
                _buildTableCell('Date', isHeader: true),
                _buildTableCell('Income', isHeader: true),
                _buildTableCell('Expense', isHeader: true),
                _buildTableCell('Net', isHeader: true),
              ],
            ),
            ...dailyData.entries.map((entry) {
              final income = entry.value['income']!;
              final expense = entry.value['expense']!;
              final net = income - expense;
              
              return pw.TableRow(
                children: [
                  _buildTableCell(entry.key),
                  _buildTableCell(
                    FormatUtils.formatCurrency(income),
                    alignment: pw.Alignment.centerRight,
                    color: income > 0 ? PdfColors.green : null,
                  ),
                  _buildTableCell(
                    FormatUtils.formatCurrency(expense),
                    alignment: pw.Alignment.centerRight,
                    color: expense > 0 ? PdfColors.red : null,
                  ),
                  _buildTableCell(
                    FormatUtils.formatCurrency(net),
                    alignment: pw.Alignment.centerRight,
                    color: net >= 0 ? PdfColors.green : PdfColors.red,
                  ),
                ],
              );
            }),
          ],
        ),
      ],
    );
  }

  // No transactions message
  pw.Widget _buildNoTransactionsMessage() {
    return pw.Container(
      padding: const pw.EdgeInsets.all(32),
      alignment: pw.Alignment.center,
      child: pw.Column(
        children: [
          pw.Text(
            'No Transactions Found',
            style: pw.TextStyle(
              fontSize: 18,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Text(
            'No transactions were recorded for this date.',
            style: const pw.TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }

  // Table cell helper
  pw.Widget _buildTableCell(
    String text, {
    bool isHeader = false,
    pw.Alignment alignment = pw.Alignment.centerLeft,
    PdfColor? color,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(8),
      alignment: alignment,
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: isHeader ? 10 : 9,
          fontWeight: isHeader ? pw.FontWeight.bold : pw.FontWeight.normal,
          color: color,
        ),
      ),
    );
  }

  // Save PDF to file
  Future<File> savePdfToFile(Uint8List pdfBytes, String fileName) async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/$fileName');
    await file.writeAsBytes(pdfBytes);
    return file;
  }

  // Share PDF
  Future<void> sharePdf(Uint8List pdfBytes, String fileName) async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/$fileName');
    await file.writeAsBytes(pdfBytes);
    
    await Share.shareXFiles(
      [XFile(file.path)],
      subject: 'PyBook Financial Report',
      text: 'Financial report generated by PyBook',
    );
  }

  // Print PDF
  Future<void> printPdf(Uint8List pdfBytes) async {
    await Printing.layoutPdf(onLayout: (format) => pdfBytes);
  }
}