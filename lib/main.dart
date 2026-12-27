import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'app_state.dart';
import 'screens/document_scanner_screen.dart';
import 'screens/chatbot_screen.dart';
import 'screens/info_screen.dart';
import 'screens/my_contracts_screen.dart';
import 'screens/settings_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  final appState = AppState();
  await appState.loadLanguage();

  runApp(
    ChangeNotifierProvider.value(
      value: appState,
      child: const KWorkGuideApp(),
    ),
  );
}

class KWorkGuideApp extends StatelessWidget {
  const KWorkGuideApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'K-Work Guide',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1A6B3C)),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Color(0xFF1A202C),
          elevation: 0,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  void _goToTab(int index) => setState(() => _currentIndex = index);

  @override
  Widget build(BuildContext context) {
    final t = context.watch<AppState>().t;

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          _ContractTab(onTabChange: _goToTab),
          const InfoScreen(),
          const ChatbotScreen(),
          const SettingsScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _goToTab,
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFE8F5EE),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.document_scanner_outlined),
            selectedIcon: const Icon(Icons.document_scanner, color: Color(0xFF1A6B3C)),
            label: t('contract_review'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.info_outline),
            selectedIcon: const Icon(Icons.info, color: Color(0xFF1A6B3C)),
            label: t('info'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.chat_bubble_outline),
            selectedIcon: const Icon(Icons.chat_bubble, color: Color(0xFF1A6B3C)),
            label: t('chatbot'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings, color: Color(0xFF1A6B3C)),
            label: t('settings'),
          ),
        ],
      ),
    );
  }
}

// ── 계약서 검토 탭 ──
class _ContractTab extends StatelessWidget {
  final Function(int) onTabChange;
  const _ContractTab({required this.onTabChange});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final t = state.t;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFF1A6B3C),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text('K',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
            ),
            const SizedBox(width: 8),
            const Text('K-Work Guide', style: TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── 스캔 메인 카드 ──
            GestureDetector(
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const DocumentScannerScreen())),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1A6B3C), Color(0xFF2D8A53)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF1A6B3C).withValues(alpha: 0.3),
                      blurRadius: 16, offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.document_scanner, color: Colors.white, size: 40),
                    const SizedBox(height: 16),
                    Text(t('contract_review'),
                        style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 6),
                    Text(t('scan_desc'),
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 14, height: 1.5)),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(t('scan_start'),
                              style: const TextStyle(color: Color(0xFF1A6B3C), fontWeight: FontWeight.w700, fontSize: 14)),
                          const SizedBox(width: 6),
                          const Icon(Icons.arrow_forward, color: Color(0xFF1A6B3C), size: 16),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // ── 4개 바로가기 카드 ──
            Row(
              children: [
                Expanded(
                  child: _QuickCard(
                    icon: Icons.campaign_outlined,
                    iconColor: const Color(0xFF3182CE),
                    iconBg: const Color(0xFFEBF8FF),
                    title: t('notice'),
                    onTap: () => _showNoticeDialog(context),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _QuickCard(
                    icon: Icons.help_outline,
                    iconColor: const Color(0xFF805AD5),
                    iconBg: const Color(0xFFF5F0FF),
                    title: t('faq'),
                    onTap: () => onTabChange(1), // 정보 탭으로
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _QuickCard(
                    icon: Icons.folder_outlined,
                    iconColor: const Color(0xFFDD6B20),
                    iconBg: const Color(0xFFFFF3E0),
                    title: t('my_contracts'),
                    onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const MyContractsScreen())),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _QuickCard(
                    icon: Icons.chat_bubble_outline,
                    iconColor: const Color(0xFF1A6B3C),
                    iconBg: const Color(0xFFE8F5EE),
                    title: t('ai_consult'),
                    onTap: () => onTabChange(2), // 챗봇 탭으로
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // 개인정보 안내
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5EE),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.lock_outline, color: Color(0xFF1A6B3C), size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(t('privacy_notice'),
                        style: const TextStyle(fontSize: 12, color: Color(0xFF2D6A4F), height: 1.4)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showNoticeDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('공지사항', style: TextStyle(fontWeight: FontWeight.w700)),
        content: const Text(
          '• K-Work Guide는 법률 참고용 서비스입니다.\n'
              '• AI 분석 결과는 100% 정확하지 않을 수 있습니다.\n'
              '• 중요한 법적 판단은 반드시 전문가에게 문의하세요.\n'
              '• 계약서 이미지는 기기에만 저장됩니다.',
          style: TextStyle(fontSize: 14, height: 1.6),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('확인', style: TextStyle(color: Color(0xFF1A6B3C))),
          ),
        ],
      ),
    );
  }
}

class _QuickCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final VoidCallback onTap;

  const _QuickCard({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 2)),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(title,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF1A202C))),
            ),
            const Icon(Icons.chevron_right, color: Color(0xFFA0AEC0), size: 18),
          ],
        ),
      ),
    );
  }
}