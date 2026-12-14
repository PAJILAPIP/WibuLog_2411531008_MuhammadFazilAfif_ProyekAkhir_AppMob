import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/anime.dart';

class TenraiService {
  TenraiService({this.client, this.timeout = const Duration(seconds: 10)});

  static const _host = 'api.tenrai.org';
  static const _invalidData = TenraiException('Format data anime tidak valid.');
  final http.Client? client;
  final Duration timeout;

  Future<List<Anime>> fetchTopAnime() {
    return _getAnimeList(Uri.https(_host, '/v1/top/anime'));
  }

  Future<List<Anime>> searchAnime(String query) {
    return _getAnimeList(
      Uri.https(_host, '/v1/anime', {
        'q': query,
        'sfw': 'true',
        'sfw-strict': 'true',
      }),
    );
  }

  Future<Map<int, String>> fetchPosterUrls(List<int> ids) async {
    if (ids.isEmpty) return {};

    final url = Uri.https(
      _host,
      '/v1/anime/${ids.first}/full',
      ids.length > 1 ? {'ids': ids.skip(1).join(',')} : null,
    );
    final json = await _getJson(url);
    final posters = <int, String>{};

    try {
      final entries = [
        if (json['data'] != null) json['data'],
        ...?json['included'] as List<dynamic>?,
      ];
      for (final entry in entries) {
        final anime = Anime.fromJson(entry as Map<String, dynamic>);
        final imageUrl = anime.imageUrl;
        if (imageUrl != null && imageUrl.isNotEmpty) {
          posters[anime.id] = imageUrl;
        }
      }
      return posters;
    } on TypeError {
      throw _invalidData;
    }
  }

  Future<List<Anime>> _getAnimeList(Uri url) async {
    final json = await _getJson(url);
    try {
      final data = json['data'] as List<dynamic>;
      return [
        for (final item in data) Anime.fromJson(item as Map<String, dynamic>),
      ];
    } on TypeError {
      throw _invalidData;
    }
  }

  Future<Map<String, dynamic>> _getJson(Uri url) async {
    final httpClient = client ?? http.Client();

    try {
      final response = await httpClient.get(url).timeout(timeout);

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

      return jsonDecode(utf8.decode(response.bodyBytes))
          as Map<String, dynamic>;
    } on TimeoutException {
      throw const TenraiException('Waktu tunggu habis. Silakan coba lagi.');
    } on http.ClientException {
      throw const TenraiException('Gagal terhubung. Periksa koneksi internet.');
    } on FormatException {
      throw _invalidData;
    } on TypeError {
      throw _invalidData;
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
