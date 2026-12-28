import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../models.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/primitives.dart';
import '../widgets/tiles.dart';
import '../widgets/vault_card.dart';
import '../widgets/wallet_sheets.dart';
import 'receipt_detail_screen.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({
    super.key,
    required this.onOpenTransfer,
    required this.onOpenActivity,
    required this.onOpenProfile,
  });

  final VoidCallback onOpenTransfer;
  final VoidCallback onOpenActivity;
  final VoidCallback onOpenProfile;

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  bool _hidden = false;

  void _openReceipt(BuildContext context, String receiptId) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ReceiptDetailScreen(receiptId: receiptId),
      ),
    );
  }

  Future<void> _deposit(BuildContext context) async {
    final receiptId = await showDepositSheet(context);
    if (receiptId != null && context.mounted) {
      _openReceipt(context, receiptId);
    }
  }

  Future<void> _bills(BuildContext context) async {
    final receiptId = await showBillsSheet(context);
    if (receiptId != null && context.mounted) {
      _openReceipt(context, receiptId);
    }
  }

  void _openTransaction(BuildContext context, WalletTransaction tx) {
    final receiptId = tx.receiptId;
    if (receiptId != null) {
      _openReceipt(context, receiptId);
    } else {
      showTransactionDetailsSheet(context, tx);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.soda;
    final controller = AppScope.of(context);
    final customer = controller.currentCustomer;
    if (customer == null) return const SizedBox.shrink();
    final hour = DateTime.now().hour;
    final greeting = hour < 12 ? 'صباح الخير' : 'مساء الخير';
    final transactions = controller.transactions;
    final recent = transactions.take(4).toList();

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
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$greeting، ${firstNameOf(customer.name)}',
                              style: context.texts.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              customer.isVip
                                  ? 'عضو VIP #${customer.vipNumber} • محفظتك جاهزة'
                                  : 'محفظتك جاهزة بين يديك',
                              style: context.texts.bodySmall?.copyWith(
                                color: c.onSurfaceVariant,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Semantics(
                        button: true,
                        label: 'فتح الحساب',
                        child: Tooltip(
                          message: 'الحساب',
                          child: InkWell(
                            onTap: () {
                              hapticTap();
                              widget.onOpenProfile();
                            },
                            customBorder: const CircleBorder(),
                            child: Padding(
                              padding: const EdgeInsets.all(3),
                              child: BeneficiaryAvatar(
                                name: customer.name,
                                size: 46,
                                isSoda: customer.isVip,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  VaultCard(
                    customer: customer,
                    hidden: _hidden,
                    sheenTick: controller.sheenTick,
                    onToggle: () => setState(() => _hidden = !_hidden),
                  ),
                  const SizedBox(height: 22),
                  _QuickActions(
                    onTransfer: () {
                      hapticSoft();
                      widget.onOpenTransfer();
                    },
                    onReceive: () {
                      hapticSoft();
                      showReceiveSheet(context);
                    },
                    onDeposit: () {
                      hapticSoft();
                      _deposit(context);
                    },
                    onBills: () {
                      hapticSoft();
                      _bills(context);
                    },
                  ),
                  const SizedBox(height: 24),
                  const SectionHeader(title: 'نبض المحفظة'),
                  const SizedBox(height: 10),
                  _MonthlyPulse(
                    sent: controller.sentThisMonth,
                    received: controller.receivedThisMonth,
                  ),
                  const SizedBox(height: 24),
                  SectionHeader(
                    title: 'آخر العمليات',
                    actionLabel: 'عرض الكل',
                    onAction: widget.onOpenActivity,
                  ),
                  const SizedBox(height: 8),
                  if (recent.isEmpty)
                    Container(
                      decoration: BoxDecoration(
                        color: c.surface,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: c.border),
                      ),
                      child: EmptyState(
                        compact: true,
                        icon: Icons.receipt_long_rounded,
                        title: 'لا توجد عمليات بعد',
                        message:
                            'أول خطوة تبدأ بإيداع أو تحويل. ستظهر عملياتك هنا فور تنفيذها.',
                        actionLabel: 'إيداع الآن',
                        onAction: () => _deposit(context),
                      ),
                    )
                  else
                    Container(
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: c.surface,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: c.border),
                      ),
                      child: Column(
                        children: [
                          for (var i = 0; i < recent.length; i++) ...[
                            TransactionTile(
                              transaction: recent[i],
                              onTap: () => _openTransaction(context, recent[i]),
                            ),
                            if (i != recent.length - 1)
                              Divider(
                                height: 1,
                                indent: 16,
                                endIndent: 16,
                                color: c.border,
                              ),
                          ],
                        ],
                      ),
                    ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({
    required this.onTransfer,
    required this.onReceive,
    required this.onDeposit,
    required this.onBills,
  });

  final VoidCallback onTransfer;
  final VoidCallback onReceive;
  final VoidCallback onDeposit;
  final VoidCallback onBills;

  @override
  Widget build(BuildContext context) {
    final c = context.soda;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _QuickAction(
            label: 'تحويل',
            icon: Icons.swap_horiz_rounded,
            background: c.primary,
            foreground: c.onPrimary,
            borderColor: Colors.transparent,
            onTap: onTransfer,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _QuickAction(
            label: 'استلام',
            icon: Icons.call_received_rounded,
            background: c.primaryContainer,
            foreground: c.onPrimaryContainer,
            borderColor: c.primary.withValues(alpha: 0.18),
            onTap: onReceive,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _QuickAction(
            label: 'إيداع',
            icon: Icons.add_card_rounded,
            background: c.successContainer,
            foreground: c.success,
            borderColor: c.success.withValues(alpha: 0.2),
            onTap: onDeposit,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _QuickAction(
            label: 'الفواتير',
            icon: Icons.receipt_long_rounded,
            background: c.accentContainer,
            foreground: c.accent,
            borderColor: c.accent.withValues(alpha: 0.2),
            onTap: onBills,
          ),
        ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.label,
    required this.icon,
    required this.background,
    required this.foreground,
    required this.borderColor,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color background;
  final Color foreground;
  final Color borderColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.soda;
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: background,
                      borderRadius: BorderRadius.circular(19),
                      border: Border.all(color: borderColor),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(
                            alpha: c.isDark ? 0.22 : 0.05,
                          ),
                          blurRadius: 12,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Icon(icon, color: foreground, size: 25),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.texts.labelMedium?.copyWith(
                      color: c.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MonthlyPulse extends StatelessWidget {
  const _MonthlyPulse({required this.sent, required this.received});

  final double sent;
  final double received;

  @override
  Widget build(BuildContext context) {
    final c = context.soda;
    final ratio = received <= 0 ? 0.0 : (sent / received).clamp(0.0, 1.0);
    final String insight;
    if (received <= 0) {
      insight = 'لم تستلم مبالغ هذا الشهر بعد. ابدأ بإيداع أو استلام أول مبلغ.';
    } else if (sent > received) {
      insight = 'أرسلت أكثر مما استلمت هذا الشهر.';
    } else {
      final retained = ((received - sent) / received * 100).round();
      insight = 'احتفظت بنحو $retained% مما استلمته هذا الشهر.';
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _PulseStat(
                  label: 'أرسلت هذا الشهر',
                  amount: sent,
                  icon: Icons.north_east_rounded,
                  iconColor: c.onSurfaceVariant,
                ),
              ),
              Container(
                width: 1,
                height: 58,
                margin: const EdgeInsets.symmetric(horizontal: 12),
                color: c.border,
              ),
              Expanded(
                child: _PulseStat(
                  label: 'استلمت هذا الشهر',
                  amount: received,
                  icon: Icons.south_west_rounded,
                  iconColor: c.success,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 8,
              backgroundColor: c.surfaceAlt,
              color: c.primary,
              semanticsLabel: 'نسبة ما أرسلته من الوارد هذا الشهر',
              semanticsValue: '${(ratio * 100).round()}%',
            ),
          ),
          const SizedBox(height: 10),
          Text(
            insight,
            style: context.texts.bodySmall?.copyWith(
              color: c.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _PulseStat extends StatelessWidget {
  const _PulseStat({
    required this.label,
    required this.amount,
    required this.icon,
    required this.iconColor,
  });

  final String label;
  final double amount;
  final IconData icon;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    final c = context.soda;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(icon, size: 15, color: iconColor),
            ),
            const SizedBox(width: 5),
            Expanded(
              child: Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.texts.labelSmall?.copyWith(
                  color: c.onSurfaceVariant,
                  height: 1.35,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerRight,
          child: Text(
            '${formatMoney(amount)} SDG',
            textDirection: TextDirection.ltr,
            style: context.texts.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}
