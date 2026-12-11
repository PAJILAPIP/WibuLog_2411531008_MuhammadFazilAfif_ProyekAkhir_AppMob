import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wibulog_1008/main.dart';

void main() {
  testWidgets('Menampilkan halaman awal WibuLog', (tester) async {
    await tester.pumpWidget(const WibuLogApp());
    await tester.pumpAndSettle();

    expect(find.text('WibuLog 1008'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
  });
}
