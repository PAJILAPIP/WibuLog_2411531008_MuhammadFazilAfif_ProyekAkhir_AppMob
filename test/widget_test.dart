import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:wibulog_1008/main.dart';
import 'package:wibulog_1008/services/auth_service.dart';
import 'package:wibulog_1008/services/tenrai_service.dart';

class FakeAuthService implements AuthService {
  final _changes = StreamController<User?>()..add(null);

  @override
  Stream<User?> get authStateChanges => _changes.stream;

  @override
  Future<void> register(String email, String password) =>
      signIn(email, password);

  @override
  Future<void> signIn(String email, String password) async {
    _changes.add(_FakeUser(email));
  }

  @override
  Future<void> signOut() async {
    _changes.add(null);
  }

  Future<void> dispose() => _changes.close();
}

class _FakeUser extends Fake implements User {
  _FakeUser(this.email);

  @override
  final String email;

  @override
  String get uid => email;
}

void main() {
  testWidgets('Memuat grid anime dari endpoint Tenrai', (tester) async {
    final client = MockClient((request) async {
      expect(request.method, 'GET');
      expect(request.url, Uri.https('api.tenrai.org', '/v1/top/anime'));
      return http.Response(
        '{"data":[{"mal_id":1,"title":"Anime Contoh"}]}',
        200,
      );
    });
    addTearDown(client.close);
    final auth = FakeAuthService();
    addTearDown(auth.dispose);

    await tester.pumpWidget(
      WibuLogApp(
        authService: auth,
        tenraiService: TenraiService(client: client),
      ),
    );
    await tester.pumpAndSettle();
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
