import 'package:flutter/material.dart';
import '../services/api_service.dart';

class MainAppBar extends StatefulWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  const MainAppBar({super.key, required this.title, this.actions});

  @override
  State<MainAppBar> createState() => _MainAppBarState();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class _MainAppBarState extends State<MainAppBar> {
  final ApiService _api = ApiService();
  bool _connected = false;
  String _host = '';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    setState(() {
      _loading = true;
    });
    try {
      final base = await _api.getBaseUrl();
      _host = base;
      final body = await _api.pingRoot();
      // Consider connected when server replies with text
      _connected = body.isNotEmpty;
    } catch (_) {
      _connected = false;
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(widget.title),
      actions: [
        if (widget.actions != null) ...widget.actions!,
        InkWell(
          onTap: _refresh,
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Icon(
                  _connected ? Icons.link : Icons.link_off,
                  color: _connected ? Colors.greenAccent : Colors.redAccent,
                ),
              ),
              if (!_loading) Text(_host, style: const TextStyle(fontSize: 12)),
              const SizedBox(width: 8),
              IconButton(
                onPressed: () => Navigator.pushNamed(context, '/settings'),
                icon: const Icon(Icons.settings),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
