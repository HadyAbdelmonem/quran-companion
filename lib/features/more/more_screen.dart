/// المزيد menu (DS-01 v3): الأذكار / الحفظ والمراجعة / الإعدادات /
/// حول التطبيق والتراخيص, with the privacy line.
library;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/design.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final items = <(IconData, String, String)>[
      (Icons.wb_sunny_outlined, context.s.menuAdhkar, '/more/adhkar'),
      (Icons.school_outlined, context.s.menuMemorization, '/more/memorization'),
      (Icons.menu_book_outlined, context.s.wirdSetupTitle, '/more/wird-setup'),
      (Icons.settings_outlined, context.s.menuSettings, '/more/settings'),
      (Icons.info_outline, context.s.menuAbout, '/more/about'),
    ];
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
          children: [
            ScreenHeading(
              title: context.s.navMore,
              subtitle: context.s.moreSubtitle,
            ),
            for (final (icon, label, route) in items)
              Card(
                child: ListTile(
                  leading: Icon(icon, color: p.primary),
                  title: Text(
                    label,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  trailing: Icon(forwardChevron(context)),
                  onTap: () => context.go(route),
                ),
              ),
            const SizedBox(height: 12),
            Text(
              context.s.privacyLine,
              textAlign: TextAlign.center,
              style: TextStyle(color: p.muted, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
