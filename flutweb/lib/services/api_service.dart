import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class SavedAccount {
  final String email;
  final String password;

  SavedAccount({required this.email, required this.password});

  Map toJson() => {'email': email, 'password': password};

  factory SavedAccount.fromJson(Map json) => SavedAccount(
        email: (json['email'] ?? '').toString(),
        password: (json['password'] ?? '').toString(),
      );
}

class AuthResponse {
  final bool success;
  final String message;
  final String? token;
  final Map? user;

  AuthResponse({
    required this.success,
    required this.message,
    this.token,
    this.user,
  });
}

class ApiService {
  static const String baseUrl = 'https://laraweb.tik-pnl.my.id/api';

  static const String _tokenKey = 'jwt_token_v1';
  static const String _userKey = 'jwt_user_v1';
  static const String _savedAccountsKey = 'saved_accounts_v1';

  Future getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future getSavedUser() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_userKey);
    if (raw == null || raw.isEmpty) return null;
    return jsonDecode(raw);
  }

  Future getSavedAccounts() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_savedAccountsKey);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw);
    if (list is! List) return [];
    return list.map((e) => SavedAccount.fromJson(Map.from(e))).toList();
  }

  Future saveAccount(String email, String password) async {
    final accounts = await getSavedAccounts();
    final idx = accounts.indexWhere(
      (a) => a.email.toLowerCase() == email.trim().toLowerCase(),
    );
    final entry = SavedAccount(email: email.trim(), password: password);
    if (idx != -1) {
      accounts[idx] = entry;
    } else {
      accounts.add(entry);
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _savedAccountsKey,
      jsonEncode(accounts.map((e) => e.toJson()).toList()),
    );
  }

  Future removeSavedAccount(String email) async {
    final accounts = await getSavedAccounts();
    accounts.removeWhere(
      (a) => a.email.toLowerCase() == email.trim().toLowerCase(),
    );
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _savedAccountsKey,
      jsonEncode(accounts.map((e) => e.toJson()).toList()),
    );
  }

  Future _headers({bool withAuth = true}) async {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (withAuth) {
      final token = await getToken();
      if (token != null && token.toString().isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  Future login({
    required String email,
    required String password,
    bool rememberAccount = true,
  }) async {
    try {
      final res = await http
          .post(
            Uri.parse('$baseUrl/login'),
            headers: await _headers(withAuth: false),
            body: jsonEncode({
              'email': email.trim(),
              'password': password,
            }),
          )
          .timeout(const Duration(seconds: 15));

      final body = res.body.isNotEmpty ? jsonDecode(res.body) : {};

      final token = (body is Map
              ? (body['token'] ??
                  body['access_token'] ??
                  (body['data'] is Map ? body['data']['token'] : null) ??
                  (body['data'] is Map ? body['data']['access_token'] : null))
              : null)
          ?.toString();

      if (res.statusCode >= 200 &&
          res.statusCode < 300 &&
          token != null &&
          token.isNotEmpty) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_tokenKey, token);

        final userMap = (body is Map && body['user'] is Map)
            ? Map.from(body['user'])
            : ((body is Map && body['data'] is Map && body['data']['user'] is Map)
                ? Map.from(body['data']['user'])
                : {'email': email.trim()});
        await prefs.setString(_userKey, jsonEncode(userMap));

        if (rememberAccount) {
          await saveAccount(email, password);
        }

        return AuthResponse(
          success: true,
          message: (body is Map ? (body['message'] ?? 'Login berhasil') : 'Login berhasil')
              .toString(),
          token: token,
          user: userMap,
        );
      }

      return AuthResponse(
        success: false,
        message: (body is Map
                ? (body['message'] ??
                    'Login gagal. Periksa email dan password akun terdaftar.')
                : 'Login gagal. Periksa email dan password akun terdaftar.')
            .toString(),
      );
    } catch (e) {
      return AuthResponse(
        success: false,
        message: 'Gagal terhubung ke server API: $e',
      );
    }
  }

  Future logout() async {
    try {
      await http
          .post(
            Uri.parse('$baseUrl/logout'),
            headers: await _headers(withAuth: true),
          )
          .timeout(const Duration(seconds: 10));
    } catch (_) {
    } finally {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_tokenKey);
      await prefs.remove(_userKey);
    }
  }

  List _extractList(dynamic json) {
    if (json is List) {
      return json.map((e) => Map.from(e)).toList();
    }
    if (json is Map) {
      final d = json['data'];
      if (d is List) {
        return d.map((e) => Map.from(e)).toList();
      }
      if (d is Map && d['data'] is List) {
        return (d['data'] as List).map((e) => Map.from(e)).toList();
      }
    }
    return [];
  }

  Future fetchMahasiswa({String? query}) async {
    final uri = Uri.parse('$baseUrl/mahasiswa').replace(
      queryParameters: (query != null && query.trim().isNotEmpty)
          ? {'q': query.trim()}
          : null,
    );
    final res = await http.get(uri, headers: await _headers());
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('Gagal memuat data mahasiswa (${res.statusCode})');
    }
    return _extractList(res.body.isNotEmpty ? jsonDecode(res.body) : []);
  }

  Future createMahasiswa(Map payload) async {
    final res = await http.post(
      Uri.parse('$baseUrl/mahasiswa'),
      headers: await _headers(),
      body: jsonEncode(payload),
    );
    final decoded = res.body.isNotEmpty ? jsonDecode(res.body) : {};
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception(
        decoded is Map
            ? (decoded['message'] ?? 'Gagal menambah mahasiswa (${res.statusCode})')
            : 'Gagal menambah mahasiswa (${res.statusCode})',
      );
    }
    return decoded is Map ? decoded : {'data': decoded};
  }

  Future updateMahasiswa(String id, Map payload) async {
    final res = await http.put(
      Uri.parse('$baseUrl/mahasiswa/$id'),
      headers: await _headers(),
      body: jsonEncode(payload),
    );
    final decoded = res.body.isNotEmpty ? jsonDecode(res.body) : {};
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception(
        decoded is Map
            ? (decoded['message'] ?? 'Gagal memperbarui mahasiswa (${res.statusCode})')
            : 'Gagal memperbarui mahasiswa (${res.statusCode})',
      );
    }
    return decoded is Map ? decoded : {'data': decoded};
  }

  Future deleteMahasiswa(String id) async {
    final res = await http.delete(
      Uri.parse('$baseUrl/mahasiswa/$id'),
      headers: await _headers(),
    );
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('Gagal menghapus mahasiswa (${res.statusCode})');
    }
  }

  Future fetchDosen({String? query}) async {
    final uri = Uri.parse('$baseUrl/dosen').replace(
      queryParameters: (query != null && query.trim().isNotEmpty)
          ? {'q': query.trim()}
          : null,
    );
    final res = await http.get(uri, headers: await _headers());
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('Gagal memuat data dosen (${res.statusCode})');
    }
    return _extractList(res.body.isNotEmpty ? jsonDecode(res.body) : []);
  }

  Future createDosen(Map payload) async {
    final res = await http.post(
      Uri.parse('$baseUrl/dosen'),
      headers: await _headers(),
      body: jsonEncode(payload),
    );
    final decoded = res.body.isNotEmpty ? jsonDecode(res.body) : {};
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception(
        decoded is Map
            ? (decoded['message'] ?? 'Gagal menambah dosen (${res.statusCode})')
            : 'Gagal menambah dosen (${res.statusCode})',
      );
    }
    return decoded is Map ? decoded : {'data': decoded};
  }

  Future updateDosen(String id, Map payload) async {
    final res = await http.put(
      Uri.parse('$baseUrl/dosen/$id'),
      headers: await _headers(),
      body: jsonEncode(payload),
    );
    final decoded = res.body.isNotEmpty ? jsonDecode(res.body) : {};
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception(
        decoded is Map
            ? (decoded['message'] ?? 'Gagal memperbarui dosen (${res.statusCode})')
            : 'Gagal memperbarui dosen (${res.statusCode})',
      );
    }
    return decoded is Map ? decoded : {'data': decoded};
  }

  Future deleteDosen(String id) async {
    final res = await http.delete(
      Uri.parse('$baseUrl/dosen/$id'),
      headers: await _headers(),
    );
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('Gagal menghapus dosen (${res.statusCode})');
    }
  }
}