import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'review_pages_screen.dart';

class DocumentScannerScreen extends StatefulWidget {
  const DocumentScannerScreen({super.key});

  @override
  State<DocumentScannerScreen> createState() => _DocumentScannerScreenState();
}

class _DocumentScannerScreenState extends State<DocumentScannerScreen>
    with WidgetsBindingObserver {
  CameraController? _controller;
  List<CameraDescription> _cameras = [];
  final List<String> _capturedPages = []; // 로컬 저장된 이미지 경로들
  bool _isInitialized = false;
  bool _isCapturing = false;
  bool _showFlash = false;
  int _selectedCameraIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_controller == null || !_controller!.value.isInitialized) return;
    if (state == AppLifecycleState.inactive) {
      _controller?.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _initCamera();
    }
  }

  Future<void> _initCamera() async {
    _cameras = await availableCameras();
    if (_cameras.isEmpty) return;

    final camera = _cameras[_selectedCameraIndex];
    _controller = CameraController(
      camera,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );

    await _controller!.initialize();
    await _controller!.setFlashMode(FlashMode.off);

    if (mounted) {
      setState(() => _isInitialized = true);
    }
  }

  Future<void> _captureImage() async {
    if (_controller == null || !_controller!.value.isInitialized) return;
    if (_isCapturing) return;

    setState(() {
      _isCapturing = true;
      _showFlash = true;
    });

    try {
      // 플래시 효과
      await Future.delayed(const Duration(milliseconds: 100));
      setState(() => _showFlash = false);

      final XFile image = await _controller!.takePicture();

      // 로컬 앱 디렉토리에 저장 (외부 접근 불가)
      final appDir = await getApplicationDocumentsDirectory();
      final contractDir = Directory('${appDir.path}/contracts');
      if (!await contractDir.exists()) {
        await contractDir.create(recursive: true);
      }

      final fileName =
          'page_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final savedPath = path.join(contractDir.path, fileName);
      await File(image.path).copy(savedPath);

      setState(() {
        _capturedPages.add(savedPath);
        _isCapturing = false;
      });

      // 페이지 추가 확인 다이얼로그
      if (mounted) _showPageAddedSnackbar();
    } catch (e) {
      setState(() => _isCapturing = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('촬영 실패: $e')),
        );
      }
    }
  }

  void _showPageAddedSnackbar() {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF1A6B3C),
        duration: const Duration(seconds: 2),
        content: Text(
          '${_capturedPages.length}페이지 촬영 완료',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        action: SnackBarAction(
          label: '분석 시작',
          textColor: Colors.white,
          onPressed: _goToReview,
        ),
      ),
    );
  }

  void _goToReview() {
    if (_capturedPages.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('먼저 근로계약서를 촬영해 주세요.')),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReviewPagesScreen(imagePaths: List.from(_capturedPages)),
      ),
    );
  }

  void _deletePage(int index) {
    // 로컬 파일도 삭제
    final file = File(_capturedPages[index]);
    file.deleteSync();
    setState(() => _capturedPages.removeAt(index));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // 카메라 프리뷰
          if (_isInitialized && _controller != null)
            Positioned.fill(
              child: CameraPreview(_controller!),
            )
          else
            const Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),

          // 촬영 플래시 효과
          if (_showFlash)
            Positioned.fill(
              child: Container(color: Colors.white.withOpacity(0.6)),
            ),

          // 문서 가이드 오버레이
          Positioned.fill(
            child: _DocumentGuideOverlay(
              pageCount: _capturedPages.length,
            ),
          ),

          // 상단 바
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white, size: 28),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Spacer(),
                    const Text(
                      'K-Work Guide',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    // 플래시 토글
                    IconButton(
                      icon: Icon(
                        _controller?.value.flashMode == FlashMode.torch
                            ? Icons.flash_on
                            : Icons.flash_off,
                        color: Colors.white,
                        size: 28,
                      ),
                      onPressed: () async {
                        if (_controller == null) return;
                        final newMode =
                            _controller!.value.flashMode == FlashMode.torch
                                ? FlashMode.off
                                : FlashMode.torch;
                        await _controller!.setFlashMode(newMode);
                        setState(() {});
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 하단 촬영 컨트롤
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // 촬영된 페이지 썸네일 목록
                    if (_capturedPages.isNotEmpty)
                      SizedBox(
                        height: 80,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: _capturedPages.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            return _PageThumbnail(
                              imagePath: _capturedPages[index],
                              pageNumber: index + 1,
                              onDelete: () => _deletePage(index),
                            );
                          },
                        ),
                      ),
                    if (_capturedPages.isNotEmpty)
                      const SizedBox(height: 16),

                    // 버튼 행
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        // 갤러리 (추후 확장)
                        const SizedBox(width: 56),

                        // 촬영 버튼
                        GestureDetector(
                          onTap: _isCapturing ? null : _captureImage,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            width: _isCapturing ? 68 : 72,
                            height: _isCapturing ? 68 : 72,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                              border: Border.all(
                                color: const Color(0xFF1A6B3C),
                                width: 4,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: _isCapturing
                                ? const Padding(
                                    padding: EdgeInsets.all(18),
                                    child: CircularProgressIndicator(
                                      color: Color(0xFF1A6B3C),
                                      strokeWidth: 2.5,
                                    ),
                                  )
                                : const Icon(
                                    Icons.camera_alt,
                                    color: Color(0xFF1A6B3C),
                                    size: 32,
                                  ),
                          ),
                        ),

                        // 분석 시작 버튼
                        GestureDetector(
                          onTap: _capturedPages.isNotEmpty ? _goToReview : null,
                          child: AnimatedOpacity(
                            duration: const Duration(milliseconds: 200),
                            opacity: _capturedPages.isNotEmpty ? 1.0 : 0.3,
                            child: Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                color: const Color(0xFF1A6B3C),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Icon(
                                Icons.check_rounded,
                                color: Colors.white,
                                size: 28,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),
                    Text(
                      _capturedPages.isEmpty
                          ? '근로계약서를 가이드 선 안에 맞춰 촬영하세요'
                          : '${_capturedPages.length}페이지 촬영됨 · 추가 촬영하거나 ✓ 눌러 분석 시작',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.85),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// 문서 가이드 오버레이 위젯
class _DocumentGuideOverlay extends StatelessWidget {
  final int pageCount;
  const _DocumentGuideOverlay({required this.pageCount});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _GuidePainter(),
      child: Align(
        alignment: const Alignment(0, -0.15),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 80),
            // 가이드 텍스트
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                pageCount == 0
                    ? '문서를 가이드 선 안에 맞춰주세요'
                    : '${pageCount}p 촬영됨 · 다음 페이지를 맞춰주세요',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// 가이드 라인 페인터
class _GuidePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // 어두운 오버레이
    final overlayPaint = Paint()..color = Colors.black.withOpacity(0.45);

    // 가이드 영역 (A4 비율 약 1:1.41)
    final guideW = size.width * 0.82;
    final guideH = guideW * 1.41;
    final guideLeft = (size.width - guideW) / 2;
    final guideTop = (size.height - guideH) / 2 - 20;
    final guideRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(guideLeft, guideTop, guideW, guideH),
      const Radius.circular(8),
    );

    // 오버레이 (가이드 영역 제외)
    final fullRect = Rect.fromLTWH(0, 0, size.width, size.height);
    final path = Path()
      ..addRect(fullRect)
      ..addRRect(guideRect)
      ..fillType = PathFillType.evenOdd;
    canvas.drawPath(path, overlayPaint);

    // 가이드 테두리
    final borderPaint = Paint()
      ..color = const Color(0xFF4ADE80)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    canvas.drawRRect(guideRect, borderPaint);

    // 모서리 강조 (ㄱ자 코너)
    final cornerPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    const cLen = 22.0;
    final corners = [
      // 좌상단
      [guideLeft, guideTop + cLen, guideLeft, guideTop, guideLeft + cLen, guideTop],
      // 우상단
      [guideLeft + guideW - cLen, guideTop, guideLeft + guideW, guideTop, guideLeft + guideW, guideTop + cLen],
      // 좌하단
      [guideLeft, guideTop + guideH - cLen, guideLeft, guideTop + guideH, guideLeft + cLen, guideTop + guideH],
      // 우하단
      [guideLeft + guideW - cLen, guideTop + guideH, guideLeft + guideW, guideTop + guideH, guideLeft + guideW, guideTop + guideH - cLen],
    ];

    for (final c in corners) {
      final p = Path()
        ..moveTo(c[0], c[1])
        ..lineTo(c[2], c[3])
        ..lineTo(c[4], c[5]);
      canvas.drawPath(p, cornerPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// 페이지 썸네일 위젯
class _PageThumbnail extends StatelessWidget {
  final String imagePath;
  final int pageNumber;
  final VoidCallback onDelete;

  const _PageThumbnail({
    required this.imagePath,
    required this.pageNumber,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: 56,
          height: 80,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.white, width: 1.5),
            image: DecorationImage(
              image: FileImage(File(imagePath)),
              fit: BoxFit.cover,
            ),
          ),
        ),
        // 페이지 번호
        Positioned(
          bottom: 4,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '$pageNumber',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
        // 삭제 버튼
        Positioned(
          top: -4,
          right: -4,
          child: GestureDetector(
            onTap: onDelete,
            child: Container(
              width: 20,
              height: 20,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.red,
              ),
              child: const Icon(Icons.close, color: Colors.white, size: 13),
            ),
          ),
        ),
      ],
    );
  }
}
