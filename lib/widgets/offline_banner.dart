import 'package:flutter/material.dart';

class OfflineBanner extends StatefulWidget {
  const OfflineBanner({super.key});

  @override
  State<OfflineBanner> createState() => _OfflineBannerState();
}

class _OfflineBannerState extends State<OfflineBanner> {
  // Web doesn't have reliable connectivity plugins without native code,
  // so we keep it simple: show nothing unless explicitly triggered.
  // On a real app you'd use connectivity_plus package.

  @override
  Widget build(BuildContext context) {
    // Placeholder — always returns empty for now.
    // To enable: add connectivity_plus and listen to connectivity changes.
    return const SizedBox.shrink();
  }
}
