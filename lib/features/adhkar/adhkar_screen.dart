/// Adhkar categories, favorites, history and counter (Phase 6,
/// §11, DS-01 v4 adhkar screen).
///
/// Content is licensing-gated (D-05/D-16): until an owner-approved
/// Qur'anic seed AND the licensed Mushaf content exist, categories
/// show clearly labelled placeholder slots with no dhikr text,
/// counts or sources typed from memory. When seeded items exist,
/// their text resolves from the `ayahs` table and every item
/// shows its type and source reference (AD-02).
///
/// Counter: stops at the repeat target (AD-01), persists per item
/// per local date (D-12), manual reset asks first and offers undo,
/// a new date starts at zero (checked on resume), completion goes
/// to history, and the count is announced to screen readers.
library;

import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/app_database.dart';
import '../../core/database/providers.dart';
import '../../core/dates/hijri.dart' show numericDate;
import '../../core/localization/strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/design.dart';
import '../wird/wird_logic.dart';
import 'adhkar.dart';

String _num(BuildContext context, int value) =>
    context.isEnglish ? '$value' : arabicDigits(value);

class _AdhkarHomeData {
  const _AdhkarHomeData({
    required this.seededCount,
    required this.favorites,
    required this.history,
  });
  final int seededCount;
  final List<AdhkarData> favorites;
  final List<AdhkarHistoryData> history;
}

final _adhkarHomeProvider = FutureProvider<_AdhkarHomeData>((ref) async {
  ref.watch(dataRevisionProvider);
  final repo = AdhkarRepository(ref.read(appDatabaseProvider));
  return _AdhkarHomeData(
    seededCount: await repo.seededItemCount(),
    favorites: await repo.favoriteItems(),
    history: await repo.history(limit: 10),
  );
});

class AdhkarScreen extends ConsumerWidget {
  const AdhkarScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final data = ref.watch(_adhkarHomeProvider);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(backIcon(context)),
          tooltip: context.s.backToMore,
          onPressed: () => context.go('/more'),
        ),
        title: Text(context.s.menuAdhkar),
      ),
      body: data.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Padding(
          padding: const EdgeInsets.all(16),
          child: LoadErrorCard(
            onRetry: () => ref.invalidate(_adhkarHomeProvider),
          ),
        ),
        data: (d) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          children: [
            if (d.seededCount == 0)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.hourglass_empty, color: p.giltDeep),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              context.s.adhkarPendingTitle,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        context.s.adhkarPendingBody,
                        style: TextStyle(color: p.text2),
                      ),
                    ],
                  ),
                ),
              ),
            for (var i = 0; i < adhkarCategories.length; i++)
              Card(
                child: ListTile(
                  leading: Icon(switch (adhkarCategories[i].id) {
                    'morning' => Icons.wb_sunny_outlined,
                    'evening' => Icons.nightlight_outlined,
                    'sleep' => Icons.bedtime_outlined,
                    'after_prayer' => Icons.schedule_outlined,
                    'after_fajr_maghrib' => Icons.wb_twilight_outlined,
                    _ => Icons.favorite_outline,
                  }, color: p.primary),
                  title: Text(
                    adhkarCategories[i].title(english: context.isEnglish),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: d.seededCount == 0
                      ? Text(context.s.adhkarPendingTitle)
                      : null,
                  trailing: Icon(forwardChevron(context)),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => AdhkarCategoryScreen(categoryIndex: i),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 16),
            Text(
              context.tr('المفضلة', 'Favorites'),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            if (d.favorites.isEmpty)
              EmptyStateCard(
                icon: Icons.favorite_border,
                title: context.tr('لا مفضلة بعد', 'No favorites yet'),
                body: context.tr(
                  'علّم أي ذكر بالقلب وسيظهر هنا للوصول السريع.',
                  'Mark any dhikr with the heart and it will appear here for quick access.',
                ),
              )
            else
              for (final item in d.favorites)
                Card(
                  child: ListTile(
                    leading: Icon(Icons.favorite, color: p.giltDeep),
                    title: Text(
                      adhkarCategories
                          .firstWhere(
                            (c) => c.id == item.category,
                            orElse: () => adhkarCategories.last,
                          )
                          .title(english: context.isEnglish),
                    ),
                    subtitle: Text(
                      '${adhkarTypeLabel(item.itemType, english: context.isEnglish)} • ${item.sourceReference}',
                    ),
                    trailing: Icon(forwardChevron(context)),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => AdhkarCategoryScreen(
                          categoryIndex: adhkarCategories.indexWhere(
                            (c) => c.id == item.category,
                          ),
                          initialDhikrId: item.id,
                        ),
                      ),
                    ),
                  ),
                ),
            const SizedBox(height: 16),
            Text(
              context.tr('سجل الإتمام', 'Completion history'),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            if (d.history.isEmpty)
              Text(
                context.tr(
                  'لا إتمام مسجل بعد. أكمل عدّاد ذكر وسيظهر هنا.',
                  'No completions recorded yet. Complete a dhikr counter and it will appear here.',
                ),
                style: TextStyle(color: p.text2),
              )
            else
              for (final entry in d.history)
                Card(
                  child: ListTile(
                    leading: Icon(Icons.check_circle_outline, color: p.primary),
                    title: Text(
                      context.isEnglish
                          ? 'Completed ${_num(context, entry.count)} repetitions'
                          : 'اكتمل ${arabicDigits(entry.count)} مرة',
                    ),
                    subtitle: Text(
                      numericDate(
                        entry.completedAt,
                        english: context.isEnglish,
                      ),
                    ),
                  ),
                ),
            const SizedBox(height: 16),
            const OfflineNote(),
          ],
        ),
      ),
    );
  }
}

class AdhkarCategoryScreen extends ConsumerStatefulWidget {
  const AdhkarCategoryScreen({
    super.key,
    required this.categoryIndex,
    this.initialDhikrId,
  });
  final int categoryIndex;
  final int? initialDhikrId;

  @override
  ConsumerState<AdhkarCategoryScreen> createState() =>
      _AdhkarCategoryScreenState();
}

class _AdhkarCategoryScreenState extends ConsumerState<AdhkarCategoryScreen>
    with WidgetsBindingObserver {
  int _slot = 0;
  List<AdhkarData> _items = const [];
  DhikrCounter _counter = DhikrCounter(target: adhkarPlaceholderTarget);
  Set<int> _favorites = {};
  String? _itemText;
  (int, int, int)? _reference;
  bool _loaded = false;
  bool _loadFailed = false;
  String _loadedDate = '';

  bool get _hasRealItems => _items.isNotEmpty;
  int get _slotCount => _hasRealItems ? _items.length : adhkarPlaceholderSlots;
  AdhkarData? get _item => _hasRealItems ? _items[_slot] : null;
  int get _dhikrId =>
      _item?.id ?? placeholderDhikrId(widget.categoryIndex, _slot);
  int get _target => _item?.repeatCount ?? adhkarPlaceholderTarget;
  String get _today => localDateKey(DateTime.now());

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Date rollover (D-12): returning to the app on a new local
  /// date reloads today's counter (zero for the new date).
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _loadedDate != _today) {
      _load();
    }
  }

  Future<void> _load() async {
    try {
      final repo = AdhkarRepository(ref.read(appDatabaseProvider));
      final category = adhkarCategories[widget.categoryIndex];
      _items = await repo.itemsInCategory(category.id);
      if (widget.initialDhikrId != null && _hasRealItems) {
        final index = _items.indexWhere((i) => i.id == widget.initialDhikrId);
        if (index >= 0) _slot = index;
      }
      _slot = _slot.clamp(0, _slotCount - 1);
      final count = await repo.countOn(_dhikrId, _today);
      final favorites = await repo.favoriteIds();
      final item = _item;
      final text = item == null ? null : await repo.quranicText(item);
      final reference = item == null ? null : await repo.referenceOf(item);
      if (!mounted) return;
      setState(() {
        _counter = DhikrCounter(target: _target, initial: count);
        _favorites = favorites;
        _itemText = text;
        _reference = reference;
        _loadedDate = _today;
        _loaded = true;
        _loadFailed = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loaded = true;
        _loadFailed = true;
      });
    }
  }

  Future<void> _goToSlot(int slot) async {
    setState(() {
      _slot = slot.clamp(0, _slotCount - 1);
      _loaded = false;
    });
    await _load();
  }

  Future<void> _tap() async {
    if (_loadedDate != _today) {
      // Midnight passed while counting: start the new date at 0.
      await _load();
      return;
    }
    final newlyComplete = _counter.tap();
    setState(() {});
    final repo = AdhkarRepository(ref.read(appDatabaseProvider));
    await repo.saveCount(_dhikrId, _today, _counter.count);
    if (newlyComplete) {
      await repo.recordCompletion(_dhikrId, _counter.count);
      ref.bumpData();
      final settings = ref.read(settingsProvider).value;
      if (settings?.vibrationEnabled ?? true) {
        await HapticFeedback.mediumImpact();
      }
    }
  }

  /// Manual reset (D-12, v4 «تصفير»): confirm first when there is
  /// progress to lose, then offer undo with the exact old count.
  Future<void> _reset() async {
    if (_counter.count == 0) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.s.adhkarCounterReset),
        content: SingleChildScrollView(
          child: Text(
            context.isEnglish
                ? 'Reset today\'s count from ${_counter.count} to 0? Past completions stay in history.'
                : 'تصفير عدّاد اليوم من ${arabicDigits(_counter.count)} إلى صفر؟ الإتمام السابق يفضل في السجل.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(context.s.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(context.s.adhkarCounterReset),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final repo = AdhkarRepository(ref.read(appDatabaseProvider));
    final previous = await repo.resetCount(_dhikrId, _today);
    if (!mounted) return;
    setState(() => _counter.reset());
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.tr('اتصفّر العدّاد', 'Counter reset')),
        action: SnackBarAction(
          label: context.tr('تراجع', 'Undo'),
          onPressed: () async {
            await repo.restoreCount(_dhikrId, _today, previous);
            if (!mounted) return;
            setState(
              () => _counter = DhikrCounter(target: _target, initial: previous),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final category = adhkarCategories[widget.categoryIndex];
    final isFavorite = _favorites.contains(_dhikrId);
    final item = _item;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(backIcon(context)),
          tooltip: context.tr('رجوع للأقسام', 'Back to categories'),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(category.title(english: context.isEnglish)),
        actions: [
          IconButton(
            tooltip: isFavorite
                ? context.tr(
                    'إزالة هذا الذكر من المفضلة',
                    'Remove this dhikr from favorites',
                  )
                : context.tr(
                    'إضافة هذا الذكر إلى المفضلة',
                    'Add this dhikr to favorites',
                  ),
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? p.giltDeep : null,
            ),
            onPressed: () async {
              final repo = AdhkarRepository(ref.read(appDatabaseProvider));
              final nowFavorite = await repo.toggleFavorite(_dhikrId);
              ref.bumpData();
              if (!mounted) return;
              setState(() {
                if (nowFavorite) {
                  _favorites.add(_dhikrId);
                } else {
                  _favorites.remove(_dhikrId);
                }
              });
            },
          ),
        ],
      ),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : _loadFailed
          ? Padding(
              padding: const EdgeInsets.all(16),
              child: LoadErrorCard(onRetry: _load),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              children: [
                if (!_hasRealItems)
                  Text(
                    context.s.adhkarPendingBody,
                    style: TextStyle(color: p.muted, fontSize: 13),
                  ),
                const SizedBox(height: 16),
                // T-29 position + type/source metadata.
                Text(
                  context.isEnglish
                      ? 'Dhikr ${_slot + 1} of $_slotCount'
                      : 'الذكر ${arabicDigits(_slot + 1)} من ${arabicDigits(_slotCount)}',
                  style: TextStyle(color: p.muted),
                ),
                const SizedBox(height: 8),
                WellCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _itemText ?? context.s.adhkarPlaceholderItem,
                        // A Qur'anic dhikr is Qur'an text: it is drawn with
                        // the same Mushaf face and line spacing as the
                        // reader (D-02), because its Uthmanic marks only
                        // render correctly there. Other dhikr text stays on
                        // the interface font.
                        style: TextStyle(
                          fontFamily: (item?.itemType ?? 'quranic') == 'quranic'
                              ? 'KFGQPC Hafs Uthmanic Script'
                              : null,
                          fontSize: 22,
                          height: 1.9,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        item == null
                            ? context.s.adhkarTypePending
                            : '${context.tr('النوع', 'Type')}: '
                                  '${adhkarTypeLabel(item.itemType, english: context.isEnglish)}'
                                  '${_reference == null ? '' : ' • ${_reference!.$1}:${_reference!.$2}–${_reference!.$3}'}',
                        style: TextStyle(color: p.text2, fontSize: 13),
                      ),
                      Text(
                        item == null
                            ? context.s.adhkarSourcePending
                            : '${context.tr('المصدر', 'Source')}: ${item.sourceReference}',
                        style: TextStyle(color: p.text2, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  context.tr(
                    'اضغط الدائرة للعدّ، واهتزاز خفيف عند بلوغ الهدف',
                    'Tap the circle to count; a gentle vibration at the target',
                  ),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: p.text2),
                ),
                const SizedBox(height: 16),
                Center(
                  // Screen readers announce the count (T-07); the
                  // counter stops at the target (AD-01).
                  child: Semantics(
                    button: true,
                    liveRegion: true,
                    label: context.isEnglish
                        ? '${context.s.adhkarCountTap}: ${_counter.count} of ${_counter.target}'
                              '${_counter.isComplete ? ', count complete' : ''}'
                        : '${context.s.adhkarCountTap}: '
                              '${arabicDigits(_counter.count)} من '
                              '${arabicDigits(_counter.target)}'
                              '${_counter.isComplete ? '، اكتمل العدد' : ''}',
                    child: InkWell(
                      onTap: _tap,
                      customBorder: const CircleBorder(),
                      child: Container(
                        width: 180,
                        height: 180,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: p.well,
                          border: Border.all(
                            color: _counter.isComplete ? p.primary : p.gilt,
                            width: 3,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _num(context, _counter.count),
                              style: TextStyle(
                                fontSize: 48,
                                fontWeight: FontWeight.w600,
                                color: p.primary,
                              ),
                            ),
                            Text(
                              context.isEnglish
                                  ? 'of ${_counter.target}'
                                  : 'من ${arabicDigits(_counter.target)}',
                              style: TextStyle(color: p.text2),
                            ),
                            if (_counter.isComplete)
                              Icon(Icons.check_circle, color: p.primary),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    OutlinedButton.icon(
                      icon: const Icon(Icons.restart_alt),
                      label: Text(context.tr('تصفير', 'Reset')),
                      onPressed: _counter.count == 0 ? null : _reset,
                    ),
                    OutlinedButton(
                      onPressed: _slot > 0 ? () => _goToSlot(_slot - 1) : null,
                      child: Text(context.tr('الذكر السابق', 'Previous dhikr')),
                    ),
                    OutlinedButton(
                      onPressed: _slot < _slotCount - 1
                          ? () => _goToSlot(_slot + 1)
                          : null,
                      child: Text(context.tr('الذكر التالي', 'Next dhikr')),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  context.tr(
                    'يمكن إيقاف الاهتزاز من الإعدادات',
                    'Vibration can be turned off in Settings',
                  ),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: p.muted, fontSize: 13),
                ),
              ],
            ),
    );
  }
}
