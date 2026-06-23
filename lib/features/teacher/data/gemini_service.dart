import 'dart:convert';
import 'dart:io';

import '../../../core/env.dart';

class QuizQuestion {
  final String question;
  final String optionA;
  final String optionB;
  final String optionC;
  final String optionD;
  final String correctOption; // 'a' | 'b' | 'c' | 'd'
  final String explanation;

  // Mutable so teacher can edit before saving
  String editedQuestion;
  String editedOptionA;
  String editedOptionB;
  String editedOptionC;
  String editedOptionD;
  String editedCorrectOption;

  QuizQuestion({
    required this.question,
    required this.optionA,
    required this.optionB,
    required this.optionC,
    required this.optionD,
    required this.correctOption,
    required this.explanation,
  }) : editedQuestion = question,
       editedOptionA = optionA,
       editedOptionB = optionB,
       editedOptionC = optionC,
       editedOptionD = optionD,
       editedCorrectOption = correctOption;

  QuizQuestion copyWith({
    String? question,
    String? optionA,
    String? optionB,
    String? optionC,
    String? optionD,
    String? correctOption,
    String? explanation,
  }) {
    return QuizQuestion(
      question: question ?? this.question,
      optionA: optionA ?? this.optionA,
      optionB: optionB ?? this.optionB,
      optionC: optionC ?? this.optionC,
      optionD: optionD ?? this.optionD,
      correctOption: correctOption ?? this.correctOption,
      explanation: explanation ?? this.explanation,
    );
  }
}

class GeminiService {
  static const _model = 'gemini-2.5-flash';
  static const _apiKey = Env.geminiApiKey;
  static const _geminiUrl =
      'https://generativelanguage.googleapis.com/v1beta/models/$_model:generateContent?key=$_apiKey';

  static const _supadataUrl =
      'https://api.supadata.ai/v1/youtube/transcript';

  static const _systemInstruction =
      'You are an educational quiz creator for a school climate and sustainability '
      'app used by students aged 12–18 in Nepal. You create clear, factual, and '
      'age-appropriate multiple-choice questions focused on climate change, carbon '
      'footprints, and environmental sustainability in Nepal\'s context '
      '(Himalayan glaciers, monsoon patterns, hydropower, deforestation, etc.).';

  // ── Topic-based prompt (5 questions) ─────────────────────────────────────────

  static String _buildTopicPrompt(String topic) =>
      '''
Generate exactly 5 multiple-choice quiz questions on the topic: "$topic".

Requirements:
- Questions must be clear, factual, and suitable for students aged 12–18
- Connect questions to Nepal's real-world environmental context where relevant
- Each question has exactly 4 options (a, b, c, d); only ONE is correct
- Include a brief explanation (1–2 sentences) for the correct answer

IMPORTANT: Return ONLY a valid JSON array — no markdown, no code fences, no extra text.

JSON structure:
[
  {
    "question": "...",
    "option_a": "...",
    "option_b": "...",
    "option_c": "...",
    "option_d": "...",
    "correct_option": "a",
    "explanation": "..."
  }
]
''';

  // ── Transcript-based prompt (10 questions) ────────────────────────────────

  static String _buildTranscriptPrompt(String transcript) =>
      'Based on this video transcript, generate 10 multiple choice questions. '
      'Each question must have 4 options (a, b, c, d), one correct answer and a brief explanation. '
      'Return only a JSON array with fields: question, option_a, option_b, option_c, option_d, correct_option, explanation.\n\n'
      'Transcript: $transcript';

  static Map<String, dynamic> _buildTranscriptRequestBody(String transcript) {
    return {
      'contents': [
        {
          'role': 'user',
          'parts': [
            {'text': _buildTranscriptPrompt(transcript)},
          ],
        },
      ],
      'generation_config': {'temperature': 0.3, 'max_output_tokens': 4096},
    };
  }

  // ── Public API ───────────────────────────────────────────────────────────────

  /// Fetches transcript from YouTube video URL via Supabase edge function,
  /// then generates 10 quiz questions from the transcript using Gemini.
  static Future<List<QuizQuestion>> generateQuestionsFromVideoUrl(
    String videoUrl,
    String videoTitle,
  ) async {
    try {
      // Step 1: Fetch transcript from Supadata
      final transcript = await _fetchTranscriptFromSupadata(videoUrl);

      // Step 2: Generate quiz questions from transcript using Gemini
      return await _callGemini(
        jsonEncode(_buildTranscriptRequestBody(transcript)),
      );
    } on HttpException catch (e) {
      throw Exception(
        'Could not generate quiz for "$videoTitle". '
        'Make sure the YouTube video has captions enabled and is public. '
        'Details: ${e.message}',
      );
    } catch (e) {
      throw Exception(
        'Could not generate quiz for "$videoTitle". '
        'Make sure the YouTube video has captions enabled and is public. '
        'Details: $e',
      );
    }
  }

  /// Fetches the YouTube video transcript from Supadata API.
  /// Response shape: { "content": [{ "text": "..." }, ...] }
  static Future<String> _fetchTranscriptFromSupadata(String videoUrl) async {
    final client = HttpClient();
    try {
      final uri = Uri.parse(
        '$_supadataUrl?url=${Uri.encodeComponent(videoUrl)}',
      );
      final request = await client.getUrl(uri);
      request.headers
        ..set(HttpHeaders.acceptHeader, 'application/json')
        ..set('x-api-key', Env.supadataApiKey);

      final response = await request.close();
      final responseBody = await response.transform(utf8.decoder).join();

      if (response.statusCode != 200) {
        throw Exception(
          'Supadata returned ${response.statusCode}. '
          'Make sure the video is public and has captions. '
          'Details: $responseBody',
        );
      }

      final data = jsonDecode(responseBody) as Map<String, dynamic>;
      final content = data['content'] as List?;
      if (content == null || content.isEmpty) {
        throw Exception(
          'No transcript content returned. '
          'The video may not have captions enabled.',
        );
      }

      final transcript = content
          .map((e) => (e as Map<String, dynamic>)['text'] as String? ?? '')
          .where((t) => t.isNotEmpty)
          .join(' ');

      if (transcript.isEmpty) {
        throw Exception('Transcript is empty after joining all segments.');
      }

      return transcript;
    } finally {
      client.close();
    }
  }

  /// Generates 5 quiz questions on a free-text [topic].
  static Future<List<QuizQuestion>> generateQuestions(String topic) async {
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
            {'text': _buildTopicPrompt(topic)},
          ],
        },
      ],
      'generationConfig': {
        'temperature': 0.4,
        'topP': 0.9,
        'maxOutputTokens': 2048,
      },
    });
    return _callGemini(body);
  }

  // ── Shared Gemini HTTP call ───────────────────────────────────────────────────

  static Future<List<QuizQuestion>> _callGemini(String body) async {
    final client = HttpClient();
    try {
      final request = await client.postUrl(Uri.parse(_geminiUrl));
      request.headers
        ..set(HttpHeaders.contentTypeHeader, 'application/json')
        ..set(HttpHeaders.acceptHeader, 'application/json');
      request.write(body);

      final response = await request.close();
      final responseBody = await response.transform(utf8.decoder).join();

      if (response.statusCode != 200) {
        throw Exception(
          'Gemini rejected the video request (${response.statusCode}). '
          'Please try a different public YouTube video. '
          'Details: $responseBody',
        );
      }

      final data = jsonDecode(responseBody) as Map<String, dynamic>;
      final candidates = data['candidates'] as List?;
      if (candidates == null || candidates.isEmpty) {
        throw Exception(
          'Gemini could not process this video. '
          'Please try a different public YouTube video.',
        );
      }

      final content = candidates.first['content'] as Map<String, dynamic>?;
      final parts = content?['parts'] as List?;
      String? text;
      if (parts != null) {
        for (final part in parts) {
          final map = part as Map<String, dynamic>;
          final candidateText = map['text'] as String?;
          if (candidateText != null && candidateText.isNotEmpty) {
            text = candidateText;
            break;
          }
        }
      }

      if (text == null || text.isEmpty) {
        throw Exception(
          'Gemini returned an empty response for this video. '
          'Please try a different public YouTube video.',
        );
      }

      final start = text.indexOf('[');
      final end = text.lastIndexOf(']');
      if (start == -1 || end == -1 || end < start) {
        throw const FormatException('Gemini did not return a JSON array');
      }

      final jsonArray = jsonDecode(text.substring(start, end + 1)) as List;
      return jsonArray.map((e) {
        final m = e as Map<String, dynamic>;
        return QuizQuestion(
          question: m['question'] as String,
          optionA: m['option_a'] as String,
          optionB: m['option_b'] as String,
          optionC: m['option_c'] as String,
          optionD: m['option_d'] as String,
          correctOption: m['correct_option'] as String,
          explanation: (m['explanation'] as String?) ?? '',
        );
      }).toList();
    } on FormatException catch (e) {
      throw Exception(
        'Gemini returned malformed quiz data for this video. '
        'Please try a different public YouTube video. '
        'Details: ${e.message}',
      );
    } finally {
      client.close();
    }
  }
}
