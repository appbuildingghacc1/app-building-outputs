import 'package:flutter/material.dart';

import 'models.dart';
import 'utils.dart';

class BankController extends ChangeNotifier {
  BankController() {
    _seed();
  }

  static const String demoPhone = '0900000001';
  static const String demoPin = '1234';
  static const int vipLimit = 5;
  static const double maxOperationAmount = 50000000;

  static const List<String> beneficiaryBanks = [
    'بنك الخرطوم',
    'فوربنك',
    'بنك فيصل الإسلامي',
    'بنك الجزيرة',
    'SODA BANK',
  ];

  final List<Customer> _customers = [];
  final Map<String, List<Beneficiary>> _beneficiaries = {};
  final Map<String, List<WalletTransaction>> _transactions = {};
  final Map<String, List<Receipt>> _receipts = {};

  final List<Biller> _billers = const [
    Biller(
      id: 'biller_zain',
      name: 'زين السودان',
      handle: '1800123456',
      category: BillCategory.telecom,
    ),
    Biller(
      id: 'biller_mtn',
      name: 'MTN السودان',
      handle: '1800234567',
      category: BillCategory.telecom,
    ),
    Biller(
      id: 'biller_sudani',
      name: 'سوداني',
      handle: '1800345678',
      category: BillCategory.telecom,
    ),
    Biller(
      id: 'biller_elec',
      name: 'كهرباء ولاية الخرطوم',
      handle: '1100001001',
      category: BillCategory.electricity,
    ),
    Biller(
      id: 'biller_water',
      name: 'مياه ولاية الخرطوم',
      handle: '1100002002',
      category: BillCategory.water,
    ),
  ];

  String? _currentCustomerId;
  int _customerSeq = 1;
  int _seq = 1;
  bool _bootstrapping = true;
  bool _reduceMotion = false;
  ThemeMode _themeMode = ThemeMode.system;
  int _sheenTick = 0;

  bool get isBootstrapping => _bootstrapping;
  bool get isAuthenticated => currentCustomer != null;
  ThemeMode get themeMode => _themeMode;
  bool get reduceMotion => _reduceMotion;
  int get sheenTick => _sheenTick;
  List<Biller> get billers => _billers;

  Customer? get currentCustomer {
    final id = _currentCustomerId;
    if (id == null) return null;
    for (final customer in _customers) {
      if (customer.id == id) return customer;
    }
    return null;
  }

  int get vipTaken => _customers.where((customer) => customer.isVip).length;

  int get vipRemaining {
    final left = vipLimit - vipTaken;
    return left < 0 ? 0 : left;
  }

  List<Beneficiary> get beneficiaries {
    final customer = currentCustomer;
    if (customer == null) return const [];
    return List<Beneficiary>.unmodifiable(
      _beneficiaries[customer.id] ?? const [],
    );
  }

  List<WalletTransaction> get transactions {
    final customer = currentCustomer;
    if (customer == null) return const [];
    final list = List<WalletTransaction>.from(
      _transactions[customer.id] ?? const [],
    );
    list.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return List<WalletTransaction>.unmodifiable(list);
  }

  List<Receipt> get receipts {
    final customer = currentCustomer;
    if (customer == null) return const [];
    final list = List<Receipt>.from(_receipts[customer.id] ?? const []);
    list.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return List<Receipt>.unmodifiable(list);
  }

  double get sentThisMonth {
    final now = DateTime.now();
    var total = 0.0;
    for (final tx in transactions) {
      if (tx.direction == TxDirection.outgoing &&
          tx.timestamp.year == now.year &&
          tx.timestamp.month == now.month) {
        total += tx.amount;
      }
    }
    return roundMoney(total);
  }

  double get receivedThisMonth {
    final now = DateTime.now();
    var total = 0.0;
    for (final tx in transactions) {
      if (tx.direction == TxDirection.incoming &&
          tx.timestamp.year == now.year &&
          tx.timestamp.month == now.month) {
        total += tx.amount;
      }
    }
    return roundMoney(total);
  }

  Future<void> bootstrap() async {
    if (!_bootstrapping) return;
    await Future<void>.delayed(const Duration(milliseconds: 650));
    _bootstrapping = false;
    notifyListeners();
  }

  Future<void> refresh() async {
    await Future<void>.delayed(const Duration(milliseconds: 420));
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
  }

  void setReduceMotion(bool value) {
    if (_reduceMotion == value) return;
    _reduceMotion = value;
    notifyListeners();
  }

  String? login({required String phone, required String pin}) {
    final normalized = normalizePhone(phone);
    Customer? match;
    for (final customer in _customers) {
      if (customer.phone == normalized) {
        match = customer;
        break;
      }
    }
    if (match == null || match.pin != pin) {
      return 'رقم الهاتف أو رمز الدخول غير صحيح';
    }
    _currentCustomerId = match.id;
    notifyListeners();
    return null;
  }

  String? loginDemo() => login(phone: demoPhone, pin: demoPin);

  RegistrationResult register({
    required String name,
    required String phone,
    required String pin,
  }) {
    final cleanName = name.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (cleanName.length < 2) {
      return const RegistrationResult.failure(
        'أدخل اسمك الكامل، حرفان على الأقل',
      );
    }
    final normalized = normalizePhone(phone);
    if (!RegExp(r'^09\d{8}$').hasMatch(normalized)) {
      return const RegistrationResult.failure(
        'أدخل رقم هاتف سوداني صحيحاً مثل 0912345678',
      );
    }
    for (final customer in _customers) {
      if (customer.phone == normalized) {
        return const RegistrationResult.failure(
          'هذا الرقم مسجل لدينا بالفعل. يمكنك تسجيل الدخول به.',
        );
      }
    }
    if (!RegExp(r'^\d{4}$').hasMatch(pin)) {
      return const RegistrationResult.failure(
        'رمز الدخول يجب أن يتكون من 4 أرقام',
      );
    }

    final customerId = _customerSeq++;
    final customer = Customer(
      id: 'cus_$customerId',
      name: cleanName,
      phone: normalized,
      pin: pin,
      accountNumber: '1001${customerId.toString().padLeft(8, '0')}',
      balance: 0,
      vipNumber: _nextVipNumber(),
      joinedAt: DateTime.now(),
    );
    _customers.add(customer);
    _transactions[customer.id] = [];
    _receipts[customer.id] = [];
    _beneficiaries[customer.id] = _seedBeneficiariesFor(customer);
    _currentCustomerId = customer.id;
    notifyListeners();
    return RegistrationResult.success(customer);
  }

  void logout() {
    _currentCustomerId = null;
    notifyListeners();
  }

  TransferOutcome transfer({
    required String beneficiaryId,
    required double amount,
    required String pin,
    String note = '',
    DateTime? at,
  }) {
    final sender = currentCustomer;
    if (sender == null) {
      return const TransferOutcome.failure(
        'انتهت الجلسة. سجّل الدخول للمتابعة.',
      );
    }
    Beneficiary? beneficiary;
    for (final item in _beneficiaries[sender.id] ?? const <Beneficiary>[]) {
      if (item.id == beneficiaryId) {
        beneficiary = item;
        break;
      }
    }
    if (beneficiary == null) {
      return const TransferOutcome.failure(
        'المستلم غير متاح. اختر مستلماً آخر.',
      );
    }
    if (pin != sender.pin) {
      return const TransferOutcome.failure('رمز الدخول غير صحيح');
    }
    final amountError = _validateAmount(amount);
    if (amountError != null) return TransferOutcome.failure(amountError);
    final value = roundMoney(amount);
    if (value > sender.balance + 0.0001) {
      return TransferOutcome.failure(
        'الرصيد غير كافٍ. المتاح لديك ${formatSdg(sender.balance)}',
      );
    }

    Customer? recipient;
    if (beneficiary.accountId != null) {
      recipient = _customerById(beneficiary.accountId!);
      if (recipient == null) {
        return const TransferOutcome.failure(
          'حساب المستلم غير متاح حالياً. حاول لاحقاً.',
        );
      }
      if (recipient.id == sender.id) {
        return const TransferOutcome.failure(
          'لا يمكن إرسال تحويل إلى حسابك.',
        );
      }
    }

    final when = at ?? DateTime.now();
    final reference = _nextReference(when);
    final code = _verificationCode(
      reference: reference,
      senderAccount: sender.accountNumber,
      recipientHandle: beneficiary.handle,
      amount: value,
      timestamp: when,
    );
    final cleanNote = note.trim();
    final senderReceiptId = _nextId('rc');
    final senderTxId = _nextId('tx');

    sender.balance = roundMoney(sender.balance - value);
    if (recipient != null) {
      recipient.balance = roundMoney(recipient.balance + value);
    }

    final senderReceipt = Receipt(
      id: senderReceiptId,
      ownerId: sender.id,
      type: ReceiptType.transfer,
      direction: TxDirection.outgoing,
      amount: value,
      timestamp: when,
      senderName: sender.name,
      senderHandle: sender.phone,
      recipientName: beneficiary.name,
      recipientHandle: beneficiary.handle,
      note: cleanNote,
      reference: reference,
      verificationCode: code,
      transactionId: senderTxId,
    );
    _addReceipt(sender, senderReceipt);
    _addTransaction(
      sender,
      WalletTransaction(
        id: senderTxId,
        title: 'تحويل إلى ${beneficiary.name}',
        subtitle: '${beneficiary.bankName} • ${beneficiary.handle}',
        amount: value,
        direction: TxDirection.outgoing,
        category: TxCategory.transfer,
        timestamp: when,
        receiptId: senderReceipt.id,
        counterparty: beneficiary.name,
      ),
    );

    if (recipient != null) {
      final recipientReceiptId = _nextId('rc');
      final recipientTxId = _nextId('tx');
      _addReceipt(
        recipient,
        Receipt(
          id: recipientReceiptId,
          ownerId: recipient.id,
          type: ReceiptType.transfer,
          direction: TxDirection.incoming,
          amount: value,
          timestamp: when,
          senderName: sender.name,
          senderHandle: sender.phone,
          recipientName: recipient.name,
          recipientHandle: recipient.phone,
          note: cleanNote,
          reference: reference,
          verificationCode: code,
          transactionId: recipientTxId,
        ),
      );
      _addTransaction(
        recipient,
        WalletTransaction(
          id: recipientTxId,
          title: 'تحويل من ${sender.name}',
          subtitle: 'SODA BANK • ${sender.phone}',
          amount: value,
          direction: TxDirection.incoming,
          category: TxCategory.received,
          timestamp: when,
          receiptId: recipientReceiptId,
          counterparty: sender.name,
        ),
      );
    }

    _sheenTick++;
    notifyListeners();
    return TransferOutcome.success(senderReceipt);
  }

  TransferOutcome deposit({
    required double amount,
    required String channel,
    DateTime? at,
  }) {
    final customer = currentCustomer;
    if (customer == null) {
      return const TransferOutcome.failure(
        'انتهت الجلسة. سجّل الدخول للمتابعة.',
      );
    }
    final amountError = _validateAmount(amount);
    if (amountError != null) return TransferOutcome.failure(amountError);
    final value = roundMoney(amount);
    final when = at ?? DateTime.now();
    final reference = _nextReference(when);
    final code = _verificationCode(
      reference: reference,
      senderAccount: channel,
      recipientHandle: customer.accountNumber,
      amount: value,
      timestamp: when,
    );
    final txId = _nextId('tx');
    final receiptId = _nextId('rc');

    customer.balance = roundMoney(customer.balance + value);
    _addTransaction(
      customer,
      WalletTransaction(
        id: txId,
        title: 'إيداع فوري',
        subtitle: channel,
        amount: value,
        direction: TxDirection.incoming,
        category: TxCategory.deposit,
        timestamp: when,
        receiptId: receiptId,
        counterparty: channel,
      ),
    );
    final receipt = Receipt(
      id: receiptId,
      ownerId: customer.id,
      type: ReceiptType.deposit,
      direction: TxDirection.incoming,
      amount: value,
      timestamp: when,
      senderName: channel,
      senderHandle: 'إيداع فوري',
      recipientName: customer.name,
      recipientHandle: customer.accountNumber,
      note: '',
      reference: reference,
      verificationCode: code,
      transactionId: txId,
    );
    _addReceipt(customer, receipt);
    _sheenTick++;
    notifyListeners();
    return TransferOutcome.success(receipt);
  }

  TransferOutcome payBill({
    required String billerId,
    required double amount,
    DateTime? at,
  }) {
    final customer = currentCustomer;
    if (customer == null) {
      return const TransferOutcome.failure(
        'انتهت الجلسة. سجّل الدخول للمتابعة.',
      );
    }
    Biller? biller;
    for (final item in _billers) {
      if (item.id == billerId) {
        biller = item;
        break;
      }
    }
    if (biller == null) {
      return const TransferOutcome.failure(
        'الجهة غير متاحة حالياً. اختر جهة أخرى.',
      );
    }
    final amountError = _validateAmount(amount);
    if (amountError != null) return TransferOutcome.failure(amountError);
    final value = roundMoney(amount);
    if (value > customer.balance + 0.0001) {
      return TransferOutcome.failure(
        'الرصيد غير كافٍ. المتاح لديك ${formatSdg(customer.balance)}',
      );
    }

    final isTelecom = biller.category == BillCategory.telecom;
    final when = at ?? DateTime.now();
    final reference = _nextReference(when);
    final code = _verificationCode(
      reference: reference,
      senderAccount: customer.accountNumber,
      recipientHandle: biller.handle,
      amount: value,
      timestamp: when,
    );
    final txId = _nextId('tx');
    final receiptId = _nextId('rc');

    customer.balance = roundMoney(customer.balance - value);
    final title = isTelecom ? 'شحن رصيد ${biller.name}' : 'سداد ${biller.name}';
    _addTransaction(
      customer,
      WalletTransaction(
        id: txId,
        title: title,
        subtitle: isTelecom ? 'شحن رصيد فوري' : 'سداد ${biller.category.label}',
        amount: value,
        direction: TxDirection.outgoing,
        category: isTelecom ? TxCategory.airtime : TxCategory.bill,
        timestamp: when,
        receiptId: receiptId,
        counterparty: biller.name,
      ),
    );
    final receipt = Receipt(
      id: receiptId,
      ownerId: customer.id,
      type: isTelecom ? ReceiptType.airtime : ReceiptType.bill,
      direction: TxDirection.outgoing,
      amount: value,
      timestamp: when,
      senderName: customer.name,
      senderHandle: customer.phone,
      recipientName: biller.name,
      recipientHandle: biller.handle,
      note: isTelecom ? 'شحن رصيد فوري' : 'سداد فاتورة',
      reference: reference,
      verificationCode: code,
      transactionId: txId,
    );
    _addReceipt(customer, receipt);
    _sheenTick++;
    notifyListeners();
    return TransferOutcome.success(receipt);
  }

  BeneficiaryResult addBeneficiary({
    required String name,
    required String handle,
    required String bankName,
  }) {
    final customer = currentCustomer;
    if (customer == null) {
      return const BeneficiaryResult.failure(
        'انتهت الجلسة. سجّل الدخول للمتابعة.',
      );
    }
    final cleanName = name.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (cleanName.length < 2) {
      return const BeneficiaryResult.failure(
        'أدخل اسم المستلم، حرفان على الأقل',
      );
    }
    final normalized = normalizeHandle(handle);
    if (!RegExp(r'^\d{8,16}$').hasMatch(normalized)) {
      return const BeneficiaryResult.failure(
        'أدخل رقم هاتف أو رقم حساب صحيحاً',
      );
    }
    Customer? internal;
    for (final item in _customers) {
      if (item.phone == normalized || item.accountNumber == normalized) {
        internal = item;
        break;
      }
    }
    if (internal != null && internal.id == customer.id) {
      return const BeneficiaryResult.failure(
        'لا يمكنك إضافة حسابك كمستلم.',
      );
    }
    if (internal == null && bankName.trim() == 'SODA BANK') {
      return const BeneficiaryResult.failure(
        'لا يوجد حساب SODA بهذا الرقم. اختر البنك المستلم أو راجع الرقم.',
      );
    }
    final existing = _beneficiaries[customer.id] ?? const <Beneficiary>[];
    for (final item in existing) {
      if (item.handle == normalized ||
          (internal != null && item.accountId == internal.id)) {
        return const BeneficiaryResult.failure(
          'هذا المستلم موجود بالفعل في قائمتك.',
        );
      }
    }

    final beneficiary = Beneficiary(
      id: _nextId('ben'),
      name: internal?.name ?? cleanName,
      handle: internal?.phone ?? normalized,
      bankName: internal != null
          ? 'SODA BANK'
          : (bankName.trim().isEmpty ? 'بنك الخرطوم' : bankName.trim()),
      accountId: internal?.id,
      createdAt: DateTime.now(),
    );
    _beneficiaries.putIfAbsent(customer.id, () => []).insert(0, beneficiary);
    notifyListeners();
    return BeneficiaryResult.success(beneficiary);
  }

  String? changePin({required String currentPin, required String newPin}) {
    final customer = currentCustomer;
    if (customer == null) return 'انتهت الجلسة. سجّل الدخول للمتابعة.';
    if (customer.pin != currentPin) return 'رمز الدخول الحالي غير صحيح';
    if (!RegExp(r'^\d{4}$').hasMatch(newPin)) {
      return 'رمز الدخول الجديد يجب أن يتكون من 4 أرقام';
    }
    if (newPin == customer.pin) {
      return 'اختر رمزاً جديداً مختلفاً عن الحالي';
    }
    customer.pin = newPin;
    notifyListeners();
    return null;
  }

  String? sodaCustomerNameForHandle(String handle) {
    final normalized = normalizeHandle(handle);
    if (normalized.isEmpty) return null;
    final currentId = _currentCustomerId;
    for (final customer in _customers) {
      if (customer.id == currentId) continue;
      if (customer.phone == normalized ||
          customer.accountNumber == normalized) {
        return customer.name;
      }
    }
    return null;
  }

  Beneficiary? beneficiaryById(String id) {
    for (final item in beneficiaries) {
      if (item.id == id) return item;
    }
    return null;
  }

  Receipt? receiptById(String id) {
    final customer = currentCustomer;
    if (customer == null) return null;
    for (final receipt in _receipts[customer.id] ?? const <Receipt>[]) {
      if (receipt.id == id) return receipt;
    }
    return null;
  }

  Biller? billerById(String id) {
    for (final biller in _billers) {
      if (biller.id == id) return biller;
    }
    return null;
  }

  Customer? _customerById(String id) {
    for (final customer in _customers) {
      if (customer.id == id) return customer;
    }
    return null;
  }

  String? _validateAmount(double amount) {
    if (!amount.isFinite || amount <= 0) {
      return 'أدخل مبلغاً أكبر من صفر';
    }
    if (amount > maxOperationAmount) {
      return 'الحد الأقصى للعملية الواحدة 50,000,000 SDG';
    }
    return null;
  }

  int? _nextVipNumber() {
    if (vipTaken >= vipLimit) return null;
    var highest = 0;
    for (final customer in _customers) {
      final number = customer.vipNumber;
      if (number != null && number > highest) highest = number;
    }
    final next = highest + 1;
    return next <= vipLimit ? next : null;
  }

  String _nextId(String prefix) {
    final value = _seq++;
    return '${prefix}_${value.toString().padLeft(6, '0')}';
  }

  String _nextReference(DateTime when) {
    final value = _seq++;
    final month = when.month.toString().padLeft(2, '0');
    final day = when.day.toString().padLeft(2, '0');
    final year = (when.year % 100).toString().padLeft(2, '0');
    return 'SD-$year$month$day-${value.toString().padLeft(5, '0')}';
  }

  String _verificationCode({
    required String reference,
    required String senderAccount,
    required String recipientHandle,
    required double amount,
    required DateTime timestamp,
  }) {
    final payload =
        '$reference|$senderAccount|$recipientHandle|${amount.toStringAsFixed(2)}|${timestamp.millisecondsSinceEpoch}';
    final first = stableHash(payload).toRadixString(16).padLeft(8, '0');
    final second = stableHash(
      '$payload|soda-bank',
      seed: 0x9e3779b9,
    ).toRadixString(16).padLeft(8, '0');
    final a = first.substring(0, 6).toUpperCase();
    final b = second.substring(0, 6).toUpperCase();
    return '$a-$b';
  }

  void _addTransaction(Customer customer, WalletTransaction tx) {
    _transactions.putIfAbsent(customer.id, () => []).add(tx);
  }

  void _addReceipt(Customer customer, Receipt receipt) {
    _receipts.putIfAbsent(customer.id, () => []).add(receipt);
  }

  List<Beneficiary> _seedBeneficiariesFor(Customer owner) {
    final entries = <Map<String, String?>>[
      {
        'name': 'سارة عبدالله',
        'handle': '0900000002',
        'bank': 'SODA BANK',
        'accountId': 'cus_2',
      },
      {
        'name': 'أمين الطيب',
        'handle': '0900000001',
        'bank': 'SODA BANK',
        'accountId': 'cus_1',
      },
      {
        'name': 'فاطمة أحمد',
        'handle': '0912345670',
        'bank': 'بنك الخرطوم',
        'accountId': null,
      },
      {
        'name': 'محمد عثمان',
        'handle': '0923456781',
        'bank': 'فوربنك',
        'accountId': null,
      },
      {
        'name': 'مطعم الياسمين',
        'handle': '1200345678',
        'bank': 'بنك فيصل الإسلامي',
        'accountId': null,
      },
    ];
    final result = <Beneficiary>[];
    for (final entry in entries) {
      if (entry['accountId'] == owner.id) continue;
      result.add(
        Beneficiary(
          id: _nextId('ben'),
          name: entry['name']!,
          handle: entry['handle']!,
          bankName: entry['bank']!,
          accountId: entry['accountId'],
          createdAt: owner.joinedAt,
        ),
      );
    }
    return result;
  }

  void _seed() {
    final now = DateTime.now();
    final amin = Customer(
      id: 'cus_1',
      name: 'أمين الطيب',
      phone: '0900000001',
      pin: '1234',
      accountNumber: '100100000001',
      balance: 0,
      vipNumber: 1,
      joinedAt: now.subtract(const Duration(days: 420)),
    );
    final sara = Customer(
      id: 'cus_2',
      name: 'سارة عبدالله',
      phone: '0900000002',
      pin: '1234',
      accountNumber: '100100000002',
      balance: 0,
      vipNumber: 2,
      joinedAt: now.subtract(const Duration(days: 365)),
    );
    _customers.addAll([amin, sara]);
    _customerSeq = 3;

    _beneficiaries[amin.id] = _seedBeneficiariesFor(amin);
    _beneficiaries[sara.id] = _seedBeneficiariesFor(sara);
    for (final customer in _customers) {
      _transactions[customer.id] = [];
      _receipts[customer.id] = [];
    }

    _currentCustomerId = amin.id;
    deposit(
      amount: 40000,
      channel: 'وكيل SODA النقدي',
      at: now.subtract(const Duration(days: 4, hours: 2)),
    );
    _addTransaction(
      amin,
      WalletTransaction(
        id: _nextId('tx'),
        title: 'راتب ديسمبر',
        subtitle: 'شركة النيل للبرمجيات',
        amount: 238000,
        direction: TxDirection.incoming,
        category: TxCategory.salary,
        timestamp: now.subtract(const Duration(days: 3, hours: 1)),
        counterparty: 'شركة النيل للبرمجيات',
      ),
    );
    amin.balance = roundMoney(amin.balance + 238000);
    payBill(
      billerId: 'biller_elec',
      amount: 18200,
      at: now.subtract(const Duration(days: 3)),
    );
    payBill(
      billerId: 'biller_zain',
      amount: 5000,
      at: now.subtract(const Duration(days: 2, hours: 3)),
    );
    final saraBeneficiary = _beneficiaries[amin.id]!.firstWhere(
      (item) => item.accountId == sara.id,
    );
    transfer(
      beneficiaryId: saraBeneficiary.id,
      amount: 35000,
      pin: amin.pin,
      note: 'دعم عائلي',
      at: now.subtract(const Duration(days: 1, hours: 2)),
    );
    _addTransaction(
      amin,
      WalletTransaction(
        id: _nextId('tx'),
        title: 'بقالة الواحة',
        subtitle: 'مشتريات يومية',
        amount: 24500,
        direction: TxDirection.outgoing,
        category: TxCategory.groceries,
        timestamp: now.subtract(const Duration(days: 1)),
        counterparty: 'بقالة الواحة',
      ),
    );
    _addTransaction(
      amin,
      WalletTransaction(
        id: _nextId('tx'),
        title: 'مطعم الياسمين',
        subtitle: 'عشاء مع العائلة',
        amount: 8800,
        direction: TxDirection.outgoing,
        category: TxCategory.dining,
        timestamp: now.subtract(const Duration(hours: 5)),
        counterparty: 'مطعم الياسمين',
      ),
    );
    amin.balance = roundMoney(amin.balance - 24500 - 8800);

    _currentCustomerId = sara.id;
    deposit(
      amount: 70000,
      channel: 'حوالة من بنك آخر',
      at: now.subtract(const Duration(days: 4, hours: 1)),
    );
    _addTransaction(
      sara,
      WalletTransaction(
        id: _nextId('tx'),
        title: 'سوق الخرطوم المركزي',
        subtitle: 'مشتريات',
        amount: 10800,
        direction: TxDirection.outgoing,
        category: TxCategory.groceries,
        timestamp: now.subtract(const Duration(days: 2)),
        counterparty: 'سوق الخرطوم المركزي',
      ),
    );
    sara.balance = roundMoney(sara.balance - 10800);

    _currentCustomerId = null;
    _sheenTick = 0;
  }
}
