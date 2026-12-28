import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_scope.dart';
import '../models.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/primitives.dart';

class ReceiptDetailScreen extends StatefulWidget {
  const ReceiptDetailScreen({super.key, required this.receiptId});

  final String receiptId;

  @override
  State<ReceiptDetailScreen> createState() => _ReceiptDetailScreenState();
}

class _ReceiptDetailScreenState extends State<ReceiptDetailScreen> {
  Timer? _resetTimer;
  bool _copied = false;

  @override
  void dispose() {
    _resetTimer?.cancel();
    super.dispose();
  }

  Future<void> _copyCode(Receipt receipt) async {
    await Clipboard.setData(ClipboardData(text: receipt.verificationCode));
    if (!mounted) return;
    hapticConfirm();
    setState(() => _copied = true);
    _resetTimer?.cancel();
    _resetTimer = Timer(const Duration(milliseconds: 1900), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  Future<void> _copyReference(Receipt receipt) async {
    await Clipboard.setData(ClipboardData(text: receipt.reference));
    if (!mounted) return;
    hapticTap();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('تم نسخ رقم المرجع')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.soda;
    final controller = AppScope.of(context);
    final receipt = controller.receiptById(widget.receiptId);

    return Scaffold(
      backgroundColor: c.background,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          tooltip: 'رجوع',
          icon: const Icon(Icons.arrow_forward_rounded),
        ),
        title: const Text('الإيصال المعتمد'),
        actions: [
          if (receipt != null)
            IconButton(
              onPressed: () => _copyReference(receipt),
              tooltip: 'نسخ رقم المرجع',
              icon: const Icon(Icons.copy_rounded, size: 21),
            ),
          const SizedBox(width: 4),
        ],
      ),
      body: receipt == null
          ? Center(
              child: SingleChildScrollView(
                child: EmptyState(
                  icon: Icons.receipt_long_rounded,
                  title: 'الإيصال غير متاح',
                  message:
                      'لم نعثر على هذا الإيصال في محفظتك. قد يكون الحساب قد تغيّر.',
                  actionLabel: 'رجوع',
                  onAction: () => Navigator.of(context).maybePop(),
                ),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _ReceiptPaper(receipt: receipt, copied: _copied),
                      const SizedBox(height: 20),
                      SodaPrimaryButton(
                        label: _copied ? 'تم نسخ رمز التحقق' : 'نسخ رمز التحقق',
                        icon: _copied
                            ? Icons.check_circle_rounded
                            : Icons.copy_rounded,
                        onPressed: () => _copyCode(receipt),
                      ),
                      const SizedBox(height: 10),
                      SodaSecondaryButton(
                        label: 'نسخ رقم المرجع',
                        icon: Icons.tag_rounded,
                        onPressed: () => _copyReference(receipt),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}

class _ReceiptPaper extends StatelessWidget {
  const _ReceiptPaper({required this.receipt, required this.copied});

  final Receipt receipt;
  final bool copied;

  @override
  Widget build(BuildContext context) {
    final c = context.soda;
    final texts = context.texts;
    final incoming = receipt.direction == TxDirection.incoming;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: c.border),
        boxShadow: context.liftShadow,
      ),
      child: Stack(
        children: [
          Positioned(
            top: 24,
            right: -36,
            child: Icon(
              Icons.verified_rounded,
              size: 170,
              color: c.primary.withValues(alpha: c.isDark ? 0.07 : 0.045),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 24, 22, 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(child: SuccessCheck(size: 76)),
                const SizedBox(height: 14),
                Text(
                  receiptHeroTitle(receipt),
                  textAlign: TextAlign.center,
                  style: texts.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'تمت العملية وتوثيقها بإيصال معتمد.',
                  textAlign: TextAlign.center,
                  style: texts.bodySmall?.copyWith(
                    color: c.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    formatSignedSdg(receipt.amount, receipt.direction),
                    textDirection: TextDirection.ltr,
                    textAlign: TextAlign.center,
                    style: texts.displaySmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: incoming ? c.success : c.onSurface,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Center(child: CertifiedPill(label: 'إيصال معتمد')),
                const SizedBox(height: 22),
                const PerforatedDivider(),
                const SizedBox(height: 14),
                DetailRow(
                  label: 'من',
                  value: '${receipt.senderName} • ${receipt.senderHandle}',
                ),
                DetailRow(
                  label: 'إلى',
                  value:
                      '${receipt.recipientName} • ${receipt.recipientHandle}',
                ),
                if (receipt.note.isNotEmpty)
                  DetailRow(label: 'ملاحظة', value: receipt.note),
                DetailRow(
                  label: 'الرسوم',
                  value: 'بدون رسوم',
                  valueColor: c.success,
                ),
                DetailRow(
                  label: 'الإجمالي',
                  value: formatUnsignedSdg(receipt.amount),
                  ltr: true,
                ),
                DetailRow(
                  label: 'رقم المرجع',
                  value: receipt.reference,
                  ltr: true,
                ),
                DetailRow(
                  label: 'التاريخ',
                  value: formatFullDateTime(receipt.timestamp),
                ),
                DetailRow(
                  label: 'الحالة',
                  value: 'مكتملة وموثقة',
                  valueColor: c.success,
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: c.surfaceAlt,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: c.border),
                  ),
                  child: Row(
                    children: [
                      CertificationSeal(
                        code: receipt.verificationCode,
                        size: 82,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.verified_user_rounded,
                                  size: 16,
                                  color: c.primary,
                                ),
                                const SizedBox(width: 5),
                                Flexible(
                                  child: Text(
                                    'توثيق SODA',
                                    style: texts.labelLarge?.copyWith(
                                      color: c.primary,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'يمكن التحقق من صحة العملية برمز التحقق ورقم المرجع.',
                              style: texts.bodySmall?.copyWith(
                                color: c.onSurfaceVariant,
                                height: 1.45,
                              ),
                            ),
                            const SizedBox(height: 8),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                receipt.verificationCode,
                                textDirection: TextDirection.ltr,
                                style: texts.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.2,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SodaMark(size: 18),
                    const SizedBox(width: 7),
                    Flexible(
                      child: Text(
                        'SODA BANK • محفظة رقمية موثوقة',
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        style: texts.labelSmall?.copyWith(
                          color: c.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class CertificationSeal extends StatelessWidget {
  const CertificationSeal({
    super.key,
    required this.code,
    this.size = 82,
  });

  final String code;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.soda;
    return Semantics(
      image: true,
      label: 'ختم التوثيق لإيصال SODA BANK',
      child: CustomPaint(
        size: Size.square(size),
        painter: _SealPainter(
          foreground: c.success,
          background: c.successContainer,
          seed: stableHash(code),
        ),
      ),
    );
  }
}

class _SealPainter extends CustomPainter {
  const _SealPainter({
    required this.foreground,
    required this.background,
    required this.seed,
  });

  final Color foreground;
  final Color background;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final center = Offset(s / 2, s / 2);
    canvas.drawCircle(center, s * 0.48, Paint()..color = background);
    canvas.drawCircle(
      center,
      s * 0.465,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.024
        ..color = foreground.withValues(alpha: 0.55),
    );
    final dotPaint = Paint()..color = foreground.withValues(alpha: 0.55);
    const dots = 24;
    for (var i = 0; i < dots; i++) {
      if (((seed >> (i % 30)) & 1) == 0) continue;
      final angle = (i / dots) * 6.28318530718;
      final point = Offset(
        center.dx + s * 0.405 * math.cos(angle),
        center.dy + s * 0.405 * math.sin(angle),
      );
      canvas.drawCircle(point, s * 0.013, dotPaint);
    }
    canvas.drawCircle(
      center,
      s * 0.33,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.02
        ..color = foreground.withValues(alpha: 0.85),
    );
    final check = Path()
      ..moveTo(center.dx - s * 0.15, center.dy + s * 0.005)
      ..lineTo(center.dx - s * 0.035, center.dy + s * 0.125)
      ..lineTo(center.dx + s * 0.17, center.dy - s * 0.115);
    canvas.drawPath(
      check,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.085
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = foreground,
    );
  }

  @override
  bool shouldRepaint(covariant _SealPainter oldDelegate) =>
      oldDelegate.foreground != foreground ||
      oldDelegate.background != background ||
      oldDelegate.seed != seed;
}
