import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/app_theme.dart';
import '../../../../core/router/app_router.dart';
import '../../../../generated/l10n/app_localizations.dart';
import '../../../../shared/providers/user_profile_provider.dart';
import '../../data/class_repository.dart';
import '../providers/teacher_management_provider.dart';
import '../widgets/principal_bottom_nav.dart';

class PrincipalTeachersScreen extends ConsumerStatefulWidget {
  const PrincipalTeachersScreen({super.key});

  @override
  ConsumerState<PrincipalTeachersScreen> createState() =>
      _PrincipalTeachersScreenState();
}

class _PrincipalTeachersScreenState
    extends ConsumerState<PrincipalTeachersScreen> {
  String? _deletingId;

  Future<void> _confirmDelete(TeacherInfo teacher, String schoolId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(AppLocalizations.of(context).removeTeacherDialogTitle,
            style: const TextStyle(fontWeight: FontWeight.w800)),
        content: Text(
          'This will permanently delete ${teacher.displayName}\'s account'
          '${teacher.className != null ? ' and unlink them from ${teacher.className}' : ''}.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppLocalizations.of(context).commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppLocalizations.of(context).commonRemove,
                style: const TextStyle(
                    color: Colors.red, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _deletingId = teacher.id);
    try {
      await deleteTeacher(teacher.id);
      ref.invalidate(schoolTeachersProvider(schoolId));
      ref.invalidate(schoolClassesProvider(schoolId));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _deletingId = null);
    }
  }

  void _showAddSheet(String schoolId, List<ClassInfo> classes) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddTeacherSheet(
        schoolId: schoolId,
        classes: classes,
        onSuccess: () {
          ref.invalidate(schoolTeachersProvider(schoolId));
          ref.invalidate(schoolClassesProvider(schoolId));
        },
      ),
    );
  }

  void _showEditSheet(
      TeacherInfo teacher, String schoolId, List<ClassInfo> classes) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _EditTeacherSheet(
        teacher: teacher,
        schoolId: schoolId,
        classes: classes,
        onSuccess: () {
          ref.invalidate(schoolTeachersProvider(schoolId));
          ref.invalidate(schoolClassesProvider(schoolId));
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(currentUserProfileProvider);

    return profileAsync.when(
      loading: () => const Scaffold(
        body:
            Center(child: CircularProgressIndicator(color: AppTheme.primary)),
      ),
      error: (e, _) => Scaffold(body: Center(child: Text('$e'))),
      data: (profile) {
        final schoolId = profile?['school_id'] as String? ?? '';
        final teachersAsync = ref.watch(schoolTeachersProvider(schoolId));
        final classesAsync = ref.watch(schoolClassesProvider(schoolId));

        return Scaffold(
          backgroundColor: const Color(0xFFF4FBF8),
          bottomNavigationBar: const PrincipalBottomNav(currentIndex: 1),
          body: SafeArea(
            child: teachersAsync.when(
              loading: () => const Center(
                  child:
                      CircularProgressIndicator(color: AppTheme.primary)),
              error: (e, _) => Center(child: Text('$e')),
              data: (teachers) {
                final classes = classesAsync.value ?? [];
                return CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Teachers',
                              style: TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w900,
                                color: AppTheme.darkSlate,
                              ),
                            ),
                            Text(
                              '${teachers.length} teacher${teachers.length == 1 ? '' : 's'} in your school',
                              style: TextStyle(
                                  fontSize: 13, color: AppTheme.gray400),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                        child: Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => context
                                    .push(AppRoutes.principalBulkUpload),
                                icon: const Icon(Icons.upload_file_rounded,
                                    size: 18),
                                label: Text(AppLocalizations.of(context).uploadCsvButton),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppTheme.primary,
                                  side: const BorderSide(
                                      color: AppTheme.primary),
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 12),
                                  shape: RoundedRectangleBorder(
                                      borderRadius:
                                          BorderRadius.circular(12)),
                                  textStyle: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () =>
                                    _showAddSheet(schoolId, classes),
                                icon: const Icon(Icons.person_add_rounded,
                                    size: 18),
                                label: Text(AppLocalizations.of(context).addTeacherButton),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.primary,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 12),
                                  shape: RoundedRectangleBorder(
                                      borderRadius:
                                          BorderRadius.circular(12)),
                                  textStyle: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SliverToBoxAdapter(child: SizedBox(height: 16)),
                    if (teachers.isEmpty)
                      SliverFillRemaining(
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.people_outline_rounded,
                                  size: 64, color: AppTheme.gray300),
                              const SizedBox(height: 16),
                              const Text(
                                'No teachers yet',
                                style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.darkSlate),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Upload a CSV or add a teacher manually',
                                style: TextStyle(
                                    fontSize: 13, color: AppTheme.gray400),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (_, i) => _TeacherCard(
                              teacher: teachers[i],
                              isDeleting: _deletingId == teachers[i].id,
                              onEdit: () => _showEditSheet(
                                  teachers[i], schoolId, classes),
                              onDelete: () =>
                                  _confirmDelete(teachers[i], schoolId),
                            ),
                            childCount: teachers.length,
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }
}

// ── Teacher card ──────────────────────────────────────────────────────────────

class _TeacherCard extends StatelessWidget {
  final TeacherInfo teacher;
  final bool isDeleting;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _TeacherCard({
    required this.teacher,
    required this.isDeleting,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final initial = teacher.displayName.isNotEmpty
        ? teacher.displayName[0].toUpperCase()
        : '?';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
      child: isDeleting
          ? const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: CircularProgressIndicator(
                    color: AppTheme.primary, strokeWidth: 2),
              ),
            )
          : Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: AppTheme.bgMint,
                    shape: BoxShape.circle,
                    border:
                        Border.all(color: AppTheme.borderMint, width: 2),
                  ),
                  child: Center(
                    child: Text(
                      initial,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        teacher.displayName,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.darkSlate,
                        ),
                      ),
                      Text(
                        '@${teacher.username}',
                        style: TextStyle(
                            fontSize: 12, color: AppTheme.gray400),
                      ),
                      const SizedBox(height: 6),
                      if (teacher.className != null)
                        Row(
                          children: [
                            _Chip(teacher.className!, AppTheme.bgMint,
                                AppTheme.primary),
                            const SizedBox(width: 6),
                            _Chip(teacher.classCode ?? '',
                                AppTheme.bgBlue, AppTheme.infoBlue),
                          ],
                        )
                      else
                        _Chip('No class assigned',
                            const Color(0xFFFFF7ED), Colors.orange),
                    ],
                  ),
                ),
                Column(
                  children: [
                    _ActionBtn(
                      icon: Icons.edit_rounded,
                      color: AppTheme.infoBlue,
                      bg: AppTheme.bgBlue,
                      onTap: onEdit,
                    ),
                    const SizedBox(height: 6),
                    _ActionBtn(
                      icon: Icons.delete_outline_rounded,
                      color: Colors.red,
                      bg: const Color(0xFFFFF0F0),
                      onTap: onDelete,
                    ),
                  ],
                ),
              ],
            ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final Color bg;
  final Color fg;
  const _Chip(this.label, this.bg, this.fg);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
      child: Text(label,
          style: TextStyle(
              fontSize: 11, fontWeight: FontWeight.w700, color: fg)),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color bg;
  final VoidCallback onTap;
  const _ActionBtn(
      {required this.icon,
      required this.color,
      required this.bg,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
            color: bg, borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, color: color, size: 16),
      ),
    );
  }
}

// ── Add Teacher bottom sheet ──────────────────────────────────────────────────

class _AddTeacherSheet extends StatefulWidget {
  final String schoolId;
  final List<ClassInfo> classes;
  final VoidCallback onSuccess;

  const _AddTeacherSheet({
    required this.schoolId,
    required this.classes,
    required this.onSuccess,
  });

  @override
  State<_AddTeacherSheet> createState() => _AddTeacherSheetState();
}

class _AddTeacherSheetState extends State<_AddTeacherSheet> {
  final _displayNameCtrl = TextEditingController();
  final _usernameCtrl = TextEditingController();
  final _pinCtrl = TextEditingController();
  final _newClassCtrl = TextEditingController();
  String? _selectedClassId;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _displayNameCtrl.dispose();
    _usernameCtrl.dispose();
    _pinCtrl.dispose();
    _newClassCtrl.dispose();
    super.dispose();
  }

  bool get _canSubmit {
    if (_displayNameCtrl.text.trim().isEmpty) return false;
    if (_usernameCtrl.text.trim().isEmpty) return false;
    if (_pinCtrl.text.length != 6) return false;
    if (_selectedClassId == '__new__' &&
        _newClassCtrl.text.trim().isEmpty) {
      return false;
    }
    return true;
  }

  Future<void> _submit() async {
    if (!_canSubmit) return;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final supabase = Supabase.instance.client;
      final displayName = _displayNameCtrl.text.trim();
      final username = _usernameCtrl.text.trim().toLowerCase();
      final pin = _pinCtrl.text.trim();
      final schoolId = widget.schoolId;

      // 1. Resolve class — find existing or auto-create
      String? classId;
      if (_selectedClassId != null && _selectedClassId != '__new__') {
        classId = _selectedClassId;
      } else if (_selectedClassId == '__new__') {
        final result = await ensureClass(
            supabase, _newClassCtrl.text.trim(), schoolId);
        classId = result.id;
      }

      // 2. Create teacher + assign class in one edge function call (service role
      //    handles the user_profiles.class_id update — Flutter client can't do it).
      final createBody = <String, dynamic>{
        'display_name': displayName,
        'username': username,
        'pin': pin,
        'school_id': schoolId,
      };
      if (classId != null) createBody['class_id'] = classId;

      final response = await supabase.functions.invoke(
        'create-teacher',
        body: createBody,
      );

      final data =
          (response.data as Map?)?.cast<String, dynamic>() ?? {};
      if (response.status != 200) {
        throw Exception(data['error'] ?? 'Failed to create teacher');
      }

      widget.onSuccess();
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(24, 12, 24, 24 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SheetHandle(),
            const SizedBox(height: 20),
            const Text(
              'Add Teacher',
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.darkSlate),
            ),
            const SizedBox(height: 20),
            _SheetField(
              controller: _displayNameCtrl,
              label: 'Display Name',
              hint: 'Ram Bahadur Shrestha',
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 14),
            _SheetField(
              controller: _usernameCtrl,
              label: 'Username',
              hint: 'teacher1',
              onChanged: (v) {
                final lower = v.toLowerCase();
                if (lower != v) {
                  _usernameCtrl.value = _usernameCtrl.value.copyWith(
                    text: lower,
                    selection:
                        TextSelection.collapsed(offset: lower.length),
                  );
                }
                setState(() {});
              },
            ),
            const SizedBox(height: 14),
            _SheetField(
              controller: _pinCtrl,
              label: 'PIN (6 digits)',
              hint: '••••••',
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(6),
              ],
              obscureText: true,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 14),
            _ClassDropdown(
              label: 'Assign to Class',
              value: _selectedClassId,
              classes: widget.classes,
              showCreateNew: true,
              onChanged: (v) => setState(() => _selectedClassId = v),
            ),
            if (_selectedClassId == '__new__') ...[
              const SizedBox(height: 14),
              _SheetField(
                controller: _newClassCtrl,
                label: 'New Class Name',
                hint: 'Class 10A',
                onChanged: (_) => setState(() {}),
              ),
            ],
            _ErrorBanner(message: _error),
            const SizedBox(height: 24),
            _SubmitButton(
              label: 'Create Teacher',
              loading: _loading,
              enabled: _canSubmit,
              onTap: _submit,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Edit Teacher bottom sheet ─────────────────────────────────────────────────

class _EditTeacherSheet extends StatefulWidget {
  final TeacherInfo teacher;
  final String schoolId;
  final List<ClassInfo> classes;
  final VoidCallback onSuccess;

  const _EditTeacherSheet({
    required this.teacher,
    required this.schoolId,
    required this.classes,
    required this.onSuccess,
  });

  @override
  State<_EditTeacherSheet> createState() => _EditTeacherSheetState();
}

class _EditTeacherSheetState extends State<_EditTeacherSheet> {
  late final TextEditingController _displayNameCtrl;
  String? _selectedClassId;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _displayNameCtrl =
        TextEditingController(text: widget.teacher.displayName);
    _selectedClassId = widget.teacher.classId;
  }

  @override
  void dispose() {
    _displayNameCtrl.dispose();
    super.dispose();
  }

  bool get _hasChanges =>
      _displayNameCtrl.text.trim() != widget.teacher.displayName ||
      _selectedClassId != widget.teacher.classId;

  Future<void> _save() async {
    if (!_hasChanges) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final newName = _displayNameCtrl.text.trim();
      final nameChanged =
          newName.isNotEmpty && newName != widget.teacher.displayName;
      final classChanged = _selectedClassId != widget.teacher.classId;

      await updateTeacherFields(
        widget.teacher.id,
        displayName: nameChanged ? newName : null,
        updateClass: classChanged,
        newClassId: classChanged ? _selectedClassId : null,
      );
      widget.onSuccess();
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(24, 12, 24, 24 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SheetHandle(),
            const SizedBox(height: 20),
            const Text(
              'Edit Teacher',
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.darkSlate),
            ),
            const SizedBox(height: 4),
            Text('@${widget.teacher.username}',
                style:
                    TextStyle(fontSize: 13, color: AppTheme.gray400)),
            const SizedBox(height: 20),
            _SheetField(
              controller: _displayNameCtrl,
              label: 'Display Name',
              hint: 'Full name',
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 14),
            _ClassDropdown(
              label: 'Assigned Class',
              value: _selectedClassId,
              classes: widget.classes,
              showCreateNew: false,
              onChanged: (v) => setState(() => _selectedClassId = v),
            ),
            _ErrorBanner(message: _error),
            const SizedBox(height: 24),
            _SubmitButton(
              label: 'Save Changes',
              loading: _loading,
              enabled: true,
              onTap: _save,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Shared sheet widgets ──────────────────────────────────────────────────────

class _SheetHandle extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: AppTheme.gray300,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}

class _SheetField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final bool obscureText;
  final ValueChanged<String> onChanged;

  const _SheetField({
    required this.controller,
    required this.label,
    required this.hint,
    this.keyboardType,
    this.inputFormatters,
    this.obscureText = false,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      obscureText: obscureText,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        filled: true,
        fillColor: AppTheme.bgTint1,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }
}

/// Controlled dropdown that avoids the deprecated `value` parameter on
/// `DropdownButtonFormField` by using `DropdownButton` inside `InputDecorator`.
class _ClassDropdown extends StatelessWidget {
  final String label;
  final String? value;
  final List<ClassInfo> classes;
  final bool showCreateNew;
  final ValueChanged<String?> onChanged;

  const _ClassDropdown({
    required this.label,
    required this.value,
    required this.classes,
    required this.showCreateNew,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: AppTheme.bgTint1,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),
      child: DropdownButton<String?>(
        value: value,
        isExpanded: true,
        underline: const SizedBox.shrink(),
        items: [
          DropdownMenuItem(
            value: null,
            child: Text(AppLocalizations.of(context).dropdownNoClass),
          ),
          ...classes.map((c) => DropdownMenuItem(
                value: c.id,
                child: Text(c.name),
              )),
          if (showCreateNew)
            const DropdownMenuItem(
              value: '__new__',
              child: Text(
                '+ Create new class',
                style: TextStyle(
                    color: AppTheme.primary, fontWeight: FontWeight.w700),
              ),
            ),
        ],
        onChanged: onChanged,
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String? message;
  const _ErrorBanner({this.message});

  @override
  Widget build(BuildContext context) {
    if (message == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF0F0),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(message!,
            style: const TextStyle(color: Colors.red, fontSize: 13)),
      ),
    );
  }
}

class _SubmitButton extends StatelessWidget {
  final String label;
  final bool loading;
  final bool enabled;
  final VoidCallback onTap;

  const _SubmitButton({
    required this.label,
    required this.loading,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: (enabled && !loading) ? onTap : null,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        elevation: 0,
      ),
      child: loading
          ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                  color: Colors.white, strokeWidth: 2),
            )
          : Text(label,
              style: const TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w700)),
    );
  }
}
