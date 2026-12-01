import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatadores.dart';
import '../domain/agregacao_financeira.dart';
import 'painel_providers.dart';
import 'variacao_percentual.dart';

export 'variacao_percentual.dart';

/// Cartões do topo do painel (KAN-52).
class PainelIndicadores extends StatelessWidget {
  const PainelIndicadores({
    required this.painel,
    required this.recebiveis,
    super.key,
  });

  final PainelFinanceiro painel;

  /// `null` enquanto as promissórias não carregaram (ou se falharam).
  final PosicaoRecebiveis? recebiveis;

  @override
  Widget build(BuildContext context) {
    final t = painel.totais;
    final c = painel.comparacao;
    final recebido = painel.recebidoCompleto
        ? formatarCentavos(t.recebido)
        : '—';
    final linhas = <List<Widget>>[
      [
        CartaoIndicador(
          rotulo: 'FATURAMENTO',
          valor: formatarCentavos(t.faturamento),
          comparar: true,
          variacao: c.variacaoFaturamento,
        ),
        CartaoIndicador(
          rotulo: 'CUSTO DOS PRODUTOS',
          valor: formatarCentavos(t.custo),
        ),
      ],
      [
        CartaoIndicador(
          rotulo: 'LUCRO BRUTO',
          valor: formatarCentavos(t.lucroBruto),
        ),
        CartaoIndicador(
          rotulo: 'DESPESAS',
          valor: formatarCentavos(t.despesas),
          comparar: true,
          variacao: c.variacaoDespesas,
          altaEhRuim: true,
        ),
      ],
      [
        CartaoIndicador(
          rotulo: 'LUCRO LÍQUIDO',
          valor: formatarCentavos(t.lucroLiquido),
          comparar: true,
          variacao: c.variacaoLucroLiquido,
          destaque: true,
        ),
        CartaoIndicador(
          rotulo: 'VENDAS',
          valor: '${t.vendas}',
          detalhe: t.unidades == 1 ? '1 item' : '${t.unidades} itens',
        ),
      ],
      [
        CartaoIndicador(
          rotulo: 'TICKET MÉDIO',
          valor: formatarCentavos(t.ticketMedio),
        ),
        CartaoIndicador(
          rotulo: 'RECEBIDO NO PERÍODO',
          valor: recebido,
          detalhe: 'À vista e parcelas, fora do lucro',
        ),
      ],
      [
        CartaoIndicador(
          rotulo: 'A RECEBER',
          valor: recebiveis == null
              ? '—'
              : formatarCentavos(recebiveis!.aReceber),
          detalhe: 'Em aberto hoje',
        ),
        CartaoIndicador(
          rotulo: 'EM ATRASO',
          valor: recebiveis == null
              ? '—'
              : formatarCentavos(recebiveis!.emAtraso),
          detalhe: 'Vencido hoje',
          cor: (recebiveis?.emAtraso ?? 0) > 0
              ? AppColors.statusInadimplente
              : null,
        ),
      ],
    ];

    return Column(
      children: [
        for (final (i, linha) in linhas.indexed) ...[
          if (i > 0) const SizedBox(height: AppSpacing.sm),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: linha[0]),
                const SizedBox(width: AppSpacing.sm),
                Expanded(child: linha[1]),
              ],
            ),
          ),
        ],
        if (t.itensSemCusto > 0) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            t.itensSemCusto == 1
                ? '1 item vendido está sem custo cadastrado: o lucro '
                      'aparece maior que o real.'
                : '${t.itensSemCusto} itens vendidos estão sem custo '
                      'cadastrado: o lucro aparece maior que o real.',
            style: AppTextStyles.caption.copyWith(
              color: AppColors.statusAtencao,
            ),
          ),
        ],
      ],
    );
  }
}

/// Um indicador do painel. Com [variacao], mostra a comparação com o
/// período anterior; [altaEhRuim] inverte as cores (despesas).
class CartaoIndicador extends StatelessWidget {
  const CartaoIndicador({
    required this.rotulo,
    required this.valor,
    this.detalhe,
    this.variacao,
    this.comparar = false,
    this.altaEhRuim = false,
    this.destaque = false,
    this.grande = false,
    this.recuo = 0,
    this.cor,
    super.key,
  });

  final String rotulo;
  final String valor;
  final String? detalhe;

  /// Variação percentual; `null` com [comparar] mostra "—".
  final double? variacao;

  /// Mostra a linha de comparação com o período anterior.
  final bool comparar;
  final bool altaEhRuim;
  final bool destaque;
  final bool grande;
  final double recuo;
  final Color? cor;

  @override
  Widget build(BuildContext context) {
    final fundo = destaque ? AppColors.primaryDark : AppColors.surface;
    final texto = destaque
        ? AppColors.textoContrastante(fundo)
        : (cor ?? AppColors.textPrimary);
    final secundario = destaque
        ? AppColors.textoContrastante(fundo)
        : AppColors.textSecondary;

    return Semantics(
      container: true,
      label: '$rotulo: $valor',
      child: Card(
        color: fundo,
        child: Padding(
          padding:
              const EdgeInsets.all(AppSpacing.md) +
              EdgeInsets.only(left: recuo),
          child: Column(
            mainAxisAlignment: grande
                ? MainAxisAlignment.center
                : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                rotulo,
                style: AppTextStyles.badge.copyWith(color: secundario),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppSpacing.sm),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  valor,
                  style:
                      (grande ? AppTextStyles.moneyLarge : AppTextStyles.money)
                          .copyWith(color: texto),
                ),
              ),
              if (detalhe != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  detalhe!,
                  style: AppTextStyles.caption.copyWith(color: secundario),
                ),
              ],
              if (comparar) ...[
                const SizedBox(height: AppSpacing.xs),
                VariacaoPercentual(
                  variacao: variacao,
                  altaEhRuim: altaEhRuim,
                  corNeutra: secundario,
                  semFundoClaro: destaque,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
