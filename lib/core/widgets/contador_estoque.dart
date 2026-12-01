import 'package:flutter/material.dart';

import '../../features/estoque/domain/controle_estoque.dart';
import '../../features/produto/data/produto_model.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// Saldo do produto, com a cor da situação do estoque (KAN-41).
class ContadorEstoque extends StatelessWidget {
  const ContadorEstoque(this.produto, {super.key});

  final ProdutoModel produto;

  @override
  Widget build(BuildContext context) {
    final saldo = produto.estoqueAtual;
    final situacao = situacaoDoEstoque(
      estoqueAtual: saldo,
      estoqueMinimo: produto.estoqueMinimo,
    );
    final (fundo, descricao) = switch (situacao) {
      SituacaoEstoque.normal => (null, 'estoque normal'),
      SituacaoEstoque.baixo => (AppColors.statusAtencao, 'estoque baixo'),
      SituacaoEstoque.semEstoque => (
        AppColors.statusInadimplente,
        estoqueNegativo(saldo) ? 'estoque negativo' : 'sem estoque',
      ),
    };
    final cor = fundo == null
        ? AppColors.textPrimary
        : AppColors.textoContrastante(fundo);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: fundo,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.xs,
        children: [
          if (situacao == SituacaoEstoque.semEstoque)
            Icon(Icons.warning_rounded, size: AppSpacing.md, color: cor),
          Text(
            '$saldo',
            semanticsLabel: 'Saldo $saldo, $descricao',
            style: AppTextStyles.money.copyWith(color: cor),
          ),
        ],
      ),
    );
  }
}
