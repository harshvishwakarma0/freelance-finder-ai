import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../app_theme.dart';
import '../providers/currency_provider.dart';
import 'freelancer_actions_sheet.dart';

class FreelancerCard extends StatefulWidget {
  final Map<String, dynamic> result; // search_result row with nested freelancers
  final Map<String, dynamic> brief;
  final VoidCallback? onBookmarkToggle;

  const FreelancerCard({
    super.key,
    required this.result,
    required this.brief,
    this.onBookmarkToggle,
  });

  @override
  State<FreelancerCard> createState() => _FreelancerCardState();
}

class _FreelancerCardState extends State<FreelancerCard> {
  bool _expanded = false;

  Map<String, dynamic> get _f =>
      (widget.result['freelancers'] as Map<String, dynamic>?) ?? {};

  String get _name => _f['name'] ?? 'Unknown';
  String get _platform => (_f['platform'] ?? 'unknown').toString().toUpperCase();
  String get _avatar => _f['avatar_url'] ?? '';
  double? get _rating {
    final v = _f['rating'];
    if (v == null) return null;
    final d = (v as num).toDouble();
    return (d >= 0 && d <= 5) ? d : null;
  }
  int get _reviews => (_f['reviews_count'] ?? 0) as int;
  String get _location => _f['location'] ?? '';
  double get _hourlyRate => (_f['hourly_rate'] ?? 0).toDouble();
  List<String> get _skills =>
      List<String>.from(_f['skills'] ?? []);
  // match_score is stored as 60–99 integer by the edge function
  int get _matchScore =>
      (widget.result['match_score'] ?? 0) is int
          ? widget.result['match_score'] as int
          : (widget.result['match_score'] ?? 0).toInt();
  bool get _isBookmarked =>
      widget.result['is_bookmarked'] == true;
  String get _profileUrl => _f['profile_url'] ?? '';
  // portfolio_score and sentiment_score stored as 0–100 integers
  int get _portfolioScore =>
      (widget.result['portfolio_score'] ?? 0) is int
          ? widget.result['portfolio_score'] as int
          : (widget.result['portfolio_score'] ?? 0).toInt();
  int get _sentimentScore =>
      (widget.result['sentiment_score'] ?? 0) is int
          ? widget.result['sentiment_score'] as int
          : (widget.result['sentiment_score'] ?? 0).toInt();

  Color get _platformColor {
    switch (_f['platform']?.toString().toLowerCase()) {
      case 'fiverr':
        return const Color(0xFF1DBF73);
      case 'freelancer':
        return const Color(0xFF29B2FE);
      case 'contra':
        return const Color(0xFFFF4F00);
      default:
        return AppColors.accent;
    }
  }

  @override
  Widget build(BuildContext context) {
    final fgC = fg(context);
    final bgC = bg(context);
    final bdrC = borderColor(context);
    final cardC = cardColor(context);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: cardC,
        border: Border.all(color: bdrC, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Avatar
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    border: Border.all(color: bdrC, width: 2),
                    color: AppColors.mutedBg,
                  ),
                  child: _avatar.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: _avatar,
                          fit: BoxFit.cover,
                          errorWidget: (_, __, ___) =>
                              Icon(Icons.person, color: mutedColor(context)),
                        )
                      : Icon(Icons.person,
                          color: mutedColor(context), size: 28),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                              child: Text(
                                _name,
                                style: AppTextStyles.h3(color: fgC)
                                    .copyWith(fontSize: 16, decoration: TextDecoration.none),
                                overflow: TextOverflow.ellipsis,
                              ),
                          ),
                          // Bookmark
                          GestureDetector(
                            onTap: widget.onBookmarkToggle,
                            child: Icon(
                              _isBookmarked
                                  ? Icons.bookmark
                                  : Icons.bookmark_border,
                              color: _isBookmarked
                                  ? AppColors.accent
                                  : mutedColor(context),
                              size: 20,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            color: _platformColor.withValues(alpha: 0.15),
                            child: Text(
                              _platform,
                              style: AppTextStyles.label(
                                      color: _platformColor)
                                  .copyWith(fontSize: 9),
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (_location.isNotEmpty)
                            Row(
                              children: [
                                Icon(Icons.location_on,
                                    size: 12,
                                    color: mutedColor(context)),
                                const SizedBox(width: 2),
                                Text(
                                  _location,
                                  style: AppTextStyles.small(
                                      color: mutedColor(context)),
                                ),
                              ],
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          // Stars — only show when we have a real rating
                          if (_rating != null) ...[
                            ...List.generate(
                                5,
                                (i) => Icon(
                                      i < _rating!.round()
                                          ? Icons.star
                                          : Icons.star_border,
                                      size: 12,
                                      color: AppColors.warning,
                                    )),
                            const SizedBox(width: 4),
                            Text(
                              '${_rating!.toStringAsFixed(1)} (${_reviews} reviews)',
                              style: AppTextStyles.small(
                                  color: mutedColor(context)),
                            ),
                          ] else
                            Text(
                              'No rating yet',
                              style: AppTextStyles.small(
                                  color: mutedColor(context)),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                // Rate + match score
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Consumer<CurrencyProvider>(
                        builder: (_, currency, __) => Text(
                          _hourlyRate > 0
                              ? '${currency.format(_hourlyRate)}/hr'
                              : 'N/A',
                          style: AppTextStyles.h3(color: fgC)
                              .copyWith(fontSize: 15),
                        ),
                      ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                        color: AppColors.accent.withValues(alpha: 0.15),
                      child: Text(
                          '$_matchScore% match',
                        style: AppTextStyles.label(
                                color: AppColors.accent)
                            .copyWith(fontSize: 9),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Skills
          if (_skills.isNotEmpty)
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 0)
                      .copyWith(bottom: 12),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: _skills
                    .take(6)
                    .map((s) => Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            border: Border.all(color: bdrC, width: 1),
                          ),
                          child: Text(
                            s,
                            style: AppTextStyles.label(
                                    color: mutedColor(context))
                                .copyWith(fontSize: 9),
                          ),
                        ))
                    .toList(),
              ),
            ),

          // Score bars
          if (_expanded) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Column(
                children: [
                  _ScoreBar(
                    label: 'Portfolio',
                    score: _portfolioScore / 100.0,
                    color: AppColors.accent,
                  ),
                  const SizedBox(height: 6),
                  _ScoreBar(
                    label: 'Sentiment',
                    score: _sentimentScore / 100.0,
                    color: AppColors.success,
                  ),
                ],
              ),
            ),
          ],

          // Action row
          Container(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: bdrC, width: 1)),
            ),
            child: Row(
              children: [
                _ActionBtn(
                  label: 'ACTIONS',
                  icon: Icons.bolt,
                  onTap: () => _openActions(context),
                  fgC: bgC,
                  bgC: fgC,
                ),
                Container(width: 1, height: 40, color: bdrC),
                _ActionBtn(
                  label: _expanded ? 'LESS' : 'MORE',
                  icon: _expanded
                      ? Icons.expand_less
                      : Icons.expand_more,
                  onTap: () =>
                      setState(() => _expanded = !_expanded),
                  fgC: fgC,
                  bgC: Colors.transparent,
                ),
                if (_profileUrl.isNotEmpty) ...[
                  Container(width: 1, height: 40, color: bdrC),
                  _ActionBtn(
                    label: 'PROFILE',
                    icon: Icons.open_in_new,
                    onTap: () => launchUrl(
                      Uri.parse(_profileUrl),
                      mode: LaunchMode.externalApplication,
                    ),
                    fgC: fgC,
                    bgC: Colors.transparent,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _openActions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => FreelancerActionsSheet(
        freelancer: _f,
        result: widget.result,
        brief: widget.brief,
      ),
    );
  }
}

class _ScoreBar extends StatelessWidget {
  final String label;
  final double score; // 0-1
  final Color color;
  const _ScoreBar(
      {required this.label, required this.score, required this.color});

  @override
  Widget build(BuildContext context) {
    final pct = score.clamp(0.0, 1.0);
    return Row(
      children: [
        SizedBox(
          width: 80,
          child: Text(label,
              style: AppTextStyles.label(color: mutedColor(context))),
        ),
        Expanded(
          child: Container(
            height: 6,
            color: borderColor(context),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: pct,
              child: Container(color: color),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '${(pct * 100).round()}%',
          style: AppTextStyles.small(color: mutedColor(context)),
        ),
      ],
    );
  }
}

class _ActionBtn extends StatefulWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final Color fgC;
  final Color bgC;
  const _ActionBtn(
      {required this.label,
      required this.icon,
      required this.onTap,
      required this.fgC,
      required this.bgC});

  @override
  State<_ActionBtn> createState() => _ActionBtnState();
}

class _ActionBtnState extends State<_ActionBtn> {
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
          padding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          color: _hovered
              ? AppColors.accent
              : widget.bgC,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(widget.icon,
                  size: 14,
                  color:
                      _hovered ? AppColors.background : widget.fgC),
              const SizedBox(width: 6),
              Text(
                widget.label,
                style: AppTextStyles.label(
                    color:
                        _hovered ? AppColors.background : widget.fgC),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
