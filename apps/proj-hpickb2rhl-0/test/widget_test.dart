import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soda_bank/bank_controller.dart';
import 'package:soda_bank/main.dart';
import 'package:soda_bank/models.dart';
import 'package:soda_bank/screens/receipt_detail_screen.dart';
import 'package:soda_bank/screens/shell.dart';

Future<void> _pumpApp(
  WidgetTester tester, {
  Size logicalSize = const Size(390, 844),
  double textScale = 1.35,
}) async {
  tester.view.physicalSize = logicalSize * 3;
  tester.view.devicePixelRatio = 3;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(const SodaBankApp());
}

Future<void> _demoLogin(WidgetTester tester) async {
  final button = find.text('تجربة الحساب التجريبي');
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pumpAndSettle();
  await tester.pump(const Duration(seconds: 5));
  await tester.pumpAndSettle();
}

Future<void> _tapTab(WidgetTester tester, String label) async {
  final finder = find.descendant(
    of: find.byType(SodaTabBar),
    matching: find.text(label),
  );
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows splash, then auth, and demo login opens the vault', (
    tester,
  ) async {
    await _pumpApp(tester, textScale: 1.0);
    expect(find.text('جارٍ تجهيز محفظتك...'), findsOneWidget);
    expect(find.text('فتح الحساب والانضمام'), findsNothing);

    await tester.pumpAndSettle();
    expect(find.text('فتح الحساب والانضمام'), findsOneWidget);
    expect(find.textContaining('عضوية VIP'), findsWidgets);

    await _demoLogin(tester);
    expect(find.byType(SodaTabBar), findsOneWidget);
    expect(find.textContaining('عضو VIP #1'), findsOneWidget);
    expect(find.text('186,500.00'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('all five tabs render at 135% text scale without overflow', (
    tester,
  ) async {
    await _pumpApp(tester, logicalSize: const Size(360, 780));
    await tester.pumpAndSettle();
    await _demoLogin(tester);
    expect(tester.takeException(), isNull);

    await _tapTab(tester, 'النشاط');
    expect(find.text('العمليات'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await _tapTab(tester, 'تحويل');
    expect(find.text('تحويل الأموال'), findsOneWidget);
    expect(find.text('سارة عبدالله'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await _tapTab(tester, 'الإيصالات');
    expect(find.text('الإيصالات المعتمدة'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await _tapTab(tester, 'الحساب');
    expect(find.text('عضوية VIP #1'), findsOneWidget);
    expect(find.text('تقليل الحركة'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await _tapTab(tester, 'الرئيسية');
    expect(find.text('نبض المحفظة'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('registration grants the next VIP seat and empty receipts', (
    tester,
  ) async {
    await _pumpApp(tester, logicalSize: const Size(360, 780));
    await tester.pumpAndSettle();

    final values = ['ليلى حسن', '0911111111', '4321', '4321'];
    for (var i = 0; i < values.length; i++) {
      final field = find.byType(TextFormField).at(i);
      await tester.ensureVisible(field);
      await tester.pumpAndSettle();
      await tester.enterText(field, values[i]);
    }
    final submit = find.text('فتح الحساب والانضمام');
    await tester.ensureVisible(submit);
    await tester.pumpAndSettle();
    await tester.tap(submit);
    await tester.pumpAndSettle();

    expect(find.byType(SodaTabBar), findsOneWidget);
    expect(find.textContaining('VIP #3'), findsWidgets);
    await tester.scrollUntilVisible(
      find.text('لا توجد عمليات بعد'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('لا توجد عمليات بعد'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await _tapTab(tester, 'الإيصالات');
    await tester.scrollUntilVisible(
      find.text('لا توجد إيصالات بعد'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('لا توجد إيصالات بعد'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await _tapTab(tester, 'الحساب');
    expect(find.text('عضوية VIP #3'), findsOneWidget);
    expect(find.text('المقاعد المتبقية: 2 من 5'), findsOneWidget);

    final darkChoice = find.text('داكن');
    await tester.ensureVisible(darkChoice);
    await tester.pumpAndSettle();
    await tester.tap(darkChoice);
    await tester.pumpAndSettle();
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('profile changes PIN, logs out, and logs back in with new PIN', (
    tester,
  ) async {
    await _pumpApp(tester, logicalSize: const Size(360, 780));
    await tester.pumpAndSettle();
    await _demoLogin(tester);
    await _tapTab(tester, 'الحساب');

    final changePin = find.text('تغيير رمز الدخول');
    await tester.ensureVisible(changePin);
    await tester.pumpAndSettle();
    await tester.tap(changePin);
    await tester.pumpAndSettle();
    expect(find.text('حفظ الرمز الجديد'), findsOneWidget);

    final pins = ['1234', '5678', '5678'];
    final fields = find.byType(TextField);
    expect(fields, findsNWidgets(3));
    for (var i = 0; i < pins.length; i++) {
      await tester.ensureVisible(fields.at(i));
      await tester.enterText(fields.at(i), pins[i]);
    }
    await tester.ensureVisible(find.text('حفظ الرمز الجديد'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حفظ الرمز الجديد'));
    await tester.pumpAndSettle();
    expect(find.text('تم تحديث رمز الدخول بنجاح'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final logout = find.text('تسجيل الخروج');
    await tester.ensureVisible(logout);
    await tester.pumpAndSettle();
    await tester.tap(logout);
    await tester.pumpAndSettle();
    final dialog = find.byType(AlertDialog);
    expect(dialog, findsOneWidget);
    await tester.tap(
      find.descendant(of: dialog, matching: find.text('تسجيل الخروج')),
    );
    await tester.pumpAndSettle();
    expect(find.text('فتح الحساب والانضمام'), findsOneWidget);

    final loginTab = find.text('تسجيل الدخول');
    await tester.ensureVisible(loginTab);
    await tester.pumpAndSettle();
    await tester.tap(loginTab);
    await tester.pumpAndSettle();
    final loginFields = find.byType(TextFormField);
    expect(loginFields, findsNWidgets(2));
    for (var i = 0; i < 2; i++) {
      await tester.ensureVisible(loginFields.at(i));
      await tester.enterText(
        loginFields.at(i),
        i == 0 ? '0900000001' : '5678',
      );
    }
    final loginButton = find.text('دخول إلى محفظتي');
    await tester.ensureVisible(loginButton);
    await tester.pumpAndSettle();
    await tester.tap(loginButton);
    await tester.pumpAndSettle();
    expect(find.byType(SodaTabBar), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('deposit and bills flows issue receipts and update the balance', (
    tester,
  ) async {
    await _pumpApp(tester);
    await tester.pumpAndSettle();
    await _demoLogin(tester);
    expect(find.text('186,500.00'), findsWidgets);

    await tester.tap(find.byTooltip('إخفاء الرصيد'));
    await tester.pumpAndSettle();
    expect(find.text('••••••'), findsOneWidget);
    await tester.tap(find.byTooltip('إظهار الرصيد'));
    await tester.pumpAndSettle();
    expect(find.text('186,500.00'), findsWidgets);

    await tester.tap(find.text('استلام'));
    await tester.pumpAndSettle();
    expect(find.text('استلام الأموال'), findsOneWidget);
    final done = find.text('تم');
    await tester.ensureVisible(done);
    await tester.pumpAndSettle();
    await tester.tap(done);
    await tester.pumpAndSettle();

    await tester.tap(find.text('إيداع'));
    await tester.pumpAndSettle();
    expect(find.text('إيداع فوري'), findsOneWidget);
    final depositChip = find.text('+ 5,000.00');
    await tester.ensureVisible(depositChip);
    await tester.pumpAndSettle();
    await tester.tap(depositChip);
    await tester.pumpAndSettle();
    final depositButton = find.text('تأكيد الإيداع');
    await tester.ensureVisible(depositButton);
    await tester.pumpAndSettle();
    await tester.tap(depositButton);
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pumpAndSettle();
    expect(find.byType(ReceiptDetailScreen), findsOneWidget);
    expect(find.text('الإيصال المعتمد'), findsOneWidget);
    expect(find.textContaining('5,000.00'), findsWidgets);
    expect(tester.takeException(), isNull);
    Navigator.of(tester.element(find.byType(ReceiptDetailScreen))).pop();
    await tester.pumpAndSettle();
    expect(find.text('191,500.00'), findsWidgets);

    await tester.tap(find.text('الفواتير'));
    await tester.pumpAndSettle();
    expect(find.text('الفواتير والشحن'), findsOneWidget);
    final biller = find.text('زين السودان');
    await tester.ensureVisible(biller);
    await tester.pumpAndSettle();
    await tester.tap(biller);
    await tester.pumpAndSettle();
    final billChip = find.text('+ 10,000.00');
    await tester.ensureVisible(billChip);
    await tester.pumpAndSettle();
    await tester.tap(billChip);
    await tester.pumpAndSettle();
    final payButton = find.text('تأكيد الدفع').last;
    await tester.ensureVisible(payButton);
    await tester.pumpAndSettle();
    await tester.tap(payButton);
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pumpAndSettle();
    expect(find.byType(ReceiptDetailScreen), findsOneWidget);
    expect(find.textContaining('10,000.00'), findsWidgets);
    expect(tester.takeException(), isNull);
    Navigator.of(tester.element(find.byType(ReceiptDetailScreen))).pop();
    await tester.pumpAndSettle();
    expect(find.text('181,500.00'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('activity filters, details sheet, and adding a beneficiary work',
      (
    tester,
  ) async {
    await _pumpApp(tester, logicalSize: const Size(360, 780));
    await tester.pumpAndSettle();
    await _demoLogin(tester);
    await _tapTab(tester, 'النشاط');

    await tester.tap(find.text('وارد'));
    await tester.pumpAndSettle();
    final salary = find.text('راتب ديسمبر');
    await tester.scrollUntilVisible(
      salary,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(salary);
    await tester.pumpAndSettle();
    expect(find.text('تفاصيل العملية'), findsOneWidget);
    final close = find.text('إغلاق');
    await tester.ensureVisible(close);
    await tester.pumpAndSettle();
    await tester.tap(close);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await _tapTab(tester, 'تحويل');
    final addButton = find.text('إضافة مستلم جديد');
    await tester.ensureVisible(addButton);
    await tester.pumpAndSettle();
    await tester.tap(addButton);
    await tester.pumpAndSettle();
    expect(find.text('إضافة مستلم جديد'), findsWidgets);

    final fields = find.byType(TextField);
    expect(fields, findsNWidgets(2));
    await tester.enterText(fields.at(0), 'تجارتي');
    await tester.ensureVisible(fields.at(1));
    await tester.pumpAndSettle();
    await tester.enterText(fields.at(1), '0912345678');
    await tester.pumpAndSettle();
    final saveButton = find.text('إضافة المستلم');
    await tester.ensureVisible(saveButton);
    await tester.pumpAndSettle();
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(find.text('تجارتي'), findsOneWidget);
    expect(find.text('المبلغ بالجنيه السوداني'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('transfer flow debits once, issues receipt, and updates history',
      (
    tester,
  ) async {
    await _pumpApp(tester, textScale: 1.0);
    await tester.pumpAndSettle();
    await _demoLogin(tester);

    await _tapTab(tester, 'تحويل');
    await tester.tap(find.text('سارة عبدالله'));
    await tester.pumpAndSettle();
    expect(find.text('المبلغ'), findsWidgets);

    await tester.tap(find.text('+ 1,000'));
    await tester.pumpAndSettle();
    final reviewButton = find.text('مراجعة التحويل');
    await tester.ensureVisible(reviewButton);
    await tester.pumpAndSettle();
    await tester.tap(reviewButton);
    await tester.pumpAndSettle();
    expect(find.text('مراجعة التحويل'), findsOneWidget);

    final confirmButton = find.text('تأكيد وتحويل');
    await tester.ensureVisible(confirmButton);
    await tester.pumpAndSettle();
    await tester.tap(confirmButton);
    await tester.pumpAndSettle();
    expect(find.textContaining('أدخل رمز الدخول'), findsWidgets);

    final sheet = find.byType(BottomSheet);
    for (final digit in ['1', '2', '3', '4']) {
      await tester.tap(
        find.descendant(of: sheet, matching: find.text(digit)),
      );
      await tester.pump(const Duration(milliseconds: 60));
    }
    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pumpAndSettle();

    expect(find.text('تم التحويل بنجاح'), findsOneWidget);
    expect(find.text('عرض الإيصال'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final receiptButton = find.text('عرض الإيصال');
    await tester.ensureVisible(receiptButton);
    await tester.pumpAndSettle();
    await tester.tap(receiptButton);
    await tester.pumpAndSettle();
    expect(find.text('إيصال معتمد'), findsWidgets);
    expect(find.textContaining('1,000.00'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  group('BankController', () {
    test('internal transfer is atomic and credits the recipient', () {
      final bank = BankController();
      addTearDown(bank.dispose);

      expect(bank.vipTaken, 2);
      expect(bank.vipRemaining, 3);
      expect(bank.loginDemo(), isNull);

      final amin = bank.currentCustomer!;
      final beforeAmin = amin.balance;
      final beforeTx = bank.transactions.length;
      final beforeReceipts = bank.receipts.length;
      final sara = bank.beneficiaries.firstWhere(
        (item) => item.name == 'سارة عبدالله',
      );

      bank.logout();
      expect(bank.login(phone: '0900000002', pin: '1234'), isNull);
      final beforeSara = bank.currentCustomer!.balance;
      final beforeSaraTx = bank.transactions.length;
      bank.logout();
      expect(bank.loginDemo(), isNull);

      final outcome = bank.transfer(
        beneficiaryId: sara.id,
        amount: 1250.5,
        pin: '1234',
        note: 'اختبار',
      );
      expect(outcome.ok, isTrue);
      expect(outcome.receipt, isNotNull);
      expect(outcome.receipt!.amount, 1250.5);
      expect(bank.currentCustomer!.balance, beforeAmin - 1250.5);
      expect(bank.transactions.length, beforeTx + 1);
      expect(bank.receipts.length, beforeReceipts + 1);
      final senderReceiptId = outcome.receipt!.id;

      final failed = bank.transfer(
        beneficiaryId: sara.id,
        amount: 500,
        pin: '0000',
      );
      expect(failed.ok, isFalse);
      expect(bank.currentCustomer!.balance, beforeAmin - 1250.5);
      expect(bank.transactions.length, beforeTx + 1);
      expect(bank.receipts.length, beforeReceipts + 1);

      bank.logout();
      expect(bank.login(phone: '0900000002', pin: '1234'), isNull);
      expect(bank.currentCustomer!.balance, beforeSara + 1250.5);
      expect(bank.transactions.length, beforeSaraTx + 1);
      expect(bank.transactions.first.direction.name, 'incoming');
      expect(bank.receiptById(senderReceiptId), isNull);
      expect(
        bank.receipts.any(
          (receipt) =>
              receipt.reference == outcome.receipt!.reference &&
              receipt.direction == TxDirection.incoming,
        ),
        isTrue,
      );
    });

    test('only the first five registered customers receive VIP', () {
      final bank = BankController();
      addTearDown(bank.dispose);

      final vipNumbers = <int?>[];
      for (var i = 0; i < 4; i++) {
        final result = bank.register(
          name: 'عميل تجريبي $i',
          phone: '091111111$i',
          pin: '1234',
        );
        expect(result.ok, isTrue);
        vipNumbers.add(result.customer!.vipNumber);
      }

      expect(vipNumbers, [3, 4, 5, null]);
      expect(bank.vipTaken, 5);
      expect(bank.vipRemaining, 0);
    });

    test('deposit, bill payment, beneficiary, and PIN changes persist', () {
      final bank = BankController();
      addTearDown(bank.dispose);
      expect(bank.loginDemo(), isNull);
      final start = bank.currentCustomer!.balance;

      final deposit = bank.deposit(amount: 500, channel: 'بنك الخرطوم');
      expect(deposit.ok, isTrue);
      expect(bank.currentCustomer!.balance, start + 500);

      final bill = bank.payBill(billerId: 'biller_zain', amount: 200);
      expect(bill.ok, isTrue);
      expect(bank.currentCustomer!.balance, start + 300);

      final added = bank.addBeneficiary(
        name: 'مستلم جديد',
        handle: '0912345678',
        bankName: 'بنك الخرطوم',
      );
      expect(added.ok, isTrue);
      expect(bank.beneficiaries.any((b) => b.name == 'مستلم جديد'), isTrue);

      expect(bank.changePin(currentPin: '0000', newPin: '5678'), isNotNull);
      expect(bank.changePin(currentPin: '1234', newPin: '5678'), isNull);
      expect(bank.login(phone: '0900000001', pin: '1234'), isNotNull);
      expect(bank.login(phone: '0900000001', pin: '5678'), isNull);
    });
  });
}
