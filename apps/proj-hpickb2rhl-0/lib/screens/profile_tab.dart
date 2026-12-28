import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_scope.dart';
import '../models.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/primitives.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  Future<void> _changePin(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final changed = await showSodaSheet<bool>(
      context,
      keyboardAware: true,
      builder: (_) => const _ChangePinSheet(),
    );
    if (changed == true) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('تم تحديث رمز الدخول بنجاح')),
        );
    }
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final controller = AppScope.read(context);
    final messenger = ScaffoldMessenger.of(context);
    final c = context.soda;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Icon(Icons.logout_rounded, color: c.error),
        title: const Text('تسجيل الخروج؟'),
        content: const Text(
          'ستحتاج إلى رقم هاتفك ورمز الدخول للعودة إلى محفظتك.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              minimumSize: const Size(96, 48),
              backgroundColor: c.error,
              foregroundColor: c.onError,
              padding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 12,
              ),
            ),
            child: const Text('تسجيل الخروج'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      hapticSoft();
      controller.logout();
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('تم تسجيل الخروج بأمان')),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.soda;
    final texts = context.texts;
    final controller = AppScope.of(context);
    final customer = controller.currentCustomer;
    if (customer == null) return const SizedBox.shrink();

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'الحساب',
              style: texts.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'بياناتك وتفضيلاتك في مكان واحد.',
              style: texts.bodySmall?.copyWith(color: c.onSurfaceVariant),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: c.border),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BeneficiaryAvatar(
                    name: customer.name,
                    size: 62,
                    isSoda: customer.isVip,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          customer.name,
                          style: texts.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          customer.phone,
                          textDirection: TextDirection.ltr,
                          style: texts.bodySmall?.copyWith(
                            color: c.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            VipPill(vipNumber: customer.vipNumber),
                            Text(
                              'عضو منذ ${formatDate(customer.joinedAt)}',
                              style: texts.labelSmall?.copyWith(
                                color: c.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _VipPanel(customer: customer, remaining: controller.vipRemaining),
            const SizedBox(height: 22),
            const SectionHeader(title: 'التفضيلات'),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: c.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _SettingLabel(
                    icon: Icons.contrast_rounded,
                    title: 'المظهر',
                    subtitle: 'فاتح أو داكن أو حسب إعداد النظام',
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _ThemeChoice(
                        label: 'فاتح',
                        icon: Icons.light_mode_rounded,
                        selected: controller.themeMode == ThemeMode.light,
                        onTap: () {
                          hapticTap();
                          controller.setThemeMode(ThemeMode.light);
                        },
                      ),
                      _ThemeChoice(
                        label: 'داكن',
                        icon: Icons.dark_mode_rounded,
                        selected: controller.themeMode == ThemeMode.dark,
                        onTap: () {
                          hapticTap();
                          controller.setThemeMode(ThemeMode.dark);
                        },
                      ),
                      _ThemeChoice(
                        label: 'تلقائي',
                        icon: Icons.brightness_auto_rounded,
                        selected: controller.themeMode == ThemeMode.system,
                        onTap: () {
                          hapticTap();
                          controller.setThemeMode(ThemeMode.system);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Divider(color: c.border, height: 1),
                  const SizedBox(height: 10),
                  MergeSemantics(
                    child: Row(
                      children: [
                        Expanded(
                          child: _SettingLabel(
                            icon: Icons.animation_rounded,
                            title: 'تقليل الحركة',
                            subtitle: 'إيقاف التأثيرات الحركية والاحتفالات',
                          ),
                        ),
                        const SizedBox(width: 8),
                        Switch.adaptive(
                          value: controller.reduceMotion,
                          onChanged: (value) {
                            hapticTap();
                            controller.setReduceMotion(value);
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            const SectionHeader(title: 'بيانات الحساب'),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: c.border),
              ),
              child: Column(
                children: [
                  CopyableValueRow(
                    label: 'الاسم المسجل',
                    value: customer.name,
                    showDivider: true,
                  ),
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
                  const CopyableValueRow(
                    label: 'البنك',
                    value: 'SODA BANK',
                    ltr: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            const SectionHeader(title: 'الأمان'),
            const SizedBox(height: 8),
            Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: c.border),
              ),
              child: Column(
                children: [
                  _SettingsAction(
                    icon: Icons.lock_reset_rounded,
                    title: 'تغيير رمز الدخول',
                    subtitle: 'حدّث الرمز المكون من 4 أرقام',
                    onTap: () => _changePin(context),
                  ),
                  Divider(height: 1, indent: 62, color: c.border),
                  _SettingsAction(
                    icon: Icons.logout_rounded,
                    title: 'تسجيل الخروج',
                    subtitle: 'الخروج من هذه المحفظة التجريبية',
                    danger: true,
                    onTap: () => _confirmLogout(context),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            const Center(
              child: SodaWordmark(
                markSize: 34,
                showTagline: true,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'الإصدار 1.0.0 • نسخة تجريبية محلية',
              textAlign: TextAlign.center,
              style: texts.labelSmall?.copyWith(
                color: c.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              'العمليات مؤقتة في الذاكرة وتُفقد عند إغلاق التطبيق، ولا تتم أي حركة مالية حقيقية.',
              textAlign: TextAlign.center,
              style: texts.labelSmall?.copyWith(
                color: c.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VipPanel extends StatelessWidget {
  const _VipPanel({required this.customer, required this.remaining});

  final Customer customer;
  final int remaining;

  @override
  Widget build(BuildContext context) {
    final c = context.soda;
    final isVip = customer.isVip;
    final foreground = isVip ? c.onAccentContainer : c.onSurface;
    final secondary = isVip
        ? c.onAccentContainer.withValues(alpha: 0.86)
        : c.onSurfaceVariant;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isVip ? c.accentContainer : c.surfaceAlt,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isVip ? c.accent.withValues(alpha: 0.4) : c.border,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            height: 46,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isVip
                  ? c.accent.withValues(alpha: 0.16)
                  : c.surface.withValues(alpha: 0.7),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isVip ? Icons.workspace_premium_rounded : Icons.person_rounded,
              color: isVip ? c.accent : c.onSurfaceVariant,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isVip ? 'عضوية VIP #${customer.vipNumber}' : 'عضوية SODA',
                  style: context.texts.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: foreground,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isVip
                      ? 'أنت من أوائل 5 عملاء في SODA BANK. تحويلاتك فورية وبدون رسوم، وإيصالاتك موثقة تلقائياً.'
                      : 'اكتملت مقاعد VIP الخمسة. ما زلت تستمتع بتحويلات فورية وبدون رسوم وإيصالات معتمدة.',
                  style: context.texts.bodySmall?.copyWith(
                    color: secondary,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'المقاعد المتبقية: $remaining من 5',
                  style: context.texts.labelSmall?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingLabel extends StatelessWidget {
  const _SettingLabel({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final c = context.soda;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(icon, size: 20, color: c.onSurfaceVariant),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: context.texts.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: context.texts.bodySmall?.copyWith(
                  color: c.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ThemeChoice extends StatelessWidget {
  const _ThemeChoice({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.soda;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? c.primaryContainer : c.surfaceAlt,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: selected ? c.primary : c.border,
            width: selected ? 1.4 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 17,
                  color: selected ? c.onPrimaryContainer : c.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: context.texts.labelLarge?.copyWith(
                    fontSize: 13.5,
                    color: selected ? c.onPrimaryContainer : c.onSurface,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SettingsAction extends StatelessWidget {
  const _SettingsAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.danger = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final c = context.soda;
    final foreground = danger ? c.error : c.onSurface;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          hapticTap();
          onTap();
        },
        child: Container(
          constraints: const BoxConstraints(minHeight: 66),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: danger ? c.errorContainer : c.surfaceAlt,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 20, color: foreground),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: context.texts.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: foreground,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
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
                size: 22,
                color: danger ? c.error : c.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChangePinSheet extends StatefulWidget {
  const _ChangePinSheet();

  @override
  State<_ChangePinSheet> createState() => _ChangePinSheetState();
}

class _ChangePinSheetState extends State<_ChangePinSheet> {
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    final current = _currentController.text;
    final next = _newController.text;
    final confirm = _confirmController.text;
    String? localError;
    if (!RegExp(r'^\d{4}$').hasMatch(current)) {
      localError = 'أدخل رمز الدخول الحالي المكون من 4 أرقام';
    } else if (!RegExp(r'^\d{4}$').hasMatch(next)) {
      localError = 'رمز الدخول الجديد يجب أن يتكون من 4 أرقام';
    } else if (next != confirm) {
      localError = 'الرمزان الجديدان غير متطابقين';
    }
    if (localError != null) {
      setState(() => _error = localError);
      hapticError();
      return;
    }
    final controller = AppScope.read(context);
    final navigator = Navigator.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    await Future<void>.delayed(const Duration(milliseconds: 320));
    if (!mounted) return;
    final error = controller.changePin(currentPin: current, newPin: next);
    if (error != null) {
      setState(() {
        _busy = false;
        _error = error;
      });
      hapticError();
      return;
    }
    hapticConfirm();
    if (!mounted) return;
    navigator.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return SodaSheet(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const SheetHeader(
            title: 'تغيير رمز الدخول',
            subtitle: 'اختر رمزاً جديداً من 4 أرقام لحماية تحويلاتك.',
          ),
          const SizedBox(height: 16),
          _PinField(
            controller: _currentController,
            enabled: !_busy,
            label: 'رمز الدخول الحالي',
            hint: '4 أرقام',
            action: TextInputAction.next,
          ),
          const SizedBox(height: 14),
          _PinField(
            controller: _newController,
            enabled: !_busy,
            label: 'رمز الدخول الجديد',
            hint: '4 أرقام جديدة',
            action: TextInputAction.next,
          ),
          const SizedBox(height: 14),
          _PinField(
            controller: _confirmController,
            enabled: !_busy,
            label: 'تأكيد الرمز الجديد',
            hint: 'أعد إدخال الرمز الجديد',
            action: TextInputAction.done,
            onSubmitted: (_) => _submit(),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            ErrorBanner(message: _error!),
          ],
          const SizedBox(height: 16),
          SodaPrimaryButton(
            label: 'حفظ الرمز الجديد',
            icon: Icons.lock_reset_rounded,
            busy: _busy,
            busyLabel: 'جارٍ تحديث الرمز...',
            onPressed: _busy ? null : _submit,
          ),
        ],
      ),
    );
  }
}

class _PinField extends StatelessWidget {
  const _PinField({
    required this.controller,
    required this.enabled,
    required this.label,
    required this.hint,
    required this.action,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final bool enabled;
  final String label;
  final String hint;
  final TextInputAction action;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      enabled: enabled,
      keyboardType: TextInputType.number,
      textInputAction: action,
      obscureText: true,
      enableSuggestions: false,
      autocorrect: false,
      maxLength: 4,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(4),
      ],
      style: const TextStyle(letterSpacing: 6),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        counterText: '',
        prefixIcon: const Icon(Icons.lock_outline_rounded),
        errorMaxLines: 2,
      ),
      onSubmitted: onSubmitted,
    );
  }
}
