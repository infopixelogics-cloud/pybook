import 'package:hive/hive.dart';
import 'account_type.dart';

part 'bank_account.g.dart';

/// Bank Account Model
/// 
/// Represents a bank account with balance tracking and account type
/// Supports both personal and company accounts
@HiveType(typeId: 0)
class BankAccount extends HiveObject {
  /// Unique identifier for the account
  @HiveField(0)
  String id;

  /// Account display name (e.g., "Personal Savings", "Company Current")
  @HiveField(1)
  String name;

  /// Current account balance
  @HiveField(2)
  double balance;

  /// Account type (Personal or Company)
  @HiveField(3)
  AccountType accountType;

  /// Bank name or financial institution
  @HiveField(4)
  String bankName;

  /// Account creation date
  @HiveField(5)
  DateTime createdAt;

  /// Last update timestamp
  @HiveField(6)
  DateTime updatedAt;

  /// Account description or notes
  @HiveField(7)
  String? description;

  /// Constructor
  BankAccount({
    required this.id,
    required this.name,
    required this.balance,
    required this.accountType,
    required this.bankName,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.description,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  /// Update account balance
  /// 
  /// [amount] - Amount to add/subtract (positive for credit, negative for debit)
  /// [updateTimestamp] - Whether to update the updatedAt field
  void updateBalance(double amount, {bool updateTimestamp = true}) {
    balance += amount;
    if (updateTimestamp) {
      updatedAt = DateTime.now();
    }
  }

  /// Set new balance
  /// 
  /// [newBalance] - New balance amount
  void setBalance(double newBalance) {
    balance = newBalance;
    updatedAt = DateTime.now();
  }

  /// Check if account has sufficient balance for a transaction
  /// 
  /// [amount] - Amount to check against current balance
  /// Returns true if balance is sufficient
  bool hasSufficientBalance(double amount) {
    return balance >= amount;
  }

  /// Create a copy of the account with updated fields
  BankAccount copyWith({
    String? id,
    String? name,
    double? balance,
    AccountType? accountType,
    String? bankName,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? description,
  }) {
    return BankAccount(
      id: id ?? this.id,
      name: name ?? this.name,
      balance: balance ?? this.balance,
      accountType: accountType ?? this.accountType,
      bankName: bankName ?? this.bankName,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      description: description ?? this.description,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'balance': balance,
      'accountType': accountType.toString(),
      'bankName': bankName,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'description': description,
    };
  }

  /// Create from JSON
  factory BankAccount.fromJson(Map<String, dynamic> json) {
    return BankAccount(
      id: json['id'],
      name: json['name'],
      balance: json['balance'].toDouble(),
      accountType: AccountType.fromString(json['accountType']),
      bankName: json['bankName'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      description: json['description'],
    );
  }

  @override
  String toString() {
    return 'BankAccount(id: $id, name: $name, balance: $balance, accountType: $accountType, bankName: $bankName)';
  }
}