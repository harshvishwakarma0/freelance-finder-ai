import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../app_theme.dart';

class HowItWorksSection extends StatelessWidget {
  const HowItWorksSection({super.key});

  static const _steps = [
    _StepData(
      number: '01',
      icon: Icons.chat_bubble_outline,
      title: 'Describe Your Need',
      desc:
          "Just tell us what you're looking for in plain English. No complicated forms.",
    ),
    _StepData(
      number: '02',
      icon: Icons.psychology_outlined,
      title: 'AI Generates Brief',
      desc: 'Our AI creates a professional project brief with skills, budget, and timeline.',
    ),
    _StepData(
      number: '03',
      icon: Icons.group_outlined,
      title: 'Find & Rank Matches',
      desc: 'We search top platforms and rank freelancers by fit, reviews, and availability.',
    ),
    _StepData(
      number: '04',
      icon: Icons.check_circle_outline,
      title: 'Connect & Hire',
      desc: 'Review profiles, generate outreach messages, and hire with confidence.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
      final isMobile = w < 700;
      final bgC = bg(context);
      final fgC = fg(context);

      return Container(
        color: bgC,
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 24 : 48,
        vertical: isMobile ? 64 : 96,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            children: [
              Text(
                'HOW IT WORKS',
                style: AppTextStyles.h2(color: fgC),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                'From idea to hire in minutes, not hours. Our AI handles the heavy lifting.',
                style: AppTextStyles.body(color: mutedColor(context)),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 56),
              isMobile
                  ? Column(
                      children: _steps
                          .asMap()
                          .entries
                          .map((e) => Transform.translate(
                                offset: Offset(0, e.key > 0 ? -2.0 : 0),
                                child: _StepCard(step: e.value),
                              ))
                          .toList(),
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: _steps
                          .asMap()
                          .entries
                          .map((e) => Expanded(
                                child: Transform.translate(
                                  offset: Offset(e.key > 0 ? -2.0 : 0, 0),
                                  child: _StepCard(step: e.value),
                                ),
                              ))
                          .toList(),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepData {
  final String number;
  final IconData icon;
  final String title;
  final String desc;
  const _StepData({
    required this.number,
    required this.icon,
    required this.title,
    required this.desc,
  });
}

class _StepCard extends StatefulWidget {
  final _StepData step;
  const _StepCard({required this.step});

  @override
  State<_StepCard> createState() => _StepCardState();
}

class _StepCardState extends State<_StepCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final bgC = bg(context);
    final fgC = fg(context);
    final bdrC = borderColor(context);
    final bgColor = _hovered ? AppColors.accent : bgC;
    final fgColor = _hovered ? AppColors.background : fgC;
      final fgMuted = _hovered ? AppColors.background.withValues(alpha: 0.75) : mutedColor(context);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: bgColor,
          border: Border.all(color: bdrC, width: 2),
        ),
        padding: const EdgeInsets.all(28),
        child: Stack(
          children: [
            Positioned(
              top: 0,
              right: 4,
              child: Text(
                widget.step.number,
                style: GoogleFonts.inter(
                  fontSize: 56,
                  fontWeight: FontWeight.w800,
                  color: fgColor.withValues(alpha: 0.15),
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    border: Border.all(color: fgColor, width: 2),
                    color: _hovered ? AppColors.background : Colors.transparent,
                  ),
                  child: Icon(widget.step.icon,
                      size: 22, color: _hovered ? AppColors.accent : fgColor),
                ),
                const SizedBox(height: 20),
                Text(
                  widget.step.title.toUpperCase(),
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                    color: fgColor,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  widget.step.desc,
                  style: AppTextStyles.body(color: fgMuted).copyWith(fontSize: 13),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
