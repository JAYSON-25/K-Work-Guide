import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '../app_state.dart';
import '../models/risk_item.dart';
import '../services/contract_analysis_service.dart';
import '../widgets/risk_clause_card.dart';
import 'chatbot_screen.dart';

class AnalysisResultScreen extends StatefulWidget {
  final List<File> scannedPages;
  const AnalysisResultScreen({super.key, required this.scannedPages});

  @override
  State<AnalysisResultScreen> createState() => _AnalysisResultScreenState();
}

class _AnalysisResultScreenState extends State<AnalysisResultScreen> {
  bool _isAnalyzing = true;
  String _statusText = '';
  List<RiskItem> _clauses = [];
  ContractSummary? _summary;
  String _fullText = '';
  int _selectedIndex = -1;
  int _currentPage = 0;

  //  여기에 API 키 입력
  static const _apiKey = 'your_key';

  late ContractAnalysisService _service;

  @override
  void initState() {
    super.initState();
    final lang = context.read<AppState>().language;
    _service = ContractAnalysisService(apiKey: _apiKey, userLanguage: lang);
    _runAnalysis();
  }

  Future<void> _runAnalysis() async {
    final t = context.read<AppState>().t;
    try {
      // 1단계: OCR
      setState(() => _statusText = t('ocr_loading'));
      _fullText = await _service.extractTextFromPages(widget.scannedPages);

      // 2단계: 요약
      setState(() => _statusText = t('ai_loading'));
      final summary = await _service.summarizeContract(_fullText);
      setState(() => _summary = summary);

      // 3단계: 위험 분석
      setState(() => _statusText = '위험 조항 분석 중...');
      final clauses = await _service.analyzeRisks(_fullText);

      // 4단계: 저장
      await _saveContractPages();

      setState(() {
        _clauses = clauses;
        _isAnalyzing = false;
      });
    } catch (e) {
      setState(() {
        _isAnalyzing = false;
        _statusText = '분석 실패: $e';
      });
    }
  }

  Future<void> _saveContractPages() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final scanDir = Directory(p.join(dir.path, 'contract_scans'));
      if (!await scanDir.exists()) await scanDir.create(recursive: true);
      for (final file in widget.scannedPages) {
        if (!file.path.contains('contract_scans')) {
          final fileName =
              'page_${DateTime.now().millisecondsSinceEpoch}_${p.basename(file.path)}';
          await file.copy(p.join(scanDir.path, fileName));
        }
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _service.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.watch<AppState>().t;
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(t('risk_result'),
            style: const TextStyle(
                color: Color(0xFF1A202C),
                fontSize: 17,
                fontWeight: FontWeight.w700)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1A202C)),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (!_isAnalyzing && _clauses.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: _RiskBadgeRow(clauses: _clauses),
            ),
        ],
      ),
      body: _isAnalyzing ? _buildLoading() : _buildResult(t),
    );
  }

  Widget _buildLoading() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(
            width: 56, height: 56,
            child: CircularProgressIndicator(
                color: Color(0xFF1A6B3C), strokeWidth: 3),
          ),
          const SizedBox(height: 24),
          Text(_statusText,
              style: const TextStyle(
                  fontSize: 15,
                  color: Color(0xFF4A5568),
                  fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),

          // 요약이 완료되면 미리 보여주기
          if (_summary != null && _summary!.overview.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5EE),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _summary!.overview,
                  style: const TextStyle(
                      fontSize: 13, color: Color(0xFF2D6A4F), height: 1.4),
                  textAlign: TextAlign.center,
                ),
              ),
            ),

          const Text('개인정보는 기기 내부에만 저장됩니다',
              style: TextStyle(fontSize: 12, color: Color(0xFF9AA0AC))),
        ],
      ),
    );
  }

  Widget _buildResult(String Function(String) t) {
    final lang = context.read<AppState>().language;
    return ListView(
      children: [
        // ── 이미지 뷰어 ──
        Container(
          height: 180,
          color: Colors.black,
          child: Stack(
            children: [
              PageView.builder(
                itemCount: widget.scannedPages.length,
                onPageChanged: (i) => setState(() => _currentPage = i),
                itemBuilder: (_, i) =>
                    Image.file(widget.scannedPages[i], fit: BoxFit.contain),
              ),
              if (widget.scannedPages.length > 1)
                Positioned(
                  top: 8, right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(12)),
                    child: Text(
                        '${_currentPage + 1} / ${widget.scannedPages.length}',
                        style: const TextStyle(
                            color: Colors.white, fontSize: 12)),
                  ),
                ),
            ],
          ),
        ),

        // ── 계약서 요약 카드 ──
        if (_summary != null)
          Padding(
            padding: const EdgeInsets.all(16),
            child: _SummaryCard(summary: _summary!, lang: lang),
          ),

        // ── 위험 조항 없음 ──
        if (_clauses.isEmpty)
          Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              children: [
                const Icon(Icons.check_circle,
                    color: Color(0xFF1A6B3C), size: 56),
                const SizedBox(height: 12),
                Text(t('risk_none'),
                    style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1A202C))),
                const SizedBox(height: 6),
                Text(t('risk_check'),
                    style: const TextStyle(
                        fontSize: 13, color: Color(0xFF718096))),
              ],
            ),
          )
        else ...[
          // ── 위험 조항 헤더 ──
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
            child: Row(
              children: [
                Text(t('risk_found'),
                    style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1A202C))),
                const SizedBox(width: 8),
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE53E3E).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text('${_clauses.length}건',
                      style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFE53E3E))),
                ),
              ],
            ),
          ),

          // ── 위험 조항 카드 리스트 ──
          ...List.generate(
            _clauses.length,
                (i) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: RiskClauseCard(
                clause: _clauses[i],
                isSelected: _selectedIndex == i,
                onTap: () => setState(() =>
                _selectedIndex = _selectedIndex == i ? -1 : i),
                onChatbot: () {
                  final clause = _clauses[i];
                  final isKo = lang == 'ko';
                  final msg = isKo
                      ? '[원문] ${clause.originalText}\n'
                      '[위험 이유] ${clause.reason}\n'
                      '[위험도] ${clause.riskPercent}%\n'
                      '이 조항에 대해 자세히 설명하고 어떻게 대응해야 하는지 알려주세요.'
                      : '[Original] ${clause.originalText}\n'
                      '[Risk Reason] ${clause.reason}\n'
                      '[Risk Level] ${clause.riskPercent}%\n'
                      'Please explain this clause and advise how to respond.';
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChatbotScreen(
                          initialMessage: msg,
                          contractContext: _fullText,
                        ),
                      ));
                },
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ],
    );
  }
}

// ── 계약서 요약 카드 ──
class _SummaryCard extends StatelessWidget {
  final ContractSummary summary;
  final String lang;

  const _SummaryCard({required this.summary, required this.lang});

  @override
  Widget build(BuildContext context) {
    final isKo = lang == 'ko';
    final rows = [
      [isKo ? '고용주' : 'Employer', summary.employer],
      [isKo ? '직종' : 'Job Title', summary.jobTitle],
      [isKo ? '임금' : 'Salary', summary.salary],
      [isKo ? '근무시간' : 'Work Hours', summary.workHours],
      [isKo ? '근무장소' : 'Work Place', summary.workPlace],
      [isKo ? '계약기간' : 'Contract Period', summary.contractPeriod],
    ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 헤더
          Container(
            padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: Color(0xFF1A6B3C),
              borderRadius:
              BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Row(
              children: [
                const Icon(Icons.description_outlined,
                    color: Colors.white, size: 18),
                const SizedBox(width: 8),
                Text(
                  isKo ? '📋 계약서 핵심 요약' : '📋 Contract Summary',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),

          // 요약 한 문장
          if (summary.overview.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              color: const Color(0xFFE8F5EE),
              child: Text(
                summary.overview,
                style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF2D6A4F),
                    height: 1.4),
              ),
            ),

          // 항목별 정보
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: rows.map((row) => _SummaryRow(
                label: row[0],
                value: row[1],
              )).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  const _SummaryRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 72,
            child: Text(label,
                style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF9AA0AC),
                    fontWeight: FontWeight.w600)),
          ),
          Expanded(
            child: Text(value,
                style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF2D3748),
                    fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }
}

class _RiskBadgeRow extends StatelessWidget {
  final List<RiskItem> clauses;
  const _RiskBadgeRow({required this.clauses});

  @override
  Widget build(BuildContext context) {
    final danger = clauses.where((c) => c.isDanger).length;
    final warning = clauses.where((c) => !c.isDanger).length;
    return Row(
      children: [
        if (danger > 0)
          _Badge(count: danger, color: const Color(0xFFE53E3E)),
        if (warning > 0) ...[
          const SizedBox(width: 4),
          _Badge(count: warning, color: const Color(0xFFDD6B20)),
        ],
      ],
    );
  }
}

class _Badge extends StatelessWidget {
  final int count;
  final Color color;
  const _Badge({required this.count, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text('$count',
          style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: color)),
    );
  }
}