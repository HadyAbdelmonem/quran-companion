/// Shared DS-01 v3 design pieces: gilt medallion numbers, calm beige
/// .well card, segmented tabs, honest blocked-content card.
library;

import 'package:material_ui/material_ui.dart';

import '../localization/strings.dart';
import '../theme/app_theme.dart';

/// Diamond medallion with a number (v3 .medallion: 36px, gilt border,
/// rotated square, upright number).
class Medallion extends StatelessWidget {
  const Medallion({super.key, required this.number, this.size = 36});
  final int number;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      width: size,
      height: size,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      alignment: Alignment.center,
      child: Transform.rotate(
        angle: 0.7853981633974483, // 45 degrees
        child: Container(
          width: size * 0.78,
          height: size * 0.78,
          decoration: BoxDecoration(
            color: p.surface,
            border: Border.all(color: p.gilt),
            borderRadius: BorderRadius.circular(8),
          ),
          alignment: Alignment.center,
          child: Transform.rotate(
            angle: -0.7853981633974483,
            child: Text(
              arabicDigits(number),
              style: TextStyle(
                color: p.primary,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Calm beige well card (v3 .well) — the wird card stays this colour
/// by owner decision, in light and (dark paper-3) dark mode.
class WellCard extends StatelessWidget {
  const WellCard({super.key, required this.child, this.padding});
  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.palette.well,
        borderRadius: BorderRadius.circular(12),
      ),
      child: child,
    );
  }
}

/// Segmented control (v3 .seg): paper-3 track, selected paper-2 pill.
class SegmentedTabs extends StatelessWidget {
  const SegmentedTabs({
    super.key,
    required this.labels,
    required this.selected,
    required this.onSelected,
  });
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.all(4),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: p.well,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              // T-07: screen readers announce the selected choice.
              child: Semantics(
                button: true,
                selected: i == selected,
                label: labels[i],
                child: Material(
                  color: i == selected ? p.surface : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => onSelected(i),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 48),
                      alignment: Alignment.center,
                      // T-04: labels wrap to two lines at large
                      // text scales; scaling is never capped.
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 6,
                        ),
                        child: Text(
                          labels[i],
                          textAlign: TextAlign.center,
                          softWrap: true,
                          style: TextStyle(
                            fontSize: 15,
                            color: i == selected ? p.primary : p.text2,
                            fontWeight: i == selected
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Honest blocked-content state (CT-02): explanation + owner action,
/// no fake ayahs anywhere.
class ContentWaitingCard extends StatelessWidget {
  const ContentWaitingCard({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.hourglass_empty, color: p.giltDeep),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    context.s.contentWaitingTitle,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: p.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(context.s.contentWaitingBody),
            const SizedBox(height: 8),
            Text(
              context.s.contentWaitingAction,
              style: TextStyle(color: p.muted, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}

/// Screen heading like v3: title + muted subtitle.
class ScreenHeading extends StatelessWidget {
  const ScreenHeading({super.key, required this.title, this.subtitle});
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 28,
              height: 1.35,
              fontWeight: FontWeight.w600,
              color: p.primary,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(subtitle!, style: TextStyle(color: p.text2)),
          ],
        ],
      ),
    );
  }
}

/// Loading/error/offline states (T-36): local-data error with retry.
/// The app is offline-first; this is a storage error, never a
/// network spinner pretending content needs a connection.
class LoadErrorCard extends StatelessWidget {
  const LoadErrorCard({super.key, required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.error_outline, color: p.error),
                const SizedBox(width: 8),
                Expanded(child: Text(context.s.loadError)),
              ],
            ),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: onRetry, child: Text(context.s.retry)),
          ],
        ),
      ),
    );
  }
}

/// Direction-aware navigation icons (UI-01): forward points left
/// in RTL and right in LTR; back is the opposite. Never hard-code
/// chevron_left/arrow_forward in screens.
IconData forwardChevron(BuildContext context) =>
    Directionality.of(context) == TextDirection.rtl
    ? Icons.chevron_left
    : Icons.chevron_right;

IconData backIcon(BuildContext context) =>
    Directionality.of(context) == TextDirection.rtl
    ? Icons.arrow_forward
    : Icons.arrow_back;

/// Empty state (T-36): calm, honest, with an optional action.
class EmptyStateCard extends StatelessWidget {
  const EmptyStateCard({
    super.key,
    required this.icon,
    required this.title,
    this.body,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String? body;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: p.giltDeep, size: 32),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
            ),
            if (body != null) ...[
              const SizedBox(height: 8),
              Text(body!, style: TextStyle(color: p.text2)),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 12),
              OutlinedButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}

/// Offline note (T-36): reading/memorization/adhkar work offline;
/// only downloads need a connection.
class OfflineNote extends StatelessWidget {
  const OfflineNote({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      children: [
        Icon(Icons.cloud_off_outlined, size: 18, color: p.muted),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            context.tr(
              'القراءة والحفظ والأذكار تعمل دون اتصال. التنزيلات فقط تحتاج إنترنت',
              'Reading, memorization and adhkar work offline. Only downloads need internet',
            ),
            style: TextStyle(color: p.muted, fontSize: 13),
          ),
        ),
      ],
    );
  }
}
