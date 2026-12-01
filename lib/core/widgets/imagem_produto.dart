import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/produto/data/produto_model.dart';
import '../providers/imagem_produto_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Foto do produto ou um ícone, se não houver foto. Sem [lado], ocupa o
/// espaço disponível.
class ImagemProduto extends ConsumerWidget {
  const ImagemProduto({
    required this.produto,
    this.lado,
    this.raio = AppSpacing.radiusSm,
    super.key,
  });

  final ProdutoModel? produto;
  final double? lado;
  final double raio;

  static const _semImagem = Icon(
    Icons.image_outlined,
    color: AppColors.textSecondary,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = produto;
    final imagem = p == null ? null : ref.watch(imagemProdutoProvider)(p);
    return Container(
      width: lado,
      height: lado,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(raio),
        border: Border.all(color: AppColors.border),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: imagem == null
                ? _semImagem
                : Image(
                    image: imagem,
                    fit: BoxFit.cover,
                    excludeFromSemantics: true,
                    errorBuilder: (_, _, _) => _semImagem,
                  ),
          ),
        ],
      ),
    );
  }
}
