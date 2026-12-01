import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../app_theme.dart';

class ConnectSection extends StatelessWidget {
  const ConnectSection({super.key});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final isMobile = w < 600;
    final bgC = bg(context);
    final fgC = fg(context);
    final bdrC = borderColor(context);

    return Container(
      decoration: BoxDecoration(
        color: bgC,
        border: Border(top: BorderSide(color: bdrC, width: 2)),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 24 : 48,
        vertical: isMobile ? 48 : 64,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: bdrC, width: 2),
            ),
            padding: const EdgeInsets.all(40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('CONNECT', style: AppTextStyles.h3(color: fgC)),
                const SizedBox(height: 32),
                Wrap(
                  spacing: 16,
                  runSpacing: 12,
                  children: [
                    _ConnectButton(
                      icon: Icons.code,
                      label: 'Github',
                      url: 'https://github.com/harshvishwakarma',
                      fgC: fgC,
                      bgC: bgC,
                      bdrC: bdrC,
                    ),
                    _ConnectButton(
                      icon: Icons.email_outlined,
                      label: 'Email',
                      url: 'mailto:contact@example.com',
                      fgC: fgC,
                      bgC: bgC,
                      bdrC: bdrC,
                    ),
                    _ConnectButton(
                      icon: Icons.arrow_forward,
                      label: 'Get Started Free',
                      url: '/auth',
                      isInternal: true,
                      fgC: bgC,
                      bgC: fgC,
                      bdrC: bdrC,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ConnectButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final String url;
  final bool isInternal;
  final Color fgC, bgC, bdrC;
  const _ConnectButton({
    required this.icon,
    required this.label,
    required this.url,
    this.isInternal = false,
    required this.fgC,
    required this.bgC,
    required this.bdrC,
  });

  @override
  State<_ConnectButton> createState() => _ConnectButtonState();
}

class _ConnectButtonState extends State<_ConnectButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: () {
          if (widget.isInternal) {
            context.go(widget.url);
          }
          // For external URLs: url_launcher
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          decoration: BoxDecoration(
            color: _hovered ? AppColors.accent : widget.bgC,
            border: Border.all(
              color: _hovered ? AppColors.accent : widget.bdrC,
              width: 2,
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(widget.icon,
                  size: 18,
                  color: _hovered ? AppColors.background : widget.fgC),
              const SizedBox(width: 10),
              Text(
                widget.label.toUpperCase(),
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                  color: _hovered ? AppColors.background : widget.fgC,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
