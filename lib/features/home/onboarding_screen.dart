/// First-run onboarding (DS-01 T-35, §13.3 screen 1): privacy and
/// offline use, shown once, no navigation bar (T-45 spirit: the
/// splash/onboarding never carries the shell chrome).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/providers.dart';
import '../../core/localization/strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/design.dart';

class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
          children: [
            Icon(Icons.menu_book_outlined, size: 52, color: p.primary),
            const SizedBox(height: 16),
            Text(
              context.s.onboardingTitle,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w600,
                color: p.primary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              context.s.onboardingBody,
              style: TextStyle(fontSize: 17, height: 1.7),
            ),
            const SizedBox(height: 16),
            // Language choice on first run (D-08: Arabic default).
            SegmentedTabs(
              labels: [context.s.languageArabic, context.s.languageEnglish],
              selected: context.isEnglish ? 1 : 0,
              onSelected: (i) => ref
                  .read(settingsProvider.notifier)
                  .setLanguage(i == 0 ? 'ar' : 'en'),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () =>
                  ref.read(settingsProvider.notifier).setOnboardingSeen(),
              child: Text(context.s.onboardingStart),
            ),
            const OfflineNote(),
          ],
        ),
      ),
    );
  }
}
