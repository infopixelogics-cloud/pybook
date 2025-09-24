import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/transaction.dart';
import '../models/transaction_category.dart';

import '../providers/transaction_provider.dart';
import '../providers/bank_account_provider.dart';
import '../utils/format_utils.dart';

/// Chat Step Enum
enum ChatStep {
  welcome,
  transactionType,
  amount,
  category,
  description,
  platform,
  upiApp,
  confirmation,
  completed,
}

/// Chat Message Model
class ChatMessage {
  final String text;
  final bool isBot;
  final DateTime timestamp;
  final Widget? customWidget;

  ChatMessage({
    required this.text,
    required this.isBot,
    DateTime? timestamp,
    this.customWidget,
  }) : timestamp = timestamp ?? DateTime.now();
}

/// Add Transaction Screen - Chatbot Style
/// 
/// Conversational interface for adding transactions step by step
class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final List<ChatMessage> _messages = [];
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  
  ChatStep _currentStep = ChatStep.welcome;
  TransactionType? _selectedType;
  double? _amount;
  TransactionCategory? _selectedCategory;
  String? _description;
  String? _platform;
  String? _upiApp;
  
  final List<String> _platforms = [
    'Cash',
    'Credit Card',
    'Debit Card',
    'UPI/Digital Wallet',
    'Net Banking',
    'Cheque',
    'Other',
  ];

  final List<String> _upiApps = [
    'Google Pay',
    'PhonePe',
    'Paytm',
    'Amazon Pay',
    'BHIM UPI',
    'PayPal',
    'MobiKwik',
    'FreeCharge',
    'JioMoney',
    'Airtel Money',
    'SBI Pay',
    'ICICI iMobile',
    'HDFC PayZapp',
    'Axis Pay',
    'Other UPI App',
  ];

  @override
  void initState() {
    super.initState();
    _startConversation();
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _startConversation() {
    _addBotMessage(
      "Hello! I'm here to help you add a new transaction. 🤖\n\n"
      "Let's start by selecting the type of transaction you want to add:",
    );
    
    Future.delayed(const Duration(milliseconds: 500), () {
      _showTransactionTypeOptions();
    });
  }

  void _addBotMessage(String text, {Widget? customWidget}) {
    setState(() {
      _messages.add(ChatMessage(
        text: text,
        isBot: true,
        customWidget: customWidget,
      ));
    });
    _scrollToBottom();
  }

  void _addUserMessage(String text) {
    setState(() {
      _messages.add(ChatMessage(
        text: text,
        isBot: false,
      ));
    });
    _scrollToBottom();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _showTransactionTypeOptions() {
    setState(() {
      _currentStep = ChatStep.transactionType;
    });
    
    _addBotMessage(
      "Please choose the transaction type:",
      customWidget: Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () => _selectTransactionType(TransactionType.expense),
              icon: const Icon(Icons.money_off, color: Colors.red),
              label: const Text('Expense'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade50,
                foregroundColor: Colors.red,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () => _selectTransactionType(TransactionType.income),
              icon: const Icon(Icons.attach_money, color: Colors.green),
              label: const Text('Income'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green.shade50,
                foregroundColor: Colors.green,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _selectTransactionType(TransactionType type) {
    _selectedType = type;
    _addUserMessage(type == TransactionType.expense ? 'Expense' : 'Income');
    
    Future.delayed(const Duration(milliseconds: 500), () {
      _askForAmount();
    });
  }

  void _askForAmount() {
    setState(() {
      _currentStep = ChatStep.amount;
    });
    
    _addBotMessage(
      "Great! Now, what's the amount for this ${_selectedType == TransactionType.expense ? 'expense' : 'income'}?\n\n"
      "Please enter the amount (numbers only):",
    );
  }

  void _selectCategory(TransactionCategory category) {
    _selectedCategory = category;
    _addUserMessage(category.name);
    
    Future.delayed(const Duration(milliseconds: 500), () {
      _askForDescription();
    });
  }

  void _askForDescription() {
    setState(() {
      _currentStep = ChatStep.description;
    });
    
    _addBotMessage(
      "Perfect! Now, can you tell me what this ${_selectedType == TransactionType.expense ? 'expense' : 'income'} is for?\n\n"
      "Enter a brief description:",
    );
  }

  void _askForPlatform() {
    setState(() {
      _currentStep = ChatStep.platform;
    });
    
    _addBotMessage(
      "Almost done! How did you make this payment/receive this amount?",
      customWidget: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: _platforms.map((platform) {
          return ChoiceChip(
            label: Text(platform),
            selected: false,
            onSelected: (selected) {
              if (selected) {
                _selectPlatform(platform);
              }
            },
          );
        }).toList(),
      ),
    );
  }

  void _selectPlatform(String platform) {
    _platform = platform;
    _addUserMessage(platform);
    
    Future.delayed(const Duration(milliseconds: 500), () {
      if (platform.toLowerCase() == 'upi/digital wallet') {
        _showUpiAppSelection();
      } else {
        _showConfirmation();
      }
    });
  }

  void _showUpiAppSelection() {
    setState(() {
      _currentStep = ChatStep.upiApp;
    });
    
    _addBotMessage(
      "Which UPI app did you use for this transaction?",
      customWidget: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: _upiApps.map((upiApp) {
          return ChoiceChip(
            label: Text(upiApp),
            selected: false,
            onSelected: (selected) {
              if (selected) {
                _selectUpiApp(upiApp);
              }
            },
          );
        }).toList(),
      ),
    );
  }

  void _selectUpiApp(String upiApp) {
    _upiApp = upiApp;
    _addUserMessage(upiApp);
    
    Future.delayed(const Duration(milliseconds: 500), () {
      _showConfirmation();
    });
  }

  void _showConfirmation() {
    setState(() {
      _currentStep = ChatStep.confirmation;
    });
    
    final accountProvider = Provider.of<BankAccountProvider>(context, listen: false);
    final currentAccount = accountProvider.currentAccount;
    
    String paymentDetails = _platform!;
    if (_platform?.toLowerCase() == 'upi/digital wallet' && _upiApp != null) {
      paymentDetails = '$_platform ($_upiApp)';
    }
    
    _addBotMessage(
      "Perfect! Let me confirm the details:\n\n"
      "Type: ${_selectedType == TransactionType.expense ? 'Expense' : 'Income'}\n"
      "Amount: ${FormatUtils.formatCurrency(_amount!)}\n"
      "Category: ${_selectedCategory!.name}\n"
      "Description: $_description\n"
      "Payment Method: $paymentDetails\n"
      "Account: ${currentAccount?.name ?? 'Unknown'}\n\n"
      "Is this correct?",
      customWidget: Row(
        children: [
          Expanded(
            child: ElevatedButton(
              onPressed: _saveTransaction,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
              child: const Text('Confirm & Save'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: OutlinedButton(
              onPressed: _startOver,
              child: const Text('Start Over'),
            ),
          ),
        ],
      ),
    );
  }

  void _saveTransaction() async {
    final transactionProvider = Provider.of<TransactionProvider>(context, listen: false);
    final accountProvider = Provider.of<BankAccountProvider>(context, listen: false);
    final currentAccount = accountProvider.currentAccount;
    
    if (currentAccount == null) {
      _addBotMessage("Sorry, no account is selected. Please go back and select an account first.");
      return;
    }

    try {
      // Prepare notes with UPI app information if applicable
      String? transactionNotes;
      if (_platform?.toLowerCase() == 'upi/digital wallet' && _upiApp != null) {
        transactionNotes = 'Paid via $_upiApp';
      }

      await transactionProvider.createTransaction(
        description: _description!,
        amount: _amount!,
        type: _selectedType!,
        category: _selectedCategory!,
        accountType: currentAccount.accountType,
        bankAccountId: currentAccount.id,
        paymentPlatform: _getPlatformFromString(_platform!),
        date: DateTime.now(),
        notes: transactionNotes,
      );
      
      setState(() {
        _currentStep = ChatStep.completed;
      });

      _addBotMessage(
        "🎉 Fantastic! Your transaction has been saved successfully.\n\n"
        "The ${currentAccount.name} account balance has been updated.\n\n"
        "Would you like to add another transaction?",
        customWidget: Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: _startOver,
                child: const Text('Add Another'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Done'),
              ),
            ),
          ],
        ),
      );
    } catch (e) {
      _addBotMessage("Sorry, there was an error saving your transaction. Please try again.");
    }
  }

  void _startOver() {
    setState(() {
      _messages.clear();
      _currentStep = ChatStep.welcome;
      _selectedType = null;
      _amount = null;
      _selectedCategory = null;
      _description = null;
      _platform = null;
      _upiApp = null; // Reset UPI app selection
    });
    _textController.clear();
    _startConversation();
  }

  void _handleTextInput(String text) {
    if (text.trim().isEmpty) return;

    switch (_currentStep) {
      case ChatStep.amount:
        _handleAmountInput(text);
        break;
      case ChatStep.description:
        _handleDescriptionInput(text);
        break;
      default:
        break;
    }
    
    _textController.clear();
  }

  void _handleAmountInput(String text) {
    final amount = double.tryParse(text.replaceAll(',', ''));
    if (amount == null || amount <= 0) {
      _addBotMessage("Please enter a valid positive number for the amount. Try again:");
      return;
    }
    
    _amount = amount;
    _addUserMessage(FormatUtils.formatCurrency(amount));
    
    Future.delayed(const Duration(milliseconds: 500), () {
      _showCategoryOptions();
    });
  }

  void _handleDescriptionInput(String text) {
    if (text.trim().length < 3) {
      _addBotMessage("Please enter at least 3 characters for the description. Try again:");
      return;
    }
    
    _description = text.trim();
    _addUserMessage(_description!);
    
    Future.delayed(const Duration(milliseconds: 500), () {
      _askForPlatform();
    });
  }

  void _showCategoryOptions() {
    setState(() {
      _currentStep = ChatStep.category;
    });
    
    final categories = _selectedType == TransactionType.expense
        ? TransactionCategory.defaultExpenseCategories
        : TransactionCategory.defaultIncomeCategories;
    
    _addBotMessage(
      "Now, please select a category for this ${_selectedType == TransactionType.expense ? 'expense' : 'income'}:",
      customWidget: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: categories.map((category) {
          return ChoiceChip(
            label: Text(
              category.name,
              style: const TextStyle(fontSize: 12),
            ),
            selected: false,
            onSelected: (selected) {
              if (selected) {
                _selectCategory(category);
              }
            },
          );
        }).toList(),
      ),
    );
  }

  PaymentPlatform _getPlatformFromString(String platform) {
    switch (platform.toLowerCase()) {
      case 'cash':
        return PaymentPlatform.cash;
      case 'credit card':
      case 'debit card':
        return PaymentPlatform.card;
      case 'upi/digital wallet':
        return PaymentPlatform.digitalWallet;
      case 'net banking':
        return PaymentPlatform.netBanking;
      case 'cheque':
        return PaymentPlatform.cheque;
      default:
        return PaymentPlatform.other;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: const Text('Add Transaction'),
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _startOver,
            icon: const Icon(Icons.refresh),
            tooltip: 'Start Over',
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                return _buildMessageBubble(message);
              },
            ),
          ),
          if (_currentStep == ChatStep.amount || _currentStep == ChatStep.description)
            _buildInputArea(),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: message.isBot ? MainAxisAlignment.start : MainAxisAlignment.end,
        children: [
          if (message.isBot)
            CircleAvatar(
              radius: 16,
              backgroundColor: Theme.of(context).colorScheme.surface,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  width: 24,
                  height: 24,
                  color: Colors.black,
                  padding: const EdgeInsets.all(3),
                  child: Image.asset(
                    'assets/pybook-w.png',
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
          const SizedBox(width: 8),
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: message.isBot
                    ? Theme.of(context).colorScheme.primaryContainer
                    : Theme.of(context).colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (message.text.isNotEmpty)
                    Text(
                      message.text,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  if (message.customWidget != null) ...[
                    if (message.text.isNotEmpty) const SizedBox(height: 12),
                    message.customWidget!,
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          if (!message.isBot)
            CircleAvatar(
              radius: 16,
              backgroundColor: Theme.of(context).colorScheme.secondary,
              child: const Icon(Icons.person, size: 16, color: Colors.white),
            ),
        ],
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          top: BorderSide(
            color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _textController,
              decoration: InputDecoration(
                hintText: _currentStep == ChatStep.amount 
                    ? 'Enter amount (e.g., 500)'
                    : 'Enter description',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
              keyboardType: _currentStep == ChatStep.amount 
                  ? TextInputType.number
                  : TextInputType.text,
              inputFormatters: _currentStep == ChatStep.amount
                  ? [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))]
                  : null,
              onSubmitted: _handleTextInput,
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: () => _handleTextInput(_textController.text),
            icon: const Icon(Icons.send),
            style: IconButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}