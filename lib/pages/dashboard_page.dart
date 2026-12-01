import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../app_theme.dart';
import '../providers/auth_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/currency_provider.dart';
import '../widgets/search_wizard.dart';
import '../widgets/search_history_tab.dart';
import '../widgets/bookmarks_tab.dart';
import '../widgets/offline_banner.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _selectedTab = 0;

  static const _tabs = ['NEW SEARCH', 'HISTORY', 'BOOKMARKS'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
    _tabController.addListener(() {
      setState(() => _selectedTab = _tabController.index);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final theme = context.watch<ThemeProvider>();
    final currency = context.watch<CurrencyProvider>();
    final fgC = fg(context);
    final bgC = bg(context);
    final bdrC = borderColor(context);
    final w = MediaQuery.of(context).size.width;
    final isMobile = w < 700;

    return Scaffold(
      backgroundColor: bgC,
      body: Column(
        children: [
          const OfflineBanner(),
            // Top bar
            Container(
              decoration: BoxDecoration(
                color: bgC,
                border: Border(bottom: BorderSide(color: bdrC, width: 2)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Status bar spacer
                  SizedBox(height: MediaQuery.of(context).padding.top),
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isMobile ? 16 : 32,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        // Logo
                        GestureDetector(
                          onTap: () => context.go('/'),
                          child: Row(
                            children: [
                              Container(
                                width: 28,
                                height: 28,
                                color: fgC,
                                child: Icon(Icons.psychology,
                                    color: bgC, size: 16),
                              ),
                              const SizedBox(width: 10),
                              if (!isMobile)
                                Text(
                                  'FREELANCE FINDER AI',
                                  style: AppTextStyles.label(color: fgC)
                                      .copyWith(fontSize: 11),
                                ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        // User info
                        if (!isMobile && auth.user != null) ...[
                          Text(
                            auth.user!.email ?? '',
                            style: AppTextStyles.small(
                                color: mutedColor(context)),
                          ),
                          const SizedBox(width: 16),
                        ],
                          // Theme toggle
                          GestureDetector(
                            onTap: theme.toggle,
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                border: Border.all(color: bdrC, width: 2),
                              ),
                              child: Icon(
                                theme.isDark
                                    ? Icons.light_mode
                                    : Icons.dark_mode,
                                size: 16,
                                color: fgC,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Currency picker
                          _CurrencyPicker(
                            currency: currency,
                            fgC: fgC,
                            bgC: bgC,
                            bdrC: bdrC,
                          ),
                          const SizedBox(width: 8),
                        // Sign out
                        GestureDetector(
                            onTap: () async {
                              await auth.signOut();
                              if (!context.mounted) return;
                              context.go('/');
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              border: Border.all(color: bdrC, width: 2),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.logout, size: 14, color: fgC),
                                if (!isMobile) ...[
                                  const SizedBox(width: 6),
                                  Text('SIGN OUT',
                                      style:
                                          AppTextStyles.label(color: fgC)),
                                ],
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

          // Tab bar
          Container(
            decoration: BoxDecoration(
              border:
                  Border(bottom: BorderSide(color: bdrC, width: 2)),
            ),
            child: Row(
              children: List.generate(_tabs.length, (i) {
                final active = _selectedTab == i;
                return GestureDetector(
                  onTap: () => _tabController.animateTo(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 14),
                    decoration: BoxDecoration(
                      color:
                          active ? fgC : Colors.transparent,
                      border: Border(
                        right: BorderSide(color: bdrC, width: 1),
                        bottom: BorderSide(
                          color: active
                              ? Colors.transparent
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                    ),
                    child: Text(
                      _tabs[i],
                      style: AppTextStyles.label(
                          color: active ? bgC : fgC),
                    ),
                  ),
                );
              }),
            ),
          ),

          // Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                // Tab 0: New Search
                SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 16 : 32,
                    vertical: 24,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 900),
                      child: const SearchWizard(),
                    ),
                  ),
                ),

                // Tab 1: History
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 16 : 32,
                    vertical: 24,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 900),
                      child: const SearchHistoryTab(),
                    ),
                  ),
                ),

                // Tab 2: Bookmarks
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 16 : 32,
                    vertical: 24,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 900),
                      child: const BookmarksTab(),
                    ),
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

class _CurrencyPicker extends StatelessWidget {
  final CurrencyProvider currency;
  final Color fgC, bgC, bdrC;

  const _CurrencyPicker({
    required this.currency,
    required this.fgC,
    required this.bgC,
    required this.bdrC,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showPicker(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          border: Border.all(color: bdrC, width: 2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              currency.current.symbol,
              style: AppTextStyles.label(color: fgC).copyWith(fontSize: 12),
            ),
            const SizedBox(width: 4),
            Text(
              currency.current.code,
              style: AppTextStyles.label(color: fgC).copyWith(fontSize: 10),
            ),
            const SizedBox(width: 4),
            Icon(Icons.arrow_drop_down, size: 14, color: fgC),
          ],
        ),
      ),
    );
  }

  void _showPicker(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: bgC,
        shape: const RoundedRectangleBorder(),
        child: Container(
          decoration: BoxDecoration(
            color: bgC,
            border: Border.all(color: bdrC, width: 2),
          ),
          width: 320,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'SELECT CURRENCY',
                  style: AppTextStyles.label(color: fgC),
                ),
              ),
              Container(height: 1, color: bdrC),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 360),
                child: ListView(
                  shrinkWrap: true,
                  children: CurrencyProvider.supported.map((c) {
                    final selected = c.code == currency.current.code;
                    return GestureDetector(
                      onTap: () {
                        currency.setCurrency(c);
                        Navigator.of(ctx).pop();
                      },
                      child: Container(
                        color: selected ? fgC.withValues(alpha: 0.08) : Colors.transparent,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 36,
                              child: Text(
                                c.symbol,
                                style: AppTextStyles.body(color: fgC)
                                    .copyWith(fontSize: 14),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                c.name,
                                style: AppTextStyles.body(color: fgC)
                                    .copyWith(fontSize: 13),
                              ),
                            ),
                            Text(
                              c.code,
                              style: AppTextStyles.label(
                                  color: selected
                                      ? AppColors.accent
                                      : mutedColor(context)),
                            ),
                            if (selected) ...[
                              const SizedBox(width: 6),
                              Icon(Icons.check,
                                  size: 14, color: AppColors.accent),
                            ],
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

