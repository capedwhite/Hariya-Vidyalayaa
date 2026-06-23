import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/app_theme.dart';
import '../../../../core/router/app_router.dart';
import '../providers/class_challenge_provider.dart';
import '../providers/task_submissions_provider.dart';
import '../providers/teacher_dashboard_provider.dart';
import '_teacher_bottom_nav.dart';

class TeacherStudentsScreen extends ConsumerStatefulWidget {
  const TeacherStudentsScreen({super.key});

  @override
  ConsumerState<TeacherStudentsScreen> createState() =>
      _TeacherStudentsScreenState();
}

class _TeacherStudentsScreenState
    extends ConsumerState<TeacherStudentsScreen> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final dashAsync       = ref.watch(teacherDashboardProvider);
    final challengesAsync = ref.watch(teacherChallengesProvider);

    final allStudents = dashAsync.valueOrNull?.allStudents ?? [];
    final filtered = allStudents.where((s) {
      final name = ((s['display_name'] ?? s['username']) as String? ?? '')
          .toLowerCase();
      return name.contains(_search.toLowerCase());
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF4FBF8),
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            // ── Header ──────────────────────────────────────────────────────
            SliverToBoxAdapter(
              child: dashAsync.when(
                loading: () => _Header(total: 0, checkedIn: 0),
                error:   (_, _) => _Header(total: 0, checkedIn: 0),
                data:    (d) => _Header(
                    total: d.totalStudents, checkedIn: d.checkedInToday),
              ),
            ),

            // ── Search ──────────────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: TextField(
                  onChanged: (v) => setState(() => _search = v),
                  decoration: InputDecoration(
                    hintText: 'Search students...',
                    prefixIcon: const Icon(Icons.search_rounded,
                        color: AppTheme.gray400),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide:
                          const BorderSide(color: AppTheme.borderLight),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide:
                          const BorderSide(color: AppTheme.borderLight),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                  ),
                ),
              ),
            ),

            // ── Task verify banner ───────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: _TaskVerifyBanner(),
              ),
            ),

            // ── Challenges section ───────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
                child: _ChallengesSection(
                  challengesAsync: challengesAsync,
                  allStudents: allStudents,
                ),
              ),
            ),

            // ── Column headers ───────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Text(
                        'Name',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.gray400,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 72,
                      child: Text(
                        "Today's CO₂",
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.gray400,
                          letterSpacing: 0.5,
                        ),
                        textAlign: TextAlign.right,
                      ),
                    ),
                    const SizedBox(width: 40),
                  ],
                ),
              ),
            ),

            // ── Student rows ─────────────────────────────────────────────────
            if (dashAsync.isLoading)
              const SliverFillRemaining(
                child: Center(
                  child: CircularProgressIndicator(color: AppTheme.primary),
                ),
              )
            else if (filtered.isEmpty)
              SliverFillRemaining(
                child: Center(
                  child: Text(
                    _search.isEmpty ? 'No students in class' : 'No results',
                    style: const TextStyle(color: AppTheme.gray400),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (_, i) {
                      final s    = filtered[i];
                      final name = (s['display_name'] ?? s['username'])
                              as String? ??
                          'Student';
                      final xp    = s['total_xp']       as int?    ?? 0;
                      final isIn  = s['is_checked_in']  as bool?   ?? false;
                      final co2   = s['co2_today']       as double?;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _StudentRow(
                          name:      name,
                          xp:        xp,
                          checkedIn: isIn,
                          co2:
                              co2 != null ? '${co2.toStringAsFixed(2)} kg' : '—',
                        ),
                      );
                    },
                    childCount: filtered.length,
                  ),
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: const TeacherBottomNav(currentIndex: 3),
    );
  }
}

// ── Header ────────────────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  final int total;
  final int checkedIn;
  const _Header({required this.total, required this.checkedIn});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Students',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: AppTheme.darkSlate,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              _Chip(label: '$total total',       color: AppTheme.gray400),
              const SizedBox(width: 8),
              _Chip(label: '$checkedIn checked in', color: AppTheme.primary),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Challenges section ────────────────────────────────────────────────────────

class _ChallengesSection extends ConsumerWidget {
  final AsyncValue<List<Map<String, dynamic>>> challengesAsync;
  final List<Map<String, dynamic>> allStudents;
  const _ChallengesSection(
      {required this.challengesAsync, required this.allStudents});

  static const _typeColors = {
    'global':     AppTheme.primary,
    'individual': AppTheme.infoBlue,
    'weekly':     AppTheme.rankGold,
  };

  static String _typeLabel(String t) {
    switch (t) {
      case 'global':     return 'Global';
      case 'individual': return 'Individual';
      case 'weekly':     return 'Weekly';
      default:           return t;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final challenges = challengesAsync.valueOrNull ?? [];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Active Challenges',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.darkSlate,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => _showCreateSheet(context, ref),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppTheme.primary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.add_rounded,
                      color: Colors.white, size: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            'Add global, individual, or weekly tasks for your class',
            style: TextStyle(fontSize: 11, color: AppTheme.gray400),
          ),
          const SizedBox(height: 14),
          if (challengesAsync.isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(12),
                child: CircularProgressIndicator(color: AppTheme.primary),
              ),
            )
          else if (challenges.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: AppTheme.bgMint,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Column(
                children: [
                  Icon(Icons.flag_outlined, color: AppTheme.primary, size: 28),
                  SizedBox(height: 6),
                  Text(
                    'No challenges yet — tap + to add one',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            )
          else
            ...challenges.map((c) {
              final type      = c['type']  as String? ?? 'global';
              final title     = c['title'] as String? ?? '';
              final xp        = c['xp_reward'] as int? ?? 50;
              final color     = _typeColors[type] ?? AppTheme.primary;
              final id        = c['id'] as String;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _ChallengeCard(
                  id:          id,
                  title:       title,
                  type:        _typeLabel(type),
                  typeColor:   color,
                  xp:          xp,
                  allStudents: allStudents,
                ),
              );
            }),
        ],
      ),
    );
  }

  void _showCreateSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _CreateChallengeSheet(ref: ref),
    );
  }
}

// ── Challenge card (with participants expand) ─────────────────────────────────

class _ChallengeCard extends ConsumerStatefulWidget {
  final String id;
  final String title;
  final String type;
  final Color typeColor;
  final int xp;
  final List<Map<String, dynamic>> allStudents;
  const _ChallengeCard({
    required this.id,
    required this.title,
    required this.type,
    required this.typeColor,
    required this.xp,
    required this.allStudents,
  });

  @override
  ConsumerState<_ChallengeCard> createState() => _ChallengeCardState();
}

class _ChallengeCardState extends ConsumerState<_ChallengeCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final submissionsAsync = _expanded
        ? ref.watch(challengeSubmissionsForTeacherProvider(widget.id))
        : const AsyncData(<Map<String, dynamic>>[]);

    final submissions = submissionsAsync.valueOrNull ?? [];

    return Container(
      decoration: BoxDecoration(
        color: widget.typeColor.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: widget.typeColor.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Card header ──────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: widget.typeColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    widget.type,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: widget.typeColor,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    widget.title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.darkSlate,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.bgMint,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '+${widget.xp} XP',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: () => setState(() => _expanded = !_expanded),
                  child: AnimatedRotation(
                    turns: _expanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(Icons.keyboard_arrow_down_rounded,
                        color: widget.typeColor, size: 22),
                  ),
                ),
              ],
            ),
          ),

          // ── Submissions list (expanded) ───────────────────────────────────
          if (_expanded) ...[
            Divider(height: 1, color: widget.typeColor.withValues(alpha: 0.15)),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
              child: submissionsAsync.isLoading
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(8),
                        child: CircularProgressIndicator(
                            color: AppTheme.primary),
                      ),
                    )
                  : submissions.isEmpty
                      ? const Text(
                          'No submissions yet',
                          style: TextStyle(
                              fontSize: 12, color: AppTheme.gray400),
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${submissions.length} student${submissions.length == 1 ? '' : 's'} submitted',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: widget.typeColor,
                              ),
                            ),
                            const SizedBox(height: 10),
                            ...submissions.map((s) => _SubmissionRow(
                                  submission: s,
                                  typeColor: widget.typeColor,
                                )),
                          ],
                        ),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Single submission row for teacher view ────────────────────────────────────

class _SubmissionRow extends StatelessWidget {
  final Map<String, dynamic> submission;
  final Color typeColor;
  const _SubmissionRow(
      {required this.submission, required this.typeColor});

  @override
  Widget build(BuildContext context) {
    final name     = (submission['display_name'] ?? submission['username'] ?? 'Student') as String;
    final desc     = submission['task_description'] as String? ?? '';
    final photoUrl = submission['proof_url']        as String?;
    final submittedAt = submission['submitted_at']  as String?;

    String timeAgo = '';
    if (submittedAt != null) {
      final dt   = DateTime.tryParse(submittedAt)?.toLocal();
      final diff = dt != null ? DateTime.now().difference(dt) : Duration.zero;
      if (diff.inMinutes < 60) {
        timeAgo = '${diff.inMinutes}m ago';
      } else if (diff.inHours < 24) {
        timeAgo = '${diff.inHours}h ago';
      } else {
        timeAgo = '${diff.inDays}d ago';
      }
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Photo thumbnail (or placeholder)
          GestureDetector(
            onTap: photoUrl != null
                ? () => _showPhoto(context, photoUrl, name)
                : null,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: photoUrl != null
                  ? Image.network(
                      photoUrl,
                      width: 64,
                      height: 64,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => _photoPlaceholder(),
                    )
                  : _photoPlaceholder(),
            ),
          ),
          const SizedBox(width: 10),
          // Name + description + time
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        name,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.darkSlate,
                        ),
                      ),
                    ),
                    if (timeAgo.isNotEmpty)
                      Text(
                        timeAgo,
                        style: const TextStyle(
                            fontSize: 10, color: AppTheme.gray400),
                      ),
                  ],
                ),
                if (desc.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    desc,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppTheme.gray400,
                      height: 1.4,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                if (photoUrl != null) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.photo_rounded,
                          size: 11, color: typeColor),
                      const SizedBox(width: 3),
                      Text(
                        'Tap photo to view',
                        style: TextStyle(
                            fontSize: 10,
                            color: typeColor,
                            fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _photoPlaceholder() => Container(
        width: 64,
        height: 64,
        color: AppTheme.bgTint1,
        child: const Icon(Icons.image_outlined,
            color: AppTheme.gray300, size: 28),
      );

  void _showPhoto(BuildContext context, String url, String studentName) {
    showDialog<void>(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                url,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const Center(
                  child: Text('Could not load photo',
                      style: TextStyle(color: Colors.white)),
                ),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                      color: Colors.black54, shape: BoxShape.circle),
                  child: const Icon(Icons.close,
                      color: Colors.white, size: 18),
                ),
              ),
            ),
            Positioned(
              bottom: 8,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    studentName,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Create challenge bottom sheet ─────────────────────────────────────────────

class _CreateChallengeSheet extends ConsumerStatefulWidget {
  final WidgetRef ref;
  const _CreateChallengeSheet({required this.ref});

  @override
  ConsumerState<_CreateChallengeSheet> createState() =>
      _CreateChallengeSheetState();
}

class _CreateChallengeSheetState
    extends ConsumerState<_CreateChallengeSheet> {
  final _titleCtrl = TextEditingController();
  final _descCtrl  = TextEditingController();
  final _xpCtrl    = TextEditingController(text: '50');
  bool _saving     = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _xpCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) return;
    final xp = int.tryParse(_xpCtrl.text) ?? 50;

    setState(() => _saving = true);
    try {
      final now = DateTime.now();
      await ref.read(challengeActionsProvider.notifier).createChallenge(
            type:        'weekly',
            title:       title,
            description: _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
            xpReward:    xp,
            weekStart:   now.subtract(Duration(days: now.weekday - 1)),
            weekEnd:     now.add(Duration(days: 7 - now.weekday)),
          );
      if (mounted) Navigator.pop(context);
    } catch (_) {
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Container(
      margin: EdgeInsets.only(bottom: bottom),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.gray200,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'New Weekly Challenge',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppTheme.darkSlate,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Students in your class will see this challenge in their Learn tab.',
              style: TextStyle(fontSize: 12, color: AppTheme.gray400),
            ),
            const SizedBox(height: 20),

            // Title
            const Text(
              'TITLE',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppTheme.gray400,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _titleCtrl,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: 'e.g. Walk to school 5 days',
                filled: true,
                fillColor: AppTheme.bgTint1,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppTheme.borderLight),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppTheme.borderLight),
                ),
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 12),
              ),
            ),
            const SizedBox(height: 12),

            // Description
            const Text(
              'DESCRIPTION (optional)',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppTheme.gray400,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _descCtrl,
              maxLines: 2,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: 'More details about the challenge…',
                filled: true,
                fillColor: AppTheme.bgTint1,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppTheme.borderLight),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppTheme.borderLight),
                ),
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 12),
              ),
            ),
            const SizedBox(height: 12),

            // XP reward
            const Text(
              'XP REWARD',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppTheme.gray400,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _xpCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: '50',
                suffixText: 'XP',
                filled: true,
                fillColor: AppTheme.bgTint1,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppTheme.borderLight),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppTheme.borderLight),
                ),
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 12),
              ),
            ),
            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saving ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: _saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2),
                      )
                    : const Text(
                        'Create Challenge',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w700),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Shared small widgets ──────────────────────────────────────────────────────

class _Chip extends StatelessWidget {
  final String label;
  final Color color;
  const _Chip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class _StudentRow extends StatelessWidget {
  final String name;
  final int xp;
  final bool checkedIn;
  final String co2;
  const _StudentRow({
    required this.name,
    required this.xp,
    required this.checkedIn,
    required this.co2,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: checkedIn ? AppTheme.bgMint : AppTheme.gray200,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.person_rounded,
              color: checkedIn ? AppTheme.primary : AppTheme.gray400,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.darkSlate,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '$xp XP',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.gray400,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 72,
            child: Text(
              co2,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: checkedIn ? AppTheme.primary : AppTheme.gray400,
              ),
              textAlign: TextAlign.right,
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            checkedIn
                ? Icons.check_circle_rounded
                : Icons.radio_button_unchecked_rounded,
            color: checkedIn ? AppTheme.primary : AppTheme.gray300,
            size: 22,
          ),
        ],
      ),
    );
  }
}

class _TaskVerifyBanner extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(pendingTaskCountProvider);
    return GestureDetector(
      onTap: () => context.push(AppRoutes.teacherTaskVerify),
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: count > 0 ? AppTheme.bgOrange : AppTheme.bgMint,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: count > 0 ? AppTheme.borderOrange : AppTheme.borderLight,
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.task_alt_rounded,
              color:
                  count > 0 ? const Color(0xFFD97706) : AppTheme.primary,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                count > 0
                    ? '$count task${count == 1 ? '' : 's'} waiting for review'
                    : 'No pending task submissions',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: count > 0
                      ? const Color(0xFFD97706)
                      : AppTheme.primary,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color:
                  count > 0 ? const Color(0xFFD97706) : AppTheme.primary,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
