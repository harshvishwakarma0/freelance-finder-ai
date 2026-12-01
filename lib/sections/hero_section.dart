import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../app_theme.dart';
import '../providers/auth_provider.dart';
import '../providers/theme_provider.dart';

const _accent = Color(0xFFD946EF); // pink accent

class HeroSection extends StatelessWidget {
  final VoidCallback? onHowItWorksTap;
  const HeroSection({super.key, this.onHowItWorksTap});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    final isDark = theme.isDark;

    final heroBg = isDark ? AppColors.darkBackground : AppColors.background;
    final heroFg = isDark ? AppColors.darkForeground : AppColors.foreground;
    final heroMuted = isDark ? AppColors.darkMuted : AppColors.muted;
    final heroBorder = isDark ? AppColors.darkBorder : const Color(0xFFE5E5E5);

    final w = MediaQuery.of(context).size.width;
    final isMobile = w < 600;
    final isTablet = w >= 600 && w < 1024;
    final heroFontSize = isMobile ? 52.0 : isTablet ? 72.0 : 96.0;

    // Account for nav bar (52px) + status bar
    final topPad =
        MediaQuery.of(context).padding.top + 52 + (isMobile ? 40 : 80);

    return Container(
      width: double.infinity,
      color: heroBg,
      padding: EdgeInsets.only(
        left: isMobile ? 20 : 48,
        right: isMobile ? 20 : 48,
        top: topPad,
        bottom: isMobile ? 60 : 100,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 860),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // AI Badge
              Container(
                decoration: BoxDecoration(
                  color: heroBg,
                  border: Border.all(color: heroFg, width: 2),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.auto_awesome, size: 13, color: heroFg),
                    const SizedBox(width: 8),
                    Text(
                      'AI-POWERED DISCOVERY',
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 2.0,
                        color: heroFg,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 36),
              // FIND THE
              Text(
                'FIND THE',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: heroFontSize,
                  fontWeight: FontWeight.w900,
                  height: 0.92,
                  letterSpacing: -2,
                  color: heroFg,
                ),
              ),
              // PERFECT — accent pink
              Text(
                'PERFECT',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: heroFontSize,
                  fontWeight: FontWeight.w900,
                  height: 0.92,
                  letterSpacing: -2,
                  color: _accent,
                ),
              ),
              // FREELANCER
              Text(
                'FREELANCER',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: heroFontSize,
                  fontWeight: FontWeight.w900,
                  height: 0.92,
                  letterSpacing: -2,
                  color: heroFg,
                ),
              ),
              const SizedBox(height: 28),
              // Subtitle
              Text(
                'Describe your project in English, हिंदी, मराठी, Español, Français, Deutsch, ਪੰਜਾਬੀ, 中文, or any language. Our AI finds the best freelancers for you.',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: isMobile ? 14 : 16,
                  fontWeight: FontWeight.w400,
                  height: 1.6,
                  color: heroMuted,
                ),
              ),
              const SizedBox(height: 40),
              // Buttons
              Wrap(
                spacing: 16,
                runSpacing: 12,
                alignment: WrapAlignment.center,
                children: [
                  _HeroButton(
                    label: 'START FINDING',
                    filled: true,
                    icon: Icons.arrow_forward,
                    isDark: isDark,
                    onTap: () {
                      final auth = context.read<AuthProvider>();
                      context
                          .go(auth.isAuthenticated ? '/dashboard' : '/auth');
                    },
                  ),
                  _HeroButton(
                    label: 'HOW IT WORKS',
                    filled: false,
                    isDark: isDark,
                    onTap: onHowItWorksTap ?? () {},
                  ),
                ],
              ),
              const SizedBox(height: 60),
              // Stats
              Container(
                decoration: BoxDecoration(
                  border: Border(
                      top: BorderSide(color: heroBorder, width: 1)),
                ),
                padding: const EdgeInsets.only(top: 32),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _StatItem(
                        number: '15+', label: 'Platforms', fgC: heroFg, mutedC: heroMuted),
                    _StatItem(
                        number: '1M+', label: 'Freelancers', fgC: heroFg, mutedC: heroMuted),
                    _StatItem(
                        number: 'Free', label: 'Forever', fgC: heroFg, mutedC: heroMuted),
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

class _HeroButton extends StatefulWidget {
  final String label;
  final bool filled;
  final bool isDark;
  final IconData? icon;
  final VoidCallback onTap;
  const _HeroButton({
    required this.label,
    required this.filled,
    required this.isDark,
    required this.onTap,
    this.icon,
  });

  @override
  State<_HeroButton> createState() => _HeroButtonState();
}

class _HeroButtonState extends State<_HeroButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final heroBg =
        widget.isDark ? AppColors.darkBackground : AppColors.background;
    final heroFg =
        widget.isDark ? AppColors.darkForeground : AppColors.foreground;

    final bgColor =
        _hovered ? _accent : (widget.filled ? heroFg : heroBg);
    final fgColor =
        _hovered ? Colors.white : (widget.filled ? heroBg : heroFg);
    final borderC = _hovered ? _accent : heroFg;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          decoration: BoxDecoration(
            color: bgColor,
            border: Border.all(color: borderC, width: 2),
          ),
          padding:
              const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.label,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                  color: fgColor,
                ),
              ),
              if (widget.icon != null) ...[
                const SizedBox(width: 8),
                Icon(widget.icon, size: 16, color: fgColor),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String number;
  final String label;
  final Color fgC;
  final Color mutedC;
  const _StatItem(
      {required this.number,
      required this.label,
      required this.fgC,
      required this.mutedC});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          number,
          style: GoogleFonts.inter(
            fontSize: 32,
            fontWeight: FontWeight.w800,
            letterSpacing: -1,
            color: fgC,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label.toUpperCase(),
          style: GoogleFonts.inter(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            letterSpacing: 2.0,
            color: mutedC,
          ),
        ),
      ],
    );
  }
}
