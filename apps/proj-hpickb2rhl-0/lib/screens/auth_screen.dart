import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_scope.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/primitives.dart';

enum _AuthMode { register, login }

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _pinController = TextEditingController();
  final _confirmController = TextEditingController();

  _AuthMode _mode = _AuthMode.register;
  bool _busy = false;
  bool _demoBusy = false;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _pinController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _switchMode(_AuthMode mode) {
    if (_mode == mode || _busy || _demoBusy) return;
    hapticTap();
    FocusScope.of(context).unfocus();
    setState(() {
      _mode = mode;
      _error = null;
    });
  }

  String? _validateName(String? value) {
    if ((value ?? '').trim().length < 2) return 'أدخل اسمك الكامل';
    return null;
  }

  String? _validatePhone(String? value) {
    if (!isValidSudanPhone(value ?? '')) {
      return 'أدخل رقم هاتف سوداني صحيحاً مثل 0912345678';
    }
    return null;
  }

  String? _validatePin(String? value) {
    if (!RegExp(r'^\d{4}$').hasMatch(value ?? '')) {
      return 'رمز الدخول يجب أن يتكون من 4 أرقام';
    }
    return null;
  }

  String? _validateConfirm(String? value) {
    if (value != _pinController.text) return 'الرمزان غير متطابقين';
    return null;
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (_busy || _demoBusy) return;
    if (!(_formKey.currentState?.validate() ?? false)) {
      hapticError();
      return;
    }
    final controller = AppScope.read(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    await Future<void>.delayed(const Duration(milliseconds: 380));
    if (!mounted) return;

    if (_mode == _AuthMode.login) {
      final error = controller.login(
        phone: _phoneController.text,
        pin: _pinController.text,
      );
      if (error != null) {
        if (mounted) {
          setState(() {
            _busy = false;
            _error = error;
          });
        }
        hapticError();
        return;
      }
      final name = firstNameOf(controller.currentCustomer?.name ?? '');
      messenger.showSnackBar(
        SnackBar(content: Text('أهلاً بعودتك، $name')),
      );
    } else {
      final result = controller.register(
        name: _nameController.text,
        phone: _phoneController.text,
        pin: _pinController.text,
      );
      if (!result.ok) {
        if (mounted) {
          setState(() {
            _busy = false;
            _error = result.error;
          });
        }
        hapticError();
        return;
      }
      final customer = result.customer!;
      final message = customer.isVip
          ? 'تم فتح حسابك. حصلت على عضوية VIP #${customer.vipNumber}!'
          : 'تم فتح حسابك بنجاح. أهلاً بك في SODA BANK.';
      messenger.showSnackBar(SnackBar(content: Text(message)));
      hapticConfirm();
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _demoLogin() async {
    if (_busy || _demoBusy) return;
    FocusScope.of(context).unfocus();
    final controller = AppScope.read(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _demoBusy = true;
      _error = null;
    });
    await Future<void>.delayed(const Duration(milliseconds: 320));
    if (!mounted) return;
    final error = controller.loginDemo();
    if (error != null) {
      setState(() {
        _demoBusy = false;
        _error = 'تعذر الدخول إلى الحساب التجريبي. حاول مرة أخرى.';
      });
      hapticError();
      return;
    }
    hapticConfirm();
    messenger.showSnackBar(
      const SnackBar(content: Text('تم الدخول إلى الحساب التجريبي')),
    );
    if (mounted) setState(() => _demoBusy = false);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.soda;
    final controller = AppScope.of(context);
    final busy = _busy || _demoBusy;
    final isRegister = _mode == _AuthMode.register;

    return Scaffold(
      backgroundColor: c.background,
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _AuthHero(
              taken: controller.vipTaken,
              remaining: controller.vipRemaining,
              limit: 5,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 22, 24, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _ModeToggle(
                    mode: _mode,
                    enabled: !busy,
                    onChanged: _switchMode,
                  ),
                  const SizedBox(height: 20),
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        if (isRegister) ...[
                          TextFormField(
                            controller: _nameController,
                            enabled: !busy,
                            textInputAction: TextInputAction.next,
                            textCapitalization: TextCapitalization.words,
                            autofillHints: const [AutofillHints.name],
                            decoration: const InputDecoration(
                              labelText: 'الاسم الكامل',
                              hintText: 'مثال: أمين الطيب',
                              prefixIcon: Icon(Icons.badge_outlined),
                            ),
                            validator: _validateName,
                          ),
                          const SizedBox(height: 14),
                        ],
                        TextFormField(
                          controller: _phoneController,
                          enabled: !busy,
                          keyboardType: TextInputType.phone,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [
                            AutofillHints.telephoneNumber,
                          ],
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(12),
                          ],
                          decoration: const InputDecoration(
                            labelText: 'رقم الهاتف',
                            hintText: '09xxxxxxxx',
                            prefixIcon: Icon(Icons.phone_iphone_rounded),
                          ),
                          validator: _validatePhone,
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _pinController,
                          enabled: !busy,
                          keyboardType: TextInputType.number,
                          textInputAction: isRegister
                              ? TextInputAction.next
                              : TextInputAction.done,
                          obscureText: true,
                          enableSuggestions: false,
                          autocorrect: false,
                          maxLength: 4,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(4),
                          ],
                          style: const TextStyle(letterSpacing: 6),
                          decoration: const InputDecoration(
                            labelText: 'رمز الدخول',
                            hintText: '4 أرقام',
                            counterText: '',
                            prefixIcon: Icon(Icons.lock_outline_rounded),
                          ),
                          validator: _validatePin,
                          onFieldSubmitted: (_) {
                            if (!isRegister) _submit();
                          },
                        ),
                        if (isRegister) ...[
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _confirmController,
                            enabled: !busy,
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.done,
                            obscureText: true,
                            enableSuggestions: false,
                            autocorrect: false,
                            maxLength: 4,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(4),
                            ],
                            style: const TextStyle(letterSpacing: 6),
                            decoration: const InputDecoration(
                              labelText: 'تأكيد رمز الدخول',
                              hintText: 'أعد إدخال الرمز',
                              counterText: '',
                              prefixIcon: Icon(Icons.lock_rounded),
                            ),
                            validator: _validateConfirm,
                            onFieldSubmitted: (_) => _submit(),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 14),
                    ErrorBanner(message: _error!),
                  ],
                  const SizedBox(height: 18),
                  SodaPrimaryButton(
                    label:
                        isRegister ? 'فتح الحساب والانضمام' : 'دخول إلى محفظتي',
                    icon: isRegister
                        ? Icons.verified_user_rounded
                        : Icons.lock_open_rounded,
                    busy: _busy,
                    busyLabel:
                        isRegister ? 'جارٍ فتح حسابك...' : 'جارٍ التحقق...',
                    onPressed: busy ? null : _submit,
                  ),
                  if (isRegister) ...[
                    const SizedBox(height: 10),
                    Text(
                      'بفتح الحساب توافق على شروط الاستخدام وسياسة الخصوصية.',
                      textAlign: TextAlign.center,
                      style: context.texts.bodySmall?.copyWith(
                        color: c.onSurfaceVariant,
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      const Expanded(child: Divider()),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          'أو',
                          style: context.texts.labelMedium?.copyWith(
                            color: c.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const Expanded(child: Divider()),
                    ],
                  ),
                  const SizedBox(height: 18),
                  SodaSecondaryButton(
                    label: 'تجربة الحساب التجريبي',
                    icon: Icons.bolt_rounded,
                    busy: _demoBusy,
                    onPressed: busy ? null : _demoLogin,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'دخول فوري بحساب أمين الطيب التجريبي بدون تسجيل',
                    textAlign: TextAlign.center,
                    style: context.texts.bodySmall?.copyWith(
                      color: c.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 22),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: c.surfaceAlt.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          size: 18,
                          color: c.onSurfaceVariant,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'نسخة تجريبية محلية: العمليات مؤقتة في الذاكرة وتُفقد عند إغلاق التطبيق، ولا تتم أي حركة مالية حقيقية.',
                            style: context.texts.bodySmall?.copyWith(
                              color: c.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AuthHero extends StatelessWidget {
  const _AuthHero({
    required this.taken,
    required this.remaining,
    required this.limit,
  });

  final int taken;
  final int remaining;
  final int limit;

  @override
  Widget build(BuildContext context) {
    final c = context.soda;
    final texts = context.texts;
    final topPadding = MediaQuery.paddingOf(context).top;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [c.cardStart, c.cardEnd],
        ),
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(36),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _AuthHeroPattern(color: c.gold),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(24, topPadding + 20, 24, 26),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SodaWordmark(
                  onDark: true,
                  markSize: 44,
                  showTagline: true,
                ),
                const SizedBox(height: 28),
                Text(
                  'محفظتك السودانية\nبلمسة استثنائية.',
                  style: texts.displaySmall?.copyWith(
                    color: c.cardText,
                    fontSize: 31,
                    height: 1.28,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'حوّل، استلم، وادفع بالجنيه السوداني عبر تجربة مصرفية خاصة، بإيصالات معتمدة وتحويلات فورية.',
                  style: texts.bodyMedium?.copyWith(
                    color: c.cardMuted,
                    height: 1.55,
                  ),
                ),
                const SizedBox(height: 22),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: c.gold.withValues(alpha: 0.32),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.workspace_premium_rounded,
                            color: c.gold,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'عضوية VIP للأول 5 عملاء',
                              style: texts.titleSmall?.copyWith(
                                color: c.cardText,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        remaining > 0
                            ? 'المقاعد المتبقية: $remaining من $limit. افتح حسابك الآن واحصل على عضويتك المؤسسة.'
                            : 'اكتملت مقاعد VIP الخمسة. انضم إلى SODA BANK واستمتع بتحويلات فورية وبدون رسوم.',
                        style: texts.bodySmall?.copyWith(
                          color: c.cardMuted,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: List.generate(limit, (index) {
                          final filled = index < taken;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 260),
                            width: 28,
                            height: 6,
                            margin: const EdgeInsetsDirectional.only(end: 6),
                            decoration: BoxDecoration(
                              color: filled ? c.gold : Colors.transparent,
                              borderRadius: BorderRadius.circular(99),
                              border: Border.all(
                                color: c.gold.withValues(
                                  alpha: filled ? 0.9 : 0.5,
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ],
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

class _AuthHeroPattern extends CustomPainter {
  const _AuthHeroPattern({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = color.withValues(alpha: 0.1);
    final center = Offset(size.width * 0.92, size.height * 0.12);
    for (final radius in const [80.0, 140.0, 205.0, 275.0, 350.0]) {
      canvas.drawCircle(center, radius, paint);
    }
    final bottomCenter = Offset(-size.width * 0.05, size.height * 0.94);
    for (final radius in const [60.0, 120.0, 185.0]) {
      canvas.drawCircle(bottomCenter, radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _AuthHeroPattern oldDelegate) =>
      oldDelegate.color != color;
}

class _ModeToggle extends StatelessWidget {
  const _ModeToggle({
    required this.mode,
    required this.enabled,
    required this.onChanged,
  });

  final _AuthMode mode;
  final bool enabled;
  final ValueChanged<_AuthMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.soda;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: c.surfaceAlt,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: _ModeTab(
              label: 'فتح حساب',
              icon: Icons.person_add_alt_1_rounded,
              selected: mode == _AuthMode.register,
              enabled: enabled,
              onTap: () => onChanged(_AuthMode.register),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _ModeTab(
              label: 'تسجيل الدخول',
              icon: Icons.login_rounded,
              selected: mode == _AuthMode.login,
              enabled: enabled,
              onTap: () => onChanged(_AuthMode.login),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeTab extends StatelessWidget {
  const _ModeTab({
    required this.label,
    required this.icon,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.soda;
    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(14),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            decoration: BoxDecoration(
              color: selected ? c.surface : Colors.transparent,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected
                    ? c.primary.withValues(alpha: 0.35)
                    : Colors.transparent,
              ),
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: Colors.black.withValues(
                          alpha: c.isDark ? 0.25 : 0.06,
                        ),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: selected ? c.primary : c.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: context.texts.labelLarge?.copyWith(
                      fontSize: 13.5,
                      color: selected ? c.primary : c.onSurfaceVariant,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    ),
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
