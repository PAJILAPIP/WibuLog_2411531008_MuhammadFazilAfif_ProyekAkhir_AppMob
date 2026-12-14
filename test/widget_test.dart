import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:wibulog_1008/main.dart';
import 'package:wibulog_1008/services/jikan_service.dart';

void main() {
  testWidgets('Menampilkan grid anime di beranda WibuLog', (tester) async {
    final client = MockClient((_) async {
      return http.Response('{"data":[{"mal_id":1,"title":"Anime Contoh"}]}', 200);
    });
    addTearDown(client.close);

    await tester.pumpWidget(
      WibuLogApp(jikanService: JikanService(client: client)),
    );
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'contoh@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'contoh123');
    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('WibuLog 1008'), findsOneWidget);
    expect(find.byType(GridView), findsOneWidget);
    expect(find.text('Anime Contoh'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
  });
}
