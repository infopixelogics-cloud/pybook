import 'package:hive/hive.dart';
import 'account_type.dart';
import 'transaction_category.dart';

part 'transaction.g.dart';

/// Payment Platform Enumeration
/// 
/// Defines the platforms/methods used for payments
@HiveType(typeId: 4)
enum PaymentPlatform {
  @HiveField(0)
  cash('Cash', 'money'),
  @HiveField(1)
  card('Debit/Credit Card', 'credit_card'),
  @HiveField(2)
  upi('UPI', 'smartphone'),
  @HiveField(3)
  netBanking('Net Banking', 'account_balance'),
  @HiveField(4)
  cheque('Cheque', 'receipt'),
  @HiveField(5)
  digitalWallet('Digital Wallet', 'account_balance_wallet'),
  @HiveField(6)
  bankTransfer('Bank Transfer', 'swap_horiz'),
  @HiveField(7)
  other('Other', 'more_horiz');

  const PaymentPlatform(this.displayName, this.iconName);

  /// Human-readable display name
  final String displayName;
  
  /// Icon identifier for UI representation
  final String iconName;

  /// Convert from string representation
  static PaymentPlatform fromString(String value) {
    for (PaymentPlatform platform in PaymentPlatform.values) {
      if (platform.name.toLowerCase() == value.toLowerCase()) {
        return platform;
      }
    }
    return PaymentPlatform.other;
  }
}

/// Transaction Type Enumeration
/// 
/// Defines whether a transaction is income or expense
@HiveType(typeId: 5)
enum TransactionType {
  @HiveField(0)
  income('Income', 'add_circle', '#4CAF50'),
  @HiveField(1)
  expense('Expense', 'remove_circle', '#F44336');

  const TransactionType(this.displayName, this.iconName, this.color);

  /// Human-readable display name
  final String displayName;
  
  /// Icon identifier for UI representation
  final String iconName;
  
  /// Default color for this transaction type
  final String color;
}

/// Transaction Model
/// 
/// Represents a financial transaction (income or expense)
/// Includes comprehensive details for tracking and analysis
@HiveType(typeId: 3)
class Transaction extends HiveObject {
  /// Unique identifier for the transaction
  @HiveField(0)
  String id;

  /// Transaction amount (always positive, type determines income/expense)
  @HiveField(1)
  double amount;

  /// Transaction type (Income or Expense)
  @HiveField(2)
  TransactionType type;

  /// Transaction category
  @HiveField(3)
  TransactionCategory category;

  /// Transaction description or note
  @HiveField(4)
  String description;

  /// Date when the transaction occurred
  @HiveField(5)
  DateTime date;

  /// Account type (Personal or Company)
  @HiveField(6)
  AccountType accountType;

  /// Bank account ID associated with this transaction
  @HiveField(7)
  String bankAccountId;

  /// Payment platform used
  @HiveField(8)
  PaymentPlatform paymentPlatform;

  /// Recipient or payer name (for expenses: "to whom", for income: "from whom")
  @HiveField(9)
  String? recipientOrPayer;

  /// Additional notes or comments
  @HiveField(10)
  String? notes;

  /// Transaction creation timestamp
  @HiveField(11)
  DateTime createdAt;

  /// Last update timestamp
  @HiveField(12)
  DateTime updatedAt;

  /// Tags for better organization (comma-separated string)
  @HiveField(13)
  String? tags;

  /// Whether this is a recurring transaction
  @HiveField(14)
  bool isRecurring;

  /// Reference number or transaction ID from payment platform
  @HiveField(15)
  String? referenceNumber;

  /// Constructor
  Transaction({
    required this.id,
    required this.amount,
    required this.type,
    required this.category,
    required this.description,
    required this.date,
    required this.accountType,
    required this.bankAccountId,
    required this.paymentPlatform,
    this.recipientOrPayer,
    this.notes,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.tags,
    this.isRecurring = false,
    this.referenceNumber,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  /// Get the signed amount (negative for expenses, positive for income)
  double get signedAmount => type == TransactionType.expense ? -amount : amount;

  /// Get formatted amount string with currency symbol
  String get formattedAmount {
    final symbol = type == TransactionType.expense ? '-₹' : '+₹';
    return '$symbol${amount.toStringAsFixed(2)}';
  }

  /// Check if transaction is income
  bool get isIncome => type == TransactionType.income;

  /// Get transaction tags as a list
  List<String> get tagList {
    if (tags == null || tags!.isEmpty) return [];
    return tags!.split(',').map((tag) => tag.trim()).where((tag) => tag.isNotEmpty).toList();
  }

  /// Set transaction tags from a list
  void setTags(List<String> tagList) {
    tags = tagList.join(', ');
    updatedAt = DateTime.now();
  }

  /// Add a tag to the transaction
  void addTag(String tag) {
    final currentTags = tagList;
    if (!currentTags.contains(tag.trim())) {
      currentTags.add(tag.trim());
      setTags(currentTags);
    }
  }

  /// Remove a tag from the transaction
  void removeTag(String tag) {
    final currentTags = tagList;
    currentTags.remove(tag.trim());
    setTags(currentTags);
  }

  /// Check if transaction matches search criteria
  bool matchesSearch(String searchTerm) {
    final term = searchTerm.toLowerCase();
    return description.toLowerCase().contains(term) ||
           category.name.toLowerCase().contains(term) ||
           (recipientOrPayer?.toLowerCase().contains(term) ?? false) ||
           (notes?.toLowerCase().contains(term) ?? false) ||
           tagList.any((tag) => tag.toLowerCase().contains(term));
  }

  /// Create a copy with updated fields
  Transaction copyWith({
    String? id,
    double? amount,
    TransactionType? type,
    TransactionCategory? category,
    String? description,
    DateTime? date,
    AccountType? accountType,
    String? bankAccountId,
    PaymentPlatform? paymentPlatform,
    String? recipientOrPayer,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? tags,
    bool? isRecurring,
    String? referenceNumber,
  }) {
    return Transaction(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      category: category ?? this.category,
      description: description ?? this.description,
      date: date ?? this.date,
      accountType: accountType ?? this.accountType,
      bankAccountId: bankAccountId ?? this.bankAccountId,
      paymentPlatform: paymentPlatform ?? this.paymentPlatform,
      recipientOrPayer: recipientOrPayer ?? this.recipientOrPayer,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      tags: tags ?? this.tags,
      isRecurring: isRecurring ?? this.isRecurring,
      referenceNumber: referenceNumber ?? this.referenceNumber,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'amount': amount,
      'type': type.name,
      'category': category.toJson(),
      'description': description,
      'date': date.toIso8601String(),
      'accountType': accountType.toString(),
      'bankAccountId': bankAccountId,
      'paymentPlatform': paymentPlatform.name,
      'recipientOrPayer': recipientOrPayer,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'tags': tags,
      'isRecurring': isRecurring,
      'referenceNumber': referenceNumber,
    };
  }

  /// Create from JSON
  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'],
      amount: json['amount'].toDouble(),
      type: json['type'] == 'income' ? TransactionType.income : TransactionType.expense,
      category: TransactionCategory.fromJson(json['category']),
      description: json['description'],
      date: DateTime.parse(json['date']),
      accountType: AccountType.fromString(json['accountType']),
      bankAccountId: json['bankAccountId'],
      paymentPlatform: PaymentPlatform.fromString(json['paymentPlatform']),
      recipientOrPayer: json['recipientOrPayer'],
      notes: json['notes'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      tags: json['tags'],
      isRecurring: json['isRecurring'] ?? false,
      referenceNumber: json['referenceNumber'],
    );
  }

  @override
  String toString() {
    return 'Transaction(id: $id, amount: $amount, type: $type, description: $description, date: $date)';
  }
}