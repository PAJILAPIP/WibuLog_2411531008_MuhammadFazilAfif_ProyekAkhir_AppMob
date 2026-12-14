import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:wibulog_1008/services/tenrai_service.dart';

TenraiService _serviceWithResponse(http.Response response) {
  final client = MockClient((_) async => response);
  addTearDown(client.close);
  return TenraiService(client: client);
}

void main() {
  group('TenraiService.fetchTopAnime', () {
    test(
      'mengubah respons HTTP 200 menjadi daftar anime dengan judul UTF-8',
      () async {
        final response = http.Response.bytes(
          utf8.encode('{"data":[{"mal_id":42,"title":"日本語"}]}'),
          200,
        );
        final service = _serviceWithResponse(response);

        final anime = (await service.fetchTopAnime()).single;

        expect(anime.id, 42);
        expect(anime.title, '日本語');
      },
    );

    test('mengembalikan daftar kosong jika data dari API kosong', () async {
      final service = _serviceWithResponse(http.Response('{"data":[]}', 200));

      expect(await service.fetchTopAnime(), isEmpty);
    });

    test('memberi pesan khusus saat menerima HTTP 429', () async {
      final service = _serviceWithResponse(http.Response('', 429));

      await expectLater(
        service.fetchTopAnime(),
        throwsA(
          isA<TenraiException>()
              .having((error) => error.statusCode, 'statusCode', 429)
              .having(
                (error) => error.message,
                'pesan',
                contains('Tunggu sebentar'),
              ),
        ),
      );
    });

    test('menyertakan status HTTP saat server gagal', () async {
      final service = _serviceWithResponse(http.Response('', 503));

      await expectLater(
        service.fetchTopAnime(),
        throwsA(
          isA<TenraiException>().having(
            (error) => error.statusCode,
            'statusCode',
            503,
          ),
        ),
      );
    });

    test('memberi pesan format salah ketika respons bukan JSON', () async {
      final service = _serviceWithResponse(http.Response('<html>', 200));

      await expectLater(
        service.fetchTopAnime(),
        throwsA(
          isA<TenraiException>().having(
            (error) => error.message,
            'pesan',
            'Format data anime tidak valid.',
          ),
        ),
      );
    });

    test('memberi pesan timeout jika respons melewati batas waktu', () async {
      final client = MockClient((_) => Completer<http.Response>().future);
      addTearDown(client.close);
      final service = TenraiService(client: client, timeout: Duration.zero);

      await expectLater(
        service.fetchTopAnime(),
        throwsA(
          isA<TenraiException>().having(
            (error) => error.message,
            'pesan',
            contains('Waktu tunggu habis'),
          ),
        ),
      );
    });
  });
}
