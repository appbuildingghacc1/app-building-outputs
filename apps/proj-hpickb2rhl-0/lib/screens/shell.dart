import 'package:flutter/material.dart';

import '../theme.dart';
import '../utils.dart';
import 'activity_tab.dart';
import 'home_tab.dart';
import 'profile_tab.dart';
import 'receipts_tab.dart';
import 'transfer_tab.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  int _transferNonce = 0;

  void _select(int index) {
    if (_index == index) return;
    ScaffoldMessenger.maybeOf(context)?.removeCurrentSnackBar();
    hapticSoft();
    setState(() => _index = index);
  }

  void _openTransfer() {
    ScaffoldMessenger.maybeOf(context)?.removeCurrentSnackBar();
    hapticTap();
    setState(() {
      _transferNonce++;
      _index = 2;
    });
  }

  void _onTransferFinished() {
    ScaffoldMessenger.maybeOf(context)?.removeCurrentSnackBar();
    setState(() {
      _index = 0;
      _transferNonce++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;

    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _index != 0) {
          _select(0);
        }
      },
      child: Scaffold(
        body: IndexedStack(
          index: _index,
          children: [
            HomeTab(
              onOpenTransfer: _openTransfer,
              onOpenActivity: () => _select(1),
              onOpenProfile: () => _select(4),
            ),
            const ActivityTab(),
            TransferTab(
              startNonce: _transferNonce,
              onFinished: _onTransferFinished,
            ),
            ReceiptsTab(onStartTransfer: _openTransfer),
            const ProfileTab(),
          ],
        ),
        bottomNavigationBar: keyboardOpen
            ? null
            : SodaTabBar(
                index: _index,
                onSelect: _select,
                onTransfer: _openTransfer,
              ),
      ),
    );
  }
}

class SodaTabBar extends StatelessWidget {
  const SodaTabBar({
    super.key,
    required this.index,
    required this.onSelect,
    required this.onTransfer,
  });

  final int index;
  final ValueChanged<int> onSelect;
  final VoidCallback onTransfer;

  @override
  Widget build(BuildContext context) {
    final c = context.soda;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.border)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: c.isDark ? 0.36 : 0.06),
            blurRadius: 24,
            offset: const Offset(0, -8),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
          child: Row(
            children: [
              Expanded(
                child: _NavItem(
                  label: 'الرئيسية',
                  icon: Icons.home_outlined,
                  activeIcon: Icons.home_rounded,
                  selected: index == 0,
                  onTap: () => onSelect(0),
                ),
              ),
              Expanded(
                child: _NavItem(
                  label: 'النشاط',
                  icon: Icons.receipt_long_outlined,
                  activeIcon: Icons.receipt_long_rounded,
                  selected: index == 1,
                  onTap: () => onSelect(1),
                ),
              ),
              Expanded(
                child: _TransferNavItem(
                  selected: index == 2,
                  onTap: onTransfer,
                ),
              ),
              Expanded(
                child: _NavItem(
                  label: 'الإيصالات',
                  icon: Icons.verified_outlined,
                  activeIcon: Icons.verified_rounded,
                  selected: index == 3,
                  onTap: () => onSelect(3),
                ),
              ),
              Expanded(
                child: _NavItem(
                  label: 'الحساب',
                  icon: Icons.person_outline_rounded,
                  activeIcon: Icons.person_rounded,
                  selected: index == 4,
                  onTap: () => onSelect(4),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.soda;
    final color = selected ? c.primary : c.onSurfaceVariant;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: ExcludeSemantics(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 48,
                  height: 30,
                  decoration: BoxDecoration(
                    color: selected ? c.primaryContainer : Colors.transparent,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Icon(
                    selected ? activeIcon : icon,
                    size: 23,
                    color: color,
                  ),
                ),
                const SizedBox(height: 3),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      maxLines: 1,
                      style: context.texts.labelSmall?.copyWith(
                        color: color,
                        fontWeight:
                            selected ? FontWeight.w800 : FontWeight.w600,
                        fontSize: 11.5,
                      ),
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

class _TransferNavItem extends StatelessWidget {
  const _TransferNavItem({required this.selected, required this.onTap});

  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.soda;
    return Semantics(
      button: true,
      selected: selected,
      label: 'تحويل',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: ExcludeSemantics(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [c.primary, c.primary.withValues(alpha: 0.82)],
                    ),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: selected ? c.accent : c.surface,
                      width: selected ? 2.5 : 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: c.primary.withValues(
                          alpha: c.isDark ? 0.34 : 0.28,
                        ),
                        blurRadius: 12,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.swap_horiz_rounded,
                    color: c.onPrimary,
                    size: 25,
                  ),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'تحويل',
                    maxLines: 1,
                    style: context.texts.labelSmall?.copyWith(
                      color: selected ? c.primary : c.onSurfaceVariant,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w700,
                      fontSize: 11.5,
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
