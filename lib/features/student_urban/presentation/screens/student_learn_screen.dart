import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/app_theme.dart';
import '../../../../core/l10n/app_strings.dart';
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
                  const Text(
                    S.learnTitle,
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
                  tabs: const [
                    Tab(text: S.learnVideos),
                    Tab(text: S.learnQuizzes),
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
class _VideosTab extends ConsumerWidget {
  const _VideosTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final videosAsync   = ref.watch(studentVideosProvider);
    final completedAsync = ref.watch(completedVideoIdsProvider);

    return videosAsync.when(
      loading: () => const Center(
          child: CircularProgressIndicator(color: AppTheme.primary)),
      error: (e, _) => Center(
        child: Text('Error loading videos: $e',
            style: TextStyle(color: AppTheme.gray400)),
      ),
      data: (videos) {
        if (videos.isEmpty) {
          return Center(
            child: Text('No videos yet — check back soon',
                style: TextStyle(color: AppTheme.gray400)),
          );
        }
        final completedIds = completedAsync.valueOrNull ?? {};
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
          itemCount: videos.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (_, i) {
            final v = videos[i];
            return _VideoCard(
              video:   v,
              watched: completedIds.contains(v['id'] as String),
            );
          },
        );
      },
    );
  }
}

class _VideoCard extends StatelessWidget {
  final Map<String, dynamic> video;
  final bool watched;
  const _VideoCard({required this.video, required this.watched});

  @override
  Widget build(BuildContext context) {
    final title = video['title_en'] as String? ?? 'Untitled';
    final xp    = video['xp_reward'] as int? ?? 20;
    return GestureDetector(
      onTap: () => context.push(
        AppRoutes.studentVideo,
        extra: video,
      ),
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
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              child: Container(
                height: 140,
                color: AppTheme.bgTint2,
                child: Stack(
                  children: [
                    const Center(
                      child: Icon(Icons.play_circle_rounded,
                          color: AppTheme.primary, size: 52),
                    ),
                    if (watched)
                      Positioned(
                        left: 8, top: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppTheme.primary,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'Watched',
                            style: TextStyle(
                                fontSize: 10,
                                color: Colors.white,
                                fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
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
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: watched ? AppTheme.gray200 : AppTheme.bgMint,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      watched ? 'Rewatch' : '+$xp XP',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: watched ? AppTheme.gray400 : AppTheme.primary,
                      ),
                    ),
                  ),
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
    final groupsAsync = ref.watch(studentQuizGroupsProvider);

    return groupsAsync.when(
      loading: () => const Center(
          child: CircularProgressIndicator(color: AppTheme.primary)),
      error: (e, _) => Center(
        child: Text('Error loading quizzes: $e',
            style: TextStyle(color: AppTheme.gray400)),
      ),
      data: (groups) {
        if (groups.isEmpty) {
          return Center(
            child: Text('No quizzes yet — your teacher will add them soon',
                style: TextStyle(color: AppTheme.gray400)),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
          itemCount: groups.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (_, i) {
            final g    = groups[i];
            final topic = g['topic'] as String;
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

class _QuizGroupCard extends StatelessWidget {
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
  Widget build(BuildContext context) {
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

// ── Eco Challenges ────────────────────────────────────────────────────────────
class _ChallengesTab extends StatelessWidget {
  const _ChallengesTab();

  static const _challenges = [
    ('Walk to School', 'Walk to school 5 times this week', 'transport', false),
    ('Vegan Week', 'Choose vegan meals 3 times', 'food', false),
    ('Zero Plastic', 'Avoid single-use plastic for 5 days', 'waste', true),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
      itemCount: _challenges.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (_, i) {
        final c = _challenges[i];
        return _ChallengeCard(
            title: c.$1, desc: c.$2, type: c.$3, done: c.$4);
      },
    );
  }
}

class _ChallengeCard extends StatelessWidget {
  final String title;
  final String desc;
  final String type;
  final bool done;
  const _ChallengeCard({
    required this.title,
    required this.desc,
    required this.type,
    required this.done,
  });

  (IconData, Color) get _typeStyle {
    switch (type) {
      case 'transport':
        return (Icons.directions_walk_rounded, AppTheme.primary);
      case 'food':
        return (Icons.eco_rounded, AppTheme.emerald);
      case 'waste':
        return (Icons.delete_outline_rounded, const Color(0xFFE85008));
      default:
        return (Icons.star_rounded, AppTheme.gold);
    }
  }

  @override
  Widget build(BuildContext context) {
    final style = _typeStyle;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border:
            Border.all(color: done ? AppTheme.borderMint : AppTheme.borderLight),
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
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: style.$2.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(style.$1, color: style.$2, size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.darkSlate,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  desc,
                  style: TextStyle(
                    fontSize: 11,
                    color: AppTheme.gray400,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          done
              ? Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: AppTheme.bgMint,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check_rounded,
                      color: AppTheme.primary, size: 18),
                )
              : const Icon(Icons.chevron_right_rounded,
                  color: AppTheme.gray400, size: 22),
        ],
      ),
    );
  }
}
