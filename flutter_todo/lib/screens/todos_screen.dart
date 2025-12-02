import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/main_app_bar.dart';
import '../models/todo.dart';
import '../services/api_service.dart';
import '../providers/auth_provider.dart';

class TodosScreen extends StatefulWidget {
  const TodosScreen({super.key});

  @override
  State<TodosScreen> createState() => _TodosScreenState();
}

class _TodosScreenState extends State<TodosScreen> {
  final ApiService _api = ApiService();
  List<Todo> _todos = [];
  bool _loading = true;
  final _controller = TextEditingController();
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      _todos = await _api.getTodos();
    } catch (e) {
      _error = e.toString();
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _add() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    try {
      final created = await _api.createTodo(text);
      _todos.insert(0, created);
      _controller.clear();
      setState(() {});
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Ekleme hatası: $e')));
    }
  }

  Future<void> _toggle(Todo t) async {
    try {
      // The backend requires both `task` and `isCompleted` in the body when updating.
      await _api.updateTodo(t.id!, task: t.task, isCompleted: !t.isCompleted);
      t.isCompleted = !t.isCompleted;
      setState(() {});
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Güncelleme hatası: $e')));
    }
  }

  Future<void> _delete(Todo t) async {
    try {
      await _api.deleteTodo(t.id!);
      _todos.removeWhere((e) => e.id == t.id);
      setState(() {});
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Silme hatası: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: MainAppBar(
        title: 'My Todos',
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await auth.logout();
              if (!mounted) return;
              Navigator.pushReplacementNamed(context, '/');
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(hintText: 'Yeni görev'),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(onPressed: _add, child: const Text('Ekle')),
              ],
            ),
            const SizedBox(height: 12),
            if (_loading)
              const Expanded(child: Center(child: CircularProgressIndicator())),
            if (_error != null)
              Text(_error!, style: const TextStyle(color: Colors.red)),
            if (!_loading)
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.builder(
                    itemCount: _todos.length,
                    itemBuilder: (ctx, i) {
                      final t = _todos[i];
                      return Dismissible(
                        key: ValueKey(t.id ?? i),
                        background: Container(
                          color: Colors.red,
                          alignment: Alignment.centerLeft,
                          child: const Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Icon(Icons.delete, color: Colors.white),
                          ),
                        ),
                        direction: DismissDirection.startToEnd,
                        onDismissed: (_) => _delete(t),
                        child: ListTile(
                          title: Text(t.task),
                          leading: Checkbox(
                            value: t.isCompleted,
                            onChanged: (_) => _toggle(t),
                          ),
                          onLongPress: () => _delete(t),
                        ),
                      );
                    },
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
