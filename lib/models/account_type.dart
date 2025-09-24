import 'package:hive/hive.dart';

part 'account_type.g.dart';

/// Account Type Enumeration
/// 
/// Defines the types of accounts supported in PyBook
/// - Personal: For individual expense tracking
/// - Company: For Pydart Inteli Corp Pvt Ltd business expenses
@HiveType(typeId: 10)
enum AccountType {
  @HiveField(0)
  personal('Personal', 'person'),
  
  @HiveField(1)
  company('Company', 'business');

  const AccountType(this.displayName, this.iconName);

  /// Human-readable display name
  final String displayName;
  
  /// Icon identifier for UI representation
  final String iconName;

  /// Convert from string representation
  static AccountType fromString(String value) {
    switch (value.toLowerCase()) {
      case 'personal':
        return AccountType.personal;
      case 'company':
        return AccountType.company;
      default:
        return AccountType.personal;
    }
  }

  /// Convert to string representation
  @override
  String toString() => name;
}