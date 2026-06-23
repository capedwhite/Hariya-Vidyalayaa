import 'dart:convert';
import 'dart:typed_data';

import 'package:csv/csv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../data/class_repository.dart';

// ── Models ────────────────────────────────────────────────────────────────────

class TeacherCsvRow {
  final int rowIndex;
  final String displayName;
  final String username;
  final String pin;
  final String className;

  const TeacherCsvRow({
    required this.rowIndex,
    required this.displayName,
    required this.username,
    required this.pin,
    required this.className,
  });

  bool get isValid =>
      displayName.isNotEmpty &&
      username.isNotEmpty &&
      pin.isNotEmpty &&
      pin.length == 6 &&
      int.tryParse(pin) != null &&
      className.isNotEmpty;

  String? get validationError {
    if (displayName.isEmpty) return 'Missing display name';
    if (username.isEmpty) return 'Missing username';
    if (pin.isEmpty) return 'Missing PIN';
    if (pin.length != 6 || int.tryParse(pin) == null) {
      return 'PIN must be 6 digits';
    }
    if (className.isEmpty) return 'Missing class name';
    return null;
  }
}

class TeacherUploadResult {
  final TeacherCsvRow row;
  final bool success;
  /// True when the teacher was linked to a class (existing or newly created).
  final bool classFound;
  /// True when the class did not exist yet and was auto-created.
  final bool classCreated;
  final String? teacherId;
  final String? errorMessage;

  const TeacherUploadResult({
    required this.row,
    required this.success,
    required this.classFound,
    this.classCreated = false,
    this.teacherId,
    this.errorMessage,
  });
}

enum BulkUploadPhase { idle, previewing, uploading, done }

class BulkUploadState {
  final BulkUploadPhase phase;
  final List<TeacherCsvRow> rows;
  final List<TeacherUploadResult> results;
  final int currentProcessingIndex;
  final String? parseError;

  const BulkUploadState({
    required this.phase,
    required this.rows,
    required this.results,
    required this.currentProcessingIndex,
    this.parseError,
  });

  factory BulkUploadState.initial() => const BulkUploadState(
        phase: BulkUploadPhase.idle,
        rows: [],
        results: [],
        currentProcessingIndex: -1,
      );

  int get validRowCount => rows.where((r) => r.isValid).length;
  int get invalidRowCount => rows.where((r) => !r.isValid).length;
  int get successCount => results.where((r) => r.success).length;
  int get failedCount => results.where((r) => !r.success).length;
  int get assignedCount => results.where((r) => r.success && r.classFound).length;
  int get unassignedCount =>
      results.where((r) => r.success && !r.classFound).length;
  int get classesCreatedCount =>
      results.where((r) => r.success && r.classCreated).length;
}

// ── Notifier ──────────────────────────────────────────────────────────────────

class BulkUploadNotifier extends StateNotifier<BulkUploadState> {
  BulkUploadNotifier() : super(BulkUploadState.initial());

  void parseCsv(Uint8List bytes) {
    try {
      final content = utf8.decode(bytes, allowMalformed: true);
      final normalized =
          content.replaceAll('\r\n', '\n').replaceAll('\r', '\n');

      final allRows = const CsvToListConverter().convert(
        normalized,
        eol: '\n',
        shouldParseNumbers: false, // keep PINs as strings — avoids leading-zero loss
      );

      if (allRows.isEmpty) {
        state = BulkUploadState(
          phase: BulkUploadPhase.idle,
          rows: const [],
          results: const [],
          currentProcessingIndex: -1,
          parseError: 'The file appears to be empty.',
        );
        return;
      }

      // Detect and skip header row
      int dataStart = 0;
      final first =
          allRows[0].map((e) => e.toString().toLowerCase().trim()).toList();
      if (first.any((c) => c == 'display_name' || c == 'username')) {
        dataStart = 1;
      }

      final parsed = <TeacherCsvRow>[];
      for (int i = dataStart; i < allRows.length; i++) {
        final row = allRows[i];
        if (row.isEmpty || row.every((e) => e.toString().trim().isEmpty)) {
          continue;
        }
        parsed.add(TeacherCsvRow(
          rowIndex: i + 1,
          displayName: row.isNotEmpty ? row[0].toString().trim() : '',
          username: row.length > 1 ? row[1].toString().trim() : '',
          pin: row.length > 2 ? row[2].toString().trim() : '',
          className: row.length > 3 ? row[3].toString().trim() : '',
        ));
      }

      if (parsed.isEmpty) {
        state = BulkUploadState(
          phase: BulkUploadPhase.idle,
          rows: const [],
          results: const [],
          currentProcessingIndex: -1,
          parseError: 'No data rows found after the header.',
        );
        return;
      }

      state = BulkUploadState(
        phase: BulkUploadPhase.previewing,
        rows: parsed,
        results: const [],
        currentProcessingIndex: -1,
      );
    } catch (e) {
      state = BulkUploadState(
        phase: BulkUploadPhase.idle,
        rows: const [],
        results: const [],
        currentProcessingIndex: -1,
        parseError: 'Could not read the file: $e',
      );
    }
  }

  Future<void> processUpload(String schoolId) async {
    final validRows = state.rows.where((r) => r.isValid).toList();
    if (validRows.isEmpty) return;

    state = BulkUploadState(
      phase: BulkUploadPhase.uploading,
      rows: state.rows,
      results: const [],
      currentProcessingIndex: 0,
    );

    final supabase = Supabase.instance.client;
    final results = <TeacherUploadResult>[];

    for (int i = 0; i < validRows.length; i++) {
      final row = validRows[i];

      state = BulkUploadState(
        phase: BulkUploadPhase.uploading,
        rows: state.rows,
        results: List.unmodifiable(results),
        currentProcessingIndex: i,
      );

      try {
        // 1. Create auth account + user_profile via edge function
        final response = await supabase.functions.invoke(
          'create-teacher',
          body: {
            'display_name': row.displayName,
            'username': row.username,
            'pin': row.pin,
            'school_id': schoolId,
          },
        );

        final data =
            (response.data as Map?)?.cast<String, dynamic>() ?? {};

        if (response.status != 200) {
          results.add(TeacherUploadResult(
            row: row,
            success: false,
            classFound: false,
            errorMessage: data['error']?.toString() ??
                'Server error (${response.status})',
          ));
          continue;
        }

        final teacherId = data['id'] as String;

        // 2. Ensure class exists — creates it automatically if missing
        final classResult = await ensureClass(
          supabase,
          row.className,
          schoolId,
        );

        // 3. Assign teacher to class — update both tables
        await Future.wait([
          supabase
              .from('classes')
              .update({'teacher_id': teacherId})
              .eq('id', classResult.id),
          supabase
              .from('user_profiles')
              .update({'class_id': classResult.id})
              .eq('id', teacherId),
        ]);

        results.add(TeacherUploadResult(
          row: row,
          success: true,
          classFound: true,
          classCreated: classResult.created,
          teacherId: teacherId,
        ));
      } catch (e) {
        results.add(TeacherUploadResult(
          row: row,
          success: false,
          classFound: false,
          errorMessage: e.toString(),
        ));
      }
    }

    // Append invalid rows as failures (they were skipped above)
    for (final row in state.rows.where((r) => !r.isValid)) {
      results.add(TeacherUploadResult(
        row: row,
        success: false,
        classFound: false,
        errorMessage: row.validationError ?? 'Invalid row data',
      ));
    }

    state = BulkUploadState(
      phase: BulkUploadPhase.done,
      rows: state.rows,
      results: List.unmodifiable(results),
      currentProcessingIndex: -1,
    );
  }

  void reset() => state = BulkUploadState.initial();
}

final bulkUploadProvider =
    StateNotifierProvider.autoDispose<BulkUploadNotifier, BulkUploadState>(
  (_) => BulkUploadNotifier(),
);
