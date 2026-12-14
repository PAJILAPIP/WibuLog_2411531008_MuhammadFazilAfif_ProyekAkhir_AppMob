import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/anime.dart';

class TenraiService {
  TenraiService({this.client, this.timeout = const Duration(seconds: 10)});

  static final _topAnimeUrl = Uri.https('api.tenrai.org', '/v1/top/anime');
  final http.Client? client;
  final Duration timeout;

  Future<List<Anime>> fetchTopAnime() async {
    final httpClient = client ?? http.Client();
    const invalidData = TenraiException('Format data anime tidak valid.');

    try {
      final response = await httpClient.get(_topAnimeUrl).timeout(timeout);

      if (response.statusCode == 429) {
        throw const TenraiException(
          'Terlalu banyak permintaan. Tunggu sebentar lalu coba lagi.',
          statusCode: 429,
        );
      }
      if (response.statusCode != 200) {
        throw TenraiException(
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
      throw const TenraiException('Waktu tunggu habis. Silakan coba lagi.');
    } on http.ClientException {
      throw const TenraiException('Gagal terhubung. Periksa koneksi internet.');
    } on FormatException {
      throw invalidData;
    } on TypeError {
      throw invalidData;
    } finally {
      if (client == null) httpClient.close();
    }
  }
}

class TenraiException implements Exception {
  const TenraiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}
