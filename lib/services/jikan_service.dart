import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/anime.dart';

class JikanService {
  JikanService({this.client, this.timeout = const Duration(seconds: 10)});

  static final _topAnimeUrl = Uri.https('api.jikan.moe', '/v4/top/anime');
  final http.Client? client;
  final Duration timeout;

  Future<List<Anime>> fetchTopAnime() async {
    final httpClient = client ?? http.Client();
    const invalidData = JikanException('Format data anime tidak valid.');

    try {
      final response = await httpClient.get(_topAnimeUrl).timeout(timeout);

      if (response.statusCode == 429) {
        throw const JikanException(
          'Terlalu banyak permintaan. Tunggu sebentar lalu coba lagi.',
          statusCode: 429,
        );
      }
      if (response.statusCode != 200) {
        throw JikanException(
          'Gagal memuat anime (HTTP ${response.statusCode}).',
          statusCode: response.statusCode,
        );
      }

      final json = jsonDecode(utf8.decode(response.bodyBytes));
      final data = (json as Map<String, dynamic>)['data'] as List<dynamic>;
      return data.map((item) {
        return Anime.fromJson(item as Map<String, dynamic>);
      }).toList();
    } on TimeoutException {
      throw const JikanException('Waktu tunggu habis. Silakan coba lagi.');
    } on http.ClientException {
      throw const JikanException('Gagal terhubung. Periksa koneksi internet.');
    } on FormatException {
      throw invalidData;
    } on TypeError {
      throw invalidData;
    } finally {
      if (client == null) httpClient.close();
    }
  }
}

class JikanException implements Exception {
  const JikanException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}
