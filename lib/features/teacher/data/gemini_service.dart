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
  })  : editedQuestion      = question,
        editedOptionA       = optionA,
        editedOptionB       = optionB,
        editedOptionC       = optionC,
        editedOptionD       = optionD,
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
      question:      question      ?? this.question,
      optionA:       optionA       ?? this.optionA,
      optionB:       optionB       ?? this.optionB,
      optionC:       optionC       ?? this.optionC,
      optionD:       optionD       ?? this.optionD,
      correctOption: correctOption ?? this.correctOption,
      explanation:   explanation   ?? this.explanation,
    );
  }
}

class GeminiService {
  static const _model  = 'gemini-1.5-flash';
  static const _apiKey = Env.geminiApiKey;
  static const _url    =
      'https://generativelanguage.googleapis.com/v1beta/models/$_model:generateContent?key=$_apiKey';

  static const _systemInstruction =
      'You are an educational quiz creator for a school climate and sustainability '
      'app used by students aged 12–18 in Nepal. You create clear, factual, and '
      'age-appropriate multiple-choice questions focused on climate change, carbon '
      'footprints, and environmental sustainability in Nepal\'s context '
      '(Himalayan glaciers, monsoon patterns, hydropower, deforestation, etc.).';

  static String _buildPrompt(String topic) => '''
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

  /// Calls the Gemini REST API and returns parsed questions.
  /// Throws on network error or invalid JSON.
  static Future<List<QuizQuestion>> generateQuestions(String topic) async {
    final body = jsonEncode({
      'system_instruction': {
        'parts': [{'text': _systemInstruction}]
      },
      'contents': [
        {
          'role': 'user',
          'parts': [{'text': _buildPrompt(topic)}],
        }
      ],
      'generationConfig': {
        'temperature':     0.4,
        'topP':            0.9,
        'maxOutputTokens': 2048,
      },
    });

    final client  = HttpClient();
    final request = await client.postUrl(Uri.parse(_url));
    request.headers
      ..set(HttpHeaders.contentTypeHeader, 'application/json')
      ..set(HttpHeaders.acceptHeader, 'application/json');
    request.write(body);

    final response     = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();
    client.close();

    if (response.statusCode != 200) {
      throw Exception('Gemini API error ${response.statusCode}: $responseBody');
    }

    final data = jsonDecode(responseBody) as Map<String, dynamic>;
    final text = (data['candidates'] as List).first['content']['parts'].first['text'] as String;

    // Extract the JSON array robustly — ignore any surrounding text Gemini adds
    final start = text.indexOf('[');
    final end   = text.lastIndexOf(']');
    if (start == -1 || end == -1) {
      throw const FormatException('Gemini did not return a JSON array');
    }

    final jsonArray = jsonDecode(text.substring(start, end + 1)) as List;
    return jsonArray.map((e) {
      final m = e as Map<String, dynamic>;
      return QuizQuestion(
        question:      m['question']      as String,
        optionA:       m['option_a']      as String,
        optionB:       m['option_b']      as String,
        optionC:       m['option_c']      as String,
        optionD:       m['option_d']      as String,
        correctOption: m['correct_option'] as String,
        explanation:   m['explanation']   as String,
      );
    }).toList();
  }
}
