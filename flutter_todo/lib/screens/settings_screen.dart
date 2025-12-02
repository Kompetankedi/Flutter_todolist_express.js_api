import 'package:flutter/material.dart';
import '../services/api_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _ipController = TextEditingController();
  final _portController = TextEditingController();
  final ApiService _api = ApiService();
  bool _saving = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    _loadBase();
  }

  Future<void> _loadBase() async {
    final ip = await _api.getIp();
    final port = await _api.getPort();
    _ipController.text = ip;
    _portController.text = port;
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _message = null;
    });
    await _api.setIpPort(
      ip: _ipController.text.trim(),
      port: _portController.text.trim(),
    );
    setState(() => _saving = false);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Saved')));
  }

  Future<void> _test() async {
    setState(() {
      _message = 'Testing...';
    });
    try {
      // Ensure the updated settings are used when testing
      await _api.setIpPort(
        ip: _ipController.text.trim(),
        port: _portController.text.trim(),
      );
      final res = await _api.pingRoot();
      setState(
        () => _message =
            'Success: ${res.length > 200 ? res.substring(0, 200) + '...' : res}',
      );
    } catch (e) {
      setState(() => _message = 'Failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ayarlar')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _ipController,
                    decoration: const InputDecoration(
                      labelText: 'API IP (e.g. 127.0.0.1 or 10.0.2.2)',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 96,
                  child: TextField(
                    controller: _portController,
                    decoration: const InputDecoration(
                      labelText: 'Port',
                      hintText: '3000',
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                ElevatedButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const CircularProgressIndicator()
                      : const Text('Kaydet'),
                ),
                const SizedBox(width: 12),
                OutlinedButton(
                  onPressed: _test,
                  child: const Text('Test bağlantı'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_message != null)
              Text(
                _message!,
                style: TextStyle(
                  color: _message!.startsWith('Success')
                      ? Colors.green
                      : Colors.red,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
