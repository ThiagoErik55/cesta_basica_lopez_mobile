import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';

/// Seta e percentual da variação, ou "—" sem base de comparação.
class VariacaoPercentual extends StatelessWidget {
  const VariacaoPercentual({
    required this.variacao,
    this.altaEhRuim = false,
    this.corNeutra = AppColors.textSecondary,
    this.semFundoClaro = false,
    this.compacto = false,
    super.key,
  });

  final double? variacao;

  /// Só a seta e o percentual (ou "—"), sem o "vs. anterior": para
  /// células de tabela (KAN-53).
  final bool compacto;
  final bool altaEhRuim;
  final Color corNeutra;
  final bool semFundoClaro;

  @override
  Widget build(BuildContext context) {
    final v = variacao;
    if (v == null) {
      return Text(
        compacto ? '—' : '— vs. período anterior',
        style: AppTextStyles.caption.copyWith(color: corNeutra),
      );
    }
    final arredondado = (v * 10).round() / 10;
    final subiu = arredondado > 0;
    final caiu = arredondado < 0;
    final bom = altaEhRuim ? caiu : subiu;
    final cor = semFundoClaro
        ? corNeutra
        : (!subiu && !caiu)
        ? corNeutra
        : (bom ? AppColors.scoreA : AppColors.statusInadimplente);
    final icone = subiu
        ? Icons.arrow_upward
        : caiu
        ? Icons.arrow_downward
        : Icons.remove;
    final texto =
        '${subiu ? '+' : ''}${arredondado.toStringAsFixed(1).replaceAll('.', ',')}%';
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icone, size: 14, color: cor),
        const SizedBox(width: 2),
        Text(texto, style: AppTextStyles.caption.copyWith(color: cor)),
        if (!compacto) ...[
          const SizedBox(width: AppSpacing.xs),
          Flexible(
            child: Text(
              'vs. anterior',
              style: AppTextStyles.caption.copyWith(color: corNeutra),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ],
    );
  }
}
