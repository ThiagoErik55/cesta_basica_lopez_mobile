/// Texto em minúsculas e sem acentos, para buscas que não diferenciam
/// maiúsculas nem acentuação.
const _acentos = {
  'á': 'a',
  'à': 'a',
  'â': 'a',
  'ã': 'a',
  'ä': 'a',
  'é': 'e',
  'è': 'e',
  'ê': 'e',
  'ë': 'e',
  'í': 'i',
  'ì': 'i',
  'î': 'i',
  'ï': 'i',
  'ó': 'o',
  'ò': 'o',
  'ô': 'o',
  'õ': 'o',
  'ö': 'o',
  'ú': 'u',
  'ù': 'u',
  'û': 'u',
  'ü': 'u',
  'ç': 'c',
  'ñ': 'n',
};

/// Duas iniciais: a do primeiro e a do último nome. Com um nome só, usa as
/// duas primeiras letras.
String iniciaisDoNome(String nome) {
  final partes = nome.trim().split(RegExp(r'\s+'));
  final primeiro = partes.first;
  if (primeiro.isEmpty) return '?';
  final iniciais = partes.length == 1
      ? primeiro.substring(0, primeiro.length < 2 ? 1 : 2)
      : primeiro[0] + partes.last[0];
  return iniciais.toUpperCase();
}

String normalizarBusca(String texto) {
  final b = StringBuffer();
  for (final c in texto.toLowerCase().split('')) {
    b.write(_acentos[c] ?? c);
  }
  return b.toString();
}
