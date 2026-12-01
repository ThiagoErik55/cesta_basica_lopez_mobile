import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatadores.dart';
import '../../../core/widgets/calendario.dart';
import '../domain/dia.dart';
import 'dia_financeiro_provider.dart';

/// A data só aparece quando o dia escolhido não é hoje.
class SeletorDia extends ConsumerWidget {
  const SeletorDia({super.key});

  Future<void> _escolher(BuildContext context, WidgetRef ref) async {
    final hoje = inicioDoDia(DateTime.now());
    final escolhido = await mostrarCalendario(
      context,
      dataInicial: ref.read(diaFinanceiroProvider),
      primeiraData: DateTime(hoje.year - 1, hoje.month, hoje.day),
      ultimaData: hoje,
      titulo: 'Escolha o dia',
    );
    if (escolhido != null) {
      ref.read(diaFinanceiroProvider.notifier).selecionar(escolhido);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dia = ref.watch(diaFinanceiroProvider);
    final ehHoje = mesmoDia(dia, DateTime.now());

    return Row(
      children: [
        IconButton(
          tooltip: 'Escolher dia',
          color: AppColors.primaryDark,
          icon: const Icon(Icons.calendar_month),
          onPressed: () => _escolher(context, ref),
        ),
        if (!ehHoje) ...[
          Text(formatarData(dia), style: AppTextStyles.cardTitle),
          TextButton(
            onPressed: ref.read(diaFinanceiroProvider.notifier).hoje,
            child: const Text('Hoje'),
          ),
        ],
      ],
    );
  }
}
