import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../models.dart';
import '../theme.dart';
import '../utils.dart';
import 'primitives.dart';

class VaultCard extends StatefulWidget {
  const VaultCard({
    super.key,
    required this.customer,
    required this.hidden,
    required this.onToggle,
    required this.sheenTick,
  });

  final Customer customer;
  final bool hidden;
  final VoidCallback onToggle;
  final int sheenTick;

  @override
  State<VaultCard> createState() => _VaultCardState();
}

class _VaultCardState extends State<VaultCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sheen = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 950),
  );

  @override
  void didUpdateWidget(covariant VaultCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.sheenTick != oldWidget.sheenTick) {
      _playSheen();
    }
  }

  void _playSheen() {
    final media = MediaQuery.maybeOf(context);
    final reduced = AppScope.read(context).reduceMotion ||
        (media?.disableAnimations ?? false) ||
        (media?.accessibleNavigation ?? false);
    if (reduced) return;
    _sheen.forward(from: 0);
  }

  @override
  void dispose() {
    _sheen.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.soda;
    final texts = context.texts;
    final customer = widget.customer;
    final isVip = customer.isVip;
    final balanceText =
        widget.hidden ? '••••••' : formatMoney(customer.balance);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: c.gold.withValues(alpha: isVip ? 0.55 : 0.24),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: c.isDark ? 0.45 : 0.22),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [c.cardStart, c.cardEnd],
          ),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _VaultPatternPainter(color: c.gold),
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: ClipRect(
                  child: AnimatedBuilder(
                    animation: _sheen,
                    builder: (context, _) {
                      final t = _sheen.value;
                      if (t <= 0 || t >= 1) return const SizedBox.shrink();
                      return Transform.translate(
                        offset: Offset(-220 + 720 * t, 0),
                        child: Transform.rotate(
                          angle: 0.32,
                          child: Center(
                            child: Container(
                              width: 74,
                              height: 440,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.transparent,
                                    c.gold.withValues(alpha: 0.24),
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 20, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      SodaMark(size: 32, showTile: false),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'SODA BANK',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textDirection: TextDirection.ltr,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 2.0,
                                height: 1.15,
                                color: c.cardText,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              isVip ? 'عضوية VIP مؤسسة' : 'محفظة رقمية',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: texts.labelSmall?.copyWith(
                                color: c.cardMuted,
                                fontWeight: FontWeight.w500,
                                fontSize: 10.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: isVip
                              ? c.gold.withValues(alpha: 0.16)
                              : Colors.white.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(99),
                          border: Border.all(
                            color: isVip
                                ? c.gold.withValues(alpha: 0.6)
                                : c.cardMuted.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isVip
                                  ? Icons.workspace_premium_rounded
                                  : Icons.person_rounded,
                              size: 14,
                              color: isVip ? c.gold : c.cardMuted,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              isVip ? 'VIP #${customer.vipNumber}' : 'عضو',
                              style: texts.labelSmall?.copyWith(
                                color: isVip ? c.gold : c.cardMuted,
                                fontWeight: FontWeight.w800,
                                letterSpacing: isVip ? 0.4 : 0,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'الرصيد المتاح',
                    style: texts.labelSmall?.copyWith(
                      color: c.cardMuted,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: Text(
                            balanceText,
                            textDirection: TextDirection.ltr,
                            style: texts.displayMedium?.copyWith(
                              fontSize: 32,
                              fontWeight: FontWeight.w800,
                              height: 1.15,
                              color: c.cardText,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          'SDG',
                          textDirection: TextDirection.ltr,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1,
                            color: c.gold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 2),
                      IconButton(
                        onPressed: () {
                          hapticTap();
                          widget.onToggle();
                        },
                        tooltip:
                            widget.hidden ? 'إظهار الرصيد' : 'إخفاء الرصيد',
                        icon: Icon(
                          widget.hidden
                              ? Icons.visibility_rounded
                              : Icons.visibility_off_rounded,
                          size: 21,
                          color: c.cardText,
                        ),
                        style: IconButton.styleFrom(
                          minimumSize: const Size(48, 48),
                          tapTargetSize: MaterialTapTargetSize.padded,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'رقم الحساب',
                              style: texts.labelSmall?.copyWith(
                                color: c.cardMuted,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 3),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerRight,
                              child: Text(
                                formatAccountNumber(customer.accountNumber),
                                textDirection: TextDirection.ltr,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.4,
                                  color: c.cardText,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      const _CardChip(),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.contactless_rounded,
                        color: c.gold,
                        size: 26,
                      ),
                    ],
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

class _VaultPatternPainter extends CustomPainter {
  const _VaultPatternPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = color.withValues(alpha: 0.11);
    final center = Offset(size.width * 0.96, -size.height * 0.22);
    for (final radius in const [96.0, 150.0, 210.0, 274.0, 342.0]) {
      canvas.drawCircle(center, radius, paint);
    }
    final secondCenter = Offset(-size.width * 0.08, size.height * 1.18);
    for (final radius in const [70.0, 128.0, 190.0]) {
      canvas.drawCircle(secondCenter, radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _VaultPatternPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _CardChip extends StatelessWidget {
  const _CardChip();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 30,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF0D28D), Color(0xFFB58A3F)],
        ),
      ),
      child: CustomPaint(painter: _ChipPainter()),
    );
  }
}

class _ChipPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x662A1D06)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final x1 = size.width * 0.34;
    final x2 = size.width * 0.66;
    canvas.drawLine(Offset(x1, 6), Offset(x1, size.height - 6), paint);
    canvas.drawLine(Offset(x2, 6), Offset(x2, size.height - 6), paint);
    canvas.drawLine(
      Offset(6, size.height / 2),
      Offset(size.width - 6, size.height / 2),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
