import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// Opção de um [FilterChipBar]: o rótulo exibido e o valor que ela
/// representa. Valor `null` é a opção "sem filtro" (ex. "Todos").
class OpcaoFiltro<T> {
  const OpcaoFiltro(this.rotulo, this.valor);

  final String rotulo;
  final T? valor;
}

/// Linha de chips de escolha única, rolável na horizontal, para filtrar
/// listas (KAN-16). Exatamente uma opção fica selecionada por vez.
class FilterChipBar<T> extends StatelessWidget {
  const FilterChipBar({
    required this.opcoes,
    required this.selecionado,
    required this.onSelecionar,
    this.centralizado = false,
    this.margem = AppSpacing.md,
    super.key,
  });

  final List<OpcaoFiltro<T>> opcoes;
  final T? selecionado;
  final ValueChanged<T?> onSelecionar;
  final bool centralizado;
  final double margem;

  @override
  Widget build(BuildContext context) {
    final corTextoSelecionado = AppColors.textoContrastante(AppColors.primary);

    final barra = SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: margem),
      child: Row(
        children: [
          for (final opcao in opcoes) ...[
            ChoiceChip(
              label: Text(opcao.rotulo),
              selected: opcao.valor == selecionado,
              onSelected: (_) => onSelecionar(opcao.valor),
              showCheckmark: false,
              selectedColor: AppColors.primary,
              backgroundColor: AppColors.surface,
              side: const BorderSide(color: AppColors.border),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
              ),
              labelStyle: AppTextStyles.body.copyWith(
                color: opcao.valor == selecionado
                    ? corTextoSelecionado
                    : AppColors.textPrimary,
              ),
            ),
            if (!centralizado || opcao != opcoes.last)
              const SizedBox(width: AppSpacing.sm),
          ],
        ],
      ),
    );
    return centralizado ? Center(heightFactor: 1, child: barra) : barra;
  }
}
