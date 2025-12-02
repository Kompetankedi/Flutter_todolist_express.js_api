import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/todo.dart';

class ApiService {
  // Default host components; app persists API IP and port separately.
  static const String _defaultIp = '127.0.0.1';
  static const String _defaultPort = '3000';

  Future<String> getIp() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('api_ip') ?? _defaultIp;
  }

  Future<String> getPort() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('api_port') ?? _defaultPort;
  }

  Future<void> setIpPort({required String ip, required String port}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('api_ip', ip);
    await prefs.setString('api_port', port);
  }

  /// Build base url from stored ip/port. Adds http:// automatically.
  Future<String> getBaseUrl() async {
    final ip = await getIp();
    final port = await getPort();
    // If ip already contains scheme, keep it; otherwise add http://
    final scheme = ip.startsWith('http://') || ip.startsWith('https://')
        ? ''
        : 'http://';
    return '$scheme$ip:$port';
  }

  Future<Map<String, dynamic>> register(
    String username,
    String password,
  ) async {
    final base = await getBaseUrl();
    final uri = Uri.parse('$base/api/auth/register');
    final res = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': username, 'password': password}),
    );

    final Map<String, dynamic> body = jsonDecode(res.body);
    if (res.statusCode == 201 || res.statusCode == 200) {
      final token = body['token'];
      await _saveToken(token);
    }
    return body;
  }

  Future<Map<String, dynamic>> login(String username, String password) async {
    final base = await getBaseUrl();
    final uri = Uri.parse('$base/api/auth/login');
    final res = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': username, 'password': password}),
    );

    final Map<String, dynamic> body = jsonDecode(res.body);
    if (res.statusCode == 200) {
      final token = body['token'];
      await _saveToken(token);
    }
    return body;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('jwt_token');
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('jwt_token');
  }

  Future<void> _saveToken(String? token) async {
    if (token == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('jwt_token', token);
  }

  Map<String, String> _authHeaders(String token) => {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $token',
  };

  Future<List<Todo>> getTodos() async {
    final token = await getToken();
    final base = await getBaseUrl();
    final uri = Uri.parse('$base/api/todos');
    final res = await http.get(uri, headers: _authHeaders(token ?? ''));
    if (res.statusCode == 200) {
      final List data = jsonDecode(res.body) as List;
      return data.map((e) => Todo.fromJson(e)).toList();
    }
    throw Exception('Failed to load todos (${res.statusCode}) ${res.body}');
  }

  Future<Todo> createTodo(String task) async {
    final token = await getToken();
    final base = await getBaseUrl();
    final uri = Uri.parse('$base/api/todos');
    final res = await http.post(
      uri,
      headers: _authHeaders(token ?? ''),
      body: jsonEncode({'task': task}),
    );

    if (res.statusCode == 201 || res.statusCode == 200) {
      final Map<String, dynamic> body = jsonDecode(res.body);
      return Todo.fromJson(body);
    }
    throw Exception('Failed to create todo: ${res.statusCode} ${res.body}');
  }

  Future<void> updateTodo(int id, {String? task, bool? isCompleted}) async {
    // backend expects both task and isCompleted to be provided
    if (task == null || isCompleted == null) {
      throw Exception('Update requires both task and isCompleted.');
    }
    final token = await getToken();
    final base = await getBaseUrl();
    final uri = Uri.parse('$base/api/todos/$id');
    final body = <String, dynamic>{'task': task, 'isCompleted': isCompleted};

    final res = await http.put(
      uri,
      headers: _authHeaders(token ?? ''),
      body: jsonEncode(body),
    );

    if (res.statusCode != 200) {
      throw Exception('Failed to update todo: ${res.statusCode} ${res.body}');
    }
  }

  Future<void> deleteTodo(int id) async {
    final token = await getToken();
    final base = await getBaseUrl();
    final uri = Uri.parse('$base/api/todos/$id');
    final res = await http.delete(uri, headers: _authHeaders(token ?? ''));

    if (res.statusCode != 200) {
      throw Exception('Failed to delete todo: ${res.statusCode} ${res.body}');
    }
  }

  /// Ping server root path to check connectivity. Returns the response body for success.
  Future<String> pingRoot() async {
    final base = await getBaseUrl();
    final uri = Uri.parse('$base/');
    final res = await http.get(uri);
    if (res.statusCode == 200) return res.body.toString();
    throw Exception('Ping failed ${res.statusCode}');
  }
}
