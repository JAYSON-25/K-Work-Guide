import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final t = state.t;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        title: Text(t('settings'), style: const TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── 언어 설정 ──
            _Section(title: t('language_setting')),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8)],
              ),
              child: Column(
                children: AppState.languages.entries.map((entry) {
                  final isSelected = state.language == entry.key;
                  final isLast = entry.key == AppState.languages.keys.last;
                  return Column(
                    children: [
                      GestureDetector(
                        onTap: () async {
                          await state.setLanguage(entry.key);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(state.t('lang_changed')),
                                duration: const Duration(seconds: 1),
                                backgroundColor: const Color(0xFF1A6B3C),
                              ),
                            );
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                          child: Row(
                            children: [
                              Text(
                                entry.key == 'ko' ? '🇰🇷' : '🇺🇸',
                                style: const TextStyle(fontSize: 24),
                              ),
                              const SizedBox(width: 14),
                              Text(
                                entry.value,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                  color: isSelected ? const Color(0xFF1A6B3C) : const Color(0xFF2D3748),
                                ),
                              ),
                              const Spacer(),
                              if (isSelected)
                                const Icon(Icons.check_circle, color: Color(0xFF1A6B3C), size: 22)
                              else
                                const Icon(Icons.circle_outlined, color: Color(0xFFCBD5E0), size: 22),
                            ],
                          ),
                        ),
                      ),
                      if (!isLast) const Divider(height: 1, indent: 16, endIndent: 16),
                    ],
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 28),

            // ── 앱 사용 설명서 ──
            _Section(title: t('app_manual')),
            const SizedBox(height: 10),
            _ManualCard(lang: state.language),

            const SizedBox(height: 28),

            // ── 앱 정보 ──
            _Section(title: t('app_info')),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8)],
              ),
              child: Column(
                children: [
                  _InfoRow(label: state.language == 'ko' ? '앱 이름' : 'App Name', value: 'K-Work Guide'),
                  const Divider(height: 20),
                  _InfoRow(label: state.language == 'ko' ? '버전' : 'Version', value: '1.0.4'),
                  const Divider(height: 20),
                  _InfoRow(
                    label: state.language == 'ko' ? '법적 고지' : 'Legal Notice',
                    value: state.language == 'ko'
                        ? 'AI 분석은 참고용입니다.\n중요한 판단은 전문가에게 문의하세요.'
                        : 'AI analysis is for reference only.\nConsult a professional for legal decisions.',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  const _Section({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(title,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF1A202C)));
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 80,
          child: Text(label, style: const TextStyle(fontSize: 13, color: Color(0xFF718096))),
        ),
        Expanded(
          child: Text(value,
              style: const TextStyle(fontSize: 13, color: Color(0xFF2D3748), fontWeight: FontWeight.w600, height: 1.5)),
        ),
      ],
    );
  }
}

class _ManualCard extends StatefulWidget {
  final String lang;
  const _ManualCard({required this.lang});

  @override
  State<_ManualCard> createState() => _ManualCardState();
}

class _ManualCardState extends State<_ManualCard> {
  int _openStep = -1;

  List<Map<String, String>> get steps => widget.lang == 'ko'
      ? [
    {
      'title': '1 · 계약서 촬영',
      'icon': '📷',
      'desc': '"촬영 시작"을 누르세요.\n계약서를 가이드라인 안에 맞춰 촬영하세요.\n여러 장 촬영 후 ✓ 버튼을 누르세요.',
    },
    {
      'title': '2 · 페이지 확인',
      'icon': '🗂️',
      'desc': '촬영된 페이지를 확인하세요.\n불필요한 페이지는 X로 삭제하세요.\n"분석 시작"을 누르면 AI가 분석합니다.',
    },
    {
      'title': '3 · 결과 확인',
      'icon': '🔍',
      'desc': '🔴 빨강: 명백한 법률 위반 (위험도 70%+)\n🟠 주황: 주의 필요 조항 (위험도 40~69%)\n카드를 탭하면 상세 내용을 확인할 수 있습니다.',
    },
    {
      'title': '4 · AI 챗봇 상담',
      'icon': '💬',
      'desc': '"AI 챗봇에게 물어보기" 버튼으로\n해당 조항에 대해 자세히 상담할 수 있습니다.',
    },
    {
      'title': '5 · 내 계약서',
      'icon': '📁',
      'desc': '"내 계약서 보기"에서\n이전에 촬영한 계약서를 다시 확인할 수 있습니다.',
    },
  ]
      : [
    {
      'title': '1 · Scan Contract',
      'icon': '📷',
      'desc': 'Tap "Start Scan".\nAlign the contract within the guide.\nTap ✓ when done.',
    },
    {
      'title': '2 · Review Pages',
      'icon': '🗂️',
      'desc': 'Review scanned pages.\nDelete unwanted pages with X.\nTap "Start Analysis".',
    },
    {
      'title': '3 · Check Results',
      'icon': '🔍',
      'desc': '🔴 Red: Clear legal violation (70%+)\n🟠 Orange: Caution needed (40-69%)\nTap a card for details.',
    },
    {
      'title': '4 · AI Chatbot',
      'icon': '💬',
      'desc': 'Tap "Ask AI Chatbot"\nto get detailed advice on any clause.',
    },
    {
      'title': '5 · My Contracts',
      'icon': '📁',
      'desc': 'View previously scanned\ncontracts in "My Contracts".',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8)],
      ),
      child: Column(
        children: List.generate(steps.length, (i) {
          final step = steps[i];
          final isOpen = _openStep == i;
          final isLast = i == steps.length - 1;
          return Column(
            children: [
              GestureDetector(
                onTap: () => setState(() => _openStep = isOpen ? -1 : i),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: isOpen ? const Color(0xFFE8F5EE) : Colors.transparent,
                    borderRadius: BorderRadius.only(
                      topLeft: i == 0 ? const Radius.circular(14) : Radius.zero,
                      topRight: i == 0 ? const Radius.circular(14) : Radius.zero,
                      bottomLeft: isLast && !isOpen ? const Radius.circular(14) : Radius.zero,
                      bottomRight: isLast && !isOpen ? const Radius.circular(14) : Radius.zero,
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(step['icon']!, style: const TextStyle(fontSize: 20)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(step['title']!,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: isOpen ? FontWeight.w700 : FontWeight.w600,
                              color: isOpen ? const Color(0xFF1A6B3C) : const Color(0xFF2D3748),
                            )),
                      ),
                      Icon(isOpen ? Icons.expand_less : Icons.expand_more,
                          color: const Color(0xFF9AA0AC), size: 20),
                    ],
                  ),
                ),
              ),
              if (isOpen)
                Padding(
                  padding: const EdgeInsets.fromLTRB(52, 0, 16, 14),
                  child: Text(step['desc']!,
                      style: const TextStyle(fontSize: 13, color: Color(0xFF4A5568), height: 1.6)),
                ),
              if (!isLast) const Divider(height: 1, indent: 16, endIndent: 16),
            ],
          );
        }),
      ),
    );
  }
}