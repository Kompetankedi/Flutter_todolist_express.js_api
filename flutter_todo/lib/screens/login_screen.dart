import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/main_app_bar.dart';
import '../providers/auth_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _username = TextEditingController();
  final _password = TextEditingController();
  late final AuthProvider _auth;
  bool _loading = false;
  String? _error;

  Future<void> _onLogin() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final res = await auth.login(
        _username.text.trim(),
        _password.text.trim(),
      );
      if (res['token'] != null) {
        if (!mounted) return;
        Navigator.pushReplacementNamed(context, '/todos');
      } else {
        setState(
          () => _error = res['message']?.toString() ?? 'Giriş başarısız',
        );
      }
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _auth = Provider.of<AuthProvider>(context, listen: false);
      if (_auth.initialized && _auth.isLoggedIn) {
        if (!mounted) return;
        Navigator.pushReplacementNamed(context, '/todos');
      } else {
        _auth.addListener(_authListener);
      }
    });
  }

  void _authListener() {
    if (_auth.initialized) {
      if (_auth.isLoggedIn && mounted) {
        _auth.removeListener(_authListener);
        Navigator.pushReplacementNamed(context, '/todos');
      } else {
        _auth.removeListener(_authListener);
      }
    }
  }

  @override
  void dispose() {
    try {
      _auth.removeListener(_authListener);
    } catch (_) {}
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MainAppBar(title: 'Giriş'),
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
              onPressed: _loading ? null : _onLogin,
              child: _loading
                  ? const CircularProgressIndicator()
                  : const Text('Giriş Yap'),
            ),
            TextButton(
              onPressed: () => Navigator.pushNamed(context, '/register'),
              child: const Text('Kayıt ol'),
            ),
          ],
        ),
      ),
    );
  }
}
