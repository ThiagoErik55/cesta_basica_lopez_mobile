import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatadores.dart';
import '../domain/agregacao_financeira.dart';
import 'variacao_percentual.dart';

class GraficoFaturamentoDespesas extends StatelessWidget {
  const GraficoFaturamentoDespesas({required this.comparacao, super.key});

  final ComparacaoPeriodo comparacao;

  @override
  Widget build(BuildContext context) {
    final t = comparacao.atual;
    final maximo = math.max(t.faturamento, t.despesas);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          spacing: AppSpacing.md,
          children: [
            _Barra(
              rotulo: 'FATURAMENTO',
              valor: t.faturamento,
              maximo: maximo,
              cor: AppColors.primary,
              variacao: comparacao.variacaoFaturamento,
            ),
            _Barra(
              rotulo: 'DESPESAS',
              valor: t.despesas,
              maximo: maximo,
              cor: AppColors.primaryDark,
              variacao: comparacao.variacaoDespesas,
              altaEhRuim: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _Barra extends StatelessWidget {
  const _Barra({
    required this.rotulo,
    required this.valor,
    required this.maximo,
    required this.cor,
    required this.variacao,
    this.altaEhRuim = false,
  });

  final String rotulo;
  final int valor;
  final int maximo;
  final Color cor;
  final double? variacao;
  final bool altaEhRuim;

  @override
  Widget build(BuildContext context) {
    // Trocas podem deixar o faturamento negativo.
    final proporcao = maximo <= 0 ? 0.0 : math.max(valor, 0) / maximo;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.xs,
      children: [
        Row(
          spacing: AppSpacing.sm,
          children: [
            Expanded(
              child: Text(
                rotulo,
                style: AppTextStyles.badge.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            Text(formatarCentavos(valor), style: AppTextStyles.money),
          ],
        ),
        SizedBox(
          width: double.infinity,
          height: AppSpacing.md,
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: proporcao,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: cor,
                borderRadius: const BorderRadius.horizontal(
                  right: Radius.circular(AppSpacing.xs),
                ),
              ),
            ),
          ),
        ),
        VariacaoPercentual(variacao: variacao, altaEhRuim: altaEhRuim),
      ],
    );
  }
}
