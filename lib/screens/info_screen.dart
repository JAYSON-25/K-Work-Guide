import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';

class InfoScreen extends StatelessWidget {
  const InfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final t = state.t;
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        title: Text(t('faq'), style: const TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: _FaqList(lang: state.language),
    );
  }
}

class _FaqList extends StatefulWidget {
  final String lang;
  const _FaqList({required this.lang});

  @override
  State<_FaqList> createState() => _FaqListState();
}

class _FaqListState extends State<_FaqList> {
  int _openIndex = -1;

  static const _faqs = {
    'ko': [
      {
        'q': '근로계약서를 꼭 받아야 하나요?',
        'a': '네, 근로기준법 제17조에 따라 사용자는 근로계약 체결 시 근로조건을 명시한 서면을 교부해야 합니다. 위반 시 500만원 이하의 벌금이 부과됩니다.',
      },
      {
        'q': '최저임금은 얼마인가요?',
        'a': '2026년 기준 최저임금은 시간당 10,320원입니다. 외국인 근로자에게도 동일하게 적용됩니다.',
      },
      {
        'q': '법정 근로시간은 어떻게 되나요?',
        'a': '주 40시간(1일 8시간)이 기본입니다. 연장근로는 주 12시간 한도이며, 연장·야간·휴일 근로 시 통상임금의 50%를 가산해야 합니다.',
      },
      {
        'q': '비자 문제를 이유로 임금을 안 주면?',
        'a': '불법입니다. 비자 상태와 관계없이 실제 근무한 기간의 임금은 반드시 지급받을 권리가 있습니다. 고용노동부 또는 근로복지공단에 신고할 수 있습니다.',
      },
      {
        'q': '부당해고를 당했을 때는?',
        'a': '30일 이상 근무한 근로자는 부당해고 구제신청을 할 수 있습니다. 지방노동위원회에 해고일로부터 3개월 이내에 신청하세요.',
      },
      {
        'q': '산업재해가 발생하면?',
        'a': '즉시 사업주에게 알리고 치료를 받으세요. 근로복지공단에 산재보험을 신청할 수 있으며 외국인 근로자도 적용 대상입니다.',
      },
      {
        'q': '도움받을 수 있는 기관은?',
        'a': '• 고용노동부 고객상담센터: 1350\n• 근로복지공단: 1588-0075\n• 외국인근로자 지원센터: 지역별 운영\n• 법률구조공단: 132',
      },
    ],
    'en': [
      {
        'q': 'Is a written employment contract required?',
        'a': 'Yes. Under Article 17 of the Labor Standards Act, employers must provide a written document specifying working conditions. Violation may result in a fine of up to 5 million won.',
      },
      {
        'q': 'What is the minimum wage?',
        'a': 'As of 2026, the minimum wage is 10,320 won per hour. This applies equally to foreign workers.',
      },
      {
        'q': 'What are the legal working hours?',
        'a': 'The standard is 40 hours per week (8 hours per day). Overtime is limited to 12 hours per week, with a 50% premium for overtime, night, and holiday work.',
      },
      {
        'q': 'What if wages are withheld due to visa issues?',
        'a': 'This is illegal. Regardless of visa status, workers have the right to receive wages for actual work. You can report to the Ministry of Employment and Labor.',
      },
      {
        'q': 'What to do about unfair dismissal?',
        'a': 'Workers employed for 30+ days can file for relief. Apply to the Regional Labor Relations Commission within 3 months of dismissal.',
      },
      {
        'q': 'What to do in case of industrial accident?',
        'a': 'Notify your employer immediately and seek medical treatment. Apply for workers\' compensation through the Korea Workers\' Compensation & Welfare Service. Foreign workers are also covered.',
      },
      {
        'q': 'Where can I get help?',
        'a': '• Ministry of Employment & Labor: 1350\n• Korea Workers Compensation: 1588-0075\n• Foreign Worker Support Center: by region\n• Legal Aid Corporation: 132',
      },
    ],
  };

  @override
  Widget build(BuildContext context) {
    final faqs = _faqs[widget.lang] ?? _faqs['ko']!;

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: faqs.length,
      itemBuilder: (_, i) {
        final faq = faqs[i];
        final isOpen = _openIndex == i;

        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isOpen ? const Color(0xFF1A6B3C) : Colors.transparent,
              width: 1.5,
            ),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 6)],
          ),
          child: Column(
            children: [
              GestureDetector(
                onTap: () => setState(() => _openIndex = isOpen ? -1 : i),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F5EE),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text('Q',
                            style: TextStyle(
                                color: Color(0xFF1A6B3C), fontWeight: FontWeight.w800, fontSize: 13)),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(faq['q']!,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: isOpen ? FontWeight.w700 : FontWeight.w600,
                              color: const Color(0xFF1A202C),
                            )),
                      ),
                      Icon(isOpen ? Icons.expand_less : Icons.expand_more,
                          color: const Color(0xFF9AA0AC)),
                    ],
                  ),
                ),
              ),
              if (isOpen)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1A6B3C),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text('A',
                            style: TextStyle(
                                color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13)),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(faq['a']!,
                            style: const TextStyle(
                                fontSize: 13, color: Color(0xFF4A5568), height: 1.6)),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}