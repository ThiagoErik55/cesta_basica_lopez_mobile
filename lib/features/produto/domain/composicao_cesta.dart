enum GrupoCesta {
  alimentacao('Alimentação'),
  limpeza('Limpeza');

  const GrupoCesta(this.rotulo);

  final String rotulo;
}

/// Item da composição padrão de uma cesta, com o valor em centavos.
class ItemCesta {
  const ItemCesta({
    required this.nome,
    required this.grupo,
    required this.quantidade,
    required this.valorUnitario,
  });

  final String nome;
  final GrupoCesta grupo;
  final int quantidade;
  final int valorUnitario;

  int get total => quantidade * valorUnitario;
}

int totalDaCesta(Iterable<ItemCesta> itens) =>
    itens.fold(0, (soma, item) => soma + item.total);

/// Soma das quantidades: 2 pacotes de feijão contam como 2 itens.
int quantidadeDaCesta(Iterable<ItemCesta> itens) =>
    itens.fold(0, (soma, item) => soma + item.quantidade);
