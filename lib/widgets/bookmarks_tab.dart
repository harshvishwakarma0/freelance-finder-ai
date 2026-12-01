import 'package:flutter/material.dart';
import '../app_theme.dart';
import '../services/supabase_service.dart';
import 'freelancer_card.dart';

class BookmarksTab extends StatefulWidget {
  const BookmarksTab({super.key});

  @override
  State<BookmarksTab> createState() => _BookmarksTabState();
}

class _BookmarksTabState extends State<BookmarksTab> {
  List<Map<String, dynamic>> _bookmarks = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    _bookmarks = await SupabaseService.getBookmarkedFreelancers();
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(
          child: CircularProgressIndicator(color: AppColors.accent));
    }
    if (_bookmarks.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.bookmark_border,
                size: 48, color: mutedColor(context)),
            const SizedBox(height: 12),
            Text('No bookmarks yet.',
                style: AppTextStyles.body(color: mutedColor(context))),
            const SizedBox(height: 4),
            Text(
              'Bookmark freelancers in search results to save them here.',
              style: AppTextStyles.small(color: mutedColor(context)),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      color: AppColors.accent,
      child: ListView.builder(
        itemCount: _bookmarks.length,
        padding: const EdgeInsets.all(0),
        itemBuilder: (context, i) {
          final r = _bookmarks[i];
          final brief =
              (r['searches'] as Map<String, dynamic>?)?['ai_brief']
                  as Map<String, dynamic>? ??
                  {};
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: FreelancerCard(
              result: r,
              brief: brief,
              onBookmarkToggle: () async {
                await SupabaseService.toggleBookmark(
                    r['id']?.toString() ?? '', false);
                await _load();
              },
            ),
          );
        },
      ),
    );
  }
}
