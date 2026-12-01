import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/produto/data/produto_model.dart';

/// Imagem de cada produto. Devolve `null` enquanto o projeto não tem
/// armazenamento de fotos (ADR 001).
final imagemProdutoProvider =
    Provider<ImageProvider? Function(ProdutoModel produto)>(
      (ref) =>
          (_) => null,
    );
