import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../app_theme.dart';
import '../providers/auth_provider.dart';
import '../providers/theme_provider.dart';

class AppNavigationBar extends StatelessWidget {
  final VoidCallback? onFeaturesTap;
  final VoidCallback? onHowItWorksTap;
  final VoidCallback? onAboutTap;
  final bool forceDark;

  const AppNavigationBar({
    super.key,
    this.onFeaturesTap,
    this.onHowItWorksTap,
    this.onAboutTap,
    this.forceDark = false,
  });

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final theme = context.watch<ThemeProvider>();
    final isDark = forceDark ? true : theme.isDark;
    final fgC = isDark ? AppColors.darkForeground : AppColors.foreground;
    final bgC = isDark ? AppColors.darkBackground : AppColors.background;
    final bdrC = isDark ? AppColors.darkBorder : AppColors.border;
    final w = MediaQuery.of(context).size.width;
    final isMobile = w < 700;
    final statusBarH = MediaQuery.of(context).padding.top;

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: bgC.withValues(alpha: 0.95),
            border: Border(
              bottom: BorderSide(color: bdrC, width: 2),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: statusBarH),
              Row(
                mainAxisSize: MainAxisSize.max,
                children: [
                  // Logo
                  GestureDetector(
                    onTap: () => context.go('/'),
                    child: Container(
                      width: 52,
                      height: 52,
                      color: fgC,
                      child: Icon(Icons.psychology, color: bgC, size: 24),
                    ),
                  ),
                  if (!isMobile) ...[
                    _NavItem(
                      label: 'Features',
                      fgC: fgC,
                      bgC: bgC,
                      bdrC: bdrC,
                      onTap: onFeaturesTap ?? () {},
                    ),
                    _NavItem(
                      label: 'How It Works',
                      fgC: fgC,
                      bgC: bgC,
                      bdrC: bdrC,
                      onTap: onHowItWorksTap ?? () {},
                    ),
                    _NavItem(
                      label: 'About',
                      fgC: fgC,
                      bgC: bgC,
                      bdrC: bdrC,
                      onTap: onAboutTap ?? () {},
                    ),
                  ],
                  const Spacer(),
                  // Theme toggle
                  GestureDetector(
                    onTap: theme.toggle,
                    child: Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        border: Border(left: BorderSide(color: bdrC, width: 2)),
                      ),
                      child: Icon(
                        isDark ? Icons.light_mode : Icons.dark_mode,
                        size: 18,
                        color: fgC,
                      ),
                    ),
                  ),
                  // Auth button
                  _NavItem(
                    label: auth.isAuthenticated ? 'Dashboard' : 'Sign In',
                    fgC: bgC,
                    bgC: fgC,
                    bdrC: bdrC,
                    onTap: () => context.go(
                        auth.isAuthenticated ? '/dashboard' : '/auth'),
                    isCta: true,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatefulWidget {
  final String label;
  final Color fgC, bgC, bdrC;
  final VoidCallback onTap;
  final bool isCta;
  const _NavItem({
    required this.label,
    required this.fgC,
    required this.bgC,
    required this.bdrC,
    required this.onTap,
    this.isCta = false,
  });

  @override
  State<_NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<_NavItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          decoration: BoxDecoration(
            color: _hovered ? AppColors.accent : widget.bgC,
            border: Border(
                left: BorderSide(color: widget.bdrC, width: 2)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Text(
              widget.label.toUpperCase(),
              style: AppTextStyles.nav(
                color: _hovered ? AppColors.background : widget.fgC,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
