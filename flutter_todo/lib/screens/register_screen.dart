import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/main_app_bar.dart';
import '../providers/auth_provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _username = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  String? _error;

  Future<void> _onRegister() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final res = await auth.register(
        _username.text.trim(),
        _password.text.trim(),
      );
      if (res['token'] != null) {
        if (!mounted) return;
        Navigator.pushReplacementNamed(context, '/todos');
      } else {
        setState(
          () => _error = res['message']?.toString() ?? 'Kayıt başarısız',
        );
      }
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MainAppBar(title: 'Kayıt'),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _username,
              decoration: const InputDecoration(labelText: 'Kullanıcı adı'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _password,
              decoration: const InputDecoration(labelText: 'Şifre'),
              obscureText: true,
            ),
            const SizedBox(height: 16),
            if (_error != null)
              Text(_error!, style: const TextStyle(color: Colors.red)),
            ElevatedButton(
              onPressed: _loading ? null : _onRegister,
              child: _loading
                  ? const CircularProgressIndicator()
                  : const Text('Kayıt Ol'),
            ),
          ],
        ),
      ),
    );
  }
}
