import 'package:cesta_basica_lopez_mobile/core/theme/app_colors.dart';
import 'package:cesta_basica_lopez_mobile/core/widgets/product_card.dart';
import 'package:cesta_basica_lopez_mobile/features/produto/data/produto_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final (estoque, cor, alerta) in [
    (11, null, findsNothing),
    (10, AppColors.statusAtencao, findsNothing),
    (0, AppColors.statusInadimplente, findsOneWidget),
    (-2, AppColors.statusInadimplente, findsOneWidget),
  ]) {
    testWidgets('contador com $estoque em estoque e mínimo 10', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: ProductCard(
              produto: ProdutoModel(
                id: 'p',
                codigo: 'P',
                nome: 'Produto',
                marca: 'Marca',
                categoria: 'Categoria',
                preco: 1,
                estoqueAtual: estoque,
                updatedAt: DateTime(2026),
              ),
            ),
          ),
        ),
      );

      final fundo = tester.widget<Container>(
        find
            .ancestor(
              of: find.text('$estoque'),
              matching: find.byType(Container),
            )
            .first,
      );
      expect((fundo.decoration! as BoxDecoration).color, cor);
      expect(find.byIcon(Icons.warning_rounded), alerta);
      expect(find.byIcon(Icons.image_outlined), findsOneWidget);
    });
  }
}
