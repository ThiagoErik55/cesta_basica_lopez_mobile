import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/composicao_cesta.dart';

/// Itens da cesta pelo id do produto. Fica vazio até a equipe definir como
/// a composição é gravada e se a venda baixa o estoque de cada item.
final composicaoCestaProvider = Provider.family<List<ItemCesta>, String>(
  (ref, produtoId) => const [],
);
