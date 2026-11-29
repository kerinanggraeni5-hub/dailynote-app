import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import '../models/catatan.dart';

class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}

class ApiService {
  // URL HTTPS hasil deployment Laravel di Vercel
  static const String baseUrl =
      'https://dailynote-707012400066.vercel.app/api';

  static const Map<String, String> _headers = {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
  };

  static const Duration _timeout = Duration(seconds: 15);

  // GET /api/catatan
  Future<List<Catatan>> getCatatan() async {
    final response = await _kirim(
      () => http.get(Uri.parse('$baseUrl/catatan'), headers: _headers),
    );

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      final List data = body['data'];
      return data.map((item) => Catatan.fromJson(item)).toList();
    }
    throw ApiException('Gagal memuat catatan (${response.statusCode})');
  }

  // GET /api/catatan/{id}
  Future<Catatan> getCatatanById(int id) async {
    final response = await _kirim(
      () => http.get(Uri.parse('$baseUrl/catatan/$id'), headers: _headers),
    );

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      return Catatan.fromJson(body['data']);
    }
    if (response.statusCode == 404) {
      throw ApiException('Catatan tidak ditemukan');
    }
    throw ApiException('Gagal memuat detail (${response.statusCode})');
  }

  // POST /api/catatan
  Future<Catatan> tambahCatatan(Catatan catatan) async {
    final response = await _kirim(
      () => http.post(
        Uri.parse('$baseUrl/catatan'),
        headers: _headers,
        body: jsonEncode(catatan.toJson()),
      ),
    );

    if (response.statusCode == 201) {
      final body = jsonDecode(response.body);
      return Catatan.fromJson(body['data']);
    }
    throw ApiException(_pesanError(response, 'Gagal menyimpan catatan'));
  }

  // PUT /api/catatan/{id}
  Future<Catatan> updateCatatan(int id, Catatan catatan) async {
    final response = await _kirim(
      () => http.put(
        Uri.parse('$baseUrl/catatan/$id'),
        headers: _headers,
        body: jsonEncode(catatan.toJson()),
      ),
    );

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      return Catatan.fromJson(body['data']);
    }
    throw ApiException(_pesanError(response, 'Gagal memperbarui catatan'));
  }

  // DELETE /api/catatan/{id}
  Future<void> hapusCatatan(int id) async {
    final response = await _kirim(
      () => http.delete(Uri.parse('$baseUrl/catatan/$id'), headers: _headers),
    );

    if (response.statusCode != 204 && response.statusCode != 200) {
      throw ApiException(_pesanError(response, 'Gagal menghapus catatan'));
    }
  }

  // Menangani error koneksi dan timeout
  Future<http.Response> _kirim(Future<http.Response> Function() request) async {
    try {
      return await request().timeout(_timeout);
    } on SocketException {
      throw ApiException(
          'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.');
    } on http.ClientException {
      throw ApiException(
          'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.');
    } on TimeoutException {
      throw ApiException('Server tidak merespons. Coba lagi nanti.');
    }
  }

  String _pesanError(http.Response response, String defaultMsg) {
    try {
      final body = jsonDecode(response.body);
      return body['message'] ?? '$defaultMsg (${response.statusCode})';
    } catch (_) {
      return '$defaultMsg (${response.statusCode})';
    }
  }
}