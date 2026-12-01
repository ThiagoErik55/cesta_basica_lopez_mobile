import 'package:material_ui/material_ui.dart';
 
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
 
enum ClienteFiltro { bonsPagadores, atencao, inadimplentes }
 
class ClienteFiltroChips extends StatelessWidget {
  const ClienteFiltroChips({
    super.key,
    required this.selecionado,
    required this.onChanged,
  });
 
  final ClienteFiltro? selecionado;
  final ValueChanged<ClienteFiltro?> onChanged;
 
  @override
  Widget build(BuildContext context) {
    final chips = <_ChipDados>[
      _ChipDados(
        filtro: ClienteFiltro.bonsPagadores,
        rotulo: 'Bons Pagadores',
        icone: Icons.check_circle_outline,
        fundo: AppColors.statusEmDia,
        frente: AppColors.textoContrastante(AppColors.statusEmDia),
      ),
      _ChipDados(
        filtro: ClienteFiltro.atencao,
        rotulo: 'Atenção',
        icone: Icons.warning_amber_rounded,
        fundo: AppColors.statusAtencao,
        frente: AppColors.textoContrastante(AppColors.statusAtencao),
      ),
      _ChipDados(
        filtro: ClienteFiltro.inadimplentes,
        rotulo: 'Inadimplentes',
        icone: Icons.block,
        fundo: AppColors.statusInadimplente.withValues(alpha: 0.12),
        frente: AppColors.statusInadimplente,
      ),
    ];
 
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        itemCount: chips.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (_, i) {
          final c = chips[i];
          final ativo = c.filtro == selecionado;
          return Material(
            color: c.fundo,
            shape: StadiumBorder(
              side: ativo
                  ? BorderSide(color: c.frente, width: 2)
                  : BorderSide.none,
            ),
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: () => onChanged(ativo ? null : c.filtro),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(c.icone, size: 18, color: c.frente),
                    const SizedBox(width: AppSpacing.sm - 2),
                    Text(
                      c.rotulo,
                      style: AppTextStyles.button.copyWith(
                        fontSize: 14,
                        color: c.frente,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
 
class _ChipDados {
  const _ChipDados({
    required this.filtro,
    required this.rotulo,
    required this.icone,
    required this.fundo,
    required this.frente,
  });
 
  final ClienteFiltro filtro;
  final String rotulo;
  final IconData icone;
  final Color fundo;
  final Color frente;
}
 