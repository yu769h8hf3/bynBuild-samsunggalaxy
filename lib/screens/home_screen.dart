import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_info.dart';
import '../services/app_service.dart';
import '../widgets/app_icon.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<AppInfo> _apps = [];
  List<AppInfo> _filtered = [];
  bool _loading = true;
  String? _error;
  double _squircleN = 4.0;
  bool _isDefault = true;
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final prefs = await SharedPreferences.getInstance();
    _squircleN = prefs.getDouble('squircle_n') ?? 4.0;
    _isDefault = await AppService.isDefaultLauncher();
    await _loadApps();
    if (mounted) setState(() {});
  }

  Future<void> _loadApps() async {
    try {
      final apps = await AppService.getApps();
      if (!mounted) return;
      setState(() {
        _apps = apps;
        _filtered = apps;
        _loading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'فشل تحميل التطبيقات: $e';
      });
    }
  }

  void _filter(String q) {
    setState(() {
      if (q.trim().isEmpty) {
        _filtered = _apps;
      } else {
        final ql = q.toLowerCase();
        _filtered =
            _apps.where((a) => a.name.toLowerCase().contains(ql)).toList();
      }
    });
  }

  Future<void> _openSettings() async {
    final result = await Navigator.push<double>(
      context,
      MaterialPageRoute(
        builder: (_) => SettingsScreen(currentN: _squircleN),
      ),
    );
    if (result != null) {
      setState(() => _squircleN = result);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble('squircle_n', result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F7),
      body: SafeArea(
        child: Column(
          children: [
            if (!_isDefault) _buildDefaultBanner(),
            _buildSearchBar(),
            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }

  Widget _buildDefaultBanner() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4D6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFFD666)),
      ),
      child: Row(
        children: [
          const Icon(Icons.home_outlined, color: Color(0xFF8A6100)),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'لتعيينه شاشة رئيسية: اضغط هنا ثم اختر "Samsung Icons"',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            ),
          ),
          TextButton(
            onPressed: () async {
              await AppService.openDefaultLauncherSettings();
            },
            child: const Text('تعيين'),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
              ),
              child: TextField(
                controller: _searchCtrl,
                onChanged: _filter,
                decoration: const InputDecoration(
                  hintText: 'ابحث عن تطبيق...',
                  prefixIcon: Icon(Icons.search),
                  suffixIcon: Icon(Icons.clear, size: 18),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Material(
            color: Colors.white,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: _openSettings,
              child: const Padding(
                padding: EdgeInsets.all(12),
                child: Icon(Icons.settings, color: Colors.black87),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(_error!, textAlign: TextAlign.center),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () {
                setState(() {
                  _loading = true;
                  _error = null;
                });
                _loadApps();
              },
              child: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      );
    }
    if (_filtered.isEmpty) {
      return const Center(child: Text('لا توجد تطبيقات مطابقة'));
    }
    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        childAspectRatio: 0.78,
        mainAxisSpacing: 8,
        crossAxisSpacing: 4,
      ),
      itemCount: _filtered.length,
      itemBuilder: (context, i) {
        final app = _filtered[i];
        return _AppTile(
          app: app,
          n: _squircleN,
          onTap: () => _launch(app),
          onLongPress: () => _showAppMenu(app),
        );
      },
    );
  }

  Future<void> _launch(AppInfo app) async {
    try {
      await AppService.launchApp(app.package);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('لا يمكن فتح ${app.name}')),
        );
      }
    }
  }

  void _showAppMenu(AppInfo app) {
    showModalBottomSheet(
      context: context,
      builder: (_) => Directionality(
        textDirection: TextDirection.rtl,
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: AppIconWidget(
                  iconBytes: app.icon,
                  size: 44,
                  n: _squircleN,
                ),
                title: Text(app.name,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(app.package,
                    style: const TextStyle(fontSize: 11)),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.open_in_new),
                title: const Text('فتح'),
                onTap: () {
                  Navigator.pop(context);
                  _launch(app);
                },
              ),
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text('معلومات التطبيق'),
                onTap: () {
                  Navigator.pop(context);
                  AppService.openAppInfo(app.package);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AppTile extends StatelessWidget {
  final AppInfo app;
  final double n;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const _AppTile({
    required this.app,
    required this.n,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      borderRadius: BorderRadius.circular(14),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AppIconWidget(iconBytes: app.icon, size: 58, n: n),
          const SizedBox(height: 6),
          Text(
            app.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
