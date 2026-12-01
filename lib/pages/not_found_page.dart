import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../app_theme.dart';

class NotFoundPage extends StatelessWidget {
  const NotFoundPage({super.key});

  @override
  Widget build(BuildContext context) {
    final fgC = fg(context);
    final bgC = bg(context);
    return Scaffold(
      backgroundColor: bgC,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('404', style: AppTextStyles.h1(color: fgC)),
            const SizedBox(height: 16),
            Text('PAGE NOT FOUND',
                style: AppTextStyles.label(color: mutedColor(context))),
            const SizedBox(height: 32),
            GestureDetector(
              onTap: () => context.go('/'),
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 32, vertical: 16),
                decoration: BoxDecoration(
                  color: fgC,
                  border: Border.all(color: fgC, width: 2),
                ),
                child: Text(
                  'GO HOME',
                  style: AppTextStyles.label(color: bgC),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
