import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_scope.dart';
import '../models.dart';
import '../theme.dart';
import '../utils.dart';
import 'primitives.dart';

Future<void> showReceiveSheet(BuildContext context) {
  return showSodaSheet<void>(
    context,
    builder: (sheetContext) => const _ReceiveSheet(),
  );
}

Future<String?> showDepositSheet(BuildContext context) {
  return showSodaSheet<String>(
    context,
    keyboardAware: true,
    builder: (sheetContext) => const _DepositSheet(),
  );
}

Future<String?> showBillsSheet(BuildContext context) {
  return showSodaSheet<String>(
    context,
    keyboardAware: true,
    builder: (sheetContext) => const _BillsSheet(),
  );
}

class _ReceiveSheet extends StatelessWidget {
  const _ReceiveSheet();

  @override
  Widget build(BuildContext context) {
    final c = context.soda;
    final controller = AppScope.of(context);
    final customer = controller.currentCustomer;
    if (customer == null) return const SizedBox.shrink();
    return SodaSheet(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const SheetHeader(
            title: 'استلام الأموال',
            subtitle: 'شارك بياناتك ليصلك التحويل مباشرة إلى محفظتك.',
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            decoration: BoxDecoration(
              color: c.surfaceAlt,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: c.border),
            ),
            child: Column(
              children: [
                CopyableValueRow(
                  label: 'رقم الحساب',
                  value: formatAccountNumber(customer.accountNumber),
                  ltr: true,
                  showDivider: true,
                ),
                CopyableValueRow(
                  label: 'رقم الهاتف',
                  value: customer.phone,
                  ltr: true,
                  showDivider: true,
                ),
                CopyableValueRow(
                  label: 'الاسم المسجل',
                  value: customer.name,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'التحويلات إلى هذا الحساب فورية وبدون رسوم داخل شبكة SODA BANK، ويصدر لكل عملية إيصال معتمد.',
            style: context.texts.bodySmall?.copyWith(
              color: c.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 18),
          SodaPrimaryButton(
            label: 'تم',
            icon: Icons.check_rounded,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}

class _DepositSheet extends StatefulWidget {
  const _DepositSheet();

  @override
  State<_DepositSheet> createState() => _DepositSheetState();
}

class _DepositSheetState extends State<_DepositSheet> {
  static const _channels = [
    (
      icon: Icons.storefront_rounded,
      title: 'وكيل SODA النقدي',
      subtitle: 'إيداع فوري من أقرب وكيل معتمد',
    ),
    (
      icon: Icons.credit_card_rounded,
      title: 'بطاقة بنكية',
      subtitle: 'خصم فوري من بطاقتك المسجلة',
    ),
    (
      icon: Icons.account_balance_rounded,
      title: 'حوالة من بنك آخر',
      subtitle: 'تسوية فورية داخل شبكة التحويلات',
    ),
  ];
  static const _quickAmounts = [5000, 10000, 25000, 50000];

  final _amountController = TextEditingController();
  int _channel = 0;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _setAmount(num value) {
    _amountController.text = value.toStringAsFixed(0);
    _amountController.selection = TextSelection.collapsed(
      offset: _amountController.text.length,
    );
    setState(() => _error = null);
  }

  Future<void> _submit() async {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    final amount = parseAmount(_amountController.text);
    if (amount == null || amount <= 0) {
      setState(() => _error = 'أدخل مبلغاً أكبر من صفر');
      hapticError();
      return;
    }
    final controller = AppScope.read(context);
    final navigator = Navigator.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    await Future<void>.delayed(const Duration(milliseconds: 560));
    if (!mounted) return;
    final outcome = controller.deposit(
      amount: amount,
      channel: _channels[_channel].title,
    );
    if (!outcome.ok) {
      setState(() {
        _busy = false;
        _error = outcome.error;
      });
      hapticError();
      return;
    }
    hapticConfirm();
    if (!mounted) return;
    navigator.pop(outcome.receipt!.id);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.soda;
    final controller = AppScope.of(context);
    final customer = controller.currentCustomer;
    final amount = parseAmount(_amountController.text);

    return SodaSheet(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const SheetHeader(
            title: 'إيداع فوري',
            subtitle: 'أضف رصيداً إلى محفظتك فوراً مع إيصال معتمد.',
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _amountController,
            enabled: !_busy,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textAlign: TextAlign.center,
            inputFormatters: [
              FilteringTextInputFormatter.allow(
                RegExp(r'[0-9.,٠-٩۰-۹]'),
              ),
              LengthLimitingTextInputFormatter(14),
            ],
            style: context.texts.displaySmall?.copyWith(
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
            decoration: const InputDecoration(
              labelText: 'المبلغ',
              hintText: '0.00',
              suffixText: 'SDG',
              helperText: 'الحد الأقصى للعملية الواحدة 50,000,000 SDG',
            ),
            onChanged: (_) => setState(() => _error = null),
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 12),
          Text(
            'مبالغ سريعة',
            style: context.texts.labelMedium?.copyWith(
              color: c.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final value in _quickAmounts)
                SodaAmountChip(
                  label: '+ ${formatMoney(value)}',
                  selected: amount == value,
                  onTap: () => _setAmount(value),
                ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            'مصدر الإيداع',
            style: context.texts.labelMedium?.copyWith(
              color: c.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < _channels.length; i++) ...[
            SelectableOption(
              selected: _channel == i,
              title: _channels[i].title,
              subtitle: _channels[i].subtitle,
              leading: Icon(
                _channels[i].icon,
                color: c.onSurfaceVariant,
                size: 22,
              ),
              onTap: () => setState(() => _channel = i),
            ),
            if (i != _channels.length - 1) const SizedBox(height: 8),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(
                Icons.account_balance_wallet_outlined,
                size: 16,
                color: c.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'الرصيد الحالي: ${formatSdg(customer?.balance ?? 0)}',
                  style: context.texts.bodySmall?.copyWith(
                    color: c.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            ErrorBanner(message: _error!),
          ],
          const SizedBox(height: 16),
          SodaPrimaryButton(
            label: 'تأكيد الإيداع',
            icon: Icons.add_card_rounded,
            busy: _busy,
            busyLabel: 'جارٍ تأكيد الإيداع...',
            onPressed: _busy ? null : _submit,
          ),
        ],
      ),
    );
  }
}

class _BillsSheet extends StatefulWidget {
  const _BillsSheet();

  @override
  State<_BillsSheet> createState() => _BillsSheetState();
}

class _BillsSheetState extends State<_BillsSheet> {
  static const _quickAmounts = [10000, 25000, 50000, 100000];

  final _amountController = TextEditingController();
  String? _selectedBillerId;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _setAmount(num value) {
    _amountController.text = value.toStringAsFixed(0);
    _amountController.selection = TextSelection.collapsed(
      offset: _amountController.text.length,
    );
    setState(() => _error = null);
  }

  Future<void> _submit() async {
    if (_busy) return;
    final billerId = _selectedBillerId;
    if (billerId == null) return;
    FocusScope.of(context).unfocus();
    final amount = parseAmount(_amountController.text);
    if (amount == null || amount <= 0) {
      setState(() => _error = 'أدخل مبلغاً أكبر من صفر');
      hapticError();
      return;
    }
    final controller = AppScope.read(context);
    final navigator = Navigator.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    await Future<void>.delayed(const Duration(milliseconds: 560));
    if (!mounted) return;
    final outcome = controller.payBill(billerId: billerId, amount: amount);
    if (!outcome.ok) {
      setState(() {
        _busy = false;
        _error = outcome.error;
      });
      hapticError();
      return;
    }
    hapticConfirm();
    if (!mounted) return;
    navigator.pop(outcome.receipt!.id);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.soda;
    final controller = AppScope.of(context);
    final customer = controller.currentCustomer;
    final selected = _selectedBillerId == null
        ? null
        : controller.billerById(_selectedBillerId!);

    return SodaSheet(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          SheetHeader(
            title: selected == null ? 'الفواتير والشحن' : 'تأكيد الدفع',
            subtitle: selected == null
                ? 'اختر الجهة لشحن الرصيد أو سداد الفاتورة.'
                : 'سداد فوري من رصيد محفظتك مع إيصال معتمد.',
          ),
          const SizedBox(height: 16),
          if (selected == null)
            for (final biller in controller.billers) ...[
              _BillerRow(
                biller: biller,
                onTap: () {
                  hapticTap();
                  setState(() {
                    _selectedBillerId = biller.id;
                    _error = null;
                    _amountController.clear();
                  });
                },
              ),
              const SizedBox(height: 8),
            ]
          else ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: c.surfaceAlt,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: c.border),
              ),
              child: Row(
                children: [
                  BillerBadge(category: selected.category, size: 46),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          selected.name,
                          style: context.texts.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          selected.category.label,
                          style: context.texts.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  TextButton(
                    onPressed: _busy
                        ? null
                        : () => setState(() {
                              _selectedBillerId = null;
                              _error = null;
                            }),
                    child: const Text('تغيير'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _amountController,
              enabled: !_busy,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              textAlign: TextAlign.center,
              inputFormatters: [
                FilteringTextInputFormatter.allow(
                  RegExp(r'[0-9.,٠-٩۰-۹]'),
                ),
                LengthLimitingTextInputFormatter(14),
              ],
              style: context.texts.displaySmall?.copyWith(
                fontWeight: FontWeight.w800,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
              decoration: const InputDecoration(
                labelText: 'المبلغ',
                hintText: '0.00',
                suffixText: 'SDG',
              ),
              onChanged: (_) => setState(() => _error = null),
              onSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 12),
            Text(
              'مبالغ سريعة',
              style: context.texts.labelMedium?.copyWith(
                color: c.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final value in _quickAmounts)
                  SodaAmountChip(
                    label: '+ ${formatMoney(value)}',
                    selected: parseAmount(_amountController.text) == value,
                    onTap: () => _setAmount(value),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  Icons.account_balance_wallet_outlined,
                  size: 16,
                  color: c.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'الرصيد المتاح: ${formatSdg(customer?.balance ?? 0)}',
                    style: context.texts.bodySmall?.copyWith(
                      color: c.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              ErrorBanner(message: _error!),
            ],
            const SizedBox(height: 16),
            SodaPrimaryButton(
              label: 'تأكيد الدفع',
              icon: Icons.payments_rounded,
              busy: _busy,
              busyLabel: 'جارٍ تنفيذ العملية...',
              onPressed: _busy ? null : _submit,
            ),
          ],
        ],
      ),
    );
  }
}

class _BillerRow extends StatelessWidget {
  const _BillerRow({required this.biller, required this.onTap});

  final Biller biller;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.soda;
    return Material(
      color: c.surfaceAlt,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: c.border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              BillerBadge(category: biller.category, size: 44),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      biller.name,
                      style: context.texts.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      biller.category.label,
                      style: context.texts.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_left_rounded,
                color: c.onSurfaceVariant,
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
