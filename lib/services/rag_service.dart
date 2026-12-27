import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:xml/xml.dart';

class RagService {
  static const _apiKey =
      '공공데이터포털_Encoding_인증키';

  static const _baseUrl =
      'https://apis.data.go.kr/B490001/sjbPrecedentInfoService';

  // ─────────────────────────────
  // 1. 판례 검색
  // ─────────────────────────────
  static Future<List<Map<String, String>>> searchPrecedents({
    String? kindb,
    String? kinda,
    int numOfRows = 2,
  }) async {
    try {
      final randomPage = Random().nextInt(5) + 1;

      String url =
          '$_baseUrl/getSjbPrecedentNaeyongPstate'
          '?serviceKey=$_apiKey'
          '&numOfRows=$numOfRows'
          '&pageNo=$randomPage';

      if (kindb != null && kindb.isNotEmpty) {
        url += '&kindb=${Uri.encodeComponent(kindb)}';
      }

      if (kinda != null && kinda.isNotEmpty) {
        url += '&kinda=${Uri.encodeComponent(kinda)}';
      }

      print('🔍 판례 API 요청');
      print('URL: $url');

      final res =
      await http.get(Uri.parse(url)).timeout(
        const Duration(seconds: 8),
      );

      print('📡 응답 코드: ${res.statusCode}');

      if (res.statusCode != 200) return [];

      final doc = XmlDocument.parse(
        utf8.decode(res.bodyBytes),
      );

      final items = doc.findAllElements('item');

      final results = <Map<String, String>>[];
      final seen = <String>{};

      for (final item in items) {
        final accnum =
            item.findElements('accnum').firstOrNull?.innerText ?? '';

        if (seen.contains(accnum)) continue;
        seen.add(accnum);

        final content =
            item.findElements('noncontent').firstOrNull?.innerText ?? '';

        final cleaned =
        content.replaceAll(RegExp(r'\s+'), ' ').trim();

        final summary =
        cleaned.length > 220
            ? cleaned.substring(0, 220)
            : cleaned;

        results.add({
          'accnum': accnum,
          'court':
          item.findElements('courtname').firstOrNull?.innerText ?? '',
          'result':
          item.findElements('kinda').firstOrNull?.innerText ?? '',
          'type':
          item.findElements('kindb').firstOrNull?.innerText ?? '',
          'summary': summary,
        });
      }

      print('✅ 판례 검색 완료');
      print('검색된 판례 수: ${results.length}');

      return results;
    } catch (e) {
      print('❌ searchPrecedents 오류: $e');
      return [];
    }
  }

  // ─────────────────────────────
  // 2. 질문 기반 사건 유형 추론
  // ─────────────────────────────
  static String detectCaseType(String query) {
    if (query.contains('요양')) {
      return '요양';
    }

    if (query.contains('장해')) {
      return '장해';
    }

    if (query.contains('유족') ||
        query.contains('사망')) {
      return '유족';
    }

    if (query.contains('보험료')) {
      return '보험료';
    }

    if (query.contains('재요양')) {
      return '재요양';
    }

    return '업무상사고';
  }

  // ─────────────────────────────
  // 3. 로컬 법령 지식베이스
  // ─────────────────────────────
  static const _laborLawKnowledge = '''
[근로기준법 핵심 조항]
- 제17조: 사용자는 근로계약 체결 시 임금, 소정근로시간, 휴일, 연차유급휴가를 서면으로 교부해야 함
- 제50조: 1주 40시간, 1일 8시간 초과 불가
- 제53조: 연장근로는 주 12시간 한도
- 제56조: 연장·야간·휴일 근로 시 통상임금의 50% 가산

[최저임금]
- 2026년 기준: 시간당 10,320원
- 월 환산(209시간 기준): 약 2,156,880원

[외국인 근로자 권리]
- 외국인도 동일한 근로기준법 적용
- 비자 문제와 무관하게 임금체불 보호 가능

[산재보험]
- 업무상 재해 시 산재보험 적용
- 외국인 근로자도 동일 적용

[임금체불 대응]
- 고용노동부 1350 신고 가능
''';

  // ─────────────────────────────
  // 4. 관련 법령 추출
  // ─────────────────────────────
  static String getRelevantLaw(String query) {
    final lower = query.toLowerCase();

    final relevant = <String>[];

    if (lower.contains('임금') ||
        lower.contains('월급') ||
        lower.contains('급여') ||
        lower.contains('최저임금')) {
      relevant.add(_extractSection('[최저임금]'));
    }

    if (lower.contains('외국인') ||
        lower.contains('비자')) {
      relevant.add(_extractSection('[외국인 근로자 권리]'));
    }

    if (lower.contains('산재') ||
        lower.contains('사고') ||
        lower.contains('재해') ||
        lower.contains('부상')) {
      relevant.add(_extractSection('[산재보험]'));
    }

    if (lower.contains('체불')) {
      relevant.add(_extractSection('[임금체불 대응]'));
    }

    if (relevant.isEmpty) {
      relevant.add(
        _extractSection('[근로기준법 핵심 조항]'),
      );
    }

    return relevant.join('\n');
  }

  static String _extractSection(String keyword) {
    final lines = _laborLawKnowledge.split('\n');

    final result = <String>[];

    bool inSection = false;

    for (final line in lines) {
      if (line.contains(keyword)) {
        inSection = true;
      }

      if (inSection) {
        if (line.startsWith('[') &&
            !line.contains(keyword) &&
            result.isNotEmpty) {
          break;
        }

        result.add(line);
      }
    }

    return result.join('\n');
  }

  // ─────────────────────────────
  // 5. 최종 RAG 컨텍스트 생성
  // ─────────────────────────────
  static Future<String> buildContext(
      String userQuery,
      ) async {

    print('━━━━━━━━━━━━━━━━━━━━');
    print('🧠 RAG 시작');
    print('👤 사용자 질문: $userQuery');

    final lawContext =
    getRelevantLaw(userQuery);

    print(
      '✅ 법령 컨텍스트 길이: ${lawContext.length}',
    );

    print('📚 사용된 법령 컨텍스트');
    print(lawContext);

    String precedentContext = '';

    if (userQuery.contains('산재') ||
        userQuery.contains('사고') ||
        userQuery.contains('부상') ||
        userQuery.contains('재해')) {

      final caseType =
      detectCaseType(userQuery);

      print('🔍 추론된 사건유형: $caseType');

      final items = await searchPrecedents(
        kindb: caseType,
        numOfRows: 2,
      );

      if (items.isNotEmpty) {
        final buffer = StringBuffer();

        buffer.writeln('[관련 판례 참고]');

        for (final item in items) {
          buffer.writeln(
            '- ${item['type']} / ${item['result']} (${item['court']})',
          );

          if (item['summary'] != null &&
              item['summary']!.isNotEmpty) {

            buffer.writeln(
              '  요약: ${item['summary']}...',
            );
          }
        }

        precedentContext = buffer.toString();

        print('✅ 판례 retrieval 성공');
        print('📄 사용된 판례 컨텍스트');
        print(precedentContext);
      } else {
        print('⚠️ 판례 검색 결과 없음');
      }
    } else {
      print('ℹ️ 판례 retrieval 조건 미충족');
    }

    final finalContext = [
      lawContext,
      if (precedentContext.isNotEmpty)
        precedentContext,
    ].join('\n\n');

    print('✅ 최종 컨텍스트 생성 완료');
    print('📦 전체 컨텍스트 길이: ${finalContext.length}');
    print('━━━━━━━━━━━━━━━━━━━━');

    return finalContext;
  }
}