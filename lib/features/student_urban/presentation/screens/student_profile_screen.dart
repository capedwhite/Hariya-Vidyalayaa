import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/app_theme.dart';
import '../../../../generated/l10n/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../../features/auth/presentation/providers/auth_provider.dart';
import '../../../../shared/widgets/lang_toggle.dart';
import '../../../../shared/providers/user_profile_provider.dart';
import '../providers/dashboard_data_provider.dart';
import '_student_bottom_nav.dart';

class StudentProfileScreen extends ConsumerWidget {
  const StudentProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(currentUserProfileProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF4FBF8),
      body: profileAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (profile) => _ProfileBody(profile: profile),
      ),
      bottomNavigationBar: const StudentBottomNav(currentIndex: 0),
    );
  }
}

class _ProfileBody extends ConsumerWidget {
  final Map<String, dynamic>? profile;
  const _ProfileBody({required this.profile});

  String get name   => profile?['display_name'] ?? profile?['username'] ?? 'Student';
  int    get xp     => profile?['total_xp'] ?? 0;
  int    get streak => profile?['current_streak'] ?? 0;
  String get level  => profile?['climate_level'] ?? 'New Warrior';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l      = AppLocalizations.of(context);
    final badges = ref.watch(studentBadgesProvider).valueOrNull ?? [];
    final logs   = ref.watch(weekLogsProvider).valueOrNull ?? [];
    final totalCo2 = logs.fold(0.0, (s, log) => s + log.co2Kg);

    return CustomScrollView(
      slivers: [
        // Profile hero
        SliverToBoxAdapter(
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 56, 20, 32),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppTheme.primary, AppTheme.darkTeal],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              children: [
                // Back + language toggle row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: () => context.go(AppRoutes.studentDashboard),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.20),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.arrow_back_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                    const LangToggle(),
                  ],
                ),
                const SizedBox(height: 12),
                // Avatar
                Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.2),
                    border: Border.all(color: Colors.white, width: 3),
                  ),
                  child: const Icon(Icons.person_rounded,
                      color: Colors.white, size: 52),
                ),
                const SizedBox(height: 16),
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(
                        color: Colors.white.withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    level,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _HeroStat(label: l.statXpPoints, value: '$xp'),
                    _HeroStat(label: l.statDayStreak, value: '$streak'),
                    _HeroStat(label: l.statCo2Week,   value: '${totalCo2.toStringAsFixed(1)} kg'),
                    _HeroStat(label: l.statBadges,    value: '${badges.length}'),
                  ],
                ),
              ],
            ),
          ),
        ),

        // My Journey section
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: _JourneyCard(xp: xp),
          ),
        ),

        // Badges section
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: _BadgesCard(),
          ),
        ),

        // Profile info
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: _ProfileInfoCard(profile: profile),
          ),
        ),

        // Actions
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
            child: _ActionsCard(context: context),
          ),
        ),
      ],
    );
  }
}

class _HeroStat extends ConsumerWidget {
  final String label;
  final String value;
  const _HeroStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: Colors.white.withValues(alpha: 0.7),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

// ── My Journey card ───────────────────────────────────────────────────────────
class _JourneyCard extends ConsumerWidget {
  final int xp;
  const _JourneyCard({required this.xp});

  static const _mins  = [0,   100, 300,  700,  1500];
  static const _icons = [
    Icons.shield_rounded,
    Icons.explore_rounded,
    Icons.shield_moon_rounded,
    Icons.emoji_events_rounded,
    Icons.stars_rounded,
  ];

  int get _ci {
    for (int i = _mins.length - 1; i >= 0; i--) {
      if (xp >= _mins[i]) return i;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final names = [l.levelNameNewWarrior, l.levelNameEcoExplorer, l.levelNameGreenGuardian, l.levelNameClimateChampion, l.levelNameLegend];
    final short = [l.levelShortWarrior, l.levelShortExplorer, l.levelShortGuardian, l.levelShortChampion, l.levelNameLegend];
    final ci     = _ci;
    final isMax  = ci == 4;
    final nextMin = isMax ? null : _mins[ci + 1];
    final progress = isMax
        ? 1.0
        : ((xp - _mins[ci]) / (nextMin! - _mins[ci])).clamp(0.0, 1.0);
    final xpToNext = isMax ? 0 : nextMin! - xp;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.profileMyJourney,
            style: TextStyle(
                fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.darkSlate),
          ),
          const SizedBox(height: 20),

          // ── Level timeline ───────────────────────────────────────────────
          SizedBox(
            height: 78,
            child: Stack(
              children: [
                // Connecting line segments behind the nodes
                Positioned(
                  left: 22, right: 22, top: 20,
                  child: Row(
                    children: List.generate(4, (i) => Expanded(
                      child: Container(
                        height: 3,
                        decoration: BoxDecoration(
                          color: i < ci ? AppTheme.primary : AppTheme.gray200,
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                    )),
                  ),
                ),
                // Nodes + labels
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: List.generate(5, (i) {
                    final isDone    = i < ci;
                    final isCurrent = i == ci;
                    final nodeBg = isDone
                        ? AppTheme.primary
                        : isCurrent
                            ? AppTheme.bgMint
                            : const Color(0xFFF3F4F6);
                    final iconColor = isDone
                        ? Colors.white
                        : isCurrent
                            ? AppTheme.primary
                            : AppTheme.gray400;
                    final borderColor = (isDone || isCurrent)
                        ? AppTheme.primary
                        : AppTheme.gray200;

                    return Column(
                      children: [
                        Container(
                          width: 44, height: 44,
                          decoration: BoxDecoration(
                            color: nodeBg,
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: borderColor,
                                width: isCurrent ? 2.5 : 1.5),
                            boxShadow: isCurrent
                                ? [
                                    BoxShadow(
                                      color: AppTheme.primary.withValues(alpha: 0.25),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ]
                                : null,
                          ),
                          child: Icon(_icons[i], color: iconColor, size: 22),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          short[i],
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight:
                                isCurrent ? FontWeight.w800 : FontWeight.w500,
                            color: (isDone || isCurrent)
                                ? AppTheme.primary
                                : AppTheme.gray400,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    );
                  }),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // ── XP progress bar ──────────────────────────────────────────────
          Row(
            children: [
              Text(
                '${_mins[ci]} XP',
                style: const TextStyle(
                    fontSize: 10,
                    color: AppTheme.gray400,
                    fontWeight: FontWeight.w500),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 8,
                      backgroundColor: AppTheme.gray200,
                      valueColor:
                          const AlwaysStoppedAnimation(AppTheme.primary),
                    ),
                  ),
                ),
              ),
              Text(
                isMax ? 'MAX' : '$nextMin XP',
                style: const TextStyle(
                    fontSize: 10,
                    color: AppTheme.gray400,
                    fontWeight: FontWeight.w500),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // ── XP to next level ─────────────────────────────────────────────
          Center(
            child: isMax
                ? Text(
                    l.profileMaxLevel,
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primary),
                  )
                : RichText(
                    text: TextSpan(
                      style: const TextStyle(
                          fontSize: 13, color: AppTheme.darkSlate),
                      children: [
                        TextSpan(
                          text: '$xpToNext ',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.primary,
                          ),
                        ),
                        TextSpan(text: l.profileXpToReach),
                        TextSpan(
                          text: ' ${names[ci + 1]}',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

// ── Badges card ───────────────────────────────────────────────────────────────
class _BadgesCard extends ConsumerWidget {
  // Map badge codes → display metadata
  static const _meta = <String, (IconData, Color, String)>{
    'first_log':       (Icons.shield_rounded,                   AppTheme.primary,   'First Step'),
    'streak_3':        (Icons.local_fire_department_rounded,    AppTheme.gold,      '3-Day Streak'),
    'streak_7':        (Icons.local_fire_department_rounded,    AppTheme.rankGold,  'Week Warrior'),
    'streak_14':       (Icons.local_fire_department_rounded,    AppTheme.emerald,   '14-Day Streak'),
    'streak_30':       (Icons.local_fire_department_rounded,    AppTheme.infoBlue,  'Monthly Legend'),
    'vegan_3':         (Icons.eco_rounded,                      AppTheme.emerald,   'Plant Powered'),
    'walk_5':          (Icons.directions_walk_rounded,          AppTheme.primary,   'Walk the Talk'),
    'cycle_5':         (Icons.directions_bike_rounded,          AppTheme.infoBlue,  'Pedal Power'),
    'low_waste_5':     (Icons.delete_sweep_rounded,             AppTheme.rankGold,  'Waste Watcher'),
    'video_1':         (Icons.play_circle_rounded,              AppTheme.infoBlue,  'First Watch'),
    'quiz_5':          (Icons.quiz_rounded,                     AppTheme.primary,   'Quiz Champ'),
    'eco_challenge_1': (Icons.nature_people_rounded,            AppTheme.emerald,   'Challenge!'),
    'level_explorer':  (Icons.explore_rounded,                  AppTheme.infoBlue,  'Eco Explorer'),
    'level_guardian':  (Icons.shield_moon_rounded,              AppTheme.emerald,   'Green Guardian'),
    'level_champion':  (Icons.emoji_events_rounded,             AppTheme.rankGold,  'Climate Champ'),
    'level_legend':    (Icons.stars_rounded,                    AppTheme.rankGold,  'Legend'),
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final badgesAsync = ref.watch(studentBadgesProvider);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.myBadgesTitle,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.darkSlate),
          ),
          const SizedBox(height: 16),
          badgesAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => Text(l.badgesLoadError),
            data: (badges) {
              if (badges.isEmpty) {
                return Text(
                  l.badgesEmptyState,
                  style: const TextStyle(fontSize: 13, color: AppTheme.gray400),
                );
              }
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: badges.map((b) {
                  final m = _meta[b.badgeCode];
                  final icon  = m?.$1 ?? Icons.star_rounded;
                  final color = m?.$2 ?? AppTheme.primary;
                  final label = m?.$3 ?? b.badgeCode;
                  return SizedBox(
                    width: 72,
                    child: Column(
                      children: [
                        Container(
                          width: 56, height: 56,
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                            border: Border.all(color: color.withValues(alpha: 0.3), width: 2),
                          ),
                          child: Icon(icon, color: color, size: 28),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          label,
                          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppTheme.darkSlate),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                        ),
                      ],
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ProfileInfoCard extends ConsumerWidget {
  final Map<String, dynamic>? profile;
  const _ProfileInfoCard({required this.profile});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.profileInfoTitle,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppTheme.darkSlate,
            ),
          ),
          const SizedBox(height: 16),
          _InfoRow(
              icon: Icons.school_rounded,
              label: l.profileFieldSchool,
              value: 'Hariya Vidyalaya'),
          _InfoRow(
              icon: Icons.groups_rounded,
              label: l.profileFieldClass,
              value: 'Class 8-A'),
          _InfoRow(
              icon: Icons.directions_walk_rounded,
              label: l.profileFieldHomeDistance,
              value: '${profile?['home_distance_km'] ?? '—'} km'),
          _InfoRow(
              icon: Icons.bolt_rounded,
              label: l.profileFieldEnergyType,
              value: profile?['energy_type'] ?? '—'),
          _InfoRow(
              icon: Icons.local_fire_department_rounded,
              label: l.profileFieldCookingFuel,
              value: profile?['cooking_fuel'] ?? '—'),
        ],
      ),
    );
  }
}

class _InfoRow extends ConsumerWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoRow(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppTheme.bgMint,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppTheme.primary, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: AppTheme.gray400,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppTheme.darkSlate,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionsCard extends ConsumerWidget {
  final BuildContext context;
  const _ActionsCard({required this.context});

  @override
  Widget build(BuildContext ctx, WidgetRef ref) {
    final l = AppLocalizations.of(context);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _ActionTile(
            icon: Icons.edit_outlined,
            label: l.settingsEditProfile,
            onTap: () {},
          ),
          Divider(height: 1, color: AppTheme.borderLight),
          _ActionTile(
            icon: Icons.notifications_outlined,
            label: l.settingsNotifications,
            onTap: () {},
          ),
          Divider(height: 1, color: AppTheme.borderLight),
          _ActionTile(
            icon: Icons.logout_rounded,
            label: l.settingsSignOut,
            color: const Color(0xFFE85008),
            onTap: () async {
              await ref.read(authNotifierProvider.notifier).logout();
              if (context.mounted) context.go(AppRoutes.landing);
            },
          ),
        ],
      ),
    );
  }
}

class _ActionTile extends ConsumerWidget {
  final IconData icon;
  final String label;
  final Color? color;
  final VoidCallback onTap;
  const _ActionTile(
      {required this.icon,
      required this.label,
      this.color,
      required this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = color ?? AppTheme.darkSlate;
    return ListTile(
      leading: Icon(icon, color: c, size: 22),
      title: Text(
        label,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: c,
        ),
      ),
      trailing: const Icon(Icons.chevron_right_rounded,
          color: AppTheme.gray400, size: 20),
      onTap: onTap,
    );
  }
}
