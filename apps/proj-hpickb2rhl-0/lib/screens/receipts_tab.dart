import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../theme.dart';
import '../widgets/primitives.dart';
import '../widgets/tiles.dart';
import 'receipt_detail_screen.dart';

class ReceiptsTab extends StatelessWidget {
  const ReceiptsTab({super.key, required this.onStartTransfer});

  final VoidCallback onStartTransfer;

  void _openReceipt(BuildContext context, String receiptId) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ReceiptDetailScreen(receiptId: receiptId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.soda;
    final controller = AppScope.of(context);
    final receipts = controller.receipts;

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: controller.refresh,
        color: c.primary,
        backgroundColor: c.surface,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'الإيصالات المعتمدة',
                      style: context.texts.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'سجل موثق لكل عملية من محفظتك.',
                      style: context.texts.bodySmall?.copyWith(
                        color: c.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: c.surfaceAlt,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: c.border),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.verified_rounded,
                            size: 18,
                            color: c.success,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'كل عملية مكتملة تصدر تلقائياً بإيصال معتمد ورمز تحقق فريد.',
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
            ),
            if (receipts.isEmpty)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
                sliver: SliverToBoxAdapter(
                  child: EmptyState(
                    icon: Icons.verified_outlined,
                    title: 'لا توجد إيصالات بعد',
                    message:
                        'أكمل أول تحويل أو إيداع أو سداد، وسيصدر إيصالك المعتمد هنا فوراً مع رمز تحقق فريد.',
                    actionLabel: 'إجراء تحويل',
                    onAction: onStartTransfer,
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final receipt = receipts[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Material(
                          color: c.surface,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                            side: BorderSide(color: c.border),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: ReceiptTile(
                            receipt: receipt,
                            onTap: () => _openReceipt(context, receipt.id),
                          ),
                        ),
                      );
                    },
                    childCount: receipts.length,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
