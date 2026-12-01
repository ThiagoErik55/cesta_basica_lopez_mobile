import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/dia.dart';

/// Dia exibido no financeiro (despesas e saldo do dia). Começa em hoje e
/// é compartilhado entre as telas: trocar o dia em uma vale na outra.
final diaFinanceiroProvider = NotifierProvider<DiaFinanceiroNotifier, DateTime>(
  DiaFinanceiroNotifier.new,
);

class DiaFinanceiroNotifier extends Notifier<DateTime> {
  @override
  DateTime build() => inicioDoDia(DateTime.now());

  void selecionar(DateTime dia) => state = inicioDoDia(dia);

  void hoje() => state = inicioDoDia(DateTime.now());
}