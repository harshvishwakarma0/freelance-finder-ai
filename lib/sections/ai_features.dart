import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../app_theme.dart';

class AiFeaturesSection extends StatelessWidget {
  const AiFeaturesSection({super.key});

  static const _categories = [
    _Category(
      title: 'Smart AI Features',
      features: [
        _Feature(icon: Icons.work_outline, title: 'Portfolio Analyzer', desc: 'AI rates portfolio quality and relevance to your project'),
        _Feature(icon: Icons.favorite_border, title: 'Review Sentiment', desc: 'Detects hidden gems and red flags in freelancer reviews'),
        _Feature(icon: Icons.attach_money, title: 'Price Negotiation', desc: 'Get fair pricing suggestions and negotiation tips'),
        _Feature(icon: Icons.help_outline, title: 'Interview Questions', desc: 'AI generates tailored interview questions for candidates'),
      ],
    ),
    _Category(
      title: 'Automation Features',
      features: [
        _Feature(icon: Icons.notifications_outlined, title: 'Smart Alerts', desc: 'Get notified when ideal freelancers become available'),
        _Feature(icon: Icons.chat_outlined, title: 'One-Click Outreach', desc: 'AI-generated personalized contact messages'),
        _Feature(icon: Icons.description_outlined, title: 'Contract Generator', desc: 'Auto-generate professional project contracts'),
        _Feature(icon: Icons.bar_chart, title: 'Milestone Planner', desc: 'AI breaks projects into payment milestones'),
      ],
    ),
    _Category(
      title: 'Advanced Matching',
      features: [
        _Feature(icon: Icons.group_outlined, title: 'Team Builder', desc: 'Find complementary freelancers for complex projects'),
        _Feature(icon: Icons.access_time, title: 'Availability Checker', desc: 'See who can start working TODAY'),
        _Feature(icon: Icons.star_border, title: 'Side-by-Side Compare', desc: 'Detailed comparison tables for shortlisted candidates'),
        _Feature(icon: Icons.language, title: 'Communication Matcher', desc: 'Match based on timezone and communication style'),
      ],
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Column(
                  children: [
                    RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: 'POWERFUL ',
                            style: AppTextStyles.h2(color: fgC),
                          ),
                          TextSpan(
                            text: 'AI FEATURES',
                            style: AppTextStyles.h2(color: AppColors.accent),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Everything you need to find, evaluate, and hire the perfect freelancer.',
                      style: AppTextStyles.body(color: mutedColor(context)),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 56),
              ..._categories.map((cat) => Padding(
                    padding: const EdgeInsets.only(bottom: 48),
                    child: _CategoryBlock(category: cat, isMobile: isMobile),
                  )),
            ],
          ),
        ),
      ),
    );
  }
}

class _Category {
  final String title;
  final List<_Feature> features;
  const _Category({required this.title, required this.features});
}

class _Feature {
  final IconData icon;
  final String title;
  final String desc;
  const _Feature({required this.icon, required this.title, required this.desc});
}

class _CategoryBlock extends StatelessWidget {
  final _Category category;
  final bool isMobile;
  const _CategoryBlock({required this.category, required this.isMobile});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final cols = w > 900 ? 4 : (w > 600 ? 2 : 1);
    final fgC = fg(context);
    final bdrC = borderColor(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: bdrC, width: 2)),
          ),
          padding: const EdgeInsets.only(bottom: 16),
          margin: const EdgeInsets.only(bottom: 24),
          child: Text(
            category.title.toUpperCase(),
            style: AppTextStyles.h3(color: fgC),
          ),
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            return Wrap(
              spacing: 0,
              runSpacing: 0,
              children: category.features.asMap().entries.map((e) {
                final idx = e.key;
                return SizedBox(
                  width: constraints.maxWidth / cols,
                  child: Transform.translate(
                    offset: Offset(
                      (idx % cols) > 0 ? -2.0 : 0,
                      idx >= cols ? -2.0 : 0,
                    ),
                    child: _FeatureCard(feature: e.value),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }
}

class _FeatureCard extends StatefulWidget {
  final _Feature feature;
  const _FeatureCard({required this.feature});

  @override
  State<_FeatureCard> createState() => _FeatureCardState();
}

class _FeatureCardState extends State<_FeatureCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final bgC = bg(context);
    final fgC = fg(context);
    final bdrC = borderColor(context);
    final bgColor = _hovered ? fgC : bgC;
    final fgColor = _hovered ? bgC : fgC;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          color: bgColor,
          border: Border.all(color: bdrC, width: 2),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                border: Border.all(color: fgColor, width: 2),
              ),
              child: Icon(feature.icon, size: 20, color: fgColor),
            ),
            const SizedBox(height: 14),
            Text(
              feature.title.toUpperCase(),
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
                color: fgColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              feature.desc,
                style: AppTextStyles.body(
                        color: _hovered
                            ? bgC.withValues(alpha: 0.75)
                            : mutedColor(context))
                  .copyWith(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  _Feature get feature => widget.feature;
}
