import 'package:cesta_basica_lopez_mobile/core/utils/texto.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final (nome, iniciais) in [
    ('Bruno', 'BR'),
    ('Bruno Lima', 'BL'),
    ('Maria da Silva', 'MS'),
    ('  ângela   souza ', 'ÂS'),
    ('J', 'J'),
    ('', '?'),
    ('   ', '?'),
  ]) {
    test('iniciais de "$nome"', () => expect(iniciaisDoNome(nome), iniciais));
  }
}
