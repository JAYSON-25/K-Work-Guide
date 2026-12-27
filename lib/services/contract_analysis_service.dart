import 'dart:convert';
import 'dart:io';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:http/http.dart' as http;
import '../models/risk_item.dart';

class ContractSummary {
  final String employer;      // 고용주
  final String jobTitle;      // 직종
  final String salary;        // 임금
  final String workHours;     // 근무시간
  final String workPlace;     // 근무장소
  final String contractPeriod; // 계약기간
  final String overview;      // 전체 요약 한 문장

  const ContractSummary({
    required this.employer,
    required this.jobTitle,
    required this.salary,
    required this.workHours,
    required this.workPlace,
    required this.contractPeriod,
    required this.overview,
  });

  factory ContractSummary.empty() => const ContractSummary(
    employer: '-', jobTitle: '-', salary: '-',
    workHours: '-', workPlace: '-', contractPeriod: '-',
    overview: '',
  );

  factory ContractSummary.fromJson(Map<String, dynamic> json) {
    return ContractSummary(
      employer: json['employer'] ?? '-',
      jobTitle: json['job_title'] ?? '-',
      salary: json['salary'] ?? '-',
      workHours: json['work_hours'] ?? '-',
      workPlace: json['work_place'] ?? '-',
      contractPeriod: json['contract_period'] ?? '-',
      overview: json['overview'] ?? '',
    );
  }
}

class _ClassifiedResult {
  final List<String> dangerSentences;
  final List<String> warningSentences;
  final List<String> salarySentences;

  _ClassifiedResult({
    required this.dangerSentences,
    required this.warningSentences,
    required this.salarySentences,
  });

  bool get isEmpty =>
      dangerSentences.isEmpty &&
          warningSentences.isEmpty &&
          salarySentences.isEmpty;
}

class ContractAnalysisService {
  final String apiKey;
  final String userLanguage;

  ContractAnalysisService({
    required this.apiKey,
    required this.userLanguage,
  });

  final _textRecognizer = TextRecognizer(
    script: TextRecognitionScript.korean,
  );

  static const _dangerKeywords = [
    '징수', '환급', '반환', '위약금', '몰수', '벌금',
    '손해배상', '제재', '압류', '강제징수', '공제',
    '배상', '청구', '차감', '귀책',
  ];

  static const _warningKeywords = [
    '포기', '면제', '제한', '금지', '비밀유지',
    '경업금지', '동의', '일방', '해지', '해고',
    '수습', '시용', '연장', '갱신거절',
  ];

  static const _salaryKeywords = [
    '급여', '월급', '시급', '일급', '임금',
    '수당', '보수', '급료', '연봉', '월 ', '원/',
  ];

  // ── 1. OCR 텍스트 추출 ──
  Future<String> extractTextFromPages(List<File> pages) async {
    final buffer = StringBuffer();
    for (int i = 0; i < pages.length; i++) {
      final inputImage = InputImage.fromFile(pages[i]);
      final result = await _textRecognizer.processImage(inputImage);
      buffer.writeln(result.text);
    }
    return buffer.toString();
  }

  // ── 2. 계약서 핵심 내용 요약 ──
  Future<ContractSummary> summarizeContract(String contractText) async {
    final trimmed = contractText.length > 2000
        ? contractText.substring(0, 2000)
        : contractText;

    final lang = userLanguage == 'ko' ? '한국어' : 'English';

    final prompt = '''Extract key information from this Korean employment contract.
Respond in $lang. Return JSON only:
{
  "employer": "고용주/회사명",
  "job_title": "직종/직책",
  "salary": "임금 (시급/월급/연봉 및 금액)",
  "work_hours": "근무시간 (시작~종료, 주N시간)",
  "work_place": "근무장소",
  "contract_period": "계약기간",
  "overview": "계약 전체를 한 문장으로 요약"
}
If information is not found, use "-".
Contract: $trimmed''';

    try {
      final response = await http.post(
        Uri.parse('https://api.openai.com/v1/chat/completions'),
        headers: {
          'Authorization': 'Bearer $apiKey',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'model': 'gpt-4o-mini',
          'max_tokens': 400,
          'messages': [
            {'role': 'user', 'content': prompt}
          ],
        }),
      );

      if (response.statusCode == 200) {
        final body = jsonDecode(utf8.decode(response.bodyBytes));
        final content = body['choices'][0]['message']['content'] as String;
        final start = content.indexOf('{');
        final end = content.lastIndexOf('}');
        if (start != -1 && end != -1) {
          final data = jsonDecode(content.substring(start, end + 1));
          return ContractSummary.fromJson(data);
        }
      }
    } catch (e) {
      print('요약 오류: $e');
    }
    return ContractSummary.empty();
  }

  // ── 3. 로컬 분류 ──
  _ClassifiedResult _classify(String text) {
    final sentences = text
        .split(RegExp(r'[.\n]'))
        .map((s) => s.trim())
        .where((s) => s.length > 3)
        .toList();

    final danger = <String>[];
    final warning = <String>[];
    final salary = <String>[];

    for (final sentence in sentences) {
      bool isDanger = false;
      bool isWarning = false;

      for (final keyword in _dangerKeywords) {
        if (sentence.contains(keyword)) { isDanger = true; break; }
      }
      if (!isDanger) {
        for (final keyword in _warningKeywords) {
          if (sentence.contains(keyword)) { isWarning = true; break; }
        }
      }

      final hasNumber = RegExp(r'\d+').hasMatch(sentence);
      if (hasNumber) {
        for (final keyword in _salaryKeywords) {
          if (sentence.contains(keyword)) { salary.add(sentence); break; }
        }
      }

      if (isDanger) danger.add(sentence);
      else if (isWarning) warning.add(sentence);
    }

    return _ClassifiedResult(
      dangerSentences: danger,
      warningSentences: warning,
      salarySentences: salary,
    );
  }

  // ── 4. 위험 조항 분석 ──
  Future<List<RiskItem>> analyzeRisks(String contractText) async {
    final classified = _classify(contractText);
    if (classified.isEmpty) return [];

    final lang = userLanguage == 'ko' ? '한국어' : 'English';
    final results = <RiskItem>[];

    // 위험/주의 문장 검증
    final riskSentences = [
      ...classified.dangerSentences,
      ...classified.warningSentences,
    ];

    if (riskSentences.isNotEmpty) {
      final items = await _callGpt(
        riskSentences.take(10).join('\n'),
        lang,
        isSalary: false,
      );
      results.addAll(items);
    }

    // 급여 문장 최저임금 검증
    if (classified.salarySentences.isNotEmpty) {
      final items = await _callGpt(
        classified.salarySentences.take(5).join('\n'),
        lang,
        isSalary: true,
      );
      results.addAll(items);
    }

    return results;
  }

  Future<List<RiskItem>> _callGpt(
      String text,
      String lang, {
        required bool isSalary,
      }) async {
    final prompt = isSalary
        ? '''Korean labor law expert.
2026 minimum wage: 10,320 won/hour, 2,156,880 won/month (209h).
Check if these salary clauses violate minimum wage law.
Respond in $lang. Return JSON only:
{"clauses":[{"original_text":"","translated_text":"","risk_score":0.0,"risk_level":"danger or warning","reason":""}]}
Only include violating clauses. Salary clauses:\n$text'''
        : '''Korean labor law expert.
Check if these contract sentences violate Korean labor law.
Respond in $lang. Return JSON only:
{"clauses":[{"original_text":"","translated_text":"","risk_score":0.0,"risk_level":"danger or warning","reason":""}]}
danger=clear violation(0.7+), warning=caution(0.4-0.69).
Only include problematic sentences:\n$text''';

    try {
      final response = await http.post(
        Uri.parse('https://api.openai.com/v1/chat/completions'),
        headers: {
          'Authorization': 'Bearer $apiKey',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'model': 'gpt-4o-mini',
          'max_tokens': 800,
          'messages': [
            {'role': 'user', 'content': prompt}
          ],
        }),
      );

      if (response.statusCode != 200) return [];

      final body = jsonDecode(utf8.decode(response.bodyBytes));
      final content = body['choices'][0]['message']['content'] as String;
      final start = content.indexOf('{');
      final end = content.lastIndexOf('}');
      if (start == -1 || end == -1) return [];

      final data = jsonDecode(content.substring(start, end + 1));
      final clauses = data['clauses'] as List? ?? [];
      return clauses.map((c) => RiskItem.fromJson(c)).toList();
    } catch (e) {
      return [];
    }
  }

  void dispose() => _textRecognizer.close();
}
