/// Daily wird, streak, khatma and ayah-of-the-day math (spec §37).
///
/// Pure functions over local dates (`YYYY-MM-DD`) and reading history,
/// unit-tested across month/year/DST boundaries (WI-01/WI-02/WI-05).
/// Motivation is gentle: no shaming, no loss-framed copy (§37).
library;

/// Local calendar date key `YYYY-MM-DD` for [date] in device time.
String localDateKey(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

/// Strict `YYYY-MM-DD` validity (Cycle 2): corrupt stored keys
/// (e.g. `2026-02-30`, which [DateTime.utc] would silently roll
/// into March) are rejected instead of crashing streak/khatma math.
bool isValidDateKey(String key) {
  final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(key);
  if (match == null) return false;
  final y = int.parse(match.group(1)!);
  final m = int.parse(match.group(2)!);
  final d = int.parse(match.group(3)!);
  if (m < 1 || m > 12 || d < 1 || d > 31) return false;
  final parsed = DateTime.utc(y, m, d);
  return parsed.year == y && parsed.month == m && parsed.day == d;
}

DateTime _parseKey(String key) {
  final parts = key.split('-').map(int.parse).toList();
  // Date-only arithmetic in UTC: immune to DST shifts, so consecutive
  // local calendar days always differ by exactly one day.
  return DateTime.utc(parts[0], parts[1], parts[2]);
}

/// Whole calendar days from [a] to [b] (b - a), DST-immune.
int daysBetweenKeys(String a, String b) =>
    _parseKey(b).difference(_parseKey(a)).inDays;

String addDaysToKey(String key, int days) {
  final d = _parseKey(key).add(Duration(days: days));
  return localDateKey(d);
}

/// Day of year (1-based) for a local date key.
int dayOfYearKey(String key) {
  final d = _parseKey(key);
  return d.difference(DateTime.utc(d.year)).inDays + 1;
}

enum WirdUnit { pages, ayahs }

/// Dwell counting (§37.1, WI-01): a page counts only after it has
/// been open for at least [minDwell] (default 3s); quick flipping
/// never completes the wird. The same page counts once per local day
/// toward pages/ayahs; seconds still accumulate honestly.
class DwellTracker {
  DwellTracker({
    this.minDwell = const Duration(seconds: 3),
    this.maxSegmentDwell = const Duration(hours: 1),
    this.maxPollGap = const Duration(seconds: 30),
  });

  final Duration minDwell;

  /// Backstop cap for one continuous page segment (Cycle 2): if the
  /// app is suspended overnight and no lifecycle event is delivered,
  /// wall-clock dwell must not inflate `seconds_read` by hours. One
  /// hour on a single page is already generous; the page itself is
  /// credited after [minDwell] regardless.
  final Duration maxSegmentDwell;

  /// The reader polls every 500ms. A poll gap beyond this means the
  /// timer was frozen (app suspended): only the time up to the last
  /// poll counts, and the open page starts a fresh segment.
  final Duration maxPollGap;

  int? _currentPage;
  DateTime? _enteredAt;
  DateTime? _lastPollAt;
  bool _creditedCurrent = false;
  bool _suspended = false;
  ({int page, Duration dwell, bool credited})? _pendingSegment;

  /// Pages credited today (deduplicated per local date by caller
  /// resetting with [startNewDay] or constructing per day).
  final Set<int> creditedPages = {};
  int secondsRead = 0;

  int? get currentPage => _currentPage;
  bool get isSuspended => _suspended;

  /// Segment banked by a poll-gap detection, for the caller to
  /// persist exactly once (Cycle 2).
  ({int page, Duration dwell, bool credited})? takePendingSegment() {
    final segment = _pendingSegment;
    _pendingSegment = null;
    return segment;
  }

  /// Open [page] at [now]. Returns the page that just left, with its
  /// dwell, so the caller can persist seconds honestly.
  ({int page, Duration dwell, bool credited})? openPage(
    int page,
    DateTime now,
  ) {
    final left = _suspended ? null : _leave(now);
    _currentPage = page;
    _enteredAt = _suspended ? null : now;
    _lastPollAt = now;
    _creditedCurrent = creditedPages.contains(page);
    return left;
  }

  /// Check whether the current page has met the dwell threshold by
  /// [now]; credits it (once per day) and returns true when newly
  /// credited. A frozen-timer gap (suspension without a lifecycle
  /// event) banks the segment up to the last poll into
  /// [takePendingSegment] and restarts the segment at [now], so
  /// suspended hours never count as reading (Cycle 2).
  bool poll(DateTime now) {
    if (_suspended || _currentPage == null || _enteredAt == null) {
      return false;
    }
    final lastPoll = _lastPollAt;
    if (lastPoll != null && now.difference(lastPoll) > maxPollGap) {
      _pendingSegment = _leave(lastPoll);
      _enteredAt = now;
      _lastPollAt = now;
      _creditedCurrent = creditedPages.contains(_currentPage!);
      return false;
    }
    _lastPollAt = now;
    if (_creditedCurrent) return false;
    if (now.difference(_enteredAt!) >= minDwell) {
      creditedPages.add(_currentPage!);
      _creditedCurrent = true;
      return true;
    }
    return false;
  }

  /// App going to background (Cycle 2): finalize the open segment
  /// now so suspended time is never counted. Returns the segment
  /// for the caller to persist; [close] afterwards returns null.
  ({int page, Duration dwell, bool credited})? suspend(DateTime now) {
    if (_suspended) return null;
    _suspended = true;
    final left = _leave(now);
    _enteredAt = null;
    return left;
  }

  /// App back in foreground: the open page starts a fresh segment
  /// and must dwell again if it was not already credited today.
  void resume(DateTime now) {
    if (!_suspended) return;
    _suspended = false;
    if (_currentPage != null) {
      _enteredAt = now;
      _lastPollAt = now;
      _creditedCurrent = creditedPages.contains(_currentPage!);
    }
  }

  /// Leave the reader at [now]; final dwell/credit for the last page.
  ({int page, Duration dwell, bool credited})? close(DateTime now) {
    final left = _suspended ? null : _leave(now);
    _currentPage = null;
    _enteredAt = null;
    _suspended = false;
    return left;
  }

  ({int page, Duration dwell, bool credited})? _leave(DateTime now) {
    if (_currentPage == null || _enteredAt == null) return null;
    // Clock moved backwards: never subtract read seconds (Cycle 1).
    // Segment cap (Cycle 2): never credit suspended hours.
    final raw = now.difference(_enteredAt!);
    var dwell = raw.isNegative ? Duration.zero : raw;
    if (dwell > maxSegmentDwell) dwell = maxSegmentDwell;
    secondsRead += dwell.inSeconds;
    var credited = false;
    if (!_creditedCurrent && dwell >= minDwell) {
      creditedPages.add(_currentPage!);
      credited = true;
    }
    return (page: _currentPage!, dwell: dwell, credited: credited);
  }

  /// New local day while the reader stays open (Cycle 1): credited
  /// pages reset AND the open page must dwell again today — it is
  /// not instantly credited from yesterday's entry time. The caller
  /// persists yesterday's segment first (see reader rollover).
  void startNewDay({DateTime? now}) {
    creditedPages.clear();
    secondsRead = 0;
    _creditedCurrent = false;
    if (_currentPage != null && !_suspended) {
      _enteredAt = now ?? DateTime.now();
      _lastPollAt = _enteredAt;
    }
  }
}

/// Wird progress for one day (§37.1). In ayah unit, credited pages
/// credit their mapped ayahs, deduplicated per page per day (the
/// caller supplies the page→ayah-count mapping from content tables).
({int done, int target, bool completed}) wirdProgress({
  required WirdUnit unit,
  required int target,
  required Set<int> creditedPages,
  required Map<int, int> ayahsPerPage,
}) {
  final done = unit == WirdUnit.pages
      ? creditedPages.length
      : creditedPages.fold(0, (sum, p) => sum + (ayahsPerPage[p] ?? 0));
  return (done: done, target: target, completed: target > 0 && done >= target);
}

/// Streak math (§37.3, WI-02) over local date keys of qualifying days
/// (wird met, or any reading, per user setting — caller filters).
/// Missing a day resets current to zero; longest is kept. A streak
/// ending yesterday is still current today (day not over yet).
({int current, int longest, int totalDays}) streakMath(
  Iterable<String> qualifyingDays,
  String todayKey,
) {
  // Corrupt stored keys are ignored, never crash the streak (Cycle 2).
  final days = qualifyingDays.where(isValidDateKey).toSet().toList()..sort();
  if (days.isEmpty) return (current: 0, longest: 0, totalDays: 0);
  var longest = 1;
  var run = 1;
  for (var i = 1; i < days.length; i++) {
    run = daysBetweenKeys(days[i - 1], days[i]) == 1 ? run + 1 : 1;
    if (run > longest) longest = run;
  }
  final last = days.last;
  final gap = daysBetweenKeys(last, todayKey);
  var current = 0;
  if (gap == 0 || gap == 1) {
    current = 1;
    for (var i = days.length - 1; i > 0; i--) {
      if (daysBetweenKeys(days[i - 1], days[i]) == 1) {
        current++;
      } else {
        break;
      }
    }
  }
  return (current: current, longest: longest, totalDays: days.length);
}

/// Khatma plan math (§37.2). 604 pages is the plan basis (D-01);
/// a plan starting at [startPage] covers startPage..604, so its
/// total is `604 - startPage + 1`. Paused days are excluded from
/// expected/projected math (§39.2). Progress ([readPages]) derives
/// from reading history (khatma_read_pages), never a manual counter.
class KhatmaMath {
  const KhatmaMath({
    required this.totalPages,
    required this.pagesPerDay,
    required this.readPages,
    required this.activeDaysElapsed,
    this.startPage = 1,
  });

  /// Pages this plan covers (604 when starting at page 1).
  final int totalPages;
  final double pagesPerDay;
  final int readPages;
  final int startPage;

  /// Days since start minus paused days (day one is elapsed 0 and
  /// still expects one day of reading by its end).
  final int activeDaysElapsed;

  static int totalForStartPage(int startPage, {int mushafPages = 604}) =>
      (mushafPages - startPage + 1).clamp(1, mushafPages);

  static double pagesPerDayForDays(int targetDays, {int totalPages = 604}) {
    if (targetDays < 1) {
      throw ArgumentError.value(targetDays, 'targetDays', 'must be >= 1');
    }
    return totalPages / targetDays;
  }

  /// Pages/day to finish by [targetDateKey] starting [todayKey]
  /// (both days inclusive), for custom target-date plans (§37.2).
  static double pagesPerDayForTargetDate({
    required String todayKey,
    required String targetDateKey,
    int totalPages = 604,
  }) {
    final days = daysBetweenKeys(todayKey, targetDateKey) + 1;
    return totalPages / (days < 1 ? 1 : days);
  }

  // Corrupt stored values (Cycle 2): a non-positive/NaN rate or an
  // out-of-range start page must never crash or produce nonsense.
  double get _safePagesPerDay =>
      (pagesPerDay.isFinite && pagesPerDay > 0) ? pagesPerDay : 1;
  int get _safeTotalPages => totalPages.clamp(1, 604);
  int get _safeStartPage => startPage.clamp(1, 604);

  int get remainingPages =>
      (_safeTotalPages - readPages).clamp(0, _safeTotalPages);

  /// Pages expected read by end of today.
  double get expectedByToday =>
      ((activeDaysElapsed < 0 ? 0 : activeDaysElapsed) + 1) * _safePagesPerDay;

  /// Mushaf page expected reached by end of today (capped at 604).
  int get expectedPageToday =>
      (_safeStartPage + expectedByToday.ceil() - 1).clamp(_safeStartPage, 604);

  /// Positive = ahead, negative = behind (worded neutrally in UI:
  /// «تبقّى X صفحة لورد اليوم», never punitive, §37.2).
  double get aheadBehind => readPages - expectedByToday;

  bool get isAhead => aheadBehind >= 0;

  /// Whole pages still to read today to be on plan (0 when ahead).
  int get dueTodayPages {
    final due = (expectedByToday - readPages).ceil();
    return due < 0 ? 0 : due;
  }

  int get daysRemaining =>
      remainingPages == 0 ? 0 : (remainingPages / _safePagesPerDay).ceil();

  /// Projected finish if the plan rate continues from today.
  /// While paused the caller must not present this as a promise;
  /// paused days shift it day-for-day on resume (§39.2).
  String projectedFinishKey(String todayKey) =>
      addDaysToKey(todayKey, daysRemaining);

  bool get isComplete => readPages >= _safeTotalPages;
}

/// Sequential khatma progress (§37.2, `khatma_count_out_of_order`
/// = false): only the unbroken run of pages from [startPage]
/// counts. With the setting true, progress is the distinct-page
/// count instead — the repository chooses.
int sequentialKhatmaProgress(Set<int> readPages, int startPage) {
  var count = 0;
  while (readPages.contains(startPage + count)) {
    count++;
  }
  return count;
}

/// Active days elapsed for a plan, excluding paused days (§39.2):
/// on resume, `pausedDaysTotal += today - pausedOn`.
int khatmaActiveDays({
  required String startedOn,
  required String todayKey,
  required int pausedDaysTotal,
  String? pausedOn,
}) {
  if (!isValidDateKey(startedOn) || !isValidDateKey(todayKey)) return 0;
  var paused = pausedDaysTotal < 0 ? 0 : pausedDaysTotal;
  if (pausedOn != null && isValidDateKey(pausedOn)) {
    final gap = daysBetweenKeys(pausedOn, todayKey);
    if (gap > 0) paused += gap;
  }
  final elapsed = daysBetweenKeys(startedOn, todayKey) - paused;
  return elapsed < 0 ? 0 : elapsed;
}

/// Ayah of the day (§37.4, WI-05): deterministic selection from an
/// owner-approved seed list of (surah, ayah) references only; text is
/// always read from the ayahs table. The shipped seed list is EMPTY
/// until the owner supplies/approves ≥90 references (§36) — the home
/// card then shows its honest empty state. References are never
/// generated from model memory.
const ayahOfDaySeed = <({int surah, int ayah})>[];

({int surah, int ayah})? ayahOfDay(
  String todayKey, {
  List<({int surah, int ayah})> seed = ayahOfDaySeed,
}) {
  if (seed.isEmpty) return null;
  return seed[dayOfYearKey(todayKey) % seed.length];
}
