import 'package:flutter/material.dart';
import '../widgets/navigation_bar.dart';
import '../sections/hero_section.dart';
import '../sections/how_it_works.dart';
import '../sections/ai_features.dart';
import '../sections/about_creator.dart';
import '../sections/connect_section.dart';
import '../sections/footer.dart';

class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  final _scrollController = ScrollController();
  final _featuresKey = GlobalKey();
  final _howItWorksKey = GlobalKey();
  final _aboutKey = GlobalKey();

  void _scrollTo(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeInOut,
      alignment: 0.0,
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          CustomScrollView(
            controller: _scrollController,
            slivers: [
              SliverToBoxAdapter(
                child: HeroSection(
                  onHowItWorksTap: () => _scrollTo(_howItWorksKey),
                ),
              ),
              SliverToBoxAdapter(
                child: HowItWorksSection(key: _howItWorksKey),
              ),
              SliverToBoxAdapter(
                child: AiFeaturesSection(key: _featuresKey),
              ),
              SliverToBoxAdapter(
                child: AboutCreatorSection(key: _aboutKey),
              ),
              const SliverToBoxAdapter(child: ConnectSection()),
              const SliverToBoxAdapter(child: FooterSection()),
            ],
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: AppNavigationBar(
                forceDark: true,
                onFeaturesTap: () => _scrollTo(_featuresKey),
                onHowItWorksTap: () => _scrollTo(_howItWorksKey),
                onAboutTap: () => _scrollTo(_aboutKey),
              ),
          ),
        ],
      ),
    );
  }
}
