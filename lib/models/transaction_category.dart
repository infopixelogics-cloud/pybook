import 'package:hive/hive.dart';

part 'transaction_category.g.dart';

/// Transaction Category Type
/// 
/// Defines whether the category is for income or expense
@HiveType(typeId: 2)
enum CategoryType {
  @HiveField(0)
  income,
  @HiveField(1)
  expense,
}

/// Transaction Category Model
/// 
/// Represents categories for organizing transactions
/// Includes predefined categories and supports custom categories
@HiveType(typeId: 1)
class TransactionCategory extends HiveObject {
  /// Unique identifier for the category
  @HiveField(0)
  String id;

  /// Category name (e.g., "Food", "Salary", "Transportation")
  @HiveField(1)
  String name;

  /// Category type (Income or Expense)
  @HiveField(2)
  CategoryType type;

  /// Icon name for UI representation
  @HiveField(3)
  String iconName;

  /// Category color (hex string)
  @HiveField(4)
  String color;

  /// Whether this is a predefined category or user-created
  @HiveField(5)
  bool isPredefined;

  /// Category description
  @HiveField(6)
  String? description;

  /// Creation timestamp
  @HiveField(7)
  DateTime createdAt;

  /// Constructor
  TransactionCategory({
    required this.id,
    required this.name,
    required this.type,
    required this.iconName,
    required this.color,
    this.isPredefined = false,
    this.description,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  /// Predefined Expense Categories
  static List<TransactionCategory> get defaultExpenseCategories => [
        TransactionCategory(
          id: 'exp_food',
          name: 'Food & Dining',
          type: CategoryType.expense,
          iconName: 'restaurant',
          color: '#FF9800',
          isPredefined: true,
        ),
        TransactionCategory(
          id: 'exp_transport',
          name: 'Transportation',
          type: CategoryType.expense,
          iconName: 'directions_car',
          color: '#2196F3',
          isPredefined: true,
        ),
        TransactionCategory(
          id: 'exp_shopping',
          name: 'Shopping',
          type: CategoryType.expense,
          iconName: 'shopping_cart',
          color: '#E91E63',
          isPredefined: true,
        ),
        TransactionCategory(
          id: 'exp_utilities',
          name: 'Utilities',
          type: CategoryType.expense,
          iconName: 'electrical_services',
          color: '#795548',
          isPredefined: true,
        ),
        TransactionCategory(
          id: 'exp_entertainment',
          name: 'Entertainment',
          type: CategoryType.expense,
          iconName: 'movie',
          color: '#9C27B0',
          isPredefined: true,
        ),
        TransactionCategory(
          id: 'exp_healthcare',
          name: 'Healthcare',
          type: CategoryType.expense,
          iconName: 'medical_services',
          color: '#4CAF50',
          isPredefined: true,
        ),
        TransactionCategory(
          id: 'exp_education',
          name: 'Education',
          type: CategoryType.expense,
          iconName: 'school',
          color: '#3F51B5',
          isPredefined: true,
        ),
        TransactionCategory(
          id: 'exp_office',
          name: 'Office Supplies',
          type: CategoryType.expense,
          iconName: 'business_center',
          color: '#607D8B',
          isPredefined: true,
        ),
        TransactionCategory(
          id: 'exp_other',
          name: 'Other Expenses',
          type: CategoryType.expense,
          iconName: 'more_horiz',
          color: '#9E9E9E',
          isPredefined: true,
        ),
      ];

  /// Predefined Income Categories
  static List<TransactionCategory> get defaultIncomeCategories => [
        TransactionCategory(
          id: 'inc_salary',
          name: 'Salary',
          type: CategoryType.income,
          iconName: 'account_balance_wallet',
          color: '#4CAF50',
          isPredefined: true,
        ),
        TransactionCategory(
          id: 'inc_business',
          name: 'Business Income',
          type: CategoryType.income,
          iconName: 'business',
          color: '#2196F3',
          isPredefined: true,
        ),
        TransactionCategory(
          id: 'inc_investment',
          name: 'Investments',
          type: CategoryType.income,
          iconName: 'trending_up',
          color: '#FF9800',
          isPredefined: true,
        ),
        TransactionCategory(
          id: 'inc_freelance',
          name: 'Freelancing',
          type: CategoryType.income,
          iconName: 'computer',
          color: '#9C27B0',
          isPredefined: true,
        ),
        TransactionCategory(
          id: 'inc_bonus',
          name: 'Bonus',
          type: CategoryType.income,
          iconName: 'card_giftcard',
          color: '#E91E63',
          isPredefined: true,
        ),
        TransactionCategory(
          id: 'inc_other',
          name: 'Other Income',
          type: CategoryType.income,
          iconName: 'more_horiz',
          color: '#607D8B',
          isPredefined: true,
        ),
      ];

  /// Get all default categories
  static List<TransactionCategory> get allDefaultCategories => [
        ...defaultExpenseCategories,
        ...defaultIncomeCategories,
      ];

  /// Create a copy with updated fields
  TransactionCategory copyWith({
    String? id,
    String? name,
    CategoryType? type,
    String? iconName,
    String? color,
    bool? isPredefined,
    String? description,
    DateTime? createdAt,
  }) {
    return TransactionCategory(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      iconName: iconName ?? this.iconName,
      color: color ?? this.color,
      isPredefined: isPredefined ?? this.isPredefined,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type.name,
      'iconName': iconName,
      'color': color,
      'isPredefined': isPredefined,
      'description': description,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  /// Create from JSON
  factory TransactionCategory.fromJson(Map<String, dynamic> json) {
    return TransactionCategory(
      id: json['id'],
      name: json['name'],
      type: json['type'] == 'income' ? CategoryType.income : CategoryType.expense,
      iconName: json['iconName'],
      color: json['color'],
      isPredefined: json['isPredefined'] ?? false,
      description: json['description'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  @override
  String toString() {
    return 'TransactionCategory(id: $id, name: $name, type: $type)';
  }
}