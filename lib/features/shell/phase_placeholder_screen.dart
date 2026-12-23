/// Honest phase placeholder: states which phase delivers the real
/// feature (adhkar Phase 6, memorization Phase 5, audio Phase 3,
/// recitation Phase 4). No fake content or counters.
library;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/design.dart';

class PhasePlaceholderScreen extends StatelessWidget {
  const PhasePlaceholderScreen({
    super.key,
    required this.title,
    required this.phaseLabel,
    required this.description,
    this.backRoute,
    this.backLabel,
  });

  final String title;
  final String phaseLabel;
  final String description;
  final String? backRoute;
  final String? backLabel;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Scaffold(
      appBar: backRoute == null
          ? null
          : AppBar(
              leading: IconButton(
                icon: Icon(backIcon(context)),
                tooltip: backLabel,
                onPressed: () => context.go(backRoute!),
              ),
              title: Text(title),
            ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
          children: [
            ScreenHeading(title: title, subtitle: phaseLabel),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(description),
                    const SizedBox(height: 12),
                    Text(
                      context.s.comingInPhase,
                      style: TextStyle(color: p.muted, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
