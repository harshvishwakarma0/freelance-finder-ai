import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../app_theme.dart';

class AboutCreatorSection extends StatelessWidget {
  const AboutCreatorSection({super.key});

  static const _skills = {
    'Languages': ['PYTHON', 'TYPESCRIPT', 'JAVASCRIPT', 'SQL', 'PHP'],
    'Frameworks': ['REACT 19', 'NEXT.JS', 'STREAMLIT', 'TAILWIND CSS', 'NODE.JS'],
    'Databases': ['MONGODB', 'FIREBASE', 'SUPABASE', 'MYSQL'],
    'Tools & Cloud': ['GOOGLE GEMINI API', 'VERCEL', 'GIT', 'DOCKER'],
  };

  static const _projects = [
    _Project(
      title: 'ANIMEDO',
      desc: 'Anime streaming platform with watchlist tracking and download capabilities',
      tags: ['REACT', 'NODE.JS', 'MONGODB'],
    ),
    _Project(
      title: 'FREELANCE FINDER AI',
      desc: 'AI-powered freelancer discovery across 15+ platforms with portfolio analysis',
      tags: ['REACT', 'SUPABASE', 'GEMINI API'],
    ),
    _Project(
      title: 'PROMPT CONVERTER',
      desc: 'AI tool for converting and optimizing prompts across different LLM formats',
      tags: ['REACT 19', 'GEMINI API'],
    ),
    _Project(
      title: 'AI YOUTUBE ANALYZER',
      desc: 'Scrapes and analyzes YouTube content using Python and LLM integration',
      tags: ['PYTHON', 'STREAMLIT', 'LLM'],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final isMobile = w < 700;
    final fgC = fg(context);
    final bgC = bg(context);
    final bdrC = borderColor(context);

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
                child: RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    children: [
                      TextSpan(text: 'ABOUT THE ', style: AppTextStyles.h2(color: fgC)),
                      TextSpan(
                        text: 'CREATOR',
                        style: AppTextStyles.h2(color: AppColors.accent),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 48),
              // Profile Card
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: bdrC, width: 2),
                ),
                padding: const EdgeInsets.all(32),
                child: isMobile
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _avatarWidget(fgC, bdrC),
                          const SizedBox(height: 20),
                          _bioWidget(fgC, context),
                        ],
                      )
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _avatarWidget(fgC, bdrC),
                          const SizedBox(width: 32),
                          Expanded(child: _bioWidget(fgC, context)),
                        ],
                      ),
              ),
              const SizedBox(height: 48),
              _SectionLabel(text: 'Technical Skills', fgC: fgC, bdrC: bdrC),
              const SizedBox(height: 24),
              isMobile
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: _skills.entries
                          .map((e) => Padding(
                                padding: const EdgeInsets.only(bottom: 24),
                                child: _SkillGroup(
                                    title: e.key,
                                    skills: e.value,
                                    fgC: fgC,
                                    bdrC: bdrC),
                              ))
                          .toList(),
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: _skills.entries
                          .map((e) => Expanded(
                                child: _SkillGroup(
                                    title: e.key,
                                    skills: e.value,
                                    fgC: fgC,
                                    bdrC: bdrC),
                              ))
                          .toList(),
                    ),
              const SizedBox(height: 48),
              _SectionLabel(text: 'Featured Projects', fgC: fgC, bdrC: bdrC),
              const SizedBox(height: 24),
              _projectsGrid(isMobile),
            ],
          ),
        ),
      ),
    );
  }

  Widget _avatarWidget(Color fgC, Color bdrC) {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        border: Border.all(color: bdrC, width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        'assets/images/creator_profile.jpg',
        fit: BoxFit.cover,
      ),
    );
  }

  Widget _bioWidget(Color fgC, BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Harsh Vishwakarma',
          style: GoogleFonts.inter(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
            color: fgC,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'BSC IT STUDENT | SOFTWARE ENGINEER',
          style: AppTextStyles.label(color: mutedColor(context)),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Icon(Icons.location_on_outlined, size: 14, color: mutedColor(context)),
            const SizedBox(width: 4),
            Text('Mumbai, Maharashtra',
                style: AppTextStyles.body(color: mutedColor(context))),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          'Detail-oriented developer with a focus on AI-driven web applications. Expertise in React 19, Next.js, Python, and integrating LLMs like Google Gemini API. Passionate about building tools that solve real problems.',
          style: AppTextStyles.body(color: fgC),
        ),
      ],
    );
  }

  Widget _projectsGrid(bool isMobile) {
    if (isMobile) {
      return Column(
        children: _projects
            .asMap()
            .entries
            .map((e) => Transform.translate(
                  offset: Offset(0, e.key > 0 ? -2.0 : 0),
                  child: _ProjectCard(project: e.value),
                ))
            .toList(),
      );
    }
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _ProjectCard(project: _projects[0])),
            Expanded(
              child: Transform.translate(
                offset: const Offset(-2, 0),
                child: _ProjectCard(project: _projects[1]),
              ),
            ),
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Transform.translate(
                offset: const Offset(0, -2),
                child: _ProjectCard(project: _projects[2]),
              ),
            ),
            Expanded(
              child: Transform.translate(
                offset: const Offset(-2, -2),
                child: _ProjectCard(project: _projects[3]),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Project {
  final String title;
  final String desc;
  final List<String> tags;
  const _Project({required this.title, required this.desc, required this.tags});
}

class _SectionLabel extends StatelessWidget {
  final String text;
  final Color fgC, bdrC;
  const _SectionLabel(
      {required this.text, required this.fgC, required this.bdrC});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: bdrC, width: 2)),
      ),
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(text.toUpperCase(), style: AppTextStyles.h3(color: fgC)),
    );
  }
}

class _SkillGroup extends StatelessWidget {
  final String title;
  final List<String> skills;
  final Color fgC, bdrC;
  const _SkillGroup(
      {required this.title,
      required this.skills,
      required this.fgC,
      required this.bdrC});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title.toUpperCase(),
            style: AppTextStyles.label(color: mutedColor(context))),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: skills
              .map((s) => Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: bdrC, width: 2),
                    ),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 6),
                    child: Text(
                      s,
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                        color: fgC,
                      ),
                    ),
                  ))
              .toList(),
        ),
      ],
    );
  }
}

class _ProjectCard extends StatefulWidget {
  final _Project project;
  const _ProjectCard({required this.project});

  @override
  State<_ProjectCard> createState() => _ProjectCardState();
}

class _ProjectCardState extends State<_ProjectCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final fgC = fg(context);
    final bgC = bg(context);
    final bdrC = borderColor(context);
    final cardC = cardColor(context);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          color: _hovered ? cardC : bgC,
          border: Border.all(color: bdrC, width: 2),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.project.title,
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                    color: fgC,
                  ),
                ),
                Icon(Icons.open_in_new, size: 18, color: fgC),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              widget.project.desc,
              style: AppTextStyles.body(color: mutedColor(context))
                  .copyWith(fontSize: 13),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: widget.project.tags
                  .map((t) => Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: bdrC, width: 1),
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        child: Text(
                          t,
                          style: GoogleFonts.inter(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1,
                            color: mutedColor(context),
                          ),
                        ),
                      ))
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}
