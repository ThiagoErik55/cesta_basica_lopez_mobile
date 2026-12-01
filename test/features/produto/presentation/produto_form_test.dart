import 'package:cesta_basica_lopez_mobile/core/theme/app_theme.dart';
import 'package:cesta_basica_lopez_mobile/features/produto/data/produto_model.dart';
import 'package:cesta_basica_lopez_mobile/features/produto/domain/dados_cadastrais_produto.dart';
import 'package:cesta_basica_lopez_mobile/features/produto/presentation/produto_form.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final produto = ProdutoModel(
    id: 'p',
    codigo: 'P001',
    nome: 'Cesta Básica Grande com nome bem comprido',
    marca: 'Marca',
    categoria: 'Cestas',
    preco: 220,
    custoAtual: 160,
    updatedAt: DateTime(2026),
  );

  Future<void> abrir(
    WidgetTester tester, {
    required Size tela,
    ProdutoModel? inicial,
    ValueChanged<DadosCadastraisProduto>? onSalvar,
    double teclado = 0,
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = tela
      ..viewInsets = FakeViewPadding(bottom: teclado);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: ProdutoForm(
              inicial: inicial,
              textoBotao: 'Salvar',
              salvando: false,
              onSalvar: onSalvar ?? (_) {},
            ),
          ),
        ),
      ),
    );
  }

  for (final (tela, teclado) in [
    (const Size(412, 915), 0.0),
    (const Size(320, 568), 0.0),
    (const Size(412, 915), 350.0),
  ]) {
    testWidgets('botão no rodapé em $tela com teclado de $teclado', (
      tester,
    ) async {
      await abrir(tester, tela: tela, inicial: produto, teclado: teclado);
      expect(tester.takeException(), isNull);
      expect(
        tester.getBottomLeft(find.byType(ElevatedButton)).dy,
        tela.height - teclado - 16,
      );
    });
  }

  testWidgets('salva os dados editados', (tester) async {
    DadosCadastraisProduto? dados;
    await abrir(
      tester,
      tela: const Size(412, 915),
      inicial: produto,
      onSalvar: (d) => dados = d,
    );
    await tester.enterText(find.byType(TextField).first, 'Arroz');
    await tester.tap(find.text('Salvar'));
    expect(dados?.nome, 'Arroz');
    expect(dados?.preco, 220);
    expect(dados?.custoAtual, 160);
    expect(dados?.estoqueMinimo, 10);
  });

  testWidgets('formulário vazio mostra os erros e não salva', (tester) async {
    var salvou = false;
    await abrir(
      tester,
      tela: const Size(320, 568),
      onSalvar: (_) => salvou = true,
    );
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(salvou, isFalse);
    for (final erro in [
      'Informe o nome.',
      'Informe a marca.',
      'Informe a categoria.',
      'Informe o preço.',
    ]) {
      expect(find.text(erro, skipOffstage: false), findsOneWidget);
    }
  });
}
