import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/localization/strings.dart';
import '../core/theme/app_theme.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/database/providers.dart';
import '../features/adhkar/adhkar_screen.dart';
import '../features/audio/audio_screen.dart';
import '../features/memorization/memorization_screen.dart';
import '../features/wird/wird_setup_screen.dart';
import '../features/audio/player_screen.dart';
import '../features/home/home_screen.dart';
import '../features/more/about_screen.dart';
import '../features/more/more_screen.dart';
import '../features/reader/bookmarks_screen.dart';
import '../features/reader/mushaf_screen.dart';
import '../features/reader/reader_screen.dart';
import '../features/recitation/recitation_screen.dart';
import '../features/search/search_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/settings/storage_screen.dart';

/// Bottom navigation per spec §33 / DS-01 v3:
/// الرئيسية، المصحف، التسميع، الصوتيات، المزيد.
/// Dark mode covers the whole app including this bar (theme tokens).
final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        final p = context.palette;
        return Scaffold(
          body: navigationShell,
          // Mini-player fixed above the bottom navigation (T-19).
          bottomNavigationBar: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const MiniPlayer(),
              Container(
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: p.ruleSoft)),
                ),
                // T-04: custom bar whose labels wrap to two lines
                // at 200% text scale instead of disappearing;
                // scaling is never capped. Selected state is
                // announced (T-07).
                child: Consumer(
                  builder: (context, ref, _) {
                    final english =
                        ref.watch(settingsProvider).value?.language == 'en';
                    final labels = english
                        ? const [
                            'Home',
                            'Mushaf',
                            'Recitation',
                            'Audio',
                            'More',
                          ]
                        : [
                            context.s.navHome,
                            context.s.navMushaf,
                            context.s.navRecitation,
                            context.s.navAudio,
                            context.s.navMore,
                          ];
                    const icons = [
                      Icons.home_outlined,
                      Icons.menu_book_outlined,
                      Icons.mic_none_outlined,
                      Icons.headphones_outlined,
                      Icons.more_horiz,
                    ];
                    const selectedIcons = [
                      Icons.home,
                      Icons.menu_book,
                      Icons.mic,
                      Icons.headphones,
                      Icons.more_horiz,
                    ];
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (var i = 0; i < labels.length; i++)
                          Expanded(
                            child: Semantics(
                              button: true,
                              selected: navigationShell.currentIndex == i,
                              label: labels[i],
                              child: InkWell(
                                onTap: () => navigationShell.goBranch(i),
                                child: Container(
                                  constraints: const BoxConstraints(
                                    minHeight: 56,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 2,
                                    vertical: 6,
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        navigationShell.currentIndex == i
                                            ? selectedIcons[i]
                                            : icons[i],
                                        color: navigationShell.currentIndex == i
                                            ? p.primary
                                            : p.muted,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        labels[i],
                                        textAlign: TextAlign.center,
                                        softWrap: true,
                                        style: TextStyle(
                                          fontSize: 13,
                                          color:
                                              navigationShell.currentIndex == i
                                              ? p.primary
                                              : p.muted,
                                          fontWeight:
                                              navigationShell.currentIndex == i
                                              ? FontWeight.w600
                                              : FontWeight.normal,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
      branches: [
        StatefulShellBranch(
          routes: [GoRoute(path: '/', builder: (_, _) => const HomeScreen())],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/mushaf',
              builder: (_, _) => const MushafScreen(),
              routes: [
                GoRoute(
                  path: 'reader',
                  builder: (_, state) => ReaderScreen(
                    initialPage:
                        int.tryParse(state.uri.queryParameters['page'] ?? '') ??
                        1,
                  ),
                ),
                GoRoute(
                  path: 'search',
                  builder: (_, _) => const SearchScreen(),
                ),
                GoRoute(
                  path: 'bookmarks',
                  builder: (_, _) => const BookmarksScreen(),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/recitation',
              builder: (_, _) => const RecitationScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/audio',
              builder: (_, _) => const AudioScreen(),
              routes: [
                GoRoute(
                  path: 'player',
                  builder: (_, _) => const PlayerScreen(),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/more',
              builder: (_, _) => const MoreScreen(),
              routes: [
                // T-28 design-only adhkar (content licensing-gated).
                GoRoute(
                  path: 'adhkar',
                  builder: (_, _) => const AdhkarScreen(),
                ),
                // T-25/T-26/T-27 memorization basics (Phase 5 full).
                GoRoute(
                  path: 'memorization',
                  builder: (_, _) => const MemorizationScreen(),
                ),
                // T-11/T-47 wird & khatma setup.
                GoRoute(
                  path: 'wird-setup',
                  builder: (_, _) => const WirdSetupScreen(),
                ),
                GoRoute(
                  path: 'settings',
                  builder: (_, _) => const SettingsScreen(),
                ),
                GoRoute(path: 'about', builder: (_, _) => const AboutScreen()),
                // §33 screen 19: storage management (Phase 6).
                GoRoute(
                  path: 'storage',
                  builder: (_, _) => const StorageScreen(),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  ],
);
