/// Home-screen widget data path (Phase 9, §45 v1.1 candidate,
/// WG-01). Android AppWidget (`HomeWidgetProvider.kt`) renders
/// only local study data — today's wird, continue-reading page,
/// streak — pushed from Dart through the `quran_companion/widget`
/// MethodChannel into SharedPreferences, then a widget update
/// broadcast. No ayah text: licensed content does not exist yet
/// (CT-02), and the widget must never show invented text. iOS has
/// no widget yet (no Mac/device evidence — PENDING_HUMAN).
library;

import 'package:flutter/services.dart';

const homeWidgetChannel = MethodChannel('quran_companion/widget');

class HomeWidgetData {
  const HomeWidgetData({
    required this.wirdDone,
    required this.wirdTarget,
    required this.wirdUnit,
    required this.wirdCompleted,
    required this.lastPage,
    required this.streak,
    required this.english,
  });
  final int wirdDone;
  final int wirdTarget;
  final String wirdUnit; // pages | ayahs
  final bool wirdCompleted;
  final int? lastPage;
  final int streak;
  final bool english;

  Map<String, Object?> toChannelMap() => {
    'wirdDone': wirdDone,
    'wirdTarget': wirdTarget,
    'wirdUnit': wirdUnit,
    'wirdCompleted': wirdCompleted,
    'lastPage': lastPage,
    'streak': streak,
    'english': english,
  };
}

/// Fire-and-forget: a missing channel (iOS/tests) or a launcher
/// without the widget must never break the home screen.
Future<void> pushHomeWidgetData(
  HomeWidgetData data, {
  MethodChannel channel = homeWidgetChannel,
}) async {
  try {
    await channel.invokeMethod<void>('updateWidget', data.toChannelMap());
  } catch (_) {
    // No native widget host on this platform; nothing to update.
  }
}
