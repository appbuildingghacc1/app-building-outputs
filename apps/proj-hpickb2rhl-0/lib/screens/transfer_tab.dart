import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_scope.dart';
import '../bank_controller.dart';
import '../models.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/primitives.dart';
import 'receipt_detail_screen.dart';

enum _TransferStep { beneficiary, amount, review }

class TransferTab extends StatefulWidget {
  const TransferTab({
    super.key,
    required this.startNonce,
    required this.onFinished,
  });

  final int startNonce;
  final VoidCallback onFinished;

  @override
  State<TransferTab> createState() => _TransferTabState();
}

class _TransferTabState extends State<TransferTab> {
  final _noteController = TextEditingController();

  _TransferStep _step = _TransferStep.beneficiary;
  Beneficiary? _selected;
  String _amountDigits = '';
  String? _amountError;
  Receipt? _receipt;

  @override
  void didUpdateWidget(covariant TransferTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.startNonce != widget.startNonce) {
      _resetState();
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  double get _amount {
    if (_amountDigits.isEmpty) return 0;
    return double.tryParse(_amountDigits) ?? 0;
  }

  void _resetState() {
    _step = _TransferStep.beneficiary;
    _selected = null;
    _amountDigits = '';
    _amountError = null;
    _receipt = null;
    _noteController.clear();
  }

  void _resetForNew() {
    setState(_resetState);
  }

  void _selectBeneficiary(Beneficiary beneficiary) {
    hapticSoft();
    FocusScope.of(context).unfocus();
    setState(() {
      if (_selected?.id != beneficiary.id) {
        _amountDigits = '';
        _noteController.clear();
      }
      _selected = beneficiary;
      _amountError = null;
      _step = _TransferStep.amount;
    });
  }

  Future<void> _addBeneficiary() async {
    FocusScope.of(context).unfocus();
    final beneficiary = await showSodaSheet<Beneficiary>(
      context,
      keyboardAware: true,
      builder: (_) => const _AddBeneficiarySheet(),
    );
    if (beneficiary != null && mounted) {
      _selectBeneficiary(beneficiary);
    }
  }

  void _onDigit(String digit) {
    if (_amountDigits.length >= 8) {
      hapticError();
      return;
    }
    if (_amountDigits.isEmpty && digit == '0') return;
    setState(() {
      _amountDigits += digit;
      _amountError = null;
    });
  }

  void _onBackspace() {
    if (_amountDigits.isEmpty) return;
    setState(() {
      _amountDigits = _amountDigits.substring(0, _amountDigits.length - 1);
      _amountError = null;
    });
  }

  void _setQuickAmount(int value) {
    setState(() {
      _amountDigits = value.toString();
      _amountError = null;
    });
  }

  void _goBack() {
    FocusScope.of(context).unfocus();
    if (_step == _TransferStep.review) {
      setState(() {
        _step = _TransferStep.amount;
        _amountError = null;
      });
    } else if (_step == _TransferStep.amount) {
      setState(() {
        _step = _TransferStep.beneficiary;
        _amountError = null;
      });
    }
  }

  void _goToReview() {
    FocusScope.of(context).unfocus();
    final controller = AppScope.read(context);
    final customer = controller.currentCustomer;
    if (customer == null || _selected == null) return;
    final value = _amount;
    String? error;
    if (value <= 0) {
      error = 'أدخل مبلغاً أكبر من صفر';
    } else if (value > customer.balance + 0.0001) {
      error = 'الرصيد غير كافٍ. المتاح لديك ${formatSdg(customer.balance)}';
    } else if (value > BankController.maxOperationAmount) {
      error = 'الحد الأقصى للعملية الواحدة 50,000,000 SDG';
    }
    if (error != null) {
      setState(() => _amountError = error);
      hapticError();
      return;
    }
    setState(() {
      _amountError = null;
      _step = _TransferStep.review;
    });
  }

  Future<void> _openPinSheet() async {
    FocusScope.of(context).unfocus();
    final controller = AppScope.read(context);
    final customer = controller.currentCustomer;
    final beneficiary = _selected;
    if (customer == null || beneficiary == null) return;
    final value = _amount;
    if (value <= 0 || value > customer.balance + 0.0001) {
      setState(() {
        _step = _TransferStep.amount;
        _amountError = value <= 0
            ? 'أدخل مبلغاً أكبر من صفر'
            : 'الرصيد غير كافٍ. المتاح لديك ${formatSdg(customer.balance)}';
      });
      hapticError();
      return;
    }
    final receipt = await showSodaSheet<Receipt>(
      context,
      dismissible: false,
      draggable: false,
      builder: (_) => _PinSheet(
        beneficiary: beneficiary,
        amount: value,
        note: _noteController.text.trim(),
      ),
    );
    if (receipt != null && mounted) {
      setState(() {
        _receipt = receipt;
        _step = _TransferStep.review;
      });
      hapticConfirm();
    }
  }

  void _openReceipt() {
    final receipt = _receipt;
    if (receipt == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ReceiptDetailScreen(receiptId: receipt.id),
      ),
    );
  }

  String _subtitleForStep() {
    if (_receipt != null) return 'الإيصال المعتمد جاهز للحفظ.';
    switch (_step) {
      case _TransferStep.beneficiary:
        return 'اختر مستلماً موثوقاً أو أضف رقماً جديداً.';
      case _TransferStep.amount:
        return 'حدد المبلغ الذي تريد إرساله.';
      case _TransferStep.review:
        return 'تأكد من التفاصيل قبل التأكيد.';
    }
  }

  String _titleForStep() {
    if (_receipt != null) return 'اكتمل التحويل';
    return _step == _TransferStep.review ? 'مراجعة التحويل' : 'تحويل الأموال';
  }

  int get _stepIndex {
    if (_receipt != null) return 3;
    return _step.index;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.soda;
    final controller = AppScope.of(context);
    final customer = controller.currentCustomer;
    if (customer == null) return const SizedBox.shrink();
    final showBack = _receipt == null && _step != _TransferStep.beneficiary;
    final duration = sodaMotion(context, 240);

    Widget currentStep;
    if (_receipt != null) {
      currentStep = KeyedSubtree(
        key: const ValueKey('transfer-success'),
        child: _buildSuccessStep(context, _receipt!),
      );
    } else if (_step == _TransferStep.beneficiary) {
      currentStep = KeyedSubtree(
        key: const ValueKey('transfer-beneficiary'),
        child: _buildBeneficiaryStep(context, controller),
      );
    } else if (_step == _TransferStep.amount) {
      currentStep = KeyedSubtree(
        key: ValueKey('transfer-amount-${_selected?.id}'),
        child: _buildAmountStep(context, customer),
      );
    } else {
      currentStep = KeyedSubtree(
        key: ValueKey('transfer-review-${_selected?.id}'),
        child: _buildReviewStep(context, customer),
      );
    }

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (showBack)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: IconButton(
                      onPressed: _goBack,
                      tooltip: 'الخطوة السابقة',
                      icon: const Icon(Icons.arrow_forward_rounded),
                      style: IconButton.styleFrom(
                        backgroundColor: c.surfaceAlt,
                        minimumSize: const Size(48, 48),
                        side: BorderSide(color: c.border),
                      ),
                    ),
                  ),
                if (showBack) const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _titleForStep(),
                        style: context.texts.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        _subtitleForStep(),
                        style: context.texts.bodySmall?.copyWith(
                          color: c.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: _StepIndicator(current: _stepIndex),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: duration,
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) {
                final slide = Tween<Offset>(
                  begin: const Offset(0.04, 0),
                  end: Offset.zero,
                ).animate(animation);
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(position: slide, child: child),
                );
              },
              layoutBuilder: (currentChild, previousChildren) {
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    ...previousChildren,
                    if (currentChild != null) currentChild,
                  ],
                );
              },
              child: currentStep,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBeneficiaryStep(
    BuildContext context,
    BankController controller,
  ) {
    final c = context.soda;
    final beneficiaries = controller.beneficiaries;
    return _StepScaffold(
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            'المستلمون المحفوظون',
            style: context.texts.labelLarge?.copyWith(
              color: c.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        if (beneficiaries.isEmpty)
          EmptyState(
            compact: true,
            icon: Icons.people_alt_outlined,
            title: 'لا يوجد مستلمون محفوظون',
            message: 'أضف أول مستلم لبدء إرسال الأموال.',
          )
        else
          for (final beneficiary in beneficiaries)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _BeneficiaryTile(
                beneficiary: beneficiary,
                onTap: () => _selectBeneficiary(beneficiary),
              ),
            ),
      ],
      footer: SodaSecondaryButton(
        label: 'إضافة مستلم جديد',
        icon: Icons.person_add_alt_1_rounded,
        onPressed: _addBeneficiary,
      ),
    );
  }

  Widget _buildAmountStep(BuildContext context, Customer customer) {
    final c = context.soda;
    final beneficiary = _selected;
    if (beneficiary == null) {
      return _buildBeneficiaryStep(context, AppScope.read(context));
    }
    final value = _amount;
    final exceeds = value > customer.balance + 0.0001;
    final hasValue = _amountDigits.isNotEmpty;
    return _StepScaffold(
      children: [
        _SelectedRecipientBar(
          beneficiary: beneficiary,
          onChange: () => setState(() {
            _step = _TransferStep.beneficiary;
            _amountError = null;
          }),
        ),
        const SizedBox(height: 18),
        Text(
          'المبلغ بالجنيه السوداني',
          textAlign: TextAlign.center,
          style: context.texts.labelMedium?.copyWith(
            color: c.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  formatMoney(value),
                  textDirection: TextDirection.ltr,
                  style: context.texts.displayLarge?.copyWith(
                    fontSize: 38,
                    fontWeight: FontWeight.w800,
                    color: hasValue
                        ? c.onSurface
                        : c.onSurfaceVariant.withValues(alpha: 0.45),
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 7),
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                'SDG',
                textDirection: TextDirection.ltr,
                style: context.texts.labelLarge?.copyWith(
                  color: c.accent,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 6,
          runSpacing: 8,
          children: [
            for (final quick in const [1000, 5000, 10000, 25000])
              SodaAmountChip(
                label: '+ ${formatMoney(quick).replaceAll('.00', '')}',
                selected: hasValue && value == quick,
                onTap: () => _setQuickAmount(quick),
              ),
          ],
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: exceeds ? c.errorContainer : c.surfaceAlt,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: exceeds
                  ? c.error.withValues(alpha: 0.25)
                  : Colors.transparent,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                exceeds
                    ? Icons.error_outline_rounded
                    : Icons.account_balance_wallet_outlined,
                size: 17,
                color: exceeds ? c.error : c.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  exceeds
                      ? 'الرصيد غير كافٍ. المتاح لديك ${formatSdg(customer.balance)}'
                      : 'الرصيد المتاح: ${formatSdg(customer.balance)}',
                  textAlign: TextAlign.center,
                  style: context.texts.bodySmall?.copyWith(
                    color: exceeds ? c.onErrorContainer : c.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: c.border),
          ),
          child: NumericKeypad(
            height: 220,
            onDigit: _onDigit,
            onBackspace: _onBackspace,
          ),
        ),
      ],
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_amountError != null) ...[
            ErrorBanner(message: _amountError!),
            const SizedBox(height: 10),
          ],
          SodaPrimaryButton(
            label: 'مراجعة التحويل',
            icon: Icons.fact_check_outlined,
            onPressed: _goToReview,
          ),
        ],
      ),
    );
  }

  Widget _buildReviewStep(BuildContext context, Customer customer) {
    final c = context.soda;
    final beneficiary = _selected;
    if (beneficiary == null) {
      return _buildBeneficiaryStep(context, AppScope.read(context));
    }
    final value = _amount;
    final remaining = math.max(0.0, customer.balance - value);
    return _StepScaffold(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: c.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  BeneficiaryAvatar(
                    name: beneficiary.name,
                    size: 54,
                    isSoda: beneficiary.isSoda,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          beneficiary.name,
                          style: context.texts.titleLarge,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          beneficiary.bankName,
                          style: context.texts.bodySmall,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          beneficiary.handle,
                          textDirection: TextDirection.ltr,
                          style: context.texts.bodySmall?.copyWith(
                            color: c.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  TextButton(
                    onPressed: () =>
                        setState(() => _step = _TransferStep.amount),
                    child: const Text('تعديل'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const PerforatedDivider(),
              const SizedBox(height: 10),
              DetailRow(
                label: 'المبلغ',
                value: formatUnsignedSdg(value),
                ltr: true,
              ),
              DetailRow(
                label: 'الرسوم',
                value: 'بدون رسوم',
                valueColor: c.success,
              ),
              DetailRow(
                label: 'الإجمالي',
                value: formatUnsignedSdg(value),
                ltr: true,
              ),
              DetailRow(
                label: 'الرصيد بعد التحويل',
                value: formatSdg(remaining),
                ltr: true,
                valueColor: c.onSurfaceVariant,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _noteController,
          maxLength: 80,
          maxLines: 2,
          minLines: 1,
          textInputAction: TextInputAction.done,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'ملاحظة (اختياري)',
            hintText: 'مثال: دعم عائلي',
            prefixIcon: Icon(Icons.edit_note_rounded),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.lock_outline_rounded, size: 16, color: c.success),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                'تحويل فوري وبدون رسوم. يُطلب رمز الدخول قبل التنفيذ، ولا يُخصم المبلغ إلا مرة واحدة.',
                style: context.texts.bodySmall?.copyWith(
                  color: c.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ],
      footer: SodaPrimaryButton(
        label: 'تأكيد وتحويل',
        icon: Icons.lock_rounded,
        onPressed: _openPinSheet,
      ),
    );
  }

  Widget _buildSuccessStep(BuildContext context, Receipt receipt) {
    final c = context.soda;
    final beneficiary = _selected;
    return _StepScaffold(
      children: [
        const SizedBox(height: 10),
        const Center(child: SuccessCheck(size: 86)),
        const SizedBox(height: 16),
        Text(
          'تم التحويل بنجاح',
          textAlign: TextAlign.center,
          style: context.texts.headlineMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'أرسلنا ${formatUnsignedSdg(receipt.amount)} إلى ${beneficiary?.name ?? receipt.recipientName}. الإيصال المعتمد جاهز الآن.',
          textAlign: TextAlign.center,
          style: context.texts.bodyMedium?.copyWith(
            color: c.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: c.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  BeneficiaryAvatar(
                    name: beneficiary?.name ?? receipt.recipientName,
                    size: 46,
                    isSoda: beneficiary?.isSoda ?? false,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'تحويل إلى ${beneficiary?.name ?? receipt.recipientName}',
                          style: context.texts.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${beneficiary?.bankName ?? 'SODA BANK'} • ${receipt.recipientHandle}',
                          style: context.texts.bodySmall,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const PerforatedDivider(),
              const SizedBox(height: 8),
              DetailRow(
                label: 'المبلغ المحوّل',
                value: formatUnsignedSdg(receipt.amount),
                ltr: true,
              ),
              DetailRow(
                label: 'رقم المرجع',
                value: receipt.reference,
                ltr: true,
              ),
              DetailRow(
                label: 'الحالة',
                value: 'مكتملة وموثقة',
                valueColor: c.success,
              ),
            ],
          ),
        ),
      ],
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SodaPrimaryButton(
            label: 'عرض الإيصال',
            icon: Icons.receipt_long_rounded,
            onPressed: _openReceipt,
          ),
          const SizedBox(height: 8),
          SodaSecondaryButton(
            label: 'تحويل جديد',
            icon: Icons.add_rounded,
            onPressed: _resetForNew,
          ),
          const SizedBox(height: 2),
          TextButton(
            onPressed: widget.onFinished,
            child: const Text('العودة إلى الرئيسية'),
          ),
        ],
      ),
    );
  }
}

class _StepScaffold extends StatelessWidget {
  const _StepScaffold({required this.children, required this.footer});

  final List<Widget> children;
  final Widget footer;

  @override
  Widget build(BuildContext context) {
    final c = context.soda;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            color: c.background,
            border: Border(top: BorderSide(color: c.border)),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
            child: footer,
          ),
        ),
      ],
    );
  }
}

class _StepIndicator extends StatelessWidget {
  const _StepIndicator({required this.current});

  final int current;

  @override
  Widget build(BuildContext context) {
    final c = context.soda;
    const labels = ['المستلم', 'المبلغ', 'المراجعة'];
    return Semantics(
      label: 'الخطوة ${math.min(current + 1, 3)} من 3',
      child: ExcludeSemantics(
        child: Row(
          children: [
            for (var i = 0; i < labels.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AnimatedContainer(
                      duration: sodaMotion(context, 220),
                      height: 5,
                      decoration: BoxDecoration(
                        color: i <= current ? c.primary : c.surfaceAlt,
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(
                          color: i <= current ? c.primary : c.border,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      labels[i],
                      textAlign: TextAlign.center,
                      style: context.texts.labelSmall?.copyWith(
                        color: i == current
                            ? c.onSurface
                            : (i < current ? c.primary : c.onSurfaceVariant),
                        fontWeight:
                            i == current ? FontWeight.w800 : FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _BeneficiaryTile extends StatelessWidget {
  const _BeneficiaryTile({required this.beneficiary, required this.onTap});

  final Beneficiary beneficiary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.soda;
    return Semantics(
      button: true,
      label: 'تحويل إلى ${beneficiary.name}',
      child: Material(
        color: c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: c.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                BeneficiaryAvatar(
                  name: beneficiary.name,
                  size: 46,
                  isSoda: beneficiary.isSoda,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              beneficiary.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.texts.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          if (beneficiary.isSoda) ...[
                            const SizedBox(width: 5),
                            Icon(
                              Icons.verified_rounded,
                              size: 15,
                              color: c.primary,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${beneficiary.bankName} • ${beneficiary.handle}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.texts.bodySmall?.copyWith(
                          color: c.onSurfaceVariant,
                        ),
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
      ),
    );
  }
}

class _SelectedRecipientBar extends StatelessWidget {
  const _SelectedRecipientBar({
    required this.beneficiary,
    required this.onChange,
  });

  final Beneficiary beneficiary;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    final c = context.soda;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: c.surfaceAlt,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.border),
      ),
      child: Row(
        children: [
          BeneficiaryAvatar(
            name: beneficiary.name,
            size: 42,
            isSoda: beneficiary.isSoda,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'إلى',
                  style: context.texts.labelSmall?.copyWith(
                    color: c.onSurfaceVariant,
                  ),
                ),
                Text(
                  beneficiary.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.texts.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '${beneficiary.bankName} • ${beneficiary.handle}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.texts.bodySmall?.copyWith(
                    color: c.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          TextButton(
            onPressed: onChange,
            child: const Text('تغيير'),
          ),
        ],
      ),
    );
  }
}

class _PinSheet extends StatefulWidget {
  const _PinSheet({
    required this.beneficiary,
    required this.amount,
    required this.note,
  });

  final Beneficiary beneficiary;
  final double amount;
  final String note;

  @override
  State<_PinSheet> createState() => _PinSheetState();
}

class _PinSheetState extends State<_PinSheet> {
  String _pin = '';
  bool _busy = false;
  String? _error;

  void _onDigit(String digit) {
    if (_busy || _pin.length >= 4) return;
    setState(() {
      _pin += digit;
      _error = null;
    });
    if (_pin.length == 4) {
      _submitAfterPause();
    }
  }

  void _onBackspace() {
    if (_busy || _pin.isEmpty) return;
    setState(() {
      _pin = _pin.substring(0, _pin.length - 1);
      _error = null;
    });
  }

  Future<void> _submitAfterPause() async {
    final entered = _pin;
    await Future<void>.delayed(const Duration(milliseconds: 150));
    if (!mounted || _busy || _pin.length != 4 || _pin != entered) return;
    await _submit();
  }

  Future<void> _submit() async {
    if (_busy || _pin.length != 4) return;
    final controller = AppScope.read(context);
    final navigator = Navigator.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (!mounted) return;
    final outcome = controller.transfer(
      beneficiaryId: widget.beneficiary.id,
      amount: widget.amount,
      pin: _pin,
      note: widget.note,
    );
    if (!outcome.ok) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _pin = '';
        _error = outcome.error;
      });
      hapticError();
      return;
    }
    hapticConfirm();
    if (!mounted) return;
    navigator.pop(outcome.receipt);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.soda;
    return PopScope(
      canPop: !_busy,
      child: SodaSheet(
        child: AnimatedSize(
          duration: sodaMotion(context, 240),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: _busy ? _buildProcessing(context) : _buildEntry(context, c),
        ),
      ),
    );
  }

  Widget _buildEntry(BuildContext context, SodaColors c) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        SheetHeader(
          title: 'تأكيد التحويل',
          subtitle:
              'أدخل رمز الدخول لإرسال ${formatUnsignedSdg(widget.amount)} إلى ${widget.beneficiary.name}.',
          onClose: () => Navigator.of(context).pop(),
        ),
        const SizedBox(height: 14),
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: c.surfaceAlt,
              borderRadius: BorderRadius.circular(99),
              border: Border.all(color: c.border),
            ),
            child: Text(
              formatUnsignedSdg(widget.amount),
              textDirection: TextDirection.ltr,
              style: context.texts.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: PinDots(
            filled: _pin.length,
            hasError: _error != null,
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 12),
          ErrorBanner(message: _error!),
        ],
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: c.border),
          ),
          child: NumericKeypad(
            height: 220,
            onDigit: _onDigit,
            onBackspace: _onBackspace,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'لن يُخصم المبلغ إلا بعد التحقق من الرمز.',
          textAlign: TextAlign.center,
          style: context.texts.bodySmall?.copyWith(
            color: c.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildProcessing(BuildContext context) {
    final c = context.soda;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 26),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'جارٍ تنفيذ التحويل',
            textAlign: TextAlign.center,
            style: context.texts.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'نتحقق من الرمز ونحدّث رصيد المرسل والمستلم في خطوة واحدة.',
            textAlign: TextAlign.center,
            style: context.texts.bodySmall?.copyWith(
              color: c.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 26),
          Center(
            child: Container(
              width: 76,
              height: 76,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: c.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: SizedBox(
                width: 32,
                height: 32,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: c.primary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'معالجة آمنة للعملية...',
            textAlign: TextAlign.center,
            style: context.texts.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'يرجى الإبقاء على الشاشة مفتوحة',
            textAlign: TextAlign.center,
            style: context.texts.bodySmall?.copyWith(
              color: c.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _AddBeneficiarySheet extends StatefulWidget {
  const _AddBeneficiarySheet();

  @override
  State<_AddBeneficiarySheet> createState() => _AddBeneficiarySheetState();
}

class _AddBeneficiarySheetState extends State<_AddBeneficiarySheet> {
  final _nameController = TextEditingController();
  final _handleController = TextEditingController();
  String _bank = 'بنك الخرطوم';
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _handleController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    final controller = AppScope.read(context);
    final navigator = Navigator.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    await Future<void>.delayed(const Duration(milliseconds: 280));
    if (!mounted) return;
    final result = controller.addBeneficiary(
      name: _nameController.text,
      handle: _handleController.text,
      bankName: _bank,
    );
    if (!result.ok) {
      setState(() {
        _busy = false;
        _error = result.error;
      });
      hapticError();
      return;
    }
    hapticConfirm();
    if (!mounted) return;
    navigator.pop(result.beneficiary);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.soda;
    final controller = AppScope.of(context);
    final resolvedName = controller.sodaCustomerNameForHandle(
      _handleController.text,
    );

    return SodaSheet(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const SheetHeader(
            title: 'إضافة مستلم جديد',
            subtitle:
                'أدخل بيانات المستلم مرة واحدة واستخدمه في تحويلاتك القادمة.',
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _nameController,
            enabled: !_busy,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'اسم المستلم',
              hintText: 'مثال: فاطمة أحمد',
              prefixIcon: Icon(Icons.person_outline_rounded),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _handleController,
            enabled: !_busy,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.done,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(16),
            ],
            decoration: const InputDecoration(
              labelText: 'رقم الهاتف أو رقم الحساب',
              hintText: '09xxxxxxxx',
              prefixIcon: Icon(Icons.dialpad_rounded),
              helperText: 'أرقام فقط، بدون مسافات أو رموز',
            ),
            onChanged: (_) => setState(() => _error = null),
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 12),
          if (resolvedName != null)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: c.successContainer,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: c.success.withValues(alpha: 0.25),
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.verified_rounded, color: c.success, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'حساب SODA موثق: $resolvedName. سيتم التحويل فوراً وبدون رسوم.',
                      style: context.texts.bodySmall?.copyWith(
                        color: c.onSuccessContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else ...[
            Text(
              'البنك المستلم',
              style: context.texts.labelMedium?.copyWith(
                color: c.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final bank in BankController.beneficiaryBanks)
                  SodaAmountChip(
                    label: bank,
                    selected: _bank == bank,
                    onTap: () => setState(() {
                      _bank = bank;
                      _error = null;
                    }),
                  ),
              ],
            ),
            if (_bank == 'SODA BANK') ...[
              const SizedBox(height: 8),
              Text(
                'يتعرف SODA على رقم الهاتف أو الحساب تلقائياً. إن لم يكن الرقم مسجلاً لدينا فاختر بنك المستلم.',
                style: context.texts.bodySmall?.copyWith(
                  color: c.onSurfaceVariant,
                ),
              ),
            ],
          ],
          if (_error != null) ...[
            const SizedBox(height: 12),
            ErrorBanner(message: _error!),
          ],
          const SizedBox(height: 16),
          SodaPrimaryButton(
            label: 'إضافة المستلم',
            icon: Icons.person_add_alt_1_rounded,
            busy: _busy,
            busyLabel: 'جارٍ إضافة المستلم...',
            onPressed: _busy ? null : _submit,
          ),
        ],
      ),
    );
  }
}
