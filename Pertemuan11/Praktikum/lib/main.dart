import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:io';

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: UserApiPage(),
  ));
}

// ==========================================
// 1. MODEL CLASS (Slide 15 & 16)
// ==========================================
class User {
  final int id;
  final String email;
  final String firstName;
  final String lastName;
  final String avatar;

  User({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.avatar,
  });

  // JSON -> Objek Dart (saat menerima data)
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? 0,
      email: json['email'] ?? '-',
      firstName: json['first_name'] ?? '-',
      lastName: json['last_name'] ?? '-',
      avatar: json['avatar'] ?? '',
    );
  }

  // Objek Dart -> Map (saat mengirim data)
  Map<String, dynamic> toMap() {
    return {
      'first_name': firstName,
      'last_name': lastName,
      'email': email,
    };
  }

  // Override toString() agar mudah dibaca saat print/debug
  @override
  String toString() {
    return 'User{id=$id, firstName=$firstName, lastName=$lastName}';
  }
}

// ==========================================
// 2. SERVICE API DENGAN DIO (Slide 8, 11, 12, 13)
// ==========================================
class ApiService {
  final HttpClient _client = HttpClient()
    ..connectionTimeout = const Duration(seconds: 10);
  static const String _baseUrl = 'https://reqres.in/api';

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, dynamic>? data,
  }) async {
    final uri = Uri.parse('$_baseUrl$path');
    final request = await _client.openUrl(method, uri);
    request.headers.contentType = ContentType.json;
    request.headers.set('x-api-key', 'reqres-free-v1');
    if (data != null) request.write(jsonEncode(data));

    final response = await request.close().timeout(const Duration(seconds: 10));
    final body = await response.transform(utf8.decoder).join();
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException('HTTP ${response.statusCode}: $body', uri: uri);
    }
    return body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(body) as Map<String, dynamic>;
  }

  // GET: Mengambil daftar user
  Future<List<User>?> getUsers() async {
    try {
      final response = await _request('GET', '/users');
      final List dataList = response['data'];
      return dataList.map((e) => User.fromJson(e)).toList();
    } catch (e) {
      debugPrint('Error GET Users: $e');
      return null;
    }
  }

  // GET: Mengambil satu user berdasarkan ID
  Future<User?> getSingleUser(int id) async {
    try {
      final response = await _request('GET', '/users/$id');
      return User.fromJson(response['data']);
    } catch (e) {
      debugPrint('Error GET Single User: $e');
      return null;
    }
  }

  // POST: Menambah user baru
  Future<Map<String, dynamic>?> createUser(String name, String job) async {
    try {
      return await _request('POST', '/users', data: {'name': name, 'job': job});
    } catch (e) {
      debugPrint('Error POST: $e');
      return null;
    }
  }

  // PUT: Mengubah data user
  Future<Map<String, dynamic>?> updateUser(
    int id,
    String name,
    String job,
  ) async {
    try {
      return await _request(
        'PUT',
        '/users/$id',
        data: {'name': name, 'job': job},
      );
    } catch (e) {
      debugPrint('Error PUT: $e');
      return null;
    }
  }

  // DELETE: Menghapus user
  Future<bool> deleteUser(int id) async {
    try {
      await _request('DELETE', '/users/$id');
      return true;
    } catch (e) {
      debugPrint('Error DELETE: $e');
      return false;
    }
  }
}

// ==========================================
// 3. TAMPILAN UI (Slide 10 & 17)
// ==========================================
class UserApiPage extends StatefulWidget {
  const UserApiPage({super.key});

  @override
  State<UserApiPage> createState() => _UserApiPageState();
}

class _UserApiPageState extends State<UserApiPage> {
  final ApiService _apiService = ApiService();
  List<User> _users = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchUsers();
  }

  void _showSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // Fungsi GET
  Future<void> _fetchUsers() async {
    setState(() => _isLoading = true);

    final result = await _apiService.getUsers();

    setState(() {
      _isLoading = false;
      if (result != null) {
        _users = result;
      } else {
        _showSnackBar('Gagal mengambil data (Cek internet / API Key)');
      }
    });
  }

  // Fungsi POST
  Future<void> _handleCreate() async {
    final res = await _apiService.createUser('Budi', 'Dosen');
    if (res != null) {
      _showSnackBar('POST Berhasil! ID: ${res['id']}, Created: ${res['createdAt']}');
    } else {
      _showSnackBar('Gagal menambah data');
    }
  }

  // Fungsi PUT
  Future<void> _handleUpdate(int id) async {
    final res = await _apiService.updateUser(id, 'Budi', 'Rektor');
    if (res != null) {
      _showSnackBar('PUT User #$id Berhasil! Updated: ${res['updatedAt']}');
    } else {
      _showSnackBar('Gagal mengubah data');
    }
  }

  // Fungsi DELETE
  Future<void> _handleDelete(int id) async {
    final isSuccess = await _apiService.deleteUser(id);
    if (isSuccess) {
      _showSnackBar('DELETE User #$id Berhasil (Status 204)');
    } else {
      _showSnackBar('Gagal menghapus data');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('REST API Dio - ReqRes'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchUsers,
            tooltip: 'GET Users',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _users.isEmpty
              ? const Center(child: Text('Kosong / Tidak ada data'))
              : ListView.builder(
                  itemCount: _users.length,
                  itemBuilder: (context, index) {
                    final user = _users[index];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundImage: NetworkImage(user.avatar),
                      ),
                      title: Text('${user.firstName} ${user.lastName}'),
                      subtitle: Text(user.email),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.orange),
                            onPressed: () => _handleUpdate(user.id),
                            tooltip: 'PUT Update',
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _handleDelete(user.id),
                            tooltip: 'DELETE',
                          ),
                        ],
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _handleCreate,
        icon: const Icon(Icons.add),
        label: const Text('POST User'),
      ),
    );
  }
}