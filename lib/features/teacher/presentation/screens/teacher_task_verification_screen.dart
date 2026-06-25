import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/app_theme.dart';
import '../../../../generated/l10n/app_localizations.dart';
import '../../../../features/gamification/gamification_service.dart';
import '../providers/task_submissions_provider.dart';
import '_teacher_bottom_nav.dart';

class TeacherTaskVerificationScreen extends ConsumerWidget {
  const TeacherTaskVerificationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final asyncTasks = ref.watch(pendingTasksProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF4FBF8),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 12, 20, 0),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back_rounded,
                        color: AppTheme.darkSlate),
                  ),
                  Expanded(
                    child: Text(
                      l.taskVerificationTitle,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.darkSlate,
                      ),
                    ),
                  ),
                  asyncTasks.when(
                    data: (tasks) => tasks.isEmpty
                        ? const SizedBox.shrink()
                        : _PendingBadge(count: tasks.length),
                    loading: () => const SizedBox.shrink(),
                    error: (_, _) => const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: asyncTasks.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator(color: AppTheme.primary)),
                error: (e, _) => Center(
                  child: Text('Error: $e',
                      style: const TextStyle(color: Colors.red)),
                ),
                data: (tasks) => tasks.isEmpty
                    ? _EmptyState()
                    : ListView.separated(
                        padding:
                            const EdgeInsets.fromLTRB(20, 8, 20, 100),
                        itemCount: tasks.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: 12),
                        itemBuilder: (_, i) => _TaskCard(task: tasks[i]),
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

// ── Pending badge ─────────────────────────────────────────────────────────────

class _PendingBadge extends StatelessWidget {
  final int count;
  const _PendingBadge({required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.bgOrange,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.borderOrange),
      ),
      child: Text(
        AppLocalizations.of(context).teacherPendingCount(count),
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: Color(0xFFD97706),
        ),
      ),
    );
  }
}

// ── Empty state ───────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: const BoxDecoration(
              color: AppTheme.bgMint,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.task_alt_rounded,
                color: AppTheme.primary, size: 44),
          ),
          const SizedBox(height: 20),
          Text(
            AppLocalizations.of(context).allCaughtUpTitle,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppTheme.darkSlate,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            AppLocalizations.of(context).noPendingTasks,
            style: const TextStyle(fontSize: 14, color: AppTheme.gray400),
          ),
        ],
      ),
    );
  }
}

// ── Task card ─────────────────────────────────────────────────────────────────

class _TaskCard extends ConsumerStatefulWidget {
  final Map<String, dynamic> task;
  const _TaskCard({required this.task});

  @override
  ConsumerState<_TaskCard> createState() => _TaskCardState();
}

class _TaskCardState extends ConsumerState<_TaskCard> {
  bool _actionTaken = false;
  bool _processing  = false;

  Future<void> _approve() async {
    if (_processing) return;
    setState(() => _processing = true);
    try {
      await ref.read(taskVerificationProvider.notifier).approve(
            submissionId:  widget.task['id'] as String,
            studentUserId: widget.task['user_id'] as String,
            xpReward:      GamificationService.xpTaskVerified,
          );
      if (mounted) setState(() => _actionTaken = true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
        setState(() => _processing = false);
      }
    }
  }

  Future<void> _reject() async {
    if (_processing) return;
    setState(() => _processing = true);
    try {
      await ref.read(taskVerificationProvider.notifier).reject(
            submissionId: widget.task['id'] as String,
          );
      if (mounted) setState(() => _actionTaken = true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
        setState(() => _processing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_actionTaken) return const SizedBox.shrink();

    final name        = widget.task['display_name'] as String? ?? 'Student';
    final description = widget.task['task_description'] as String? ?? '';
    final submittedAt = widget.task['submitted_at'] as String? ?? '';

    final dateLabel = submittedAt.isNotEmpty
        ? _formatDate(submittedAt)
        : '';

    return AnimatedOpacity(
      opacity: _processing ? 0.5 : 1.0,
      duration: const Duration(milliseconds: 300),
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Student + date
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    color: AppTheme.bgMint,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      name.isNotEmpty ? name[0].toUpperCase() : '?',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.darkSlate,
                        ),
                      ),
                      if (dateLabel.isNotEmpty)
                        Text(
                          dateLabel,
                          style: TextStyle(
                              fontSize: 11, color: AppTheme.gray400),
                        ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppTheme.bgOrange,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.borderOrange),
                  ),
                  child: Text(
                    AppLocalizations.of(context).statusPending,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFD97706),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Task description
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.borderLight),
              ),
              child: Text(
                description,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppTheme.darkSlate,
                  height: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 12),

            // XP reward note
            Text(
              AppLocalizations.of(context).taskApproveXpAward(GamificationService.xpTaskVerified),
              style: const TextStyle(
                  fontSize: 11, color: AppTheme.gray400),
            ),
            const SizedBox(height: 12),

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: _ActionBtn(
                    label: AppLocalizations.of(context).rejectButton,
                    icon: Icons.close_rounded,
                    color: const Color(0xFFEF4444),
                    bg: const Color(0xFFFEE2E2),
                    disabled: _processing,
                    onTap: _reject,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ActionBtn(
                    label: AppLocalizations.of(context).approveButton,
                    icon: Icons.check_rounded,
                    color: AppTheme.primary,
                    bg: AppTheme.bgMint,
                    disabled: _processing,
                    onTap: _approve,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static String _formatDate(String iso) {
    try {
      final d = DateTime.parse(iso).toLocal();
      final months = [
        '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      return '${d.day} ${months[d.month]}, ${d.year}';
    } catch (_) {
      return '';
    }
  }
}

class _ActionBtn extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final Color bg;
  final bool disabled;
  final VoidCallback onTap;
  const _ActionBtn({
    required this.label,
    required this.icon,
    required this.color,
    required this.bg,
    required this.disabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: disabled ? null : onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
