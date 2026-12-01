import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_theme.dart';
import '../providers/currency_provider.dart';
import '../services/edge_function_service.dart';
import '../services/supabase_service.dart';
import 'freelancer_card.dart';

enum _Step { input, brief, results }

class SearchWizard extends StatefulWidget {
  const SearchWizard({super.key});

  @override
  State<SearchWizard> createState() => _SearchWizardState();
}

class _SearchWizardState extends State<SearchWizard> {
  _Step _step = _Step.input;
  final _queryCtrl = TextEditingController();
  bool _loading = false;
  String? _error;

  String? _searchId;
  List<Map<String, dynamic>> _results = [];

  // Results pagination / tabs
  String _selectedPlatform = 'all';
  static const int _pageSize = 10;
  final Map<String, int> _platformPages = {'all': 0, 'fiverr': 0, 'freelancer': 0};

  // Filter & sort state
  String _sortBy = 'match'; // 'match' | 'price_asc' | 'price_desc' | 'rating'
  double _filterMinRating = 0.0;   // 0.0 means no filter
  double _filterMaxPrice = 0.0;    // 0.0 means no filter
  bool _filterPanelOpen = false;

  // Platform filters
  final Set<String> _platforms = {'fiverr', 'freelancer'};

  // Brief editing
  Map<String, dynamic> _editableBrief = {};

  @override
  void dispose() {
    _queryCtrl.dispose();
    if (_briefControllersInit) {
      _summaryCtrl?.dispose();
      _skillsCtrl?.dispose();
      _budgetMinCtrl?.dispose();
      _budgetMaxCtrl?.dispose();
      _timelineCtrl?.dispose();
      _expCtrl?.dispose();
    }
    super.dispose();
  }

  Future<void> _generateBrief() async {
    final query = _queryCtrl.text.trim();
    if (query.isEmpty) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      // 1. Create search row
      final search = await SupabaseService.createSearch(query);
      _searchId = search['id']?.toString();

      // 2. Call generate-brief edge function
      final res = await EdgeFunctionService.generateBrief(query);
        final briefData = res['brief'] as Map<String, dynamic>? ?? res;
        _editableBrief = Map<String, dynamic>.from(briefData);

          // Save brief + status to DB
            if (_searchId != null) {
              try {
                await SupabaseService.updateSearch(_searchId!, {
                  'ai_brief': _editableBrief,
                  'status': 'brief_generated',
                });
              } catch (_) {
                // ignore DB update failures - brief is in memory
              }
            }

      setState(() {
        _step = _Step.brief;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _loading = false;
      });
    }
  }

  Future<void> _findFreelancers() async {
    if (_searchId == null) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await EdgeFunctionService.findFreelancers(
        searchId: _searchId!,
        brief: _editableBrief,
        platforms: _platforms.toList(),
      );
      await SupabaseService.updateSearch(
          _searchId!, {'status': 'completed'});

      final results =
          await SupabaseService.getSearchResults(_searchId!);
      setState(() {
        _results = results;
        _step = _Step.results;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _loading = false;
      });
    }
  }

  void _reset() {
    if (_briefControllersInit) {
      _summaryCtrl?.dispose();
      _skillsCtrl?.dispose();
      _budgetMinCtrl?.dispose();
      _budgetMaxCtrl?.dispose();
      _timelineCtrl?.dispose();
      _expCtrl?.dispose();
      _summaryCtrl = null;
      _skillsCtrl = null;
      _budgetMinCtrl = null;
      _budgetMaxCtrl = null;
      _timelineCtrl = null;
      _expCtrl = null;
      _briefControllersInit = false;
    }
      setState(() {
          _step = _Step.input;
            _queryCtrl.clear();
            _searchId = null;
            _results = [];
            _error = null;
            _briefEditing = false;
            _selectedPlatform = 'all';
            _sortBy = 'match';
            _filterMinRating = 0.0;
            _filterMaxPrice = 0.0;
            _filterPanelOpen = false;
            for (final k in _platformPages.keys) {
              _platformPages[k] = 0;
            }
        });
  }

  Future<void> _toggleBookmark(int index) async {
    final result = _results[index];
    final current = result['is_bookmarked'] == true;
    try {
      await SupabaseService.toggleBookmark(
          result['id']?.toString() ?? '', !current);
      setState(() {
        _results[index] = {...result, 'is_bookmarked': !current};
      });
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final fgC = fg(context);
    final bgC = bg(context);
    final bdrC = borderColor(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Step indicator
        _StepIndicator(current: _step),
        const SizedBox(height: 32),

        // Error
        if (_error != null)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.error.withValues(alpha: 0.1),
              border: Border.all(color: AppColors.error, width: 2),
            ),
            child: Row(
              children: [
                const Icon(Icons.error_outline,
                    color: AppColors.error, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(_error!,
                      style:
                          AppTextStyles.body(color: AppColors.error)
                              .copyWith(fontSize: 13)),
                ),
                GestureDetector(
                  onTap: () => setState(() => _error = null),
                  child: const Icon(Icons.close,
                      color: AppColors.error, size: 16),
                ),
              ],
            ),
          ),

        // Step content
        if (_step == _Step.input) _buildInputStep(fgC, bgC, bdrC),
        if (_step == _Step.brief) _buildBriefStep(fgC, bgC, bdrC),
        if (_step == _Step.results) _buildResultsStep(fgC, bgC, bdrC),
      ],
    );
  }

  // ─── Step 1: Input ────────────────────────────────────────────────────────
  Widget _buildInputStep(Color fgC, Color bgC, Color bdrC) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('DESCRIBE YOUR PROJECT',
            style: AppTextStyles.h3(color: fgC).copyWith(fontSize: 18)),
        const SizedBox(height: 8),
        Text(
          'Tell us what you need in plain English. The more detail, the better matches.',
          style: AppTextStyles.body(color: mutedColor(context))
              .copyWith(fontSize: 13),
        ),
        const SizedBox(height: 20),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: bdrC, width: 2),
          ),
          child: TextField(
            controller: _queryCtrl,
            minLines: 5,
            maxLines: 10,
            style: AppTextStyles.body(color: fgC).copyWith(fontSize: 14),
            decoration: InputDecoration(
              hintText:
                  'E.g., "I need a React developer to build a dashboard with charts and authentication. Budget around \$2000, timeline 2 weeks."',
              hintStyle:
                  AppTextStyles.body(color: mutedColor(context))
                      .copyWith(fontSize: 13),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.all(16),
            ),
          ),
        ),
        const SizedBox(height: 16),
        // Example prompts
        Text('EXAMPLES',
            style: AppTextStyles.label(color: mutedColor(context))),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _ExampleChip(
              text: 'Mobile app developer (React Native)',
              onTap: (t) => setState(
                  () => _queryCtrl.text = t),
              fgC: fgC,
              bgC: bgC,
              bdrC: bdrC,
            ),
            _ExampleChip(
              text: 'Logo & brand identity designer',
              onTap: (t) => setState(
                  () => _queryCtrl.text = t),
              fgC: fgC,
              bgC: bgC,
              bdrC: bdrC,
            ),
            _ExampleChip(
              text: 'WordPress website with WooCommerce',
              onTap: (t) => setState(
                  () => _queryCtrl.text = t),
              fgC: fgC,
              bgC: bgC,
              bdrC: bdrC,
            ),
          ],
        ),
        const SizedBox(height: 24),
        _loading
            ? _LoadingBtn(label: 'GENERATING BRIEF...')
            : _PrimaryBtn(
                label: 'GENERATE AI BRIEF',
                icon: Icons.auto_awesome,
                onTap: _generateBrief,
                fgC: bgC,
                bgC: fgC,
              ),
      ],
    );
  }

  // ─── Step 2: Brief ────────────────────────────────────────────────────────
  // Controllers for editable fields — non-final so they can be re-created after reset
  TextEditingController? _summaryCtrl;
  TextEditingController? _skillsCtrl;
  TextEditingController? _budgetMinCtrl;
  TextEditingController? _budgetMaxCtrl;
  TextEditingController? _timelineCtrl;
  TextEditingController? _expCtrl;
  bool _briefControllersInit = false;
  bool _briefEditing = false;

  void _initBriefControllers() {
    if (_briefControllersInit) return;
    _briefControllersInit = true;

    final budget = _editableBrief['budget'] as Map? ??
        {'min': _editableBrief['budget_min'], 'max': _editableBrief['budget_max']};
    final skills = List<String>.from(_editableBrief['skills'] ?? []);

    _summaryCtrl = TextEditingController(
        text: _editableBrief['summary']?.toString() ??
            _editableBrief['description']?.toString() ?? '');
    _skillsCtrl = TextEditingController(text: skills.join(', '));
    _budgetMinCtrl = TextEditingController(
        text: (budget['min'] ?? 0).toString());
    _budgetMaxCtrl = TextEditingController(
        text: (budget['max'] ?? 0).toString());
    _timelineCtrl = TextEditingController(
        text: _editableBrief['timeline']?.toString() ?? '');
    _expCtrl = TextEditingController(
        text: _editableBrief['experience_level']?.toString() ?? '');
  }

  void _syncBriefFromControllers() {
    final skills = (_skillsCtrl?.text ?? '')
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    _editableBrief = {
      ..._editableBrief,
      'summary': _summaryCtrl?.text.trim() ?? '',
      'skills': skills,
      'budget': {
        'min': double.tryParse(_budgetMinCtrl?.text ?? '') ?? 0,
        'max': double.tryParse(_budgetMaxCtrl?.text ?? '') ?? 0,
      },
      'budget_min': double.tryParse(_budgetMinCtrl?.text ?? '') ?? 0,
      'budget_max': double.tryParse(_budgetMaxCtrl?.text ?? '') ?? 0,
      'timeline': _timelineCtrl?.text.trim() ?? '',
      'experience_level': _expCtrl?.text.trim() ?? '',
    };
  }

  Widget _buildBriefStep(Color fgC, Color bgC, Color bdrC) {
    _initBriefControllers();

    final budget = _editableBrief['budget'] as Map? ??
        {'min': _editableBrief['budget_min'], 'max': _editableBrief['budget_max']};
    final skills = List<String>.from(_editableBrief['skills'] ?? []);
    final summary = _editableBrief['summary']?.toString() ??
        _editableBrief['description']?.toString() ?? '';
    final timeline = _editableBrief['timeline']?.toString() ?? '';
    final experience = _editableBrief['experience_level']?.toString() ?? '';
    final budgetMin = (budget['min'] ?? 0).toString();
    final budgetMax = (budget['max'] ?? 0).toString();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('AI-GENERATED BRIEF',
                      style: AppTextStyles.h3(color: fgC).copyWith(fontSize: 18)),
                  Text(
                    _briefEditing
                        ? 'Editing brief — make your changes below'
                        : 'Review and edit before searching',
                    style: AppTextStyles.body(color: mutedColor(context))
                        .copyWith(fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // Edit / Save button
            _briefEditing
                ? _SecondaryBtn(
                    label: 'SAVE',
                    icon: Icons.check,
                    onTap: () {
                      _syncBriefFromControllers();
                      setState(() => _briefEditing = false);
                    },
                    fgC: AppColors.accent,
                    bdrC: AppColors.accent,
                  )
                : _SecondaryBtn(
                    label: 'EDIT',
                    icon: Icons.edit_outlined,
                    onTap: () => setState(() => _briefEditing = true),
                    fgC: fgC,
                    bdrC: bdrC,
                  ),
            const SizedBox(width: 8),
            _SecondaryBtn(
              label: 'START OVER',
              icon: Icons.refresh,
              onTap: _reset,
              fgC: fgC,
              bdrC: bdrC,
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Brief card — view or edit mode
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            border: Border.all(
              color: _briefEditing ? AppColors.accent : bdrC,
              width: 2,
            ),
          ),
          padding: const EdgeInsets.all(20),
          child: _briefEditing
              ? _buildBriefEditFields(fgC, bdrC)
              : _buildBriefViewFields(
                  fgC, bdrC, summary, skills, budgetMin, budgetMax, timeline, experience),
        ),

        const SizedBox(height: 20),

        // Platform filter
        Text('SEARCH PLATFORMS',
            style: AppTextStyles.label(color: mutedColor(context))),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: ['fiverr', 'freelancer'].map((p) {
            final selected = _platforms.contains(p);
            return GestureDetector(
              onTap: () => setState(() {
                if (selected) {
                  _platforms.remove(p);
                } else {
                  _platforms.add(p);
                }
              }),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: selected ? fgC : bgC,
                  border: Border.all(color: bdrC, width: 2),
                ),
                child: Text(p.toUpperCase(),
                    style:
                        AppTextStyles.label(color: selected ? bgC : fgC)),
              ),
            );
          }).toList(),
        ),

        const SizedBox(height: 24),
        _loading
            ? _LoadingBtn(label: 'SEARCHING PLATFORMS...')
            : _PrimaryBtn(
                label: 'FIND FREELANCERS',
                icon: Icons.search,
                onTap: () {
                  if (_briefEditing) {
                    _syncBriefFromControllers();
                    setState(() => _briefEditing = false);
                  }
                  _findFreelancers();
                },
                fgC: bgC,
                bgC: fgC,
              ),
      ],
    );
  }

  // ── Brief: read-only view ────────────────────────────────────────────────
  Widget _buildBriefViewFields(
    Color fgC,
    Color bdrC,
    String summary,
    List<String> skills,
    String budgetMin,
    String budgetMax,
    String timeline,
    String experience,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('SUMMARY',
            style: AppTextStyles.label(color: mutedColor(context))),
        const SizedBox(height: 6),
        Text(summary.isNotEmpty ? summary : '—',
            style: AppTextStyles.body(color: fgC).copyWith(fontSize: 14)),
        const SizedBox(height: 16),

        Text('SKILLS',
            style: AppTextStyles.label(color: mutedColor(context))),
        const SizedBox(height: 6),
        skills.isEmpty
            ? Text('—',
                style: AppTextStyles.body(color: fgC).copyWith(fontSize: 14))
            : Wrap(
                spacing: 6,
                runSpacing: 6,
                children: skills
                    .map((s) => Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.accent.withValues(alpha: 0.1),
                            border:
                                Border.all(color: AppColors.accent, width: 1),
                          ),
                          child: Text(s,
                              style: AppTextStyles.label(
                                  color: AppColors.accent)),
                        ))
                    .toList(),
              ),
        const SizedBox(height: 16),

        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Consumer<CurrencyProvider>(
                builder: (_, currency, __) {
                  final minVal = double.tryParse(budgetMin) ?? 0;
                  final maxVal = double.tryParse(budgetMax) ?? 0;
                  final budgetStr = (minVal == 0 && maxVal == 0)
                      ? '—'
                      : currency.formatRange(minVal, maxVal);
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('BUDGET',
                          style: AppTextStyles.label(color: mutedColor(context))),
                      const SizedBox(height: 4),
                      Text(
                        budgetStr,
                        style: AppTextStyles.body(color: fgC)
                            .copyWith(fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                    ],
                  );
                },
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('TIMELINE',
                      style:
                          AppTextStyles.label(color: mutedColor(context))),
                  const SizedBox(height: 4),
                  Text(timeline.isNotEmpty ? timeline : '—',
                      style: AppTextStyles.body(color: fgC)
                          .copyWith(fontSize: 15, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('EXPERIENCE',
                      style:
                          AppTextStyles.label(color: mutedColor(context))),
                  const SizedBox(height: 4),
                  Text(
                    experience.isNotEmpty
                        ? experience.toUpperCase()
                        : '—',
                    style: AppTextStyles.body(color: fgC)
                        .copyWith(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBriefEditFields(Color fgC, Color bdrC) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('SUMMARY',
            style: AppTextStyles.label(color: mutedColor(context))),
        const SizedBox(height: 6),
        _BriefTextField(
          controller: _summaryCtrl!,
          hint: 'Describe the project...',
          minLines: 2,
          maxLines: 5,
          fgC: fgC,
          bdrC: bdrC,
        ),
        const SizedBox(height: 16),

        Text('SKILLS',
            style: AppTextStyles.label(color: mutedColor(context))),
        const SizedBox(height: 6),
        _BriefTextField(
          controller: _skillsCtrl!,
          hint: 'WordPress, PHP, CSS, JavaScript...',
          minLines: 1,
          maxLines: 2,
          fgC: fgC,
          bdrC: bdrC,
        ),
        const SizedBox(height: 6),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: _skillsCtrl!,
          builder: (_, val, __) {
            final chips = val.text
                .split(',')
                .map((s) => s.trim())
                .where((s) => s.isNotEmpty)
                .toList();
            if (chips.isEmpty) return const SizedBox.shrink();
            return Wrap(
              spacing: 6,
              runSpacing: 6,
              children: chips
                  .map((s) => Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.accent.withValues(alpha: 0.1),
                          border:
                              Border.all(color: AppColors.accent, width: 1),
                        ),
                        child: Text(s,
                            style:
                                AppTextStyles.label(color: AppColors.accent)),
                      ))
                  .toList(),
            );
          },
        ),
        const SizedBox(height: 16),

        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Consumer<CurrencyProvider>(
                builder: (_, currency, __) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('BUDGET (USD)',
                        style: AppTextStyles.label(
                            color: mutedColor(context))),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: _BriefTextField(
                            controller: _budgetMinCtrl!,
                            hint: 'Min',
                            minLines: 1,
                            maxLines: 1,
                            fgC: fgC,
                            bdrC: bdrC,
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        Padding(
                          padding:
                              const EdgeInsets.symmetric(horizontal: 6),
                          child: Text('–',
                              style: AppTextStyles.body(color: fgC)),
                        ),
                        Expanded(
                          child: _BriefTextField(
                            controller: _budgetMaxCtrl!,
                            hint: 'Max',
                            minLines: 1,
                            maxLines: 1,
                            fgC: fgC,
                            bdrC: bdrC,
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('TIMELINE',
                      style: AppTextStyles.label(
                          color: mutedColor(context))),
                  const SizedBox(height: 6),
                  _BriefTextField(
                    controller: _timelineCtrl!,
                    hint: '2-4 weeks',
                    minLines: 1,
                    maxLines: 1,
                    fgC: fgC,
                    bdrC: bdrC,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('EXPERIENCE',
                      style: AppTextStyles.label(
                          color: mutedColor(context))),
                  const SizedBox(height: 6),
                  _BriefTextField(
                    controller: _expCtrl!,
                    hint: 'Intermediate',
                    minLines: 1,
                    maxLines: 1,
                    fgC: fgC,
                    bdrC: bdrC,
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ─── Step 3: Results ──────────────────────────────────────────────────────

  Widget _buildFilterBar(Color fgC, Color bgC, Color bdrC) {
    final activeFilters = (_filterMinRating > 0 ? 1 : 0) + (_filterMaxPrice > 0 ? 1 : 0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Toggle row
        Row(
          children: [
            // Sort chips
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _SortChip(label: 'BEST MATCH', value: 'match', selected: _sortBy == 'match',
                        fgC: fgC, bgC: bgC, bdrC: bdrC,
                        onTap: () => setState(() { _sortBy = 'match'; _resetPages(); })),
                    const SizedBox(width: 6),
                    _SortChip(label: 'PRICE ↑', value: 'price_asc', selected: _sortBy == 'price_asc',
                        fgC: fgC, bgC: bgC, bdrC: bdrC,
                        onTap: () => setState(() { _sortBy = 'price_asc'; _resetPages(); })),
                    const SizedBox(width: 6),
                    _SortChip(label: 'PRICE ↓', value: 'price_desc', selected: _sortBy == 'price_desc',
                        fgC: fgC, bgC: bgC, bdrC: bdrC,
                        onTap: () => setState(() { _sortBy = 'price_desc'; _resetPages(); })),
                    const SizedBox(width: 6),
                    _SortChip(label: 'TOP RATED', value: 'rating', selected: _sortBy == 'rating',
                        fgC: fgC, bgC: bgC, bdrC: bdrC,
                        onTap: () => setState(() { _sortBy = 'rating'; _resetPages(); })),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            // Filter toggle button
            GestureDetector(
              onTap: () => setState(() => _filterPanelOpen = !_filterPanelOpen),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: (_filterPanelOpen || activeFilters > 0) ? fgC : Colors.transparent,
                  border: Border.all(color: bdrC, width: 2),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.tune, size: 14,
                        color: (_filterPanelOpen || activeFilters > 0) ? bgC : fgC),
                    const SizedBox(width: 4),
                    Text('FILTER${activeFilters > 0 ? " ($activeFilters)" : ""}',
                        style: AppTextStyles.label(
                            color: (_filterPanelOpen || activeFilters > 0) ? bgC : fgC)),
                  ],
                ),
              ),
            ),
          ],
        ),
        // Expandable filter panel
        if (_filterPanelOpen) ...[
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(border: Border.all(color: bdrC, width: 2)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Min rating
                Text('MIN RATING', style: AppTextStyles.label(color: mutedColor(context))),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [0.0, 3.0, 3.5, 4.0, 4.5].map((v) {
                    final sel = _filterMinRating == v;
                    return GestureDetector(
                      onTap: () => setState(() { _filterMinRating = v; _resetPages(); }),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 120),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: sel ? fgC : Colors.transparent,
                          border: Border.all(color: bdrC, width: 2),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (v > 0) ...[
                              Icon(Icons.star, size: 12, color: sel ? bgC : AppColors.warning),
                              const SizedBox(width: 3),
                            ],
                            Text(
                              v == 0 ? 'ANY' : '${v}+',
                              style: AppTextStyles.label(color: sel ? bgC : fgC),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                // Max price
                Text('MAX PRICE (\$/hr or gig)',
                    style: AppTextStyles.label(color: mutedColor(context))),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [0.0, 25.0, 50.0, 100.0, 250.0, 500.0].map((v) {
                    final sel = _filterMaxPrice == v;
                    return GestureDetector(
                      onTap: () => setState(() { _filterMaxPrice = v; _resetPages(); }),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 120),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: sel ? fgC : Colors.transparent,
                          border: Border.all(color: bdrC, width: 2),
                        ),
                        child: Text(
                          v == 0 ? 'ANY' : 'Up to \$${ v.toInt()}',
                          style: AppTextStyles.label(color: sel ? bgC : fgC),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                if (activeFilters > 0) ...[
                  const SizedBox(height: 14),
                  GestureDetector(
                    onTap: () => setState(() {
                      _filterMinRating = 0.0;
                      _filterMaxPrice = 0.0;
                      _resetPages();
                    }),
                    child: Text('CLEAR ALL FILTERS',
                        style: AppTextStyles.label(color: AppColors.error)),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  void _resetPages() {
    for (final k in _platformPages.keys) {
      _platformPages[k] = 0;
    }
  }

  List<Map<String, dynamic>> get _filteredResults {
    var list = _results.where((r) {
      final f = r['freelancers'] as Map? ?? {};
      // Platform filter
      if (_selectedPlatform != 'all') {
        if (f['platform']?.toString().toLowerCase() != _selectedPlatform) return false;
      }
      // Min rating filter
      if (_filterMinRating > 0) {
        final rating = (f['rating'] ?? 0.0) as num;
        if (rating < _filterMinRating) return false;
      }
      // Max price filter
      if (_filterMaxPrice > 0) {
        final rate = (f['hourly_rate'] ?? 0.0) as num;
        if (rate > _filterMaxPrice) return false;
      }
      return true;
    }).toList();

    // Sort
    list.sort((a, b) {
      final fa = a['freelancers'] as Map? ?? {};
      final fb = b['freelancers'] as Map? ?? {};
      switch (_sortBy) {
          case 'price_asc':
            {
              final ra = (fa['hourly_rate'] ?? 999999) as num;
              final rb = (fb['hourly_rate'] ?? 999999) as num;
              return ra.compareTo(rb);
            }
          case 'price_desc':
            {
              final ra = (fa['hourly_rate'] ?? 0) as num;
              final rb = (fb['hourly_rate'] ?? 0) as num;
              return rb.compareTo(ra);
            }
          case 'rating':
            {
              final ra = (fa['rating'] ?? 0.0) as num;
              final rb = (fb['rating'] ?? 0.0) as num;
              return rb.compareTo(ra);
            }
          case 'match':
          default:
            {
              final ma = (a['match_score'] ?? 0) as num;
              final mb = (b['match_score'] ?? 0) as num;
              return mb.compareTo(ma);
            }
        }
    });
    return list;
  }

  Map<String, int> get _platformCounts {
    final counts = <String, int>{'all': _results.length};
    for (final p in ['fiverr', 'freelancer']) {
      counts[p] = _results
          .where((r) =>
              (r['freelancers'] as Map?)?['platform']?.toString().toLowerCase() == p)
          .length;
    }
    return counts;
  }

  List<Map<String, dynamic>> get _pagedResults {
    final page = _platformPages[_selectedPlatform] ?? 0;
    return _filteredResults.take((page + 1) * _pageSize).toList();
  }

  bool get _hasMore =>
      _filteredResults.length > (_platformPages[_selectedPlatform]! + 1) * _pageSize;

  Widget _buildResultsStep(Color fgC, Color bgC, Color bdrC) {
    final counts = _platformCounts;
      final tabs = [
        ('ALL', 'all'),
        ('FIVERR', 'fiverr'),
        ('FREELANCER', 'freelancer'),
      ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('RESULTS',
                      style: AppTextStyles.h3(color: fgC).copyWith(fontSize: 18)),
                    Text(
                      '${_results.length} freelancer${_results.length == 1 ? '' : 's'} found across ${_platforms.length} platform${_platforms.length == 1 ? '' : 's'}',
                      style: AppTextStyles.body(color: mutedColor(context))
                          .copyWith(fontSize: 13),
                    ),
                ],
              ),
            ),
            if (_loading)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(border: Border.all(color: bdrC, width: 2)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 12,
                      height: 12,
                      child: CircularProgressIndicator(strokeWidth: 2, color: fgC),
                    ),
                    const SizedBox(width: 8),
                    Text('SEARCHING...', style: AppTextStyles.label(color: fgC)),
                  ],
                ),
              )
            else ...[
              _SecondaryBtn(
                label: 'TRY AGAIN',
                icon: Icons.refresh,
                onTap: _findFreelancers,
                fgC: fgC,
                bdrC: bdrC,
              ),
              const SizedBox(width: 8),
              _SecondaryBtn(
                label: 'NEW SEARCH',
                icon: Icons.add,
                onTap: _reset,
                fgC: fgC,
                bdrC: bdrC,
              ),
            ],
          ],
        ),
        const SizedBox(height: 16),

        // Platform tabs
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: tabs.map((tab) {
              final label = tab.$1;
              final key = tab.$2;
              final count = counts[key] ?? 0;
              final selected = _selectedPlatform == key;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: GestureDetector(
                  onTap: () => setState(() => _selectedPlatform = key),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: selected ? fgC : Colors.transparent,
                      border: Border.all(color: selected ? fgC : bdrC, width: 2),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          label,
                          style: AppTextStyles.label(color: selected ? bgC : fgC),
                        ),
                        if (count > 0) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: selected
                                  ? bgC.withValues(alpha: 0.25)
                                  : fgC.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '$count',
                              style: AppTextStyles.label(
                                color: selected ? bgC : mutedColor(context),
                              ).copyWith(fontSize: 9),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 16),

        // ── Filter / Sort bar ────────────────────────────────────────────
        _buildFilterBar(fgC, bgC, bdrC),
        const SizedBox(height: 16),

        // Results or empty state
          if (_loading && _results.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(48),
              decoration: BoxDecoration(border: Border.all(color: bdrC, width: 2)),
              child: Column(
                children: [
                  SizedBox(
                    width: 32,
                    height: 32,
                    child: CircularProgressIndicator(strokeWidth: 2.5, color: fgC),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Searching for freelancers...',
                    style: AppTextStyles.body(color: mutedColor(context)),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          else if (_filteredResults.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(48),
              decoration: BoxDecoration(border: Border.all(color: bdrC, width: 2)),
              child: Column(
                children: [
                  Icon(Icons.search_off, size: 48, color: mutedColor(context)),
                  const SizedBox(height: 12),
                  Text(
                    _selectedPlatform == 'all'
                        ? 'No freelancers found. Try different keywords.'
                        : 'No results on ${_selectedPlatform.toUpperCase()} for this search.',
                    style: AppTextStyles.body(color: mutedColor(context)),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _SecondaryBtn(
                          label: 'TRY AGAIN',
                          icon: Icons.refresh,
                          onTap: _findFreelancers,
                          fgC: fgC,
                          bdrC: bdrC),
                      const SizedBox(width: 12),
                      _SecondaryBtn(
                          label: 'NEW SEARCH',
                          icon: Icons.edit_outlined,
                          onTap: _reset,
                          fgC: fgC,
                          bdrC: bdrC),
                    ],
                  ),
                ],
              ),
            )
        else ...[
          ...List.generate(_pagedResults.length, (i) {
            final result = _pagedResults[i];
            final globalIdx = _results.indexOf(result);
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: FreelancerCard(
                result: result,
                brief: _editableBrief,
                onBookmarkToggle:
                    globalIdx >= 0 ? () => _toggleBookmark(globalIdx) : null,
              ),
            );
          }),

          // Load more button
          if (_hasMore)
            Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 4),
              child: Center(
                child: GestureDetector(
                  onTap: () => setState(() {
                    _platformPages[_selectedPlatform] =
                        (_platformPages[_selectedPlatform]! + 1);
                  }),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 12),
                    decoration:
                        BoxDecoration(border: Border.all(color: bdrC, width: 2)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.expand_more, size: 16, color: fgC),
                        const SizedBox(width: 8),
                        Text(
                          'LOAD MORE  (${_filteredResults.length - _pagedResults.length} more)',
                          style: AppTextStyles.label(color: fgC),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

          // Showing count
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 16),
            child: Center(
              child: Text(
                'Showing ${_pagedResults.length} of ${_filteredResults.length}',
                style: AppTextStyles.small(color: mutedColor(context)),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

// ─── Helper Widgets ───────────────────────────────────────────────────────────

class _StepIndicator extends StatelessWidget {
  final _Step current;
  const _StepIndicator({required this.current});

  @override
  Widget build(BuildContext context) {
    final fgC = fg(context);
    final bdrC = borderColor(context);
    final steps = ['INPUT', 'AI BRIEF', 'RESULTS'];
    final idx = _Step.values.indexOf(current);

    return Row(
      children: List.generate(steps.length * 2 - 1, (i) {
        if (i.isOdd) {
          // Connector line
          final leftIdx = i ~/ 2;
          return Expanded(
            child: Container(
              height: 2,
              color: leftIdx < idx ? fgC : bdrC,
            ),
          );
        }
        final stepIdx = i ~/ 2;
        final done = stepIdx < idx;
        final active = stepIdx == idx;
        return Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: done || active ? fgC : Colors.transparent,
            border: Border.all(color: fgC, width: 2),
          ),
          child: Center(
            child: done
                ? Icon(Icons.check,
                    size: 14,
                    color: Theme.of(context).scaffoldBackgroundColor)
                : Text(
                    '${stepIdx + 1}',
                    style: AppTextStyles.label(
                        color: active
                            ? Theme.of(context).scaffoldBackgroundColor
                            : fgC),
                  ),
          ),
        );
      }),
    );
  }
}

class _PrimaryBtn extends StatefulWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final Color fgC, bgC;
  const _PrimaryBtn(
      {required this.label,
      required this.icon,
      required this.onTap,
      required this.fgC,
      required this.bgC});

  @override
  State<_PrimaryBtn> createState() => _PrimaryBtnState();
}

class _PrimaryBtnState extends State<_PrimaryBtn> {
  bool _h = false;
  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _h = true),
      onExit: (_) => setState(() => _h = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding:
              const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          color: _h ? AppColors.accent : widget.bgC,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(widget.icon,
                  size: 16,
                  color: _h ? AppColors.background : widget.fgC),
              const SizedBox(width: 8),
              Text(
                widget.label,
                style: AppTextStyles.label(
                    color: _h ? AppColors.background : widget.fgC),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SecondaryBtn extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final Color fgC, bdrC;
  const _SecondaryBtn(
      {required this.label,
      required this.icon,
      required this.onTap,
      required this.fgC,
      required this.bdrC});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          border: Border.all(color: bdrC, width: 2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: fgC),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppTextStyles.label(color: fgC),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadingBtn extends StatelessWidget {
  final String label;
  const _LoadingBtn({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        color: fg(context).withValues(alpha: 0.5),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 14,
            height: 14,
            child: CircularProgressIndicator(
              color: AppColors.background,
              strokeWidth: 2,
            ),
          ),
          const SizedBox(width: 8),
          Text(label,
              style:
                  AppTextStyles.label(color: AppColors.background)),
        ],
      ),
    );
  }
}

class _BriefTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final int minLines;
  final int maxLines;
  final Color fgC, bdrC;
  final TextInputType? keyboardType;

  const _BriefTextField({
    required this.controller,
    required this.hint,
    required this.minLines,
    required this.maxLines,
    required this.fgC,
    required this.bdrC,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(border: Border.all(color: bdrC, width: 1.5)),
      child: TextField(
        controller: controller,
        minLines: minLines,
        maxLines: maxLines,
        keyboardType: keyboardType,
        style: AppTextStyles.body(color: fgC).copyWith(fontSize: 14),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: AppTextStyles.body(color: mutedColor(context))
              .copyWith(fontSize: 13),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        ),
      ),
    );
  }
}

class _ExampleChip extends StatelessWidget {
  final String text;
  final void Function(String) onTap;
  final Color fgC, bgC, bdrC;
  const _ExampleChip({
    required this.text,
    required this.onTap,
    required this.fgC,
    required this.bgC,
    required this.bdrC,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onTap(text),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          border: Border.all(color: bdrC, width: 1),
          color: bgC,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.add, size: 12, color: mutedColor(context)),
            const SizedBox(width: 4),
            Text(text, style: AppTextStyles.small(color: mutedColor(context))),
          ],
        ),
      ),
    );
  }
}

class _SortChip extends StatelessWidget {
  final String label;
  final String value;
  final bool selected;
  final Color fgC, bgC, bdrC;
  final VoidCallback onTap;
  const _SortChip({
    required this.label,
    required this.value,
    required this.selected,
    required this.fgC,
    required this.bgC,
    required this.bdrC,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? fgC : Colors.transparent,
          border: Border.all(color: selected ? fgC : bdrC, width: 2),
        ),
        child: Text(
          label,
          style: AppTextStyles.label(color: selected ? bgC : fgC),
        ),
      ),
    );
  }
}
