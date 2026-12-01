import 'package:flutter/material.dart';

import '../theme/app_text_styles.dart';

/// Cabeçalho de seção: título à esquerda e ação opcional à direita.
class SectionHeader extends StatelessWidget {
  const SectionHeader({required this.titulo, this.acao, super.key});

  final String titulo;
  final Widget? acao;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(titulo, style: AppTextStyles.sectionTitle),
        ?acao,
      ],
    );
  }
}
