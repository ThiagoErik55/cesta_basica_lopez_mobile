import 'package:cesta_basica_lopez_mobile/features/financeiro/domain/agregacao_financeira.dart';
import 'package:cesta_basica_lopez_mobile/features/financeiro/presentation/grafico_evolucao.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

List<PontoDia> _serie(int dias, Map<int, TotaisFinanceiros> movimentos) => [
  for (var i = 0; i < dias; i++)
    PontoDia(
      DateTime(2026, 11, 1 + i),
      movimentos[i] ?? TotaisFinanceiros.zero,
    ),
];

Future<void> _montar(WidgetTester tester, List<PontoDia> serie) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: ListView(children: [GraficoEvolucao(serie: serie)]),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  const venda = TotaisFinanceiros(faturamento: 20000, custo: 5000, vendas: 1);
  const despesa = TotaisFinanceiros(despesas: 3000, quantidadeDespesas: 1);

  testWidgets('cada medida começa no último dia com valor', (tester) async {
    await _montar(tester, _serie(7, {0: venda, 2: despesa}));
    expect(find.text('01/11/2026'), findsOneWidget);
    expect(find.text('R\$ 200,00'), findsOneWidget);

    await tester.tap(find.text('Despesas'));
    await tester.pumpAndSettle();
    expect(find.text('03/11/2026'), findsOneWidget);
    expect(find.text('R\$ 30,00'), findsOneWidget);

    await tester.tap(find.text('Lucro líquido'));
    await tester.pumpAndSettle();
    expect(find.text('−R\$ 30,00'), findsOneWidget);
  });

  testWidgets('tocar e arrastar troca o dia', (tester) async {
    await _montar(tester, _serie(7, {0: venda, 2: despesa}));
    final area = tester.getRect(
      find.descendant(
        of: find.byType(GraficoEvolucao),
        matching: find.byWidgetPredicate(
          (w) => w is GestureDetector && w.onHorizontalDragUpdate != null,
        ),
      ),
    );

    await tester.tapAt(area.centerRight - const Offset(5, 0));
    await tester.pumpAndSettle();
    expect(find.text('07/11/2026'), findsOneWidget);
    expect(find.text('R\$ 0,00'), findsOneWidget);

    await tester.tapAt(area.centerLeft + const Offset(5, 0));
    await tester.pumpAndSettle();
    expect(find.text('01/11/2026'), findsOneWidget);
    expect(find.text('R\$ 200,00'), findsOneWidget);

    await tester.dragFrom(
      area.centerLeft + const Offset(5, 0),
      Offset(area.width, 0),
    );
    await tester.pumpAndSettle();
    expect(find.text('07/11/2026'), findsOneWidget);
  });

  for (final dias in [1, 31, 92]) {
    testWidgets('desenha $dias dias, com faturamento negativo', (tester) async {
      await _montar(
        tester,
        _serie(dias, {
          0: const TotaisFinanceiros(
            faturamento: -1000,
            despesas: 500,
            vendas: 1,
            quantidadeDespesas: 1,
          ),
        }),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('01/11/2026'), findsOneWidget);
    });
  }

  testWidgets('anima ao aparecer depois de um único salto na rolagem', (
    tester,
  ) async {
    final rolagem = ScrollController();
    addTearDown(rolagem.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(
            controller: rolagem,
            children: [
              const SizedBox(height: 650),
              GraficoEvolucao(serie: _serie(7, {0: venda})),
              const SizedBox(height: 600),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(GraficoEvolucao, skipOffstage: false), findsOneWidget);
    expect(tester.hasRunningAnimations, isFalse);

    rolagem.jumpTo(500);
    await tester.pump();
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpAndSettle();
  });

  testWidgets('período sem movimento mostra o aviso', (tester) async {
    await _montar(tester, _serie(7, {}));
    expect(tester.takeException(), isNull);
    expect(find.text('Nenhum valor neste período'), findsOneWidget);
  });
}
