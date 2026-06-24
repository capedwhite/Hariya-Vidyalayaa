import 'dart:convert';
import 'dart:io';

import '../../../core/env.dart';

// ── Input ─────────────────────────────────────────────────────────────────────

class StudentWeekInput {
  final String username;
  final int daysCheckedIn;
  final double totalCo2Kg;
  final double co2SavedKg;
  final double co2ChangePercent;
  final double energySavedKwh;
  final double wasteAvoidedKgCo2;
  final int greenDays;
  final int meatDays;
  final int veganDays;
  final int highWasteDays;
  final int weekXp;
  final int classRank;
  final int classTotalStudents;
  final Map<String, int> transportCounts;

  const StudentWeekInput({
    required this.username,
    required this.daysCheckedIn,
    required this.totalCo2Kg,
    required this.co2SavedKg,
    required this.co2ChangePercent,
    required this.energySavedKwh,
    required this.wasteAvoidedKgCo2,
    required this.greenDays,
    required this.meatDays,
    required this.veganDays,
    required this.highWasteDays,
    required this.weekXp,
    required this.classRank,
    required this.classTotalStudents,
    required this.transportCounts,
  });
}

// ── Output ────────────────────────────────────────────────────────────────────

class AiItem {
  final String emoji;
  final String text;
  const AiItem({required this.emoji, required this.text});
}

class GeminiStudentAnalysis {
  final String weeklyNarrative;
  final List<AiItem> insights;
  final List<AiItem> suggestions;
  final String motivationalLine;

  const GeminiStudentAnalysis({
    required this.weeklyNarrative,
    required this.insights,
    required this.suggestions,
    required this.motivationalLine,
  });

  static const empty = GeminiStudentAnalysis(
    weeklyNarrative: '',
    insights: [],
    suggestions: [],
    motivationalLine: '',
  );
}

// ── Service ───────────────────────────────────────────────────────────────────

class StudentGeminiService {
  static const _model = 'gemini-2.5-flash';
  static const _apiKey = Env.geminiApiKey;
  static const _geminiUrl =
      'https://generativelanguage.googleapis.com/v1beta/models/$_model:generateContent?key=$_apiKey';

  static const _systemInstruction =
      'You are "Hariya AI", a friendly and encouraging climate coach for school students '
      'aged 12–18 in Nepal. Your tone is warm, positive, and educational — never preachy. '
      'You understand Nepal deeply: '
      'transport options like Sajha Yatayat buses, microbuses, Safa Tempo (electric three-wheelers), '
      'walking through Kathmandu hills, and cycling; '
      'traditional food like dal bhat, sel roti, chiura, momos; '
      'seasonal patterns like monsoon, winter fog affecting commutes; '
      'Nepal\'s high-hydro clean grid electricity. '
      'Always write in English. Mention Nepal context naturally, not forcefully. '
      'Never use markdown, asterisks, bullet symbols, or code fences. '
      'Return ONLY a valid JSON object exactly matching the requested schema.';

  // ── Prompt ──────────────────────────────────────────────────────────────────

  static String _buildPrompt(StudentWeekInput d) {
    final changeText = d.co2ChangePercent == 0
        ? 'same as last week'
        : d.co2ChangePercent > 0
            ? '${d.co2ChangePercent.abs().toStringAsFixed(0)}% better than last week'
            : '${d.co2ChangePercent.abs().toStringAsFixed(0)}% worse than last week';

    final transportDesc = d.transportCounts.isEmpty
        ? 'no data'
        : d.transportCounts.entries
            .map((e) => '${e.value} day(s) of ${e.key}')
            .join(', ');

    final otherMealDays =
        (d.daysCheckedIn - d.meatDays - d.veganDays).clamp(0, 7);

    return '''
Analyze this Nepali school student's carbon footprint for the past 7 days.

STUDENT PROFILE:
Name: ${d.username}
Days checked in: ${d.daysCheckedIn} out of 7

CARBON STATS:
Total CO2 this week: ${d.totalCo2Kg.toStringAsFixed(2)} kg
CO2 saved vs Nepal urban baseline (2.5 kg/day): ${d.co2SavedKg.toStringAsFixed(2)} kg
Week-over-week change: $changeText

TRANSPORT:
Breakdown: $transportDesc
Green commute days (walking or cycling): ${d.greenDays}
Energy saved from green transport: ${d.energySavedKwh.toStringAsFixed(2)} kWh

FOOD:
Meat meal days: ${d.meatDays}
Vegan or vegetarian days: ${d.veganDays}
Other meal days: $otherMealDays

WASTE:
High-waste days: ${d.highWasteDays}
Waste CO2 avoided vs baseline: ${d.wasteAvoidedKgCo2.toStringAsFixed(2)} kg

GAMIFICATION:
XP earned this week: ${d.weekXp}
Class rank: ${d.classRank} of ${d.classTotalStudents} students

INSTRUCTIONS:
1. weekly_narrative: Write 2 to 3 sentences. Mention their single biggest eco win this week. Point out one specific area to improve. End with a motivating line. Keep it personal and reference Nepal context naturally if it fits.
2. insights: Exactly 3 items. One about transport habits, one about food choices, one about waste or energy. Each 1 to 2 sentences. Be specific, use the actual numbers provided above.
3. suggestions: Exactly 3 items. Each must be a single concrete, achievable action. Tie at least one to XP or badges. Keep them fresh and specific to this student's weak spots.

Return ONLY this JSON with no extra text:
{
  "weekly_narrative": "...",
  "insights": [
    {"emoji": "...", "text": "..."},
    {"emoji": "...", "text": "..."},
    {"emoji": "...", "text": "..."}
  ],
  "suggestions": [
    {"emoji": "...", "text": "..."},
    {"emoji": "...", "text": "..."},
    {"emoji": "...", "text": "..."}
  ],
  "motivational_line": "<one uplifting sentence tailored to this student's week — reference a specific win or improvement area>"
}''';
  }

  // ── HTTP call ────────────────────────────────────────────────────────────────

  static Future<GeminiStudentAnalysis> analyze(StudentWeekInput input) async {
    final body = jsonEncode({
      'system_instruction': {
        'parts': [
          {'text': _systemInstruction},
        ],
      },
      'contents': [
        {
          'role': 'user',
          'parts': [
            {'text': _buildPrompt(input)},
          ],
        },
      ],
      'generationConfig': {
        'temperature': 0.35,
        'topP': 0.85,
        'maxOutputTokens': 1024,
      },
    });

    final client = HttpClient();
    try {
      final request = await client.postUrl(Uri.parse(_geminiUrl));
      request.headers
        ..set(HttpHeaders.contentTypeHeader, 'application/json')
        ..set(HttpHeaders.acceptHeader, 'application/json');
      request.write(body);

      final response = await request.close();
      final raw = await response.transform(utf8.decoder).join();

      if (response.statusCode != 200) {
        throw Exception('Gemini ${response.statusCode}: $raw');
      }

      final data = jsonDecode(raw) as Map<String, dynamic>;
      final candidates = (data['candidates'] as List?) ?? [];
      if (candidates.isEmpty) throw Exception('No candidates from Gemini');

      final content = candidates.first['content'] as Map<String, dynamic>?;
      final parts = (content?['parts'] as List?) ?? [];
      String? text;
      for (final p in parts) {
        final t = (p as Map<String, dynamic>)['text'] as String?;
        if (t != null && t.isNotEmpty) {
          text = t.trim();
          break;
        }
      }
      if (text == null || text.isEmpty) throw Exception('Empty Gemini text');

      // Strip markdown fences if the model wraps the JSON anyway
      if (text.startsWith('```')) {
        text = text
            .replaceFirst(RegExp(r'^```[a-z]*\n?'), '')
            .replaceFirst(RegExp(r'```$'), '')
            .trim();
      }

      final start = text.indexOf('{');
      final end   = text.lastIndexOf('}');
      if (start == -1 || end == -1) throw const FormatException('No JSON object');
      final json = jsonDecode(text.substring(start, end + 1)) as Map<String, dynamic>;

      return GeminiStudentAnalysis(
        weeklyNarrative:  (json['weekly_narrative']  as String?) ?? '',
        insights:          _parseItems(json['insights']),
        suggestions:       _parseItems(json['suggestions']),
        motivationalLine: (json['motivational_line'] as String?) ?? '',
      );
    } on FormatException {
      rethrow;
    } finally {
      client.close();
    }
  }

  static List<AiItem> _parseItems(dynamic raw) {
    if (raw is! List) return [];
    return raw.map((e) {
      final m = e as Map<String, dynamic>;
      return AiItem(
        emoji: (m['emoji'] as String?) ?? '💡',
        text:  (m['text']  as String?) ?? '',
      );
    }).where((i) => i.text.isNotEmpty).toList();
  }
}
