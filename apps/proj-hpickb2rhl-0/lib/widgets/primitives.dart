import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_scope.dart';
import '../models.dart';
import '../theme.dart';
import '../utils.dart';

Path sodaSPath(Offset center, double unit) {
  final path = Path();
  path.moveTo(center.dx + 0.55 * unit, center.dy - 0.58 * unit);
  path.cubicTo(
    center.dx + 0.35 * unit,
    center.dy - 0.95 * unit,
    center.dx - 0.55 * unit,
    center.dy - 0.95 * unit,
    center.dx - 0.55 * unit,
    center.dy - 0.42 * unit,
  );
  path.cubicTo(
    center.dx - 0.55 * unit,
    center.dy + 0.02 * unit,
    center.dx + 0.55 * unit,
    center.dy - 0.02 * unit,
    center.dx + 0.55 * unit,
    center.dy + 0.42 * unit,
  );
  path.cubicTo(
    center.dx + 0.55 * unit,
    center.dy + 0.95 * unit,
    center.dx - 0.35 * unit,
    center.dy + 0.95 * unit,
    center.dx - 0.55 * unit,
    center.dy + 0.58 * unit,
  );
  return path;
}

class SodaMark extends StatelessWidget {
  const SodaMark({super.key, this.size = 44, this.showTile = true});

  final double size;
  final bool showTile;

  @override
  Widget build(BuildContext context) {
    final c = context.soda;
    final mark = CustomPaint(
      size: Size.square(size),
      painter: _SodaMarkPainter(colors: c, showTile: showTile),
    );
    if (!showTile) {
      return Semantics(
        image: true,
        label: 'شعار SODA BANK',
        child: SizedBox.square(dimension: size, child: mark),
      );
    }
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: size * 0.32,
            offset: Offset(0, size * 0.1),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: mark,
    );
  }
}

class _SodaMarkPainter extends CustomPainter {
  const _SodaMarkPainter({required this.colors, required this.showTile});

  final SodaColors colors;
  final bool showTile;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final rect = Offset.zero & size;
    if (showTile) {
      final rrect = RRect.fromRectAndRadius(rect, Radius.circular(s * 0.28));
      final gradient = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: const [Color(0xFF145E49), Color(0xFF052019)],
      );
      canvas.drawRRect(
        rrect,
        Paint()..shader = gradient.createShader(rect),
      );
      canvas.drawRRect(
        rrect.deflate(s * 0.014),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = s * 0.02
          ..color = colors.gold.withValues(alpha: 0.35),
      );
    }

    final center = Offset(s / 2, s / 2);
    final ringRadius = s * 0.35;
    canvas.drawCircle(
      center,
      ringRadius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.03
        ..color = colors.gold,
    );
    final bubble = Offset(
      center.dx + ringRadius * 0.7071,
      center.dy - ringRadius * 0.7071,
    );
    canvas.drawCircle(bubble, s * 0.052, Paint()..color = colors.gold);
    final path = sodaSPath(
      Offset(center.dx, center.dy + s * 0.004),
      s * 0.34,
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.078
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = colors.cardText,
    );
  }

  @override
  bool shouldRepaint(covariant _SodaMarkPainter oldDelegate) =>
      oldDelegate.colors != colors || oldDelegate.showTile != showTile;
}

class SodaWordmark extends StatelessWidget {
  const SodaWordmark({
    super.key,
    this.onDark = false,
    this.markSize = 44,
    this.showTagline = false,
  });

  final bool onDark;
  final double markSize;
  final bool showTagline;

  @override
  Widget build(BuildContext context) {
    final c = context.soda;
    final titleColor = onDark ? c.cardText : c.onSurface;
    final tagColor = onDark ? c.cardMuted : c.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SodaMark(size: markSize, showTile: !onDark),
        const SizedBox(width: 10),
        Flexible(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'SODA BANK',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textDirection: TextDirection.ltr,
                style: TextStyle(
                  fontSize: markSize * 0.36,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2.0,
                  height: 1.15,
                  color: titleColor,
                ),
              ),
              if (showTagline)
                Text(
                  'محفظة سودانية بمعايير عالمية',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.texts.labelSmall?.copyWith(
                    color: tagColor,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class VipPill extends StatelessWidget {
  const VipPill({super.key, required this.vipNumber});

  final int? vipNumber;

  @override
  Widget build(BuildContext context) {
    final c = context.soda;
    final isVip = vipNumber != null;
    final foreground =
        isVip ? (c.isDark ? c.gold : c.accent) : c.onSurfaceVariant;
    final background =
        isVip ? c.gold.withValues(alpha: c.isDark ? 0.14 : 0.2) : c.surfaceAlt;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(
          color: isVip ? c.gold.withValues(alpha: 0.55) : c.border,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isVip ? Icons.workspace_premium_rounded : Icons.person_rounded,
            size: 15,
            color: foreground,
          ),
          const SizedBox(width: 4),
          Text(
            isVip ? 'VIP #$vipNumber' : 'عضو SODA',
            style: context.texts.labelSmall?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w800,
              letterSpacing: isVip ? 0.3 : 0,
            ),
          ),
        ],
      ),
    );
  }
}

class CertifiedPill extends StatelessWidget {
  const CertifiedPill({super.key, this.label = 'معتمد'});

  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.soda;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: c.successContainer,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: c.success.withValues(alpha: 0.28)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.verified_rounded, size: 15, color: c.success),
          const SizedBox(width: 4),
          Text(
            label,
            style: context.texts.labelSmall?.copyWith(
              color: c.onSuccessContainer,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class SodaPrimaryButton extends StatelessWidget {
  const SodaPrimaryButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.busy = false,
    this.busyLabel,
    this.tone = SodaButtonTone.primary,
    this.expand = true,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool busy;
  final String? busyLabel;
  final SodaButtonTone tone;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final c = context.soda;
    final background = tone == SodaButtonTone.danger ? c.error : c.primary;
    final foreground = tone == SodaButtonTone.danger ? c.onError : c.onPrimary;
    final Widget child;
    if (busy) {
      child = Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2.3,
              color: foreground,
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              busyLabel ?? 'جارٍ التنفيذ...',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      );
    } else {
      child = Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 20),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      );
    }
    return FilledButton(
      onPressed: busy ? null : onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground,
        disabledBackgroundColor: background.withValues(alpha: 0.8),
        disabledForegroundColor: foreground,
        minimumSize: Size(expand ? double.infinity : 72, 56),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        textStyle: context.texts.labelLarge?.copyWith(
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
        elevation: 0,
      ),
      child: child,
    );
  }
}

enum SodaButtonTone { primary, danger }

class SodaSecondaryButton extends StatelessWidget {
  const SodaSecondaryButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.busy = false,
    this.expand = true,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool busy;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: busy ? null : onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: Size(expand ? double.infinity : 72, 54),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (busy)
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2.2),
            )
          else if (icon != null)
            Icon(icon, size: 20),
          if (busy || icon != null) const SizedBox(width: 8),
          Flexible(
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

class SodaCircleButton extends StatelessWidget {
  const SodaCircleButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.background,
    this.foreground,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final Color? background;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final c = context.soda;
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      icon: Icon(icon, size: 22),
      style: IconButton.styleFrom(
        backgroundColor: background ?? c.surfaceAlt,
        foregroundColor: foreground ?? c.onSurface,
        minimumSize: const Size(48, 48),
        side: BorderSide(color: c.border),
        shape: const CircleBorder(),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.soda;
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: context.texts.titleLarge,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (actionLabel != null && onAction != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              minimumSize: const Size(48, 48),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(actionLabel!),
                const SizedBox(width: 2),
                Icon(Icons.chevron_left_rounded, size: 20, color: c.primary),
              ],
            ),
          ),
      ],
    );
  }
}

class BeneficiaryAvatar extends StatelessWidget {
  const BeneficiaryAvatar({
    super.key,
    required this.name,
    this.size = 48,
    this.isSoda = false,
  });

  final String name;
  final double size;
  final bool isSoda;

  static const List<List<Color>> _palette = [
    [Color(0xFFD4EFE5), Color(0xFF073B2E)],
    [Color(0xFFF5E5C3), Color(0xFF3F2D07)],
    [Color(0xFFDFE3F7), Color(0xFF1E2A55)],
    [Color(0xFFF7DDD8), Color(0xFF5A1A12)],
    [Color(0xFFD9ECF5), Color(0xFF0B3A4D)],
    [Color(0xFFE6E0F2), Color(0xFF352350)],
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.soda;
    final pair = _palette[stableHash(name) % _palette.length];
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: pair[0],
              shape: BoxShape.circle,
              border: Border.all(color: c.surface, width: 2),
            ),
            child: Text(
              initialsOf(name),
              style: TextStyle(
                color: pair[1],
                fontSize: size * 0.33,
                fontWeight: FontWeight.w800,
                height: 1,
              ),
            ),
          ),
          if (isSoda)
            Positioned(
              left: -2,
              bottom: -2,
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: c.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: c.surface, width: 2),
                ),
                child: Icon(
                  Icons.verified_rounded,
                  size: size * 0.19,
                  color: c.onPrimary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

IconData categoryIcon(TxCategory category) {
  switch (category) {
    case TxCategory.transfer:
      return Icons.swap_horiz_rounded;
    case TxCategory.received:
      return Icons.south_west_rounded;
    case TxCategory.deposit:
      return Icons.savings_rounded;
    case TxCategory.bill:
      return Icons.receipt_long_rounded;
    case TxCategory.airtime:
      return Icons.phone_android_rounded;
    case TxCategory.salary:
      return Icons.account_balance_wallet_rounded;
    case TxCategory.groceries:
      return Icons.shopping_basket_rounded;
    case TxCategory.dining:
      return Icons.restaurant_rounded;
    case TxCategory.other:
      return Icons.receipt_rounded;
  }
}

IconData receiptIcon(ReceiptType type) {
  switch (type) {
    case ReceiptType.transfer:
      return Icons.swap_horiz_rounded;
    case ReceiptType.deposit:
      return Icons.savings_rounded;
    case ReceiptType.bill:
      return Icons.receipt_long_rounded;
    case ReceiptType.airtime:
      return Icons.phone_android_rounded;
  }
}

IconData billerIcon(BillCategory category) {
  switch (category) {
    case BillCategory.telecom:
      return Icons.cell_tower_rounded;
    case BillCategory.electricity:
      return Icons.bolt_rounded;
    case BillCategory.water:
      return Icons.water_drop_rounded;
  }
}

class CategoryBadge extends StatelessWidget {
  const CategoryBadge({super.key, required this.category, this.size = 46});

  final TxCategory category;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.soda;
    final (background, foreground) = switch (category) {
      TxCategory.transfer => (c.primaryContainer, c.onPrimaryContainer),
      TxCategory.received || TxCategory.deposit || TxCategory.salary => (
          c.successContainer,
          c.success
        ),
      TxCategory.bill => (c.warningContainer, c.warning),
      TxCategory.airtime => (c.accentContainer, c.accent),
      TxCategory.groceries || TxCategory.dining || TxCategory.other => (
          c.surfaceAlt,
          c.onSurface
        ),
    };
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Icon(categoryIcon(category), size: size * 0.5, color: foreground),
    );
  }
}

class ReceiptBadge extends StatelessWidget {
  const ReceiptBadge({super.key, required this.type, this.size = 46});

  final ReceiptType type;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.soda;
    final (background, foreground) = switch (type) {
      ReceiptType.transfer => (c.primaryContainer, c.onPrimaryContainer),
      ReceiptType.deposit => (c.successContainer, c.success),
      ReceiptType.bill => (c.warningContainer, c.warning),
      ReceiptType.airtime => (c.accentContainer, c.accent),
    };
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Icon(receiptIcon(type), size: size * 0.5, color: foreground),
    );
  }
}

class BillerBadge extends StatelessWidget {
  const BillerBadge({super.key, required this.category, this.size = 46});

  final BillCategory category;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.soda;
    final (background, foreground) = switch (category) {
      BillCategory.telecom => (c.accentContainer, c.accent),
      BillCategory.electricity => (c.warningContainer, c.warning),
      BillCategory.water => (c.primaryContainer, c.primary),
    };
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Icon(billerIcon(category), size: size * 0.5, color: foreground),
    );
  }
}

class PinDots extends StatelessWidget {
  const PinDots({
    super.key,
    required this.filled,
    this.length = 4,
    this.hasError = false,
  });

  final int filled;
  final int length;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final c = context.soda;
    return Semantics(
      label: 'رمز الدخول: $filled من $length أرقام',
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(length, (index) {
            final active = index < filled;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 7),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 140),
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  color: active
                      ? (hasError ? c.error : c.primary)
                      : Colors.transparent,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color:
                        hasError ? c.error : (active ? c.primary : c.outline),
                    width: 1.8,
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class NumericKeypad extends StatelessWidget {
  const NumericKeypad({
    super.key,
    required this.onDigit,
    required this.onBackspace,
    this.height = 228,
  });

  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;
  final double height;

  @override
  Widget build(BuildContext context) {
    const rows = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
    ];
    return SizedBox(
      height: height,
      child: Column(
        children: [
          for (final row in rows)
            Expanded(
              child: Row(
                children: [
                  for (final digit in row)
                    Expanded(
                      child: _KeyButton(
                        label: digit,
                        onTap: () => onDigit(digit),
                      ),
                    ),
                ],
              ),
            ),
          Expanded(
            child: Row(
              children: [
                const Expanded(child: SizedBox.shrink()),
                Expanded(
                  child: _KeyButton(
                    label: '0',
                    onTap: () => onDigit('0'),
                  ),
                ),
                Expanded(
                  child: _KeyButton(
                    icon: Icons.backspace_outlined,
                    tooltip: 'حذف آخر رقم',
                    onTap: onBackspace,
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

class _KeyButton extends StatelessWidget {
  const _KeyButton({
    this.label,
    this.icon,
    this.tooltip,
    required this.onTap,
  });

  final String? label;
  final IconData? icon;
  final String? tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.soda;
    final child = label != null
        ? Text(
            label!,
            style: context.texts.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          )
        : Icon(icon, color: c.onSurfaceVariant, size: 24);
    return Padding(
      padding: const EdgeInsets.all(3),
      child: Material(
        color: c.surfaceAlt.withValues(alpha: c.isDark ? 0.72 : 0.6),
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            hapticTap();
            onTap();
          },
          child: Center(
            child: tooltip != null
                ? Tooltip(
                    message: tooltip!,
                    child: Semantics(
                      button: true,
                      label: tooltip,
                      child: ExcludeSemantics(child: child),
                    ),
                  )
                : child,
          ),
        ),
      ),
    );
  }
}

class SodaSheet extends StatelessWidget {
  const SodaSheet({super.key, required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final c = context.soda;
    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(top: BorderSide(color: c.border)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 10, bottom: 4),
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: c.outline.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: padding ?? const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: child,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<T?> showSodaSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool keyboardAware = false,
  bool dismissible = true,
  bool draggable = true,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    isDismissible: dismissible,
    enableDrag: draggable,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.58),
    builder: (sheetContext) {
      final content = builder(sheetContext);
      if (!keyboardAware) return content;
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: content,
      );
    },
  );
}

class SheetHeader extends StatelessWidget {
  const SheetHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.onClose,
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final c = context.soda;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: context.texts.titleLarge),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(subtitle!, style: context.texts.bodySmall),
              ],
            ],
          ),
        ),
        const SizedBox(width: 8),
        IconButton(
          onPressed: onClose ?? () => Navigator.of(context).maybePop(),
          tooltip: 'إغلاق',
          icon: Icon(Icons.close_rounded, color: c.onSurfaceVariant),
          style: IconButton.styleFrom(
            backgroundColor: c.surfaceAlt,
            minimumSize: const Size(48, 48),
          ),
        ),
      ],
    );
  }
}

class ErrorBanner extends StatelessWidget {
  const ErrorBanner({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final c = context.soda;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: c.errorContainer,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.error.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_outline_rounded, size: 20, color: c.error),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: context.texts.bodySmall?.copyWith(
                color: c.onErrorContainer,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.compact = false,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = context.soda;
    final iconBox = compact ? 64.0 : 88.0;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: 12,
        vertical: compact ? 20 : 32,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: iconBox,
            height: iconBox,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: c.primaryContainer.withValues(alpha: c.isDark ? 0.55 : 1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: iconBox * 0.44,
              color: c.onPrimaryContainer,
            ),
          ),
          SizedBox(height: compact ? 14 : 20),
          Text(
            title,
            textAlign: TextAlign.center,
            style: context.texts.titleLarge,
          ),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 330),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: context.texts.bodyMedium?.copyWith(
                color: c.onSurfaceVariant,
              ),
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            SizedBox(height: compact ? 14 : 22),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 260),
              child: SodaPrimaryButton(
                label: actionLabel!,
                onPressed: onAction,
                expand: false,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class CopyableValueRow extends StatefulWidget {
  const CopyableValueRow({
    super.key,
    required this.label,
    required this.value,
    this.copyValue,
    this.ltr = false,
    this.showDivider = false,
  });

  final String label;
  final String value;
  final String? copyValue;
  final bool ltr;
  final bool showDivider;

  @override
  State<CopyableValueRow> createState() => _CopyableValueRowState();
}

class _CopyableValueRowState extends State<CopyableValueRow> {
  Timer? _timer;
  bool _copied = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _copy() async {
    await Clipboard.setData(
        ClipboardData(text: widget.copyValue ?? widget.value));
    if (!mounted) return;
    hapticTap();
    setState(() => _copied = true);
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 1600), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.soda;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.label,
                      style: context.texts.labelSmall?.copyWith(
                        color: c.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      widget.value,
                      textDirection: widget.ltr ? TextDirection.ltr : null,
                      style: context.texts.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              if (_copied)
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 6),
                  child: Text(
                    'تم النسخ',
                    style: context.texts.labelSmall?.copyWith(
                      color: c.success,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              IconButton(
                onPressed: _copy,
                tooltip: _copied ? 'تم النسخ' : 'نسخ ${widget.label}',
                icon: Icon(
                  _copied ? Icons.check_circle_rounded : Icons.copy_rounded,
                  size: 21,
                  color: _copied ? c.success : c.onSurfaceVariant,
                ),
                style: IconButton.styleFrom(
                  minimumSize: const Size(48, 48),
                ),
              ),
            ],
          ),
        ),
        if (widget.showDivider) Divider(color: c.border, height: 1),
      ],
    );
  }
}

class DetailRow extends StatelessWidget {
  const DetailRow({
    super.key,
    required this.label,
    required this.value,
    this.ltr = false,
    this.valueColor,
  });

  final String label;
  final String value;
  final bool ltr;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final c = context.soda;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 96,
            child: Text(
              label,
              style: context.texts.bodySmall?.copyWith(
                color: c.onSurfaceVariant,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                textAlign: TextAlign.left,
                textDirection: ltr ? TextDirection.ltr : null,
                style: context.texts.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: valueColor ?? c.onSurface,
                  height: 1.4,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PerforatedDivider extends StatelessWidget {
  const PerforatedDivider({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.soda;
    return LayoutBuilder(
      builder: (context, constraints) {
        final count = math.max(8, (constraints.maxWidth / 10).floor());
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(
            count,
            (_) => Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                color: c.border,
                shape: BoxShape.circle,
              ),
            ),
          ),
        );
      },
    );
  }
}

class SuccessCheck extends StatelessWidget {
  const SuccessCheck({super.key, this.size = 72});

  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.soda;
    final duration = sodaMotion(context, 420);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: duration == Duration.zero ? 1 : 0.55, end: 1),
      duration: duration,
      curve: Curves.easeOutBack,
      builder: (context, value, child) =>
          Transform.scale(scale: value, child: child),
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: c.successContainer,
          shape: BoxShape.circle,
          border: Border.all(color: c.success.withValues(alpha: 0.25)),
        ),
        child: Icon(Icons.check_rounded, size: size * 0.52, color: c.success),
      ),
    );
  }
}

class SodaAmountChip extends StatelessWidget {
  const SodaAmountChip({
    super.key,
    required this.label,
    required this.onTap,
    this.selected = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final c = context.soda;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? c.primaryContainer : c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: selected ? c.primary : c.border,
            width: selected ? 1.4 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            hapticTap();
            onTap();
          },
          child: Container(
            constraints: const BoxConstraints(minHeight: 48, minWidth: 64),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  textDirection: TextDirection.ltr,
                  style: context.texts.labelLarge?.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: selected ? c.onPrimaryContainer : c.onSurface,
                    fontFeatures: const [FontFeature.tabularFigures()],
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

class SelectableOption extends StatelessWidget {
  const SelectableOption({
    super.key,
    required this.selected,
    required this.title,
    this.subtitle,
    required this.leading,
    required this.onTap,
  });

  final bool selected;
  final String title;
  final String? subtitle;
  final Widget leading;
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
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: selected ? c.primary : Colors.transparent,
            width: 1.4,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            hapticTap();
            onTap();
          },
          child: Container(
            constraints: const BoxConstraints(minHeight: 60),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                leading,
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: context.texts.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: selected ? c.onPrimaryContainer : c.onSurface,
                        ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle!,
                          style: context.texts.bodySmall?.copyWith(
                            color: selected
                                ? c.onPrimaryContainer.withValues(alpha: 0.82)
                                : c.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  selected
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  size: 22,
                  color: selected ? c.primary : c.outline,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
