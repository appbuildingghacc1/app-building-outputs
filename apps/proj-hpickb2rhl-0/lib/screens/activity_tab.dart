import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../models.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/primitives.dart';
import '../widgets/tiles.dart';
import '../widgets/wallet_sheets.dart';
import 'receipt_detail_screen.dart';

enum _TxFilter { all, incoming, outgoing }

class ActivityTab extends StatefulWidget {
  const ActivityTab({super.key});

  @override
  State<ActivityTab> createState() => _ActivityTabState();
}

class _ActivityTabState extends State<ActivityTab> {
  _TxFilter _filter = _TxFilter.all;

  void _openTransaction(WalletTransaction tx) {
    final receiptId = tx.receiptId;
    if (receiptId != null) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ReceiptDetailScreen(receiptId: receiptId),
        ),
      );
    } else {
      showTransactionDetailsSheet(context, tx);
    }
  }

  Future<void> _openDeposit() async {
    final receiptId = await showDepositSheet(context);
    if (receiptId != null && mounted) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ReceiptDetailScreen(receiptId: receiptId),
        ),
      );
    }
  }

  String _dayKey(DateTime date) => '${date.year}-${date.month}-${date.day}';

  List<Widget> _buildGroups(
    BuildContext context,
    List<WalletTransaction> transactions,
  ) {
    final children = <Widget>[];
    var currentKey = '';
    var group = <WalletTransaction>[];

    void flush() {
      if (group.isEmpty) return;
      final tiles = <Widget>[];
      for (var i = 0; i < group.length; i++) {
        final tx = group[i];
        tiles.add(
          TransactionTile(
            transaction: tx,
            onTap: () => _openTransaction(tx),
          ),
        );
        if (i != group.length - 1) {
          tiles.add(
            Divider(
              height: 1,
              indent: 16,
              endIndent: 16,
              color: context.soda.border,
            ),
          );
        }
      }
      children.add(
        Padding(
          padding: EdgeInsets.only(
            top: children.isEmpty ? 6 : 18,
            bottom: 8,
          ),
          child: Text(
            formatRelativeDay(group.first.timestamp),
            style: context.texts.labelLarge?.copyWith(
              color: context.soda.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      );
      children.add(
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: context.soda.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: context.soda.border),
          ),
          child: Column(children: tiles),
        ),
      );
      group = <WalletTransaction>[];
    }

    for (final tx in transactions) {
      final key = _dayKey(tx.timestamp);
      if (key != currentKey) {
        flush();
        currentKey = key;
      }
      group.add(tx);
    }
    flush();
    return children;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.soda;
    final controller = AppScope.of(context);
    final all = controller.transactions;
    final filtered = switch (_filter) {
      _TxFilter.all => all,
      _TxFilter.incoming =>
        all.where((tx) => tx.direction == TxDirection.incoming).toList(),
      _TxFilter.outgoing =>
        all.where((tx) => tx.direction == TxDirection.outgoing).toList(),
    };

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
                      'العمليات',
                      style: context.texts.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'كل حركة في محفظتك، موثقة أولاً بأول.',
                      style: context.texts.bodySmall?.copyWith(
                        color: c.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _FilterBar(
                      filter: _filter,
                      onChanged: (value) {
                        hapticTap();
                        setState(() => _filter = value);
                      },
                    ),
                  ],
                ),
              ),
            ),
            if (filtered.isEmpty)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                sliver: SliverToBoxAdapter(
                  child: all.isEmpty
                      ? EmptyState(
                          icon: Icons.receipt_long_rounded,
                          title: 'لا توجد عمليات بعد',
                          message:
                              'ستظهر هنا كل عمليات الإيداع والتحويل والدفع فور تنفيذها مع إيصال معتمد.',
                          actionLabel: 'إيداع الآن',
                          onAction: _openDeposit,
                        )
                      : EmptyState(
                          icon: Icons.filter_alt_off_rounded,
                          title: 'لا توجد عمليات في هذا التصنيف',
                          message: 'جرّب تصنيفاً آخر لرؤية حركاتك المالية.',
                          actionLabel: 'عرض الكل',
                          onAction: () =>
                              setState(() => _filter = _TxFilter.all),
                        ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                sliver: SliverList(
                  delegate: SliverChildListDelegate(
                    _buildGroups(context, filtered),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({required this.filter, required this.onChanged});

  final _TxFilter filter;
  final ValueChanged<_TxFilter> onChanged;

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
            child: _FilterSegment(
              label: 'الكل',
              icon: Icons.all_inclusive_rounded,
              selected: filter == _TxFilter.all,
              onTap: () => onChanged(_TxFilter.all),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _FilterSegment(
              label: 'صادر',
              icon: Icons.north_east_rounded,
              selected: filter == _TxFilter.outgoing,
              onTap: () => onChanged(_TxFilter.outgoing),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _FilterSegment(
              label: 'وارد',
              icon: Icons.south_west_rounded,
              selected: filter == _TxFilter.incoming,
              onTap: () => onChanged(_TxFilter.incoming),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterSegment extends StatelessWidget {
  const _FilterSegment({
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
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
            decoration: BoxDecoration(
              color: selected ? c.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 16,
                  color: selected ? c.onPrimary : c.onSurfaceVariant,
                ),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.texts.labelLarge?.copyWith(
                      fontSize: 13.5,
                      color: selected ? c.onPrimary : c.onSurfaceVariant,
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
