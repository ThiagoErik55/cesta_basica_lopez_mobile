import 'package:cesta_basica_lopez_mobile/core/widgets/calendario.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final primeira = DateTime(2025, 11, 30);
  final ultima = DateTime(2026, 11, 30, 15);

  Future<void> abrir(
    WidgetTester tester,
    Future<void> Function(BuildContext) acao,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('pt', 'BR'),
        supportedLocales: const [Locale('pt', 'BR')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => acao(context),
            child: const Text('abrir'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
  }

  testWidgets('dia: em português, o check salva a data', (tester) async {
    DateTime? data;
    await abrir(tester, (context) async {
      data = await mostrarCalendario(
        context,
        dataInicial: DateTime(2026, 11, 20, 10),
        primeiraData: primeira,
        ultimaData: ultima,
        titulo: 'Data',
      );
    });
    expect(find.text('novembro de 2026'), findsOneWidget);

    await tester.tap(find.text('15'));
    await tester.pump();
    await tester.tap(find.byTooltip('Salvar'));
    await tester.pumpAndSettle();
    expect(data, DateTime(2026, 11, 15));
  });

  testWidgets('cancelar não devolve data', (tester) async {
    DateTime? data = DateTime(2000);
    await abrir(tester, (context) async {
      data = await mostrarCalendario(
        context,
        dataInicial: ultima,
        primeiraData: primeira,
        ultimaData: ultima,
        titulo: 'Data',
      );
    });
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(data, isNull);
  });

  testWidgets('período: escolhe o início e depois o fim', (tester) async {
    DateTimeRange? periodo;
    await abrir(tester, (context) async {
      periodo = await mostrarCalendarioPeriodo(
        context,
        periodoInicial: DateTimeRange(
          start: DateTime(2026, 11, 2),
          end: DateTime(2026, 11, 5),
        ),
        primeiraData: primeira,
        ultimaData: ultima,
        titulo: 'Período',
      );
    });

    await tester.tap(find.text('10'));
    await tester.pumpAndSettle();
    expect(find.text('10/11/2026'), findsNWidgets(2));

    await tester.tap(find.text('18'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Salvar'));
    await tester.pumpAndSettle();
    expect(
      periodo,
      DateTimeRange(start: DateTime(2026, 11, 10), end: DateTime(2026, 11, 18)),
    );
  });
}
