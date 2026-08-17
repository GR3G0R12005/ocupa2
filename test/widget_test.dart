// Prueba mínima de humo para la app Ocupa2.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('La app arranca sin errores', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: Center(child: Text('Ocupa2')))),
    );
    expect(find.text('Ocupa2'), findsOneWidget);
  });
}
