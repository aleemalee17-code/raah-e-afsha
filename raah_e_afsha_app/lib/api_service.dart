// ============================================================
//  API Service — بیک اینڈ سے ڈیٹا لانا
//
//  بیس URL: http://10.0.2.2:8000
//  Android emulator میں 10.0.2.2 host machine کا مخصوص alias ہے
// ============================================================

import 'dart:convert';
import 'package:flutter/foundation.dart'; // debugPrint
import 'package:http/http.dart' as http;

const _kBaseUrl = 'http://10.0.2.2:8000';
const _kTimeout = Duration(seconds: 10);

// ─────────────────────────────────────────────────────────────
// GET /lessons کا ہر آئٹم (مختصر — صرف فہرست کے لیے)
// first_letter: backend SPLIT_PART(takhti_letters,'|',1) سے
// ─────────────────────────────────────────────────────────────
class ApiLesson {
  final String lessonId;       // "QQ-01"
  final int    lessonNumber;   // 1, 2, 3 …
  final String lessonTitle;    // "مفرد حروف بالترتیب"  (اردو)
  final String lessonTitleEn;  // "Letters (In Order)"   (انگریزی)
  final String lessonType;     // "huroof" | "harakat" | "tajweed" …
  final String firstLetter;    // پہلا تختی حرف مثلاً "ا"

  const ApiLesson({
    required this.lessonId,
    required this.lessonNumber,
    required this.lessonTitle,
    required this.lessonTitleEn,
    required this.lessonType,
    required this.firstLetter,
  });

  factory ApiLesson.fromJson(Map<String, dynamic> json) {
    return ApiLesson(
      lessonId:      json['lesson_id']?.toString()       ?? '',
      lessonNumber:  int.tryParse(json['lesson_number'].toString()) ?? 0,
      lessonTitle:   json['lesson_title']?.toString()    ?? '',
      lessonTitleEn: json['lesson_title_en']?.toString() ?? '',
      lessonType:    json['lesson_type']?.toString()     ?? '',
      firstLetter:   json['first_letter']?.toString()   ?? '',
    );
  }
}

// ─────────────────────────────────────────────────────────────
// GET /lessons/{lesson_id} کا مکمل جواب (تفصیل اسکرین کے لیے)
// hidayat      — اردو ہدایت کا متن
// takhtiLetters — عربی حروف کی فہرست  ["ا","ب","ت",…]
// ─────────────────────────────────────────────────────────────
class ApiLessonDetail {
  final String       lessonId;
  final int          lessonNumber;
  final String       lessonTitle;    // اردو عنوان
  final String       lessonTitleEn;  // انگریزی عنوان
  final String       lessonType;
  final String       hidayat;        // اردو ہدایت
  final String       hidayatEn;      // انگریزی ہدایت
  final List<String> takhtiLetters;

  const ApiLessonDetail({
    required this.lessonId,
    required this.lessonNumber,
    required this.lessonTitle,
    required this.lessonTitleEn,
    required this.lessonType,
    required this.hidayat,
    required this.hidayatEn,
    required this.takhtiLetters,
  });

  factory ApiLessonDetail.fromJson(Map<String, dynamic> json) {
    // API تخطی حروف کو JSON array کی صورت دیتا ہے
    final rawLetters = json['takhti_letters'];
    final List<String> letters = rawLetters is List
        ? rawLetters.map((e) => e.toString()).toList()
        : <String>[];

    return ApiLessonDetail(
      lessonId:      json['lesson_id']?.toString()       ?? '',
      lessonNumber:  int.tryParse(json['lesson_number'].toString()) ?? 0,
      lessonTitle:   json['lesson_title']?.toString()    ?? '',
      lessonTitleEn: json['lesson_title_en']?.toString() ?? '',
      lessonType:    json['lesson_type']?.toString()     ?? '',
      hidayat:       json['hidayat']?.toString()         ?? '',
      hidayatEn:     json['hidayat_en']?.toString()      ?? '',
      takhtiLetters: letters,
    );
  }
}

// ─────────────────────────────────────────────────────────────
// GET /lessons → List<ApiLesson>
// ─────────────────────────────────────────────────────────────
Future<List<ApiLesson>> fetchLessons() async {
  final uri = Uri.parse('$_kBaseUrl/lessons');
  debugPrint('[API] GET $uri');

  try {
    final response = await http.get(uri).timeout(_kTimeout);
    debugPrint('[API] status: ${response.statusCode}');
    debugPrint('[API] body (first 300): '
        '${response.body.substring(0, response.body.length.clamp(0, 300))}');

    if (response.statusCode != 200) {
      throw Exception('سرور نے غلطی دی (${response.statusCode}): ${response.body}');
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final raw  = body['lessons'] as List<dynamic>;
    debugPrint('[API] parsed ${raw.length} lessons');

    return raw
        .map((e) => ApiLesson.fromJson(e as Map<String, dynamic>))
        .toList();
  } catch (e, stack) {
    debugPrint('[API] ERROR: $e');
    debugPrint('[API] STACK: $stack');
    rethrow;
  }
}

// ─────────────────────────────────────────────────────────────
// GET /lessons/{lessonId} → ApiLessonDetail
// ─────────────────────────────────────────────────────────────
Future<ApiLessonDetail> fetchLessonDetail(String lessonId) async {
  final uri = Uri.parse('$_kBaseUrl/lessons/$lessonId');
  debugPrint('[API] GET $uri');

  try {
    final response = await http.get(uri).timeout(_kTimeout);
    debugPrint('[API] detail status: ${response.statusCode}');

    if (response.statusCode != 200) {
      throw Exception('سبق نہ مل سکا (${response.statusCode})');
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    return ApiLessonDetail.fromJson(body);
  } catch (e, stack) {
    debugPrint('[API] ERROR: $e');
    debugPrint('[API] STACK: $stack');
    rethrow;
  }
}
