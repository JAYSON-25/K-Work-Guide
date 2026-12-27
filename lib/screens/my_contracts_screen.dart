import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:provider/provider.dart';
import '../app_state.dart';
import 'review_pages_screen.dart';

/// 이전에 촬영한 계약서 목록 - Adobe Scan 스타일
class MyContractsScreen extends StatefulWidget {
  const MyContractsScreen({super.key});

  @override
  State<MyContractsScreen> createState() => _MyContractsScreenState();
}

class _MyContractsScreenState extends State<MyContractsScreen> {
  List<_ContractGroup> _contracts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadContracts();
  }

  Future<void> _loadContracts() async {
    final dir = await getApplicationDocumentsDirectory();
    final scanDir = Directory(p.join(dir.path, 'contract_scans'));

    if (!await scanDir.exists()) {
      setState(() => _isLoading = false);
      return;
    }

    final files = await scanDir.list().toList();
    final imageFiles = files
        .whereType<File>()
        .where((f) => f.path.endsWith('.jpg') || f.path.endsWith('.png'))
        .toList()
      ..sort((a, b) => b.statSync().modified.compareTo(a.statSync().modified));

    // 날짜별 그룹핑
    final Map<String, List<File>> grouped = {};
    for (final file in imageFiles) {
      final date = _formatDate(file.statSync().modified);
      grouped.putIfAbsent(date, () => []).add(file);
    }

    setState(() {
      _contracts = grouped.entries
          .map((e) => _ContractGroup(date: e.key, files: e.value))
          .toList();
      _isLoading = false;
    });
  }

  String _formatDate(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt).inDays;
    if (diff == 0) return '오늘';
    if (diff == 1) return '어제';
    return '${dt.year}.${dt.month.toString().padLeft(2, '0')}.${dt.day.toString().padLeft(2, '0')}';
  }

  Future<void> _deleteFile(File file) async {
    await file.delete();
    await _loadContracts();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.watch<AppState>().t;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        title: Text(t('my_contracts'), style: const TextStyle(fontWeight: FontWeight.w700)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF1A6B3C)))
          : _contracts.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.folder_open, size: 64, color: Color(0xFFA0AEC0)),
            const SizedBox(height: 12),
            const Text('저장된 계약서가 없습니다',
                style: TextStyle(fontSize: 16, color: Color(0xFF718096))),
            const SizedBox(height: 8),
            const Text('계약서를 촬영하면 여기에 저장됩니다',
                style: TextStyle(fontSize: 13, color: Color(0xFFA0AEC0))),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.camera_alt),
              label: const Text('촬영하러 가기'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1A6B3C),
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _contracts.length,
        itemBuilder: (_, i) {
          final group = _contracts[i];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 8, top: 4),
                child: Text(group.date,
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF718096))),
              ),
              ...group.files.map((file) => _ContractTile(
                file: file,
                onOpen: () => Navigator.push(context, MaterialPageRoute(
                  builder: (_) => ReviewPagesScreen(imagePaths: [file.path]),
                )),
                onDelete: () => _showDeleteDialog(context, file),
              )),
              const SizedBox(height: 8),
            ],
          );
        },
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, File file) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('삭제 확인', style: TextStyle(fontWeight: FontWeight.w700)),
        content: const Text('이 계약서를 삭제하시겠습니까?\n삭제된 파일은 복구할 수 없습니다.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('취소')),
          TextButton(
            onPressed: () { Navigator.pop(context); _deleteFile(file); },
            child: const Text('삭제', style: TextStyle(color: Color(0xFFE53E3E))),
          ),
        ],
      ),
    );
  }
}

class _ContractGroup {
  final String date;
  final List<File> files;
  _ContractGroup({required this.date, required this.files});
}

class _ContractTile extends StatelessWidget {
  final File file;
  final VoidCallback onOpen;
  final VoidCallback onDelete;

  const _ContractTile({required this.file, required this.onOpen, required this.onDelete});

  String get _fileName {
    final name = p.basename(file.path);
    final ts = name.replaceAll('page_', '').replaceAll('.jpg', '');
    try {
      final dt = DateTime.fromMillisecondsSinceEpoch(int.parse(ts));
      return '계약서 ${dt.hour.toString().padLeft(2,'0')}:${dt.minute.toString().padLeft(2,'0')}';
    } catch (_) {
      return name;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onOpen,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 6)],
        ),
        child: Row(
          children: [
            // 썸네일
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(file, width: 52, height: 68, fit: BoxFit.cover),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_fileName,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF1A202C))),
                  const SizedBox(height: 4),
                  Text(
                    '${(file.lengthSync() / 1024).toStringAsFixed(0)} KB',
                    style: const TextStyle(fontSize: 12, color: Color(0xFF9AA0AC)),
                  ),
                ],
              ),
            ),
            // 더보기 버튼
            PopupMenuButton<String>(
              onSelected: (v) { if (v == 'delete') onDelete(); },
              itemBuilder: (_) => [
                const PopupMenuItem(value: 'open', child: Text('열기')),
                const PopupMenuItem(
                  value: 'delete',
                  child: Text('삭제', style: TextStyle(color: Color(0xFFE53E3E))),
                ),
              ],
              child: const Icon(Icons.more_vert, color: Color(0xFFA0AEC0)),
            ),
          ],
        ),
      ),
    );
  }
}