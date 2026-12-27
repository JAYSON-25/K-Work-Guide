import 'package:flutter/material.dart';
import '../models/risk_item.dart';

class RiskClauseCard extends StatelessWidget {
  final RiskItem clause;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback onChatbot;

  const RiskClauseCard({
    super.key,
    required this.clause,
    required this.isSelected,
    required this.onTap,
    required this.onChatbot,
  });

  Color get _color => clause.isDanger ? const Color(0xFFE53E3E) : const Color(0xFFDD6B20);
  Color get _bgColor => clause.isDanger ? const Color(0xFFFFF5F5) : const Color(0xFFFFFAF0);
  String get _label => clause.isDanger ? '위험' : '경고';
  IconData get _icon => clause.isDanger ? Icons.error_outline : Icons.warning_amber_outlined;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? _color : Colors.transparent,
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 헤더
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: _bgColor,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
              ),
              child: Row(
                children: [
                  Icon(_icon, color: _color, size: 18),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: _color,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      _label,
                      style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '위험도 ${clause.riskPercent}%',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: _color),
                  ),
                  const SizedBox(width: 4),
                  Icon(isSelected ? Icons.expand_less : Icons.expand_more,
                      color: const Color(0xFF718096), size: 18),
                ],
              ),
            ),

            // 원문
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('계약서 원문',
                      style: TextStyle(fontSize: 10, color: Color(0xFF9AA0AC), fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: _bgColor,
                      borderRadius: BorderRadius.circular(8),
                      border: Border(left: BorderSide(color: _color, width: 3)),
                    ),
                    child: Text(
                      clause.originalText,
                      style: const TextStyle(fontSize: 13, color: Color(0xFF2D3748), height: 1.5),
                      maxLines: isSelected ? null : 2,
                      overflow: isSelected ? TextOverflow.visible : TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),

            // 펼쳐졌을 때
            if (isSelected) ...[
              // 번역
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('번역',
                        style: TextStyle(fontSize: 10, color: Color(0xFF9AA0AC), fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text(clause.translatedText,
                        style: const TextStyle(fontSize: 13, color: Color(0xFF2D3748), height: 1.5)),
                  ],
                ),
              ),
              // 이유
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('위험한 이유',
                        style: TextStyle(fontSize: 10, color: Color(0xFF9AA0AC), fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text(clause.reason,
                        style: const TextStyle(fontSize: 13, color: Color(0xFF4A5568), height: 1.5)),
                  ],
                ),
              ),
              // 위험도 바
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('위험도', style: TextStyle(fontSize: 11, color: Color(0xFF9AA0AC))),
                        Text('${clause.riskPercent}% (AI 판단, 참고용)',
                            style: TextStyle(fontSize: 11, color: _color, fontWeight: FontWeight.w600)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: clause.riskScore,
                        minHeight: 6,
                        backgroundColor: const Color(0xFFEEF0F4),
                        valueColor: AlwaysStoppedAnimation(_color),
                      ),
                    ),
                  ],
                ),
              ),
              // 챗봇 버튼
              Padding(
                padding: const EdgeInsets.all(14),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: onChatbot,
                    icon: const Icon(Icons.chat_bubble_outline, size: 16),
                    label: const Text('AI 챗봇에게 자세히 물어보기'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1A6B3C),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ),
            ] else
              const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}