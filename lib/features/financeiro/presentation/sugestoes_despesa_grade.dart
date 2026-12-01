import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../domain/formulario_despesa.dart';

const _icones = {
  'Combustível': Icons.local_gas_station,
  'Alimentação': Icons.restaurant,
  'Manutenção do veículo': Icons.build,
  'Pedágio': Icons.toll,
};

class SugestoesDespesaGrade extends StatelessWidget {
  const SugestoesDespesaGrade({required this.onEscolher, super.key});

  final ValueChanged<String> onEscolher;

  static const _colunas = 2;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: AppSpacing.sm,
      children: [
        for (var i = 0; i < sugestoesDespesa.length; i += _colunas)
          IntrinsicHeight(
            child: Row(
              spacing: AppSpacing.sm,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var j = i; j < i + _colunas; j++)
                  Expanded(
                    child: j < sugestoesDespesa.length
                        ? _CardSugestao(
                            texto: sugestoesDespesa[j],
                            onTap: () => onEscolher(sugestoesDespesa[j]),
                          )
                        : const SizedBox.shrink(),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _CardSugestao extends StatelessWidget {
  const _CardSugestao({required this.texto, required this.onTap});

  final String texto;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const fundo = AppColors.primaryLight;
    return Semantics(
      button: true,
      child: Material(
        color: fundo,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            children: [
              Container(
                constraints: const BoxConstraints(minHeight: AppSpacing.xl * 2),
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.sm,
                  AppSpacing.xl + AppSpacing.xs,
                  AppSpacing.sm,
                ),
                child: Text(
                  texto,
                  style: AppTextStyles.button.copyWith(
                    color: AppColors.textoContrastante(fundo),
                  ),
                ),
              ),
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.xs + 2),
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(AppSpacing.radiusSm),
                    ),
                  ),
                  child: Icon(
                    _icones[texto] ?? Icons.receipt_long,
                    size: AppSpacing.md,
                    color: AppColors.textoContrastante(AppColors.primary),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
