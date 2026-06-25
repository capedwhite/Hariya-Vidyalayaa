import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/app_theme.dart';
import '../../../../generated/l10n/app_localizations.dart';
import '../../../../shared/providers/user_profile_provider.dart';
import '../providers/bulk_upload_provider.dart';

class PrincipalBulkUploadScreen extends ConsumerWidget {
  const PrincipalBulkUploadScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final phase = ref.watch(bulkUploadProvider.select((s) => s.phase));

    return PopScope(
      canPop: phase != BulkUploadPhase.uploading,
      child: Scaffold(
        backgroundColor: const Color(0xFFF4FBF8),
        appBar: AppBar(
          title: const Text(
            'Upload Teachers',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
          ),
          backgroundColor: AppTheme.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          automaticallyImplyLeading: phase != BulkUploadPhase.uploading,
        ),
        body: switch (phase) {
          BulkUploadPhase.idle       => const _IdleView(),
          BulkUploadPhase.previewing => const _PreviewView(),
          BulkUploadPhase.uploading  => const _UploadingView(),
          BulkUploadPhase.done       => const _ResultsView(),
        },
      ),
    );
  }
}

// ── Idle ─────────────────────────────────────────────────────────────────────

class _IdleView extends ConsumerWidget {
  const _IdleView();

  Future<void> _pickFile(BuildContext context, WidgetRef ref) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv'],
      withData: true,
    );

    if (result == null) return;

    final bytes = result.files.first.bytes;
    if (bytes == null) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).couldNotReadFile)),
        );
      }
      return;
    }

    ref.read(bulkUploadProvider.notifier).parseCsv(bytes);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final parseError = ref.watch(bulkUploadProvider.select((s) => s.parseError));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // How it works
          _SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'How it works',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.darkSlate,
                  ),
                ),
                const SizedBox(height: 14),
                _Step(number: 1, text: 'Prepare a CSV file with teacher information'),
                _Step(number: 2, text: 'Upload the file — we will show a preview first'),
                _Step(number: 3, text: 'Confirm to create all accounts at once'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Format reference
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.bgMint,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.borderMint),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Required CSV format',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primary,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppTheme.borderMint),
                  ),
                  child: const Text(
                    'display_name, username, pin, class_name\n'
                    'Ram Bahadur Shrestha, teacher1, 123456, Class 9A\n'
                    'Sita Devi Karki, teacher2, 654321, Class 9B',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 11,
                      color: AppTheme.darkSlate,
                      height: 1.7,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _Hint('PIN must be exactly 6 digits'),
                _Hint('class_name must match an existing class in your school'),
                _Hint('Header row is optional but recommended'),
              ],
            ),
          ),
          if (parseError != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF0F0),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.red.shade200),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      parseError,
                      style: const TextStyle(color: Colors.red, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 28),
          ElevatedButton.icon(
            onPressed: () => _pickFile(context, ref),
            icon: const Icon(Icons.upload_file_rounded, size: 20),
            label: const Text(
              'Pick CSV File',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              elevation: 0,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Preview ───────────────────────────────────────────────────────────────────

class _PreviewView extends ConsumerWidget {
  const _PreviewView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(bulkUploadProvider);
    final schoolId =
        ref.watch(currentUserProfileProvider).value?['school_id'] as String? ?? '';

    return Column(
      children: [
        // Summary bar
        Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Row(
            children: [
              _CountChip(
                count: state.validRowCount,
                label: AppLocalizations.of(context).csvValidLabel,
                color: AppTheme.primary,
                bg: AppTheme.bgMint,
              ),
              const SizedBox(width: 10),
              if (state.invalidRowCount > 0)
                _CountChip(
                  count: state.invalidRowCount,
                  label: AppLocalizations.of(context).csvInvalidLabel,
                  color: Colors.red.shade700,
                  bg: const Color(0xFFFFF0F0),
                ),
              const Spacer(),
              Text(
                AppLocalizations.of(context).csvRowsTotal(state.rows.length),
                style: const TextStyle(fontSize: 12, color: AppTheme.gray400),
              ),
            ],
          ),
        ),
        // Table
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: const BoxDecoration(
                    color: AppTheme.darkSlate,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
                  ),
                  child: Row(
                    children: [
                      _TH('Display Name', flex: 3),
                      _TH('Username', flex: 2),
                      _TH('PIN', flex: 2),
                      _TH('Class', flex: 2),
                      _TH('', flex: 1),
                    ],
                  ),
                ),
                // Rows
                ...state.rows.asMap().entries.map((e) {
                  return _PreviewRow(row: e.value, isLast: e.key == state.rows.length - 1);
                }),
                if (state.invalidRowCount > 0) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF7ED),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.orange.shade200),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.warning_amber_rounded, color: Colors.orange.shade700, size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${state.invalidRowCount} invalid row${state.invalidRowCount == 1 ? '' : 's'} will be skipped.',
                            style: TextStyle(fontSize: 12, color: Colors.orange.shade800),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        // Action bar
        SafeArea(
          child: Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => ref.read(bulkUploadProvider.notifier).reset(),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.textMuted,
                      side: BorderSide(color: AppTheme.borderMid),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text(AppLocalizations.of(context).commonCancel),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: state.validRowCount == 0 || schoolId.isEmpty
                        ? null
                        : () => ref.read(bulkUploadProvider.notifier).processUpload(schoolId),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    child: Text(
                      'Upload ${state.validRowCount} Teacher${state.validRowCount == 1 ? '' : 's'}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _PreviewRow extends StatelessWidget {
  final TeacherCsvRow row;
  final bool isLast;
  const _PreviewRow({required this.row, required this.isLast});

  @override
  Widget build(BuildContext context) {
    final valid = row.isValid;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: valid ? Colors.white : const Color(0xFFFFF7ED),
        border: Border(
          left: const BorderSide(color: AppTheme.borderLight),
          right: const BorderSide(color: AppTheme.borderLight),
          bottom: BorderSide(color: AppTheme.borderLight),
        ),
        borderRadius: isLast
            ? const BorderRadius.vertical(bottom: Radius.circular(14))
            : BorderRadius.zero,
      ),
      child: Row(
        children: [
          Expanded(flex: 3, child: _TD(row.displayName)),
          Expanded(flex: 2, child: _TD(row.username)),
          Expanded(flex: 2, child: _TD(row.pin)),
          Expanded(flex: 2, child: _TD(row.className)),
          Expanded(
            flex: 1,
            child: valid
                ? const Icon(Icons.check_circle_outline, color: AppTheme.primary, size: 16)
                : Tooltip(
                    message: row.validationError ?? 'Invalid',
                    child: Icon(Icons.warning_amber_rounded,
                        color: Colors.orange.shade700, size: 16),
                  ),
          ),
        ],
      ),
    );
  }
}

// ── Uploading ────────────────────────────────────────────────────────────────

class _UploadingView extends ConsumerWidget {
  const _UploadingView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(bulkUploadProvider);
    final validRows = state.rows.where((r) => r.isValid).toList();
    final total = validRows.length;
    final processed = state.results.length;
    final idx = state.currentProcessingIndex;
    final current = (idx >= 0 && idx < validRows.length) ? validRows[idx] : null;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(color: AppTheme.primary, strokeWidth: 3),
            const SizedBox(height: 32),
            const Text(
              'Creating teacher accounts…',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppTheme.darkSlate,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '$processed of $total',
              style: const TextStyle(
                fontSize: 42,
                fontWeight: FontWeight.w900,
                color: AppTheme.primary,
                height: 1,
              ),
            ),
            if (current != null) ...[
              const SizedBox(height: 8),
              Text(
                current.displayName,
                style: TextStyle(fontSize: 14, color: AppTheme.gray400),
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: 28),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: total > 0 ? processed / total : 0,
                minHeight: 10,
                backgroundColor: AppTheme.gray200,
                color: AppTheme.primary,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Do not close the app',
              style: TextStyle(fontSize: 12, color: Colors.red),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Results ───────────────────────────────────────────────────────────────────

class _ResultsView extends ConsumerWidget {
  const _ResultsView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(bulkUploadProvider);
    final totalAttempted = state.rows.where((r) => r.isValid).length;

    return Column(
      children: [
        // Header summary
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppTheme.primary, AppTheme.darkTeal],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            children: [
              const Icon(Icons.task_alt_rounded, color: Colors.white, size: 44),
              const SizedBox(height: 12),
              Text(
                '${state.successCount} of $totalAttempted teachers created',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                alignment: WrapAlignment.center,
                children: [
                  _ResultChip(
                    '${state.assignedCount} assigned',
                    Icons.link_rounded,
                    Colors.white.withValues(alpha: 0.9),
                  ),
                  if (state.classesCreatedCount > 0)
                    _ResultChip(
                      '${state.classesCreatedCount} classes created',
                      Icons.add_box_outlined,
                      Colors.white.withValues(alpha: 0.9),
                    ),
                  if (state.unassignedCount > 0)
                    _ResultChip(
                      '${state.unassignedCount} unassigned',
                      Icons.link_off_rounded,
                      Colors.orange.shade200,
                    ),
                  if (state.failedCount > 0)
                    _ResultChip(
                      '${state.failedCount} failed',
                      Icons.error_outline,
                      Colors.red.shade200,
                    ),
                ],
              ),
            ],
          ),
        ),
        // Per-teacher result list
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: state.results.length,
            itemBuilder: (_, i) => _ResultCard(result: state.results[i]),
          ),
        ),
        // Done button
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            child: ElevatedButton(
              onPressed: () {
                ref.read(bulkUploadProvider.notifier).reset();
                context.pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 52),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                elevation: 0,
              ),
              child: const Text(
                'Done',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ResultCard extends StatelessWidget {
  final TeacherUploadResult result;
  const _ResultCard({required this.result});

  @override
  Widget build(BuildContext context) {
    final row = result.row;

    final Color borderColor;
    final Color bgColor;
    final IconData icon;
    final Color iconColor;
    final String statusLabel;

    if (result.success && result.classFound && result.classCreated) {
      borderColor = AppTheme.borderMint;
      bgColor = AppTheme.bgMint;
      icon = Icons.check_circle_rounded;
      iconColor = AppTheme.primary;
      statusLabel = 'Assigned — new class "${row.className}" created';
    } else if (result.success && result.classFound) {
      borderColor = AppTheme.borderMint;
      bgColor = AppTheme.bgMint;
      icon = Icons.check_circle_rounded;
      iconColor = AppTheme.primary;
      statusLabel = 'Assigned to ${row.className}';
    } else if (result.success && !result.classFound) {
      borderColor = Colors.orange.shade200;
      bgColor = const Color(0xFFFFF7ED);
      icon = Icons.warning_amber_rounded;
      iconColor = Colors.orange.shade700;
      statusLabel = result.errorMessage ?? 'Created but unassigned';
    } else {
      borderColor = Colors.red.shade200;
      bgColor = const Color(0xFFFFF0F0);
      icon = Icons.cancel_rounded;
      iconColor = Colors.red.shade600;
      statusLabel = result.errorMessage ?? 'Failed';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  row.displayName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.darkSlate,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '@${row.username}  ·  ${row.className}',
                  style: TextStyle(fontSize: 12, color: AppTheme.gray400),
                ),
                const SizedBox(height: 4),
                Text(
                  statusLabel,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: iconColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Small shared widgets ──────────────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  final Widget child;
  const _SectionCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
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
      child: child,
    );
  }
}

class _Step extends StatelessWidget {
  final int number;
  final String text;
  const _Step({required this.number, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 22,
            height: 22,
            decoration: const BoxDecoration(color: AppTheme.primary, shape: BoxShape.circle),
            child: Center(
              child: Text(
                '$number',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Text(text, style: const TextStyle(fontSize: 13, color: AppTheme.darkSlate)),
            ),
          ),
        ],
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  final String text;
  const _Hint(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: Icon(Icons.circle, size: 5, color: AppTheme.primary),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
            ),
          ),
        ],
      ),
    );
  }
}

class _CountChip extends StatelessWidget {
  final int count;
  final String label;
  final Color color;
  final Color bg;
  const _CountChip({
    required this.count,
    required this.label,
    required this.color,
    required this.bg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '$count $label',
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: color),
      ),
    );
  }
}

class _TH extends StatelessWidget {
  final String text;
  final int flex;
  const _TH(this.text, {required this.flex});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: Colors.white70,
          letterSpacing: 0.3,
        ),
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

class _TD extends StatelessWidget {
  final String text;
  const _TD(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text.isEmpty ? '—' : text,
      style: TextStyle(
        fontSize: 12,
        color: text.isEmpty ? AppTheme.gray400 : AppTheme.darkSlate,
      ),
      overflow: TextOverflow.ellipsis,
    );
  }
}

class _ResultChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  const _ResultChip(this.label, this.icon, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
        ],
      ),
    );
  }
}
