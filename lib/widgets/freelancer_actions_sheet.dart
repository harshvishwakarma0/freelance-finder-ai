import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../app_theme.dart';
import '../providers/currency_provider.dart';
import '../services/edge_function_service.dart';

class FreelancerActionsSheet extends StatefulWidget {
  final Map<String, dynamic> freelancer;
  final Map<String, dynamic> result;
  final Map<String, dynamic> brief;

  const FreelancerActionsSheet({
    super.key,
    required this.freelancer,
    required this.result,
    required this.brief,
  });

  @override
  State<FreelancerActionsSheet> createState() =>
      _FreelancerActionsSheetState();
}

enum _Action { outreach, interview, negotiation, contract }

class _FreelancerActionsSheetState extends State<FreelancerActionsSheet> {
  _Action? _activeAction;
  bool _loading = false;
  String? _result;
  String? _error;

  String get _freelancerId => widget.freelancer['id']?.toString() ?? '';
  String get _searchId =>
      widget.result['search_id']?.toString() ?? '';

  Future<void> _run(_Action action) async {
    setState(() {
      _activeAction = action;
      _loading = true;
      _result = null;
      _error = null;
    });
    try {
      Map<String, dynamic> res;
      switch (action) {
        case _Action.outreach:
          res = await EdgeFunctionService.generateOutreach(
            freelancerId: _freelancerId,
            searchId: _searchId,
            brief: widget.brief,
          );
          _result =
              '**Subject:** ${res['subject'] ?? ''}\n\n${res['message'] ?? res.toString()}';
          break;
          case _Action.interview:
            res = await EdgeFunctionService.generateInterview(
              freelancerId: _freelancerId,
              brief: widget.brief,
            );
            final rawQs = res['questions'] as List? ?? [];
            _result = rawQs.asMap().entries.map((e) {
              final q = e.value;
              if (q is Map) {
                return '${e.key + 1}. [${q['category'] ?? ''}]\n${q['question'] ?? q.toString()}';
              }
              return '${e.key + 1}. $q';
            }).join('\n\n');
            break;
              case _Action.negotiation:
                final currency = context.read<CurrencyProvider>();
                res = await EdgeFunctionService.generateNegotiation(
                  freelancerId: _freelancerId,
                  brief: widget.brief,
                );
                final tips = (res['tips'] as List?)?.join('\n• ') ?? '';
                final script = res['negotiation_script']?.toString() ?? '';
                final openingRaw = res['opening_offer']?.toString() ?? '';
                final walkawayRaw = res['walk_away_rate']?.toString() ?? '';
                // Format rates – they come as USD from the AI
              final openingFmt = openingRaw.isNotEmpty
                  ? currency.format(double.tryParse(openingRaw) ?? 0)
                  : '';
              final walkawayFmt = walkawayRaw.isNotEmpty
                  ? currency.format(double.tryParse(walkawayRaw) ?? 0)
                  : '';
              _result = [
                if (openingFmt.isNotEmpty) 'Opening offer: $openingFmt/hr',
                if (walkawayFmt.isNotEmpty) 'Walk-away rate: $walkawayFmt/hr',
                if (script.isNotEmpty) '\nScript:\n$script',
                if (tips.isNotEmpty) '\nTips:\n• $tips',
              ].join('\n');
              break;
        case _Action.contract:
          res = await EdgeFunctionService.generateContract(
            freelancerId: _freelancerId,
            brief: widget.brief,
          );
          _result = res['content']?.toString() ?? res.toString();
          break;
      }
    } catch (e) {
      _error = e.toString();
    }
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final bgC = bg(context);
    final fgC = fg(context);
    final bdrC = borderColor(context);

    final name = widget.freelancer['name'] ?? 'Freelancer';

    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      maxChildSize: 0.95,
      minChildSize: 0.4,
      builder: (context, scroll) => Container(
        decoration: BoxDecoration(
          color: bgC,
          border: Border(top: BorderSide(color: bdrC, width: 2)),
        ),
        child: Column(
          children: [
            // Handle
            Container(
              margin: const EdgeInsets.symmetric(vertical: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: bdrC,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            // Title
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'AI TOOLS FOR $name'.toUpperCase(),
                      style: AppTextStyles.h3(color: fgC)
                          .copyWith(fontSize: 14),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Icon(Icons.close,
                        size: 20, color: mutedColor(context)),
                  ),
                ],
              ),
            ),

            // Action buttons
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _ActionChip(
                    label: 'OUTREACH',
                    icon: Icons.chat_outlined,
                    active: _activeAction == _Action.outreach,
                    onTap: () => _run(_Action.outreach),
                    fgC: fgC,
                    bgC: bgC,
                    bdrC: bdrC,
                  ),
                  _ActionChip(
                    label: 'INTERVIEW Qs',
                    icon: Icons.help_outline,
                    active: _activeAction == _Action.interview,
                    onTap: () => _run(_Action.interview),
                    fgC: fgC,
                    bgC: bgC,
                    bdrC: bdrC,
                  ),
                  _ActionChip(
                    label: 'NEGOTIATION',
                    icon: Icons.attach_money,
                    active: _activeAction == _Action.negotiation,
                    onTap: () => _run(_Action.negotiation),
                    fgC: fgC,
                    bgC: bgC,
                    bdrC: bdrC,
                  ),
                  _ActionChip(
                    label: 'CONTRACT',
                    icon: Icons.description_outlined,
                    active: _activeAction == _Action.contract,
                    onTap: () => _run(_Action.contract),
                    fgC: fgC,
                    bgC: bgC,
                    bdrC: bdrC,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),
            Divider(color: bdrC, height: 1),

            // Result area
            Expanded(
              child: _loading
                  ? const Center(
                      child: CircularProgressIndicator(
                          color: AppColors.accent))
                  : _error != null
                      ? Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            children: [
                              Icon(Icons.error_outline,
                                  color: AppColors.error, size: 48),
                              const SizedBox(height: 12),
                              Text(_error!,
                                  style: AppTextStyles.body(
                                      color: AppColors.error)),
                            ],
                          ),
                        )
                      : _result != null
                          ? ListView(
                              controller: scroll,
                              padding: const EdgeInsets.all(24),
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      _actionTitle(_activeAction!),
                                      style:
                                          AppTextStyles.label(color: fgC),
                                    ),
                                    GestureDetector(
                                      onTap: () {
                                        Clipboard.setData(
                                            ClipboardData(
                                                text: _result!));
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                              content: Text(
                                                  'Copied to clipboard')),
                                        );
                                      },
                                      child: Row(
                                        children: [
                                          Icon(Icons.copy,
                                              size: 14,
                                              color:
                                                  mutedColor(context)),
                                          const SizedBox(width: 4),
                                          Text('COPY',
                                              style:
                                                  AppTextStyles.label(
                                                      color:
                                                          mutedColor(
                                                              context))),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                        color: bdrC, width: 1),
                                  ),
                                  child: SelectableText(
                                    _result!,
                                    style:
                                        AppTextStyles.body(color: fgC)
                                            .copyWith(fontSize: 13),
                                  ),
                                ),
                              ],
                            )
                          : ListView(
                              controller: scroll,
                              padding: const EdgeInsets.all(24),
                              children: [
                                Center(
                                  child: Column(
                                    children: [
                                      Icon(Icons.bolt,
                                          size: 48,
                                          color: mutedColor(context)),
                                      const SizedBox(height: 12),
                                      Text(
                                        'Select an AI action above',
                                        style: AppTextStyles.body(
                                            color:
                                                mutedColor(context)),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
            ),
          ],
        ),
      ),
    );
  }

  String _actionTitle(_Action a) {
    switch (a) {
      case _Action.outreach:
        return 'OUTREACH MESSAGE';
      case _Action.interview:
        return 'INTERVIEW QUESTIONS';
      case _Action.negotiation:
        return 'NEGOTIATION TIPS';
      case _Action.contract:
        return 'CONTRACT DRAFT';
    }
  }
}

class _ActionChip extends StatefulWidget {
  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;
  final Color fgC, bgC, bdrC;
  const _ActionChip(
      {required this.label,
      required this.icon,
      required this.active,
      required this.onTap,
      required this.fgC,
      required this.bgC,
      required this.bdrC});

  @override
  State<_ActionChip> createState() => _ActionChipState();
}

class _ActionChipState extends State<_ActionChip> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final isActive = widget.active || _hovered;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: isActive ? AppColors.accent : widget.bgC,
            border: Border.all(
              color: isActive ? AppColors.accent : widget.bdrC,
              width: 2,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(widget.icon,
                  size: 14,
                  color: isActive
                      ? AppColors.background
                      : widget.fgC),
              const SizedBox(width: 6),
              Text(
                widget.label,
                style: AppTextStyles.label(
                    color: isActive
                        ? AppColors.background
                        : widget.fgC),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
