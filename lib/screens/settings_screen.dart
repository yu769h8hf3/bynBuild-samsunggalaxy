import 'package:flutter/material.dart';
import '../widgets/app_icon.dart';

class SettingsScreen extends StatefulWidget {
  final double currentN;
  const SettingsScreen({super.key, required this.currentN});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late double _n;
  late String _preset;

  static const Map<String, double> _presets = {
    'One UI 8': 4.0,
    'One UI 9': 4.5,
    'One UI 9.5': 5.0,
  };

  @override
  void initState() {
    super.initState();
    _n = widget.currentN;
    _preset = _findPreset(_n);
  }

  String _findPreset(double v) {
    for (final e in _presets.entries) {
      if ((e.value - v).abs() < 0.05) return e.key;
    }
    return 'مخصص';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('إعدادات الأيقونات')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'نمط زوايا الأيقونات',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          const Text(
            'اختر إصدار One UI الذي تريد محاكاة شكله.',
            style: TextStyle(fontSize: 12, color: Colors.black54),
          ),
          const SizedBox(height: 12),
          ..._presets.entries.map(
            (e) => RadioListTile<String>(
              title: Text(e.key),
              value: e.key,
              groupValue: _preset,
              onChanged: (v) {
                if (v == null) return;
                setState(() {
                  _preset = v;
                  _n = e.value;
                });
              },
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _preview(4.0, '8'),
                    _preview(4.5, '9'),
                    _preview(5.0, '9.5'),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'حدة الاستدارة: ${_n.toStringAsFixed(2)}  ($_preset)',
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
                Slider(
                  value: _n.clamp(2.0, 8.0),
                  min: 2.0,
                  max: 8.0,
                  divisions: 60,
                  onChanged: (v) => setState(() {
                    _n = v;
                    _preset = _findPreset(v);
                  }),
                ),
                const Text(
                  '2 = دائرة تقريباً • 4 = One UI الافتراضي • 8 = مربع تقريباً',
                  style: TextStyle(fontSize: 11, color: Colors.black45),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () => Navigator.pop(context, _n),
            icon: const Icon(Icons.check),
            label: const Text('حفظ وإرجاع'),
          ),
        ],
      ),
    );
  }

  Widget _preview(double n, String label) {
    final selected = (n - _n).abs() < 0.3;
    return Column(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: selected ? const Color(0xFF1B6EF3) : Colors.transparent,
          ),
          padding: const EdgeInsets.all(4),
          child: ClipPath(
            clipper: SquircleClipper(n: n),
            child: Container(
              color: const Color(0xFF4A90E2),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
            color: selected ? const Color(0xFF1B6EF3) : Colors.black54,
          ),
        ),
      ],
    );
  }
}
