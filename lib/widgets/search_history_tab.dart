import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../app_theme.dart';
import '../services/supabase_service.dart';
import 'freelancer_card.dart';

class SearchHistoryTab extends StatefulWidget {
  const SearchHistoryTab({super.key});

  @override
  State<SearchHistoryTab> createState() => _SearchHistoryTabState();
}

class _SearchHistoryTabState extends State<SearchHistoryTab> {
  List<Map<String, dynamic>> _searches = [];
  bool _loading = true;
  String? _expandedId;
  List<Map<String, dynamic>> _expandedResults = [];
  bool _loadingResults = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    _searches = await SupabaseService.getSearches();
    setState(() => _loading = false);
  }

  Future<void> _toggleExpand(String searchId, Map<String, dynamic>? brief) async {
    if (_expandedId == searchId) {
      setState(() => _expandedId = null);
      return;
    }
    setState(() {
      _expandedId = searchId;
      _loadingResults = true;
      _expandedResults = [];
    });
    _expandedResults = await SupabaseService.getSearchResults(searchId);
    setState(() => _loadingResults = false);
  }

  @override
  Widget build(BuildContext context) {
    final fgC = fg(context);
    final bdrC = borderColor(context);

    if (_loading) {
      return const Center(
          child: CircularProgressIndicator(color: AppColors.accent));
    }

    if (_searches.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history, size: 48, color: mutedColor(context)),
            const SizedBox(height: 12),
            Text('No searches yet.',
                style: AppTextStyles.body(color: mutedColor(context))),
            const SizedBox(height: 4),
            Text('Start a new search to see your history here.',
                style: AppTextStyles.small(color: mutedColor(context))),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      color: AppColors.accent,
      child: ListView.builder(
        padding: const EdgeInsets.all(0),
        itemCount: _searches.length,
        itemBuilder: (context, i) {
          final s = _searches[i];
          final id = s['id']?.toString() ?? '';
          final query = s['query']?.toString() ?? '';
          final status = s['status']?.toString() ?? '';
          final brief = s['ai_brief'] as Map<String, dynamic>?;
          final createdAt = s['created_at']?.toString() ?? '';
          final isExpanded = _expandedId == id;

          DateTime? dt;
          try {
            if (createdAt.isNotEmpty) dt = DateTime.parse(createdAt);
          } catch (_) {}

          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              border: Border.all(color: bdrC, width: 2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                InkWell(
                  onTap: () => _toggleExpand(id, brief),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(
                                query,
                                style: AppTextStyles.body(color: fgC)
                                    .copyWith(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  _StatusChip(status: status),
                                  const SizedBox(width: 8),
                                  if (dt != null)
                                    Text(
                                      DateFormat('MMM d, yyyy')
                                          .format(dt.toLocal()),
                                      style: AppTextStyles.small(
                                          color:
                                              mutedColor(context)),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          isExpanded
                              ? Icons.expand_less
                              : Icons.expand_more,
                          color: mutedColor(context),
                        ),
                      ],
                    ),
                  ),
                ),

                // Expanded results
                if (isExpanded) ...[
                  Divider(color: bdrC, height: 1),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: _loadingResults
                        ? const Center(
                            child: Padding(
                              padding: EdgeInsets.all(24),
                              child: CircularProgressIndicator(
                                  color: AppColors.accent),
                            ),
                          )
                        : _expandedResults.isEmpty
                            ? Text(
                                'No results found for this search.',
                                style: AppTextStyles.small(
                                    color: mutedColor(context)),
                              )
                            : Column(
                                children: _expandedResults
                                    .map((r) => Padding(
                                          padding:
                                              const EdgeInsets.only(
                                                  bottom: 8),
                                          child: FreelancerCard(
                                            result: r,
                                            brief: brief ?? {},
                                          ),
                                        ))
                                    .toList(),
                              ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String status;
  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (status) {
      case 'completed':
        color = AppColors.success;
        break;
      case 'brief_generated':
        color = AppColors.warning;
        break;
      case 'pending':
        color = mutedColor(context);
        break;
      default:
        color = mutedColor(context);
    }
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        color: color.withValues(alpha: 0.15),
      child: Text(
        status.replaceAll('_', ' ').toUpperCase(),
        style: AppTextStyles.label(color: color).copyWith(fontSize: 9),
      ),
    );
  }
}
