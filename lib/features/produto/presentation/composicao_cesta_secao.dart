import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatadores.dart';
import '../domain/composicao_cesta.dart';

class ComposicaoCestaSecao extends StatelessWidget {
  const ComposicaoCestaSecao({required this.itens, super.key});

  final List<ItemCesta> itens;

  @override
  Widget build(BuildContext context) {
    const destaque = AppColors.primaryDark;
    final textoDestaque = AppColors.textoContrastante(destaque);
    final quantidade = quantidadeDaCesta(itens);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        Row(
          spacing: AppSpacing.sm,
          children: [
            const Expanded(
              child: Text('Itens da cesta', style: AppTextStyles.sectionTitle),
            ),
            Text(
              quantidade == 1 ? '1 item' : '$quantidade itens',
              style: AppTextStyles.cardSubtitle,
            ),
          ],
        ),
        for (final grupo in GrupoCesta.values)
          if (itens.any((i) => i.grupo == grupo))
            _CardGrupo(
              grupo: grupo,
              itens: [
                for (final i in itens)
                  if (i.grupo == grupo) i,
              ],
            ),
        Card(
          color: destaque,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              spacing: AppSpacing.sm,
              children: [
                Expanded(
                  child: Text(
                    'Total da cesta',
                    style: AppTextStyles.body.copyWith(color: textoDestaque),
                  ),
                ),
                Text(
                  formatarCentavos(totalDaCesta(itens)),
                  style: AppTextStyles.screenTitle.copyWith(
                    color: textoDestaque,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CardGrupo extends StatelessWidget {
  const _CardGrupo({required this.grupo, required this.itens});

  final GrupoCesta grupo;
  final List<ItemCesta> itens;

  @override
  Widget build(BuildContext context) {
    final texto = AppColors.textoContrastante(AppColors.primary);
    final icone = switch (grupo) {
      GrupoCesta.alimentacao => Icons.restaurant,
      GrupoCesta.limpeza => Icons.cleaning_services,
    };

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            color: AppColors.primary,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              spacing: AppSpacing.sm,
              children: [
                Icon(icone, color: texto),
                Expanded(
                  child: Text(
                    grupo.rotulo,
                    style: AppTextStyles.cardTitle.copyWith(color: texto),
                  ),
                ),
                Text(
                  formatarCentavos(totalDaCesta(itens)),
                  style: AppTextStyles.money.copyWith(color: texto),
                ),
              ],
            ),
          ),
          for (final (i, item) in itens.indexed) ...[
            if (i > 0) const Divider(height: 1, color: AppColors.border),
            _LinhaItem(item),
          ],
        ],
      ),
    );
  }
}

class _LinhaItem extends StatelessWidget {
  const _LinhaItem(this.item);

  final ItemCesta item;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        spacing: AppSpacing.sm,
        children: [
          SizedBox(
            width: AppSpacing.xl,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text('${item.quantidade}x', style: AppTextStyles.money),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.nome, style: AppTextStyles.body),
                Text(
                  '${formatarCentavos(item.valorUnitario)} cada',
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
          Text(formatarCentavos(item.total), style: AppTextStyles.money),
        ],
      ),
    );
  }
}
