import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../app_theme.dart';

class FooterSection extends StatelessWidget {
  const FooterSection({super.key});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final isMobile = w < 700;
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
        vertical: 64,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            children: [
              isMobile
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _BrandCol(fgC: fgC, bgC: bgC),
                        const SizedBox(height: 32),
                        _LinkCol(
                            title: 'Product',
                            links: ['How It Works', 'Find Freelancers'],
                            fgC: fgC),
                        const SizedBox(height: 32),
                        _LinkCol(
                            title: 'Account',
                            links: ['Sign In', 'Get Started'],
                            fgC: fgC),
                      ],
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 5, child: _BrandCol(fgC: fgC, bgC: bgC)),
                        Expanded(
                          flex: 2,
                          child: _LinkCol(
                              title: 'Product',
                              links: ['How It Works', 'Find Freelancers'],
                              fgC: fgC),
                        ),
                        Expanded(
                          flex: 2,
                          child: _LinkCol(
                              title: 'Account',
                              links: ['Sign In', 'Get Started'],
                              fgC: fgC),
                        ),
                      ],
                    ),
              const SizedBox(height: 48),
              Container(
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: bdrC, width: 2)),
                ),
                padding: const EdgeInsets.only(top: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '© 2025 FREELANCE FINDER AI',
                      style: AppTextStyles.label(color: mutedColor(context)),
                    ),
                    Text(
                      'BY HARSH VISHWAKARMA',
                      style: AppTextStyles.label(color: fgC),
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

class _BrandCol extends StatelessWidget {
  final Color fgC, bgC;
  const _BrandCol({required this.fgC, required this.bgC});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 40,
              height: 40,
              color: fgC,
              child: Icon(Icons.psychology, color: bgC, size: 22),
            ),
            const SizedBox(width: 12),
            Text(
              'Freelance Finder AI',
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
                color: fgC,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          'AI-powered freelancer discovery.\nFind the perfect match for your project.',
          style: AppTextStyles.body(color: mutedColor(context)),
        ),
      ],
    );
  }
}

class _LinkCol extends StatelessWidget {
  final String title;
  final List<String> links;
  final Color fgC;
  const _LinkCol({required this.title, required this.links, required this.fgC});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title.toUpperCase(),
            style: AppTextStyles.label(color: fgC)),
        const SizedBox(height: 20),
        ...links.map((l) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: _FooterLink(label: l),
            )),
      ],
    );
  }
}

class _FooterLink extends StatefulWidget {
  final String label;
  const _FooterLink({required this.label});

  @override
  State<_FooterLink> createState() => _FooterLinkState();
}

class _FooterLinkState extends State<_FooterLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Text(
        widget.label,
        style: AppTextStyles.body(
                color: _hovered ? fg(context) : mutedColor(context))
            .copyWith(fontSize: 13),
      ),
    );
  }
}
