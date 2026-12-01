import 'package:cesta_basica_lopez_mobile/core/theme/app_theme.dart';
import 'package:cesta_basica_lopez_mobile/features/produto/data/produto_model.dart';
import 'package:cesta_basica_lopez_mobile/features/produto/domain/composicao_cesta.dart';
import 'package:cesta_basica_lopez_mobile/features/produto/presentation/composicao_cesta_secao.dart';
import 'package:cesta_basica_lopez_mobile/features/produto/presentation/produto_form.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const itens = [
    ItemCesta(
      nome: 'Detergente',
      grupo: GrupoCesta.limpeza,
      quantidade: 3,
      valorUnitario: 210,
    ),
    ItemCesta(
      nome: 'Feijão',
      grupo: GrupoCesta.alimentacao,
      quantidade: 2,
      valorUnitario: 799,
    ),
  ];

  test('soma quantidades e valores em centavos', () {
    expect(quantidadeDaCesta(itens), 5);
    expect(totalDaCesta(itens), 2228);
    expect(totalDaCesta(const []), 0);
  });

  testWidgets('separa por grupo, com subtotais e total', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: ComposicaoCestaSecao(itens: itens),
          ),
        ),
      ),
    );
    expect(find.text('5 itens'), findsOneWidget);
    expect(find.text('2x'), findsOneWidget);
    expect(find.text('R\$ 7,99 cada'), findsOneWidget);
    // Total da linha e subtotal do grupo, que só tem um item.
    expect(find.text('R\$ 15,98'), findsNWidgets(2));
    expect(find.text('R\$ 6,30'), findsNWidgets(2));
    expect(find.text('R\$ 22,28'), findsOneWidget);

    double y(String texto) => tester.getTopLeft(find.text(texto)).dy;
    expect(y('Alimentação'), lessThan(y('Feijão')));
    expect(y('Feijão'), lessThan(y('Limpeza')));
    expect(y('Limpeza'), lessThan(y('Detergente')));
  });

  testWidgets('grupo sem itens não aparece', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: ComposicaoCestaSecao(itens: [itens.first])),
      ),
    );
    expect(find.text('Limpeza'), findsOneWidget);
    expect(find.text('Alimentação'), findsNothing);
  });

  testWidgets('cabe no formulário em tela pequena, com erros', (tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(320, 568);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: ProdutoForm(
              inicial: ProdutoModel(
                id: 'c',
                codigo: 'C',
                nome: '',
                marca: '',
                categoria: '',
                preco: 0,
                updatedAt: DateTime(2026),
              ),
              textoBotao: 'Salvar',
              salvando: false,
              onSalvar: (_) {},
              complemento: const ComposicaoCestaSecao(itens: itens),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    await tester.dragUntilVisible(
      find.text('Total da cesta'),
      find.byType(CustomScrollView),
      const Offset(0, -200),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Total da cesta'), findsOneWidget);
  });
}
