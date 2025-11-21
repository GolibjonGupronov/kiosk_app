import 'package:flutter/material.dart';
import 'package:kiosk_mode/kiosk_mode.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kiosk Mode Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const KioskHomePage(),
    );
  }
}

class KioskHomePage extends StatefulWidget {
  const KioskHomePage({super.key});

  @override
  State<KioskHomePage> createState() => _KioskHomePageState();
}

class _KioskHomePageState extends State<KioskHomePage> {
  KioskMode _currentMode = KioskMode.disabled;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _checkKioskMode();
    _subscribeToKioskMode();
  }

  // Hozirgi kiosk mode holatini tekshirish
  Future<void> _checkKioskMode() async {
    try {
      final mode = await getKioskMode();
      setState(() {
        _currentMode = mode;
      });
    } catch (e) {
      _showError('Xatolik: $e');
    }
  }

  // Kiosk mode o'zgarishlarini kuzatish
  void _subscribeToKioskMode() {
    watchKioskMode().listen((mode) {
      setState(() {
        _currentMode = mode;
      });
      _showSnackBar('Kiosk mode: ${mode == KioskMode.enabled ? "Yoqildi" : "O\'chirildi"}');
    });
  }

  // Kiosk mode'ni yoqish
  Future<void> _startKioskMode() async {
    setState(() => _isLoading = true);

    try {
      await startKioskMode();
      _showSnackBar('Kiosk mode yoqildi');
    } catch (e) {
      _showError('Kiosk mode yoqishda xatolik: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // Kiosk mode'ni o'chirish
  Future<void> _stopKioskMode() async {
    setState(() => _isLoading = true);

    try {
      await stopKioskMode();
      _showSnackBar('Kiosk mode o\'chirildi');
    } catch (e) {
      _showError('Kiosk mode o\'chirishda xatolik: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showError(String error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(error),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEnabled = _currentMode == KioskMode.enabled;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kiosk Mode Demo'),
        centerTitle: true,
        elevation: 2,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Status indicator
              Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isEnabled ? Colors.green.shade100 : Colors.grey.shade200,
                  border: Border.all(
                    color: isEnabled ? Colors.green : Colors.grey,
                    width: 4,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      isEnabled ? Icons.lock : Icons.lock_open,
                      size: 80,
                      color: isEnabled ? Colors.green : Colors.grey,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      isEnabled ? 'YOQILGAN' : 'O\'CHIRILGAN',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: isEnabled ? Colors.green.shade900 : Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 48),

              // Ma'lumot
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      _buildInfoRow('Holat',
                        isEnabled ? 'Faol' : 'Nofaol',
                        isEnabled ? Colors.green : Colors.grey,
                      ),
                      const Divider(height: 24),
                      _buildInfoRow('Platforma',
                        'Android/iOS',
                        Colors.blue,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // Boshqaruv tugmalari
              if (_isLoading)
                const CircularProgressIndicator()
              else
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: isEnabled ? null : _startKioskMode,
                        icon: const Icon(Icons.lock),
                        label: const Text('Yoqish'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: Colors.grey.shade300,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: isEnabled ? _stopKioskMode : null,
                        icon: const Icon(Icons.lock_open),
                        label: const Text('O\'chirish'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: Colors.grey.shade300,
                        ),
                      ),
                    ),
                  ],
                ),

              const SizedBox(height: 32),

              // Yo'riqnoma
              Card(
                color: Colors.blue.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.info_outline, color: Colors.blue.shade700),
                          const SizedBox(width: 8),
                          Text(
                            'Ma\'lumot',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.blue.shade900,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _buildTipText('Android: Lock Task mode'),
                      _buildTipText('iOS: Guided Access'),
                      _buildTipText('Chiqish: O\'chirish tugmasini bosing'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTipText(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          Icon(Icons.circle, size: 6, color: Colors.blue.shade700),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 13,
                color: Colors.blue.shade900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}