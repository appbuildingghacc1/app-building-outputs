enum TxCategory {
  transfer,
  received,
  deposit,
  bill,
  airtime,
  salary,
  groceries,
  dining,
  other,
}

enum TxDirection { incoming, outgoing }

enum ReceiptType { transfer, deposit, bill, airtime }

enum BillCategory { telecom, electricity, water }

extension ReceiptTypeLabel on ReceiptType {
  String get label {
    switch (this) {
      case ReceiptType.transfer:
        return 'تحويل';
      case ReceiptType.deposit:
        return 'إيداع';
      case ReceiptType.bill:
        return 'سداد فاتورة';
      case ReceiptType.airtime:
        return 'شحن رصيد';
    }
  }
}

extension BillCategoryLabel on BillCategory {
  String get label {
    switch (this) {
      case BillCategory.telecom:
        return 'اتصالات وشحن رصيد';
      case BillCategory.electricity:
        return 'كهرباء';
      case BillCategory.water:
        return 'مياه';
    }
  }
}

class Customer {
  Customer({
    required this.id,
    required this.name,
    required this.phone,
    required this.pin,
    required this.accountNumber,
    required this.balance,
    required this.vipNumber,
    required this.joinedAt,
  });

  final String id;
  final String name;
  final String phone;
  String pin;
  final String accountNumber;
  double balance;
  final int? vipNumber;
  final DateTime joinedAt;

  bool get isVip => vipNumber != null;
}

class Beneficiary {
  Beneficiary({
    required this.id,
    required this.name,
    required this.handle,
    required this.bankName,
    this.accountId,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String handle;
  final String bankName;
  final String? accountId;
  final DateTime createdAt;

  bool get isSoda => accountId != null;
}

class Biller {
  const Biller({
    required this.id,
    required this.name,
    required this.handle,
    required this.category,
  });

  final String id;
  final String name;
  final String handle;
  final BillCategory category;
}

class WalletTransaction {
  WalletTransaction({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.direction,
    required this.category,
    required this.timestamp,
    this.receiptId,
    this.counterparty,
  });

  final String id;
  final String title;
  final String subtitle;
  final double amount;
  final TxDirection direction;
  final TxCategory category;
  final DateTime timestamp;
  final String? receiptId;
  final String? counterparty;

  double get signedAmount =>
      direction == TxDirection.incoming ? amount : -amount;
}

class Receipt {
  Receipt({
    required this.id,
    required this.ownerId,
    required this.type,
    required this.direction,
    required this.amount,
    required this.timestamp,
    required this.senderName,
    required this.senderHandle,
    required this.recipientName,
    required this.recipientHandle,
    required this.note,
    required this.reference,
    required this.verificationCode,
    required this.transactionId,
  });

  final String id;
  final String ownerId;
  final ReceiptType type;
  final TxDirection direction;
  final double amount;
  final DateTime timestamp;
  final String senderName;
  final String senderHandle;
  final String recipientName;
  final String recipientHandle;
  final String note;
  final String reference;
  final String verificationCode;
  final String transactionId;

  String get counterpartyName =>
      direction == TxDirection.incoming ? senderName : recipientName;
}

class TransferOutcome {
  const TransferOutcome._(this.receipt, this.error);

  const TransferOutcome.success(Receipt receipt) : this._(receipt, null);

  const TransferOutcome.failure(String error) : this._(null, error);

  final Receipt? receipt;
  final String? error;

  bool get ok => receipt != null;
}

class RegistrationResult {
  const RegistrationResult._(this.customer, this.error);

  const RegistrationResult.success(Customer customer) : this._(customer, null);

  const RegistrationResult.failure(String error) : this._(null, error);

  final Customer? customer;
  final String? error;

  bool get ok => customer != null;
}

class BeneficiaryResult {
  const BeneficiaryResult._(this.beneficiary, this.error);

  const BeneficiaryResult.success(Beneficiary beneficiary)
      : this._(beneficiary, null);

  const BeneficiaryResult.failure(String error) : this._(null, error);

  final Beneficiary? beneficiary;
  final String? error;

  bool get ok => beneficiary != null;
}
