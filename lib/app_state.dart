import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppState extends ChangeNotifier {
  static const _langKey = 'selected_language';
  String _language = 'ko';

  String get language => _language;

  // 지원 언어: 한국어/영어만
  static const languages = {
    'ko': '한국어',
    'en': 'English',
  };

  static const _text = {
    'ko': {
      'contract_review': '계약서 검토',
      'info': '정보',
      'chatbot': '챗봇',
      'settings': '설정',
      'scan_start': '촬영 시작',
      'scan_desc': '계약서를 촬영하면 AI가 위험한 조항을\n자동으로 찾아 표시해 드려요',
      'notice': '공지',
      'faq': '자주 묻는 질문',
      'my_contracts': '내 계약서 보기',
      'ai_consult': 'AI 상담',
      'privacy_notice': '촬영된 계약서는 기기 내부에만 저장되며\n외부 서버로 전송되지 않습니다.',
      'chatbot_hint': '궁금한 점을 물어보세요...',
      'chatbot_title': 'AI 노동법 상담',
      'chatbot_subtitle': '참고용 · 전문가 상담 권장',
      'risk_result': '계약서 분석 결과',
      'risk_found': '발견된 위험 조항',
      'risk_none': '위험 조항이 발견되지 않았습니다',
      'risk_check': '그래도 계약 전 내용을 꼭 확인하세요',
      'danger': '위험',
      'warning': '경고',
      'original': '계약서 원문',
      'translation': '번역',
      'reason': '위험한 이유',
      'risk_level': '위험도',
      'ask_chatbot': 'AI 챗봇에게 자세히 물어보기',
      'ocr_loading': 'OCR 텍스트 추출 중...',
      'ai_loading': 'AI 위험도 분석 중...',
      'privacy_loading': '개인정보는 기기 내부에만 저장됩니다',
      'analyze_start': '분석 시작',
      'no_contracts': '저장된 계약서가 없습니다',
      'no_contracts_sub': '계약서를 촬영하면 여기에 저장됩니다',
      'go_scan': '촬영하러 가기',
      'delete': '삭제',
      'cancel': '취소',
      'delete_confirm': '삭제 확인',
      'delete_msg': '이 계약서를 삭제하시겠습니까?\n삭제된 파일은 복구할 수 없습니다.',
      'language_setting': '언어 설정',
      'app_manual': '앱 기능 소개',
      'app_info': '앱 정보',
      'notice_content':
      '• K-Work Guide는 법률 참고용 서비스입니다.\n'
          '• AI 분석 결과는 100% 정확하지 않을 수 있습니다.\n'
          '• 중요한 법적 판단은 반드시 전문가에게 문의하세요.\n'
          '• 계약서 이미지는 기기에만 저장됩니다.',
      'confirm': '확인',
      'lang_changed': '언어가 변경되었습니다',
    },
    'en': {
      'contract_review': 'Contract Review',
      'info': 'Info',
      'chatbot': 'Chatbot',
      'settings': 'Settings',
      'scan_start': 'Start Scan',
      'scan_desc': 'Scan your contract and AI will\nautomatically find risky clauses',
      'notice': 'Notice',
      'faq': 'FAQ',
      'my_contracts': 'My Contracts',
      'ai_consult': 'AI Consult',
      'privacy_notice': 'Scanned contracts are stored locally\nand never sent to external servers.',
      'chatbot_hint': 'Ask anything you want to know...',
      'chatbot_title': 'AI Labor Law Advisor',
      'chatbot_subtitle': 'For reference only · Expert advice recommended',
      'risk_result': 'Analysis Result',
      'risk_found': 'Risky Clauses Found',
      'risk_none': 'No risky clauses found',
      'risk_check': 'Please review content before signing',
      'danger': 'Danger',
      'warning': 'Warning',
      'original': 'Original Text',
      'translation': 'Translation',
      'reason': 'Why it\'s risky',
      'risk_level': 'Risk Level',
      'ask_chatbot': 'Ask AI Chatbot for details',
      'ocr_loading': 'Extracting OCR text...',
      'ai_loading': 'AI analyzing risks...',
      'privacy_loading': 'Personal info stored locally only',
      'analyze_start': 'Start Analysis',
      'no_contracts': 'No contracts saved',
      'no_contracts_sub': 'Scanned contracts will appear here',
      'go_scan': 'Go to Scan',
      'delete': 'Delete',
      'cancel': 'Cancel',
      'delete_confirm': 'Confirm Delete',
      'delete_msg': 'Delete this contract?\nThis cannot be undone.',
      'language_setting': 'Language',
      'app_manual': 'User Guide',
      'app_info': 'App Info',
      'notice_content':
      '• K-Work Guide is for reference only.\n'
          '• AI analysis may not be 100% accurate.\n'
          '• Please consult a professional for legal decisions.\n'
          '• Contract images are stored on device only.',
      'confirm': 'OK',
      'lang_changed': 'Language changed',
    },
  };

  String t(String key) => _text[_language]?[key] ?? _text['ko']![key] ?? key;

  Future<void> loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    _language = prefs.getString(_langKey) ?? 'ko';
    notifyListeners();
  }

  Future<void> setLanguage(String lang) async {
    if (_language == lang) return;
    _language = lang;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_langKey, lang);
    notifyListeners(); // 앱 전체 리빌드
  }
}