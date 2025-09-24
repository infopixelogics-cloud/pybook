// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transaction.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class TransactionAdapter extends TypeAdapter<Transaction> {
  @override
  final int typeId = 3;

  @override
  Transaction read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Transaction(
      id: fields[0] as String,
      amount: fields[1] as double,
      type: fields[2] as TransactionType,
      category: fields[3] as TransactionCategory,
      description: fields[4] as String,
      date: fields[5] as DateTime,
      accountType: fields[6] as AccountType,
      bankAccountId: fields[7] as String,
      paymentPlatform: fields[8] as PaymentPlatform,
      recipientOrPayer: fields[9] as String?,
      notes: fields[10] as String?,
      createdAt: fields[11] as DateTime?,
      updatedAt: fields[12] as DateTime?,
      tags: fields[13] as String?,
      isRecurring: fields[14] as bool,
      referenceNumber: fields[15] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, Transaction obj) {
    writer
      ..writeByte(16)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.amount)
      ..writeByte(2)
      ..write(obj.type)
      ..writeByte(3)
      ..write(obj.category)
      ..writeByte(4)
      ..write(obj.description)
      ..writeByte(5)
      ..write(obj.date)
      ..writeByte(6)
      ..write(obj.accountType)
      ..writeByte(7)
      ..write(obj.bankAccountId)
      ..writeByte(8)
      ..write(obj.paymentPlatform)
      ..writeByte(9)
      ..write(obj.recipientOrPayer)
      ..writeByte(10)
      ..write(obj.notes)
      ..writeByte(11)
      ..write(obj.createdAt)
      ..writeByte(12)
      ..write(obj.updatedAt)
      ..writeByte(13)
      ..write(obj.tags)
      ..writeByte(14)
      ..write(obj.isRecurring)
      ..writeByte(15)
      ..write(obj.referenceNumber);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TransactionAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class PaymentPlatformAdapter extends TypeAdapter<PaymentPlatform> {
  @override
  final int typeId = 4;

  @override
  PaymentPlatform read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return PaymentPlatform.cash;
      case 1:
        return PaymentPlatform.card;
      case 2:
        return PaymentPlatform.upi;
      case 3:
        return PaymentPlatform.netBanking;
      case 4:
        return PaymentPlatform.cheque;
      case 5:
        return PaymentPlatform.digitalWallet;
      case 6:
        return PaymentPlatform.bankTransfer;
      case 7:
        return PaymentPlatform.other;
      default:
        return PaymentPlatform.cash;
    }
  }

  @override
  void write(BinaryWriter writer, PaymentPlatform obj) {
    switch (obj) {
      case PaymentPlatform.cash:
        writer.writeByte(0);
        break;
      case PaymentPlatform.card:
        writer.writeByte(1);
        break;
      case PaymentPlatform.upi:
        writer.writeByte(2);
        break;
      case PaymentPlatform.netBanking:
        writer.writeByte(3);
        break;
      case PaymentPlatform.cheque:
        writer.writeByte(4);
        break;
      case PaymentPlatform.digitalWallet:
        writer.writeByte(5);
        break;
      case PaymentPlatform.bankTransfer:
        writer.writeByte(6);
        break;
      case PaymentPlatform.other:
        writer.writeByte(7);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PaymentPlatformAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class TransactionTypeAdapter extends TypeAdapter<TransactionType> {
  @override
  final int typeId = 5;

  @override
  TransactionType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return TransactionType.income;
      case 1:
        return TransactionType.expense;
      default:
        return TransactionType.income;
    }
  }

  @override
  void write(BinaryWriter writer, TransactionType obj) {
    switch (obj) {
      case TransactionType.income:
        writer.writeByte(0);
        break;
      case TransactionType.expense:
        writer.writeByte(1);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TransactionTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
