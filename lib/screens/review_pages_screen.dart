import 'dart:io';
import 'package:flutter/material.dart';
import 'analysis_result_screen.dart';

class ReviewPagesScreen extends StatefulWidget {
  final List<String> imagePaths;
  const ReviewPagesScreen({super.key, required this.imagePaths});

  @override
  State<ReviewPagesScreen> createState() => _ReviewPagesScreenState();
}

class _ReviewPagesScreenState extends State<ReviewPagesScreen> {
  late List<String> _pages;

  @override
  void initState() {
    super.initState();
    _pages = List.from(widget.imagePaths);
  }

  void _deletePage(int index) {
    final file = File(_pages[index]);
    if (file.existsSync()) file.deleteSync();
    setState(() => _pages.removeAt(index));
  }

  void _startAnalysis() {
    if (_pages.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('페이지가 없습니다. 다시 촬영해주세요.')),
      );
      return;
    }
    Navigator.push(context, MaterialPageRoute(
      builder: (_) => AnalysisResultScreen(scannedPages: _pages.map((p) => File(p)).toList()),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text('촬영된 페이지 (${_pages.length}장)',
            style: const TextStyle(color: Color(0xFF1A202C), fontSize: 17, fontWeight: FontWeight.w700)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1A202C)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            color: const Color(0xFFE8F5EE),
            child: const Row(
              children: [
                Icon(Icons.info_outline, color: Color(0xFF1A6B3C), size: 18),
                SizedBox(width: 8),
                Expanded(
                  child: Text('페이지를 확인하고 불필요한 페이지는 삭제하세요.',
                      style: TextStyle(fontSize: 13, color: Color(0xFF2D6A4F))),
                ),
              ],
            ),
          ),
          Expanded(
            child: _pages.isEmpty
                ? const Center(child: Text('페이지가 없습니다', style: TextStyle(color: Color(0xFF718096))))
                : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 0.7,
              ),
              itemCount: _pages.length,
              itemBuilder: (_, i) => Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 8)],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                            child: Image.file(File(_pages[i]), fit: BoxFit.cover),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child: Text('${i + 1} 페이지',
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    top: 6, right: 6,
                    child: GestureDetector(
                      onTap: () => _deletePage(i),
                      child: Container(
                        width: 26, height: 26,
                        decoration: const BoxDecoration(color: Color(0xFFE53E3E), shape: BoxShape.circle),
                        child: const Icon(Icons.close, color: Colors.white, size: 15),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            color: Colors.white,
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _pages.isEmpty ? null : _startAnalysis,
                icon: const Icon(Icons.search, size: 20),
                label: Text('${_pages.length}페이지 분석 시작',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1A6B3C),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}