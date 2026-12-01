import 'package:flutter/material.dart';

import '../../features/produto/data/produto_model.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'contador_estoque.dart';
import 'imagem_produto.dart';

/// Card de produto usado nas telas de produtos e de estoque.
class ProductCard extends StatelessWidget {
  const ProductCard({
    required this.produto,
    this.onTap,
    this.detalhes = const [],
    super.key,
  });

  final ProdutoModel produto;
  final VoidCallback? onTap;

  /// Linhas extras abaixo da marca (categoria, preço, custo...).
  final List<Widget> detalhes;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              ImagemProduto(produto: produto, lado: AppSpacing.xl * 2),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(produto.nome, style: AppTextStyles.cardTitle),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '${produto.marca} · ${produto.codigo}',
                      style: AppTextStyles.cardSubtitle,
                    ),
                    ...detalhes,
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              ContadorEstoque(produto),
            ],
          ),
        ),
      ),
    );
  }
}
