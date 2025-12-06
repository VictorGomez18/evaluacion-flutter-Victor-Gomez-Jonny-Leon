import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:evaluacion_flutter_victor_gomez_jonny_leon/main.dart';
import 'package:evaluacion_flutter_victor_gomez_jonny_leon/screens/home_screen.dart';
import 'package:evaluacion_flutter_victor_gomez_jonny_leon/screens/converter_screen.dart';

void main() {
  testWidgets('CurrencyXchangeApp se inicia correctamente', (WidgetTester tester) async {
    await tester.pumpWidget(const CurrencyXchangeApp());

    expect(find.byType(MainScreen), findsOneWidget);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Inicio'), findsOneWidget);
    expect(find.text('Conversor'), findsOneWidget);
  });

  testWidgets('Cambio entre pantallas usando BottomNavigationBar', (WidgetTester tester) async {
    await tester.pumpWidget(const CurrencyXchangeApp());

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(ConverterScreen), findsNothing);

    await tester.tap(find.text('Conversor'));
    await tester.pumpAndSettle();

    expect(find.byType(ConverterScreen), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);

    await tester.tap(find.text('Inicio'));
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(ConverterScreen), findsNothing);
  });

  testWidgets('BottomNavigationBar tiene los elementos correctos', (WidgetTester tester) async {
    await tester.pumpWidget(const CurrencyXchangeApp());

    expect(find.byIcon(Icons.home), findsOneWidget);
    expect(find.byIcon(Icons.currency_exchange), findsOneWidget);
    
    expect(find.text('Inicio'), findsOneWidget);
    expect(find.text('Conversor'), findsOneWidget);
  });
}