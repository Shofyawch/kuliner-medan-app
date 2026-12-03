import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'config.dart';
import 'models.dart';

class ApiException implements Exception {
  final int status;
  final String message;
  ApiException(this.status, this.message);
  @override
  String toString() => message;
}

/// Klien untuk API Kuliner Medan (api/v1).
class Api {
  Api._();
  static final Api instance = Api._();

  String? token;
  String? username;
  String? role;

  Future<void> muatSesi() async {
    final p = await SharedPreferences.getInstance();
    token = p.getString('token');
    username = p.getString('username');
    role = p.getString('role');
  }

  Future<void> _simpanSesi() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('token', token ?? '');
    await p.setString('username', username ?? '');
    await p.setString('role', role ?? '');
  }

  Future<void> logout() async {
    token = username = role = null;
    final p = await SharedPreferences.getInstance();
    await p.remove('token');
    await p.remove('username');
    await p.remove('role');
  }

  bool get sudahLogin => token != null && token!.isNotEmpty;

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    // Hanya dikirim kalau pakai ngrok.
    if (apiBaseUrl.contains('ngrok')) 'ngrok-skip-browser-warning': 'true',
    if (sudahLogin) 'Authorization': 'Bearer $token',
  };

  Uri _uri(String path, [Map<String, String>? query]) {
    final q = query == null
        ? null
        : (Map.of(query)..removeWhere((_, v) => v.isEmpty));
    return Uri.parse('$apiBaseUrl$path').replace(queryParameters: q);
  }

  Future<Map<String, dynamic>> _kirim(
    Future<http.Response> Function() req,
  ) async {
    http.Response res;
    try {
      res = await req().timeout(const Duration(seconds: 20));
    } catch (e) {
      throw ApiException(
        0,
        'Tidak bisa terhubung ke server. Cek apakah server '
        'sudah jalan dan alamat di config.dart benar.\n($e)',
      );
    }

    Map<String, dynamic> body;
    try {
      body = jsonDecode(res.body) as Map<String, dynamic>;
    } catch (_) {
      throw ApiException(
        res.statusCode,
        'Server membalas bukan JSON (kode ${res.statusCode}). Cek alamat API.',
      );
    }

    if (res.statusCode == 401 && sudahLogin) {
      await logout(); // token kedaluwarsa
    }
    if (res.statusCode >= 400 || body['status'] == 'error') {
      var pesan = (body['message'] ?? 'Terjadi kesalahan').toString();
      final errors = body['errors'];
      if (errors is Map && errors.isNotEmpty) {
        pesan += '\n${errors.values.join('\n')}';
      }
      throw ApiException(res.statusCode, pesan);
    }
    return body;
  }

  // ---------- Admin ----------
  /// Panggilan umum yang dipakai dashboard admin.
  Future<Map<String, dynamic>> panggil(
    String metode,
    String path, {
    Map<String, String>? query,
    Map<String, dynamic>? data,
  }) {
    return _kirim(() {
      final uri = _uri(path, query);
      final isi = data == null ? null : jsonEncode(data);
      return switch (metode) {
        'POST' => http.post(uri, headers: _headers, body: isi),
        'PUT' => http.put(uri, headers: _headers, body: isi),
        'DELETE' => http.delete(uri, headers: _headers),
        _ => http.get(uri, headers: _headers),
      };
    });
  }

  // ---------- Akun ----------
  Future<void> login(String user, String pass) async {
    final body = await _kirim(
      () => http.post(
        _uri('/auth/login'),
        headers: _headers,
        body: jsonEncode({'username': user, 'password': pass}),
      ),
    );
    final d = body['data'] as Map<String, dynamic>;
    token = d['token'];
    username = d['username'];
    role = d['role'];
    await _simpanSesi();
  }

  Future<void> daftar(String user, String pass) async {
    await _kirim(
      () => http.post(
        _uri('/auth/daftar'),
        headers: _headers,
        body: jsonEncode({'username': user, 'password': pass}),
      ),
    );
  }

  // ---------- Restoran ----------
  Future<List<Kategori>> kategori() async {
    final body = await _kirim(
      () => http.get(_uri('/kategori'), headers: _headers),
    );
    return (body['data'] as List)
        .map((e) => Kategori.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  /// Mengembalikan daftar restoran dan total halaman.
  Future<(List<Restoran>, int)> restoran({
    String q = '',
    String kategori = '',
    int page = 1,
    int perPage = 20,
  }) async {
    final body = await _kirim(
      () => http.get(
        _uri('/restoran', {
          'q': q,
          'kategori': kategori,
          'page': '$page',
          'per_page': '$perPage',
        }),
        headers: _headers,
      ),
    );
    final list = (body['data'] as List)
        .map((e) => Restoran.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    final meta = (body['meta'] as Map?) ?? {};
    final totalPages = (meta['total_pages'] as num?)?.toInt() ?? 1;
    return (list, totalPages);
  }

  Future<Restoran> detail(String slug) async {
    final body = await _kirim(
      () => http.get(_uri('/restoran/$slug'), headers: _headers),
    );
    return Restoran.fromJson(Map<String, dynamic>.from(body['data']));
  }

  Future<void> ubahRestoran(int id, Map<String, dynamic> data) async {
    await _kirim(
      () => http.put(
        _uri('/restoran/$id'),
        headers: _headers,
        body: jsonEncode(data),
      ),
    );
  }

  // ---------- Ulasan ----------
  Future<List<Ulasan>> ulasan(int restoranId) async {
    final body = await _kirim(
      () => http.get(
        _uri('/restoran/$restoranId/ulasan', {'per_page': '50'}),
        headers: _headers,
      ),
    );
    return (body['data'] as List)
        .map((e) => Ulasan.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> tulisUlasan(int restoranId, int rating, String komentar) async {
    await _kirim(
      () => http.post(
        _uri('/restoran/$restoranId/ulasan'),
        headers: _headers,
        body: jsonEncode({
          'rating': rating,
          if (komentar.isNotEmpty) 'komentar': komentar,
        }),
      ),
    );
  }

  Future<void> ubahUlasan(
    int ulasanId,
    int rating,
    String komentar,
    int versi,
  ) async {
    await _kirim(
      () => http.put(
        _uri('/ulasan/$ulasanId'),
        headers: _headers,
        body: jsonEncode({
          'rating': rating,
          'komentar': komentar,
          'versi': versi,
        }),
      ),
    );
  }

  Future<void> hapusUlasan(int ulasanId) async {
    await _kirim(
      () => http.delete(_uri('/ulasan/$ulasanId'), headers: _headers),
    );
  }
}
