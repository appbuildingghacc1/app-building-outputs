import 'package:flutter/material.dart';

import '../models.dart';
import '../theme.dart';
import '../utils.dart';
import 'primitives.dart';

class TransactionTile extends StatelessWidget {
  const TransactionTile({
    super.key,
    required this.transaction,
    this.onTap,
  });

  final WalletTransaction transaction;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.soda;
    final texts = context.texts;
    final incoming = transaction.direction == TxDirection.incoming;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap == null
            ? null
            : () {
                hapticTap();
                onTap!();
              },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: [
              CategoryBadge(category: transaction.category, size: 46),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      transaction.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: texts.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      transaction.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: texts.bodySmall?.copyWith(
                        color: c.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 126),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        formatSignedSdg(
                          transaction.amount,
                          transaction.direction,
                        ),
                        textDirection: TextDirection.ltr,
                        style: texts.labelLarge?.copyWith(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: incoming ? c.success : c.onSurface,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      formatTime(transaction.timestamp),
                      textDirection: TextDirection.ltr,
                      style: texts.labelSmall?.copyWith(
                        color: c.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ReceiptTile extends StatelessWidget {
  const ReceiptTile({super.key, required this.receipt, required this.onTap});

  final Receipt receipt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.soda;
    final texts = context.texts;
    final incoming = receipt.direction == TxDirection.incoming;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          hapticTap();
          onTap();
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: [
              ReceiptBadge(type: receipt.type, size: 46),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      receiptListTitle(receipt),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: texts.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      receipt.counterpartyName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: texts.bodySmall?.copyWith(
                        color: c.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        Icon(
                          Icons.verified_rounded,
                          size: 14,
                          color: c.success,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            'معتمد • ${formatShortDate(receipt.timestamp)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: texts.labelSmall?.copyWith(
                              color: c.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 114),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        formatSignedSdg(receipt.amount, receipt.direction),
                        textDirection: TextDirection.ltr,
                        style: texts.labelLarge?.copyWith(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: incoming ? c.success : c.onSurface,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      formatTime(receipt.timestamp),
                      textDirection: TextDirection.ltr,
                      style: texts.labelSmall?.copyWith(
                        color: c.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> showTransactionDetailsSheet(
  BuildContext context,
  WalletTransaction transaction,
) {
  return showSodaSheet<void>(
    context,
    builder: (sheetContext) {
      return SodaSheet(
        child: Builder(
          builder: (context) {
            final c = context.soda;
            final incoming = transaction.direction == TxDirection.incoming;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                SheetHeader(
                  title: 'تفاصيل العملية',
                  onClose: () => Navigator.of(sheetContext).pop(),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    CategoryBadge(
                      category: transaction.category,
                      size: 52,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            transaction.title,
                            style: context.texts.titleMedium,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            transaction.subtitle,
                            style: context.texts.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Center(
                  child: Column(
                    children: [
                      Text(
                        incoming ? 'مبلغ وارد' : 'مبلغ صادر',
                        style: context.texts.labelMedium?.copyWith(
                          color: c.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          formatSignedSdg(
                            transaction.amount,
                            transaction.direction,
                          ),
                          textDirection: TextDirection.ltr,
                          style: context.texts.displaySmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: incoming ? c.success : c.onSurface,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: c.surfaceAlt,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      DetailRow(
                        label: 'الحالة',
                        value: 'مكتملة',
                        valueColor: c.success,
                      ),
                      DetailRow(
                        label: 'التاريخ',
                        value: formatFullDateTime(transaction.timestamp),
                      ),
                      DetailRow(
                        label: 'التصنيف',
                        value: txCategoryLabel(transaction.category),
                      ),
                      if (transaction.counterparty != null)
                        DetailRow(
                          label: 'الجهة',
                          value: transaction.counterparty!,
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                SodaPrimaryButton(
                  label: 'إغلاق',
                  onPressed: () => Navigator.of(sheetContext).pop(),
                ),
              ],
            );
          },
        ),
      );
    },
  );
}
