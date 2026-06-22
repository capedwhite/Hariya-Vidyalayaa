import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/app_theme.dart';
import '../../../../core/router/app_router.dart';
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
    final dashAsync = ref.watch(teacherDashboardProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF4FBF8),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            dashAsync.when(
              loading: () => _buildHeader(total: 0, checkedIn: 0),
              error: (_, _) => _buildHeader(total: 0, checkedIn: 0),
              data: (d) => _buildHeader(
                  total: d.totalStudents, checkedIn: d.checkedInToday),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
              child: TextField(
                onChanged: (v) => setState(() => _search = v),
                decoration: InputDecoration(
                  hintText: 'Search students...',
                  prefixIcon:
                      const Icon(Icons.search_rounded, color: AppTheme.gray400),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: AppTheme.borderLight),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: AppTheme.borderLight),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 12),
                ),
              ),
            ),
            const SizedBox(height: 12),
            _TaskVerifyBanner(),
            // Column headers
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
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
            Expanded(
              child: dashAsync.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator(color: AppTheme.primary)),
                error: (e, _) =>
                    Center(child: Text('$e', style: const TextStyle(color: Colors.red))),
                data: (data) {
                  final filtered = data.allStudents
                      .where((s) {
                        final name = ((s['display_name'] ?? s['username']) as String? ?? '')
                            .toLowerCase();
                        return name.contains(_search.toLowerCase());
                      })
                      .toList();

                  if (filtered.isEmpty) {
                    return Center(
                      child: Text(
                        _search.isEmpty ? 'No students in class' : 'No results',
                        style: TextStyle(color: AppTheme.gray400),
                      ),
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 80),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (_, i) {
                      final s = filtered[i];
                      final name = (s['display_name'] ?? s['username']) as String? ?? 'Student';
                      final xp = s['total_xp'] as int? ?? 0;
                      final isIn = s['is_checked_in'] as bool? ?? false;
                      final co2 = s['co2_today'] as double?;
                      return _StudentRow(
                        name: name,
                        xp: xp,
                        checkedIn: isIn,
                        co2: co2 != null ? '${co2.toStringAsFixed(2)} kg' : '—',
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const TeacherBottomNav(currentIndex: 3),
    );
  }

  Widget _buildHeader({required int total, required int checkedIn}) {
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
              _Chip(label: '$total total', color: AppTheme.gray400),
              const SizedBox(width: 8),
              _Chip(label: '$checkedIn checked in', color: AppTheme.primary),
            ],
          ),
        ],
      ),
    );
  }
}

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
                ),
                Text(
                  '$xp XP',
                  style: TextStyle(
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

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
      child: GestureDetector(
        onTap: () => context.push(AppRoutes.teacherTaskVerify),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                color: count > 0 ? const Color(0xFFD97706) : AppTheme.primary,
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
                color: count > 0 ? const Color(0xFFD97706) : AppTheme.primary,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
