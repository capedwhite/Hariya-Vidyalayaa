import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/app_theme.dart';
import '../../../../generated/l10n/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../providers/content_provider.dart';
import '_student_bottom_nav.dart';

class StudentLearnScreen extends ConsumerStatefulWidget {
  const StudentLearnScreen({super.key});

  @override
  ConsumerState<StudentLearnScreen> createState() => _StudentLearnScreenState();
}

class _StudentLearnScreenState extends ConsumerState<StudentLearnScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
    _tabCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: const Color(0xFFF4FBF8),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.learnTitle,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.darkSlate,
                    ),
                  ),
                  Text(
                    'Earn XP by watching, quizzing & completing challenges',
                    style: TextStyle(fontSize: 13, color: AppTheme.gray400),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.borderLight),
                ),
                child: TabBar(
                  controller: _tabCtrl,
                  indicatorSize: TabBarIndicatorSize.tab,
                  indicator: BoxDecoration(
                    color: AppTheme.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  labelColor: Colors.white,
                  unselectedLabelColor: AppTheme.gray400,
                  labelStyle: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w700),
                  tabs: [
                    Tab(text: l.learnVideos),
                    Tab(text: l.learnQuizzes),
                    Tab(text: 'Challenges'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: TabBarView(
                controller: _tabCtrl,
                children: const [
                  _VideosTab(),
                  _QuizzesTab(),
                  _ChallengesTab(),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const StudentBottomNav(currentIndex: 4),
    );
  }
}

// ── Videos Tab ────────────────────────────────────────────────────────────────
class _VideosTab extends ConsumerStatefulWidget {
  const _VideosTab();

  @override
  ConsumerState<_VideosTab> createState() => _VideosTabState();
}

class _VideosTabState extends ConsumerState<_VideosTab> {
  String? _filterCategory; // null = All

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    String catLabel(String cat) => switch (cat) {
      'transport' => l.categoryTransport,
      'energy'    => l.categoryEnergy,
      'water'     => l.categoryWater,
      'waste'     => l.categoryWaste,
      'carbon'    => l.categoryCarbon,
      _ => cat,
    };
    final videosAsync    = ref.watch(studentVideosProvider);
    final completedAsync = ref.watch(completedVideoIdsProvider);

    return videosAsync.when(
      loading: () => const Center(
          child: CircularProgressIndicator(color: AppTheme.primary)),
      error: (e, _) => Center(
        child: Text('${l.learnVideoLoadError}: $e',
            style: const TextStyle(color: AppTheme.gray400)),
      ),
      data: (videos) {
        final completedIds = completedAsync.valueOrNull ?? {};

        // Distinct categories from loaded videos
        final cats = videos
            .map((v) => v['category'] as String?)
            .whereType<String>()
            .toSet()
            .toList()
          ..sort();

        final filtered = _filterCategory == null
            ? videos
            : videos
                .where((v) => (v['category'] as String?) == _filterCategory)
                .toList();

        return CustomScrollView(
          slivers: [
            // ── Context banner ───────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.bgMint,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.borderMint),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppTheme.primary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.play_lesson_rounded,
                            color: Colors.white, size: 22),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Learn & Earn XP',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.primary,
                              ),
                            ),
                            SizedBox(height: 3),
                            Text(
                              'Watch climate videos from your teacher. Each completed video earns XP and helps you level up as an eco-warrior!',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppTheme.textMuted,
                                height: 1.45,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // ── Category filter chips ────────────────────────────────────────
            if (cats.isNotEmpty)
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                    children: [
                      _FilterChip(
                        label: l.filterAll,
                        selected: _filterCategory == null,
                        onTap: () => setState(() => _filterCategory = null),
                      ),
                      ...cats.map((c) => Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: _FilterChip(
                              label: catLabel(c),
                              selected: _filterCategory == c,
                              onTap: () =>
                                  setState(() => _filterCategory = c),
                            ),
                          )),
                    ],
                  ),
                ),
              ),

            if (cats.isNotEmpty)
              const SliverToBoxAdapter(child: SizedBox(height: 12)),

            // ── Video list ───────────────────────────────────────────────────
            if (filtered.isEmpty)
              SliverFillRemaining(
                child: Center(
                  child: Text(
                    _filterCategory == null
                        ? l.videosEmpty
                        : l.videosEmptyCat(catLabel(_filterCategory!)),
                    style: const TextStyle(color: AppTheme.gray400),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (_, i) => Padding(
                      padding: EdgeInsets.only(
                          bottom: i < filtered.length - 1 ? 12 : 0),
                      child: _VideoCard(
                        video:   filtered[i],
                        watched: completedIds
                            .contains(filtered[i]['id'] as String),
                      ),
                    ),
                    childCount: filtered.length,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _FilterChip extends ConsumerWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _FilterChip(
      {required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primary : Colors.white,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: selected ? AppTheme.primary : AppTheme.borderLight,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: AppTheme.primary.withValues(alpha: 0.25),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : AppTheme.gray400,
          ),
        ),
      ),
    );
  }
}

class _VideoCard extends ConsumerWidget {
  final Map<String, dynamic> video;
  final bool watched;
  const _VideoCard({required this.video, required this.watched});

  String _formatDuration(int? seconds) {
    if (seconds == null) return '';
    final m = seconds ~/ 60;
    final s = seconds % 60;
    if (s == 0) return '$m min';
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final title       = video['title_en']        as String? ?? 'Untitled';
    final description = video['description_en']  as String?;
    final thumbUrl    = video['thumbnail_url']   as String?;
    final xp          = video['xp_reward']       as int?    ?? 20;
    final durSeconds  = video['duration_seconds'] as int?;
    final duration    = _formatDuration(durSeconds);

    return GestureDetector(
      onTap: () => context.push(AppRoutes.studentVideo, extra: video),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.borderLight),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Thumbnail
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              child: SizedBox(
                height: 140,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Actual YouTube thumbnail or fallback
                    (thumbUrl != null && thumbUrl.isNotEmpty)
                        ? Image.network(
                            thumbUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => const ColoredBox(
                              color: AppTheme.bgTint2,
                              child: Center(
                                child: Icon(Icons.play_circle_rounded,
                                    color: AppTheme.primary, size: 52),
                              ),
                            ),
                          )
                        : const ColoredBox(
                            color: AppTheme.bgTint2,
                            child: Center(
                              child: Icon(Icons.play_circle_rounded,
                                  color: AppTheme.primary, size: 52),
                            ),
                          ),
                    // Play icon overlay on top of real thumbnail
                    if (thumbUrl != null && thumbUrl.isNotEmpty)
                      Center(
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.45),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.play_arrow_rounded,
                              color: Colors.white, size: 28),
                        ),
                      ),
                    // Watched badge
                    if (watched)
                      Positioned(
                        left: 10, top: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppTheme.primary,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.check_circle_rounded,
                                  color: Colors.white, size: 11),
                              const SizedBox(width: 3),
                              Text(l.videoWatchedBadge,
                                  style: const TextStyle(
                                      fontSize: 10,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700)),
                            ],
                          ),
                        ),
                      ),
                    // Duration badge
                    if (duration.isNotEmpty)
                      Positioned(
                        right: 10, bottom: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.55),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.access_time_rounded,
                                  color: Colors.white, size: 11),
                              const SizedBox(width: 3),
                              Text(duration,
                                  style: const TextStyle(
                                      fontSize: 10,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            // Info section
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.darkSlate,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: watched ? AppTheme.gray200 : AppTheme.bgMint,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          watched ? 'Rewatch' : '+$xp XP',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: watched
                                ? AppTheme.gray400
                                : AppTheme.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (description != null && description.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      description,
                      style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.gray400,
                          height: 1.4),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Quizzes Tab ───────────────────────────────────────────────────────────────
class _QuizzesTab extends ConsumerWidget {
  const _QuizzesTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final groupsAsync = ref.watch(studentQuizGroupsProvider);

    return groupsAsync.when(
      loading: () => const Center(
          child: CircularProgressIndicator(color: AppTheme.primary)),
      error: (e, _) => Center(
        child: Text('${l.learnQuizLoadError}: $e',
            style: const TextStyle(color: AppTheme.gray400)),
      ),
      data: (groups) {
        if (groups.isEmpty) {
          return Center(
            child: Text(l.learnNoQuizzesYet,
                style: const TextStyle(color: AppTheme.gray400)),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
          itemCount: groups.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (_, i) {
            final g    = groups[i];
            final topic = g['title'] as String? ?? 'Quiz';
            final count = g['count'] as int;
            // Done if the student has at least one attempt for a quiz in this group
            // (We approximate this client-side — quiz screen shows exact state)
            return _QuizGroupCard(
              topic:    topic,
              videoId:  g['video_id'] as String?,
              count:    count,
              groupExtra: g,
            );
          },
        );
      },
    );
  }
}

class _QuizGroupCard extends ConsumerWidget {
  final String topic;
  final String? videoId;
  final int count;
  final Map<String, dynamic> groupExtra;
  const _QuizGroupCard({
    required this.topic,
    required this.videoId,
    required this.count,
    required this.groupExtra,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () => context.push(AppRoutes.studentQuiz, extra: groupExtra),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.borderLight),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: AppTheme.bgBlue,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.quiz_rounded,
                  color: AppTheme.infoBlue, size: 28),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    topic,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.darkSlate,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$count questions • +${count * 5} XP',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.gray400,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.infoBlue,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'Start',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Eco Challenges (redirects to Classroom tab) ───────────────────────────────

class _ChallengesTab extends ConsumerWidget {
  const _ChallengesTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppTheme.bgMint,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.emoji_events_rounded,
                  color: AppTheme.primary, size: 40),
            ),
            const SizedBox(height: 20),
            const Text(
              'Challenges are in your Classroom',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppTheme.darkSlate,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Head to the Classroom tab to see active challenges, submit your proof, and compete for top 3.',
              style: TextStyle(
                fontSize: 13,
                color: AppTheme.gray400,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => context.go(AppRoutes.studentClass),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                    horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                elevation: 0,
              ),
              icon: const Icon(Icons.people_rounded, size: 18),
              label: const Text(
                'Go to Classroom',
                style:
                    TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
