import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import '../services/pdf_report_service.dart';
import '../providers/transaction_provider.dart';
import '../providers/bank_account_provider.dart';
import '../models/transaction.dart';
import '../utils/format_utils.dart';

class ExportReportsScreen extends StatefulWidget {
  const ExportReportsScreen({Key? key}) : super(key: key);

  @override
  State<ExportReportsScreen> createState() => _ExportReportsScreenState();
}

class _ExportReportsScreenState extends State<ExportReportsScreen> {
  final PdfReportService _pdfService = PdfReportService();
  
  DateTime _selectedDate = DateTime.now();
  DateTime? _startDate;
  DateTime? _endDate;
  String _reportType = 'daily'; // 'daily' or 'range'
  bool _isGenerating = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Export Reports'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Consumer2<TransactionProvider, BankAccountProvider>(
        builder: (context, transactionProvider, accountProvider, child) {
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Report type selection
                _buildReportTypeSelector(),
                const SizedBox(height: 24),

                // Date selection based on report type
                if (_reportType == 'daily') ...[
                  _buildDailyDateSelector(),
                ] else ...[
                  _buildDateRangeSelector(),
                ],
                
                const SizedBox(height: 32),

                // Preview section
                _buildPreviewSection(transactionProvider, accountProvider),
                
                const SizedBox(height: 32),

                // Export buttons
                _buildExportButtons(transactionProvider, accountProvider),
                
                const SizedBox(height: 16),

                // Recent exports (if any)
                _buildRecentExports(),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildReportTypeSelector() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Report Type',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: RadioListTile<String>(
                    title: const Text('Daily Report'),
                    subtitle: const Text('Single day transactions'),
                    value: 'daily',
                    groupValue: _reportType,
                    onChanged: (value) {
                      setState(() {
                        _reportType = value!;
                        _startDate = null;
                        _endDate = null;
                      });
                    },
                  ),
                ),
                Expanded(
                  child: RadioListTile<String>(
                    title: const Text('Date Range'),
                    subtitle: const Text('Custom date range'),
                    value: 'range',
                    groupValue: _reportType,
                    onChanged: (value) {
                      setState(() {
                        _reportType = value!;
                      });
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDailyDateSelector() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select Date',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                );
                if (date != null) {
                  setState(() {
                    _selectedDate = date;
                  });
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                decoration: BoxDecoration(
                  border: Border.all(color: Theme.of(context).dividerColor),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today),
                    const SizedBox(width: 12),
                    Text(
                      FormatUtils.formatDate(_selectedDate),
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const Spacer(),
                    const Icon(Icons.arrow_drop_down),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateRangeSelector() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select Date Range',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: _startDate ?? DateTime.now().subtract(const Duration(days: 7)),
                        firstDate: DateTime(2020),
                        lastDate: _endDate ?? DateTime.now(),
                      );
                      if (date != null) {
                        setState(() {
                          _startDate = date;
                          if (_endDate != null && _endDate!.isBefore(date)) {
                            _endDate = null;
                          }
                        });
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                      decoration: BoxDecoration(
                        border: Border.all(color: Theme.of(context).dividerColor),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('From Date', style: TextStyle(fontSize: 12)),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.calendar_today, size: 16),
                              const SizedBox(width: 8),
                              Text(
                                _startDate != null 
                                    ? FormatUtils.formatDate(_startDate!)
                                    : 'Select start date',
                                style: TextStyle(
                                  color: _startDate != null 
                                      ? Theme.of(context).textTheme.bodyLarge?.color
                                      : Theme.of(context).hintColor,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: InkWell(
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: _endDate ?? DateTime.now(),
                        firstDate: _startDate ?? DateTime(2020),
                        lastDate: DateTime.now(),
                      );
                      if (date != null) {
                        setState(() {
                          _endDate = date;
                        });
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                      decoration: BoxDecoration(
                        border: Border.all(color: Theme.of(context).dividerColor),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('To Date', style: TextStyle(fontSize: 12)),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.calendar_today, size: 16),
                              const SizedBox(width: 8),
                              Text(
                                _endDate != null 
                                    ? FormatUtils.formatDate(_endDate!)
                                    : 'Select end date',
                                style: TextStyle(
                                  color: _endDate != null 
                                      ? Theme.of(context).textTheme.bodyLarge?.color
                                      : Theme.of(context).hintColor,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (_startDate != null && _endDate != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, size: 16),
                    const SizedBox(width: 8),
                    Text(
                      'Range: ${_endDate!.difference(_startDate!).inDays + 1} days',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPreviewSection(TransactionProvider transactionProvider, BankAccountProvider accountProvider) {
    List<dynamic> relevantTransactions;
    
    if (_reportType == 'daily') {
      relevantTransactions = transactionProvider.transactions.where((t) => 
          t.date.year == _selectedDate.year && 
          t.date.month == _selectedDate.month && 
          t.date.day == _selectedDate.day
      ).toList();
    } else if (_startDate != null && _endDate != null) {
      relevantTransactions = transactionProvider.transactions.where((t) => 
          t.date.isAfter(_startDate!.subtract(const Duration(days: 1))) &&
          t.date.isBefore(_endDate!.add(const Duration(days: 1)))
      ).toList();
    } else {
      relevantTransactions = [];
    }

    final totalIncome = relevantTransactions
        .where((t) => t.type == TransactionType.income)
        .fold(0.0, (sum, t) => sum + t.amount);
    
    final totalExpense = relevantTransactions
        .where((t) => t.type == TransactionType.expense)
        .fold(0.0, (sum, t) => sum + t.amount);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Report Preview',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildPreviewCard(
                    'Total Income',
                    FormatUtils.formatCurrency(totalIncome),
                    Icons.trending_up,
                    Colors.green,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildPreviewCard(
                    'Total Expense',
                    FormatUtils.formatCurrency(totalExpense),
                    Icons.trending_down,
                    Colors.red,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildPreviewCard(
                    'Net Amount',
                    FormatUtils.formatCurrency(totalIncome - totalExpense),
                    Icons.account_balance_wallet,
                    totalIncome - totalExpense >= 0 ? Colors.green : Colors.red,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildPreviewCard(
                    'Transactions',
                    '${relevantTransactions.length}',
                    Icons.receipt_long,
                    Theme.of(context).primaryColor,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreviewCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    color: color.withOpacity(0.8),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExportButtons(TransactionProvider transactionProvider, BankAccountProvider accountProvider) {
    final canExport = _reportType == 'daily' || (_startDate != null && _endDate != null);
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Export Options',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: canExport && !_isGenerating
                        ? () => _exportPdf('share', transactionProvider, accountProvider)
                        : null,
                    icon: _isGenerating 
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.share),
                    label: const Text('Share PDF'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: canExport && !_isGenerating
                        ? () => _exportPdf('save', transactionProvider, accountProvider)
                        : null,
                    icon: const Icon(Icons.save),
                    label: const Text('Save PDF'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: canExport && !_isGenerating
                    ? () => _exportPdf('print', transactionProvider, accountProvider)
                    : null,
                icon: const Icon(Icons.print),
                label: const Text('Print PDF'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentExports() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Export Tips',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            _buildTipItem(
              Icons.picture_as_pdf,
              'PDF Format',
              'Reports are generated in PDF format for easy sharing and printing.',
            ),
            _buildTipItem(
              Icons.date_range,
              'Date Selection',
              'Choose daily reports for specific dates or date ranges for period analysis.',
            ),
            _buildTipItem(
              Icons.analytics,
              'Detailed Analysis',
              'Reports include transaction details, category breakdowns, and account balances.',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTipItem(IconData icon, String title, String description) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Theme.of(context).primaryColor),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).textTheme.bodySmall?.color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _exportPdf(String action, TransactionProvider transactionProvider, BankAccountProvider accountProvider) async {
    if (_isGenerating) return;

    setState(() {
      _isGenerating = true;
    });

    try {
      Uint8List pdfBytes;
      String fileName;

      if (_reportType == 'daily') {
        pdfBytes = await _pdfService.generateDailyReport(
          date: _selectedDate,
          transactions: transactionProvider.transactions,
          accounts: accountProvider.accounts,
        );
        fileName = 'PyBook_Daily_Report_${FormatUtils.formatDate(_selectedDate).replaceAll('/', '_')}.pdf';
      } else {
        pdfBytes = await _pdfService.generateDateRangeReport(
          startDate: _startDate!,
          endDate: _endDate!,
          transactions: transactionProvider.transactions,
          accounts: accountProvider.accounts,
        );
        fileName = 'PyBook_Report_${FormatUtils.formatDate(_startDate!).replaceAll('/', '_')}_to_${FormatUtils.formatDate(_endDate!).replaceAll('/', '_')}.pdf';
      }

      switch (action) {
        case 'share':
          await _pdfService.sharePdf(pdfBytes, fileName);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('PDF report shared successfully!'),
                backgroundColor: Colors.green,
              ),
            );
          }
          break;
        
        case 'save':
          String? selectedDirectory = await FilePicker.platform.getDirectoryPath();
          if (selectedDirectory != null) {
            final file = await _pdfService.savePdfToFile(pdfBytes, fileName);
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('PDF saved to: ${file.path}'),
                  backgroundColor: Colors.green,
                ),
              );
            }
          }
          break;
        
        case 'print':
          await _pdfService.printPdf(pdfBytes);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Print dialog opened!'),
                backgroundColor: Colors.blue,
              ),
            );
          }
          break;
      }

      // Provide haptic feedback
      HapticFeedback.lightImpact();

    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error generating PDF: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isGenerating = false;
        });
      }
    }
  }
}