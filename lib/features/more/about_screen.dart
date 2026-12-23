/// About & licences (DS-01 v3): honest source/licence states.
library;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/design.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final rows = <(String, String)>[
      (context.s.aboutVersion, context.s.aboutVersionValue),
      (context.s.aboutMushafSource, context.s.aboutMushafWaiting),
      (context.s.aboutAudio, context.s.aboutAudioWaiting),
    ];
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(backIcon(context)),
          tooltip: context.s.backToMore,
          onPressed: () => context.go('/more'),
        ),
        title: Text(context.s.menuAbout),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        children: [
          ScreenHeading(
            title: context.s.appNameAr,
            subtitle: context.s.aboutSubtitle,
          ),
          for (final (label, value) in rows)
            Card(
              // Value as subtitle, not trailing (Cycle 1): a long
              // trailing value crashed ListTile layout at 200% text.
              child: ListTile(
                title: Text(label),
                subtitle: Text(value, style: TextStyle(color: p.muted)),
              ),
            ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.s.aboutAudio,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    context.s.aboutAudioBody,
                    style: TextStyle(color: p.text2),
                  ),
                ],
              ),
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.s.aboutLicenses,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    context.s.aboutLicensesBody,
                    style: TextStyle(color: p.text2),
                  ),
                ],
              ),
            ),
          ),
          TextButton(
            onPressed: () => context.go('/more'),
            child: Text(context.s.backToMore),
          ),
        ],
      ),
    );
  }
}
