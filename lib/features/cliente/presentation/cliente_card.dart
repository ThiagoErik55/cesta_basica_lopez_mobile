import 'package:material_ui/material_ui.dart';
 
import '../../../../core/domain/enums.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
 
class ClienteCard extends StatelessWidget {
  const ClienteCard({
    super.key,
    required this.nome,
    required this.endereco,
    required this.statusTexto,
    required this.statusIcone,
    required this.statusCor,
    this.score,
    this.bloqueado = false,
    this.onTap,
  });
 
  final String nome;
  final String endereco;

  final String statusTexto;
  final IconData statusIcone;
  final Color statusCor;
 
  final ScoreCliente? score;
 
  final bool bloqueado;
 
  final VoidCallback? onTap;
 
  @override
  Widget build(BuildContext context) {
    final raio = BorderRadius.circular(AppSpacing.radiusLg);
 
    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: raio,
          boxShadow: [
            BoxShadow(
              color: AppColors.textPrimary.withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: InkWell(
          borderRadius: raio,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                _Avatar(nome: nome, score: score, bloqueado: bloqueado),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        nome,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.cardTitle.copyWith(
                          fontWeight: FontWeight.w700,
                          decoration: bloqueado
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        endereco,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption,
                      ),
                      const SizedBox(height: AppSpacing.xs + 2),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(statusIcone, size: 14, color: statusCor),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(
                              statusTexto,
                              style: AppTextStyles.caption.copyWith(
                                fontWeight: FontWeight.w600,
                                color: statusCor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _BadgeScore(score: score),
                    const SizedBox(height: AppSpacing.sm),
                    const Icon(
                      Icons.chevron_right,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
 
class _Avatar extends StatelessWidget {
  const _Avatar({
    required this.nome,
    required this.score,
    required this.bloqueado,
  });
 
  final String nome;
  final ScoreCliente? score;
  final bool bloqueado;
 
  @override
  Widget build(BuildContext context) {
    final base = score == null ? AppColors.border : AppColors.corDoScore(score!);
    final fundo = score == null
        ? AppColors.border.withValues(alpha: 0.7)
        : base.withValues(alpha: 0.25);
    final inicial = nome.trim().isEmpty ? '?' : nome.trim()[0].toUpperCase();
 
    return Container(
      width: 52,
      height: 52,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: fundo, shape: BoxShape.circle),
      child: Text(
        inicial,
        style: AppTextStyles.sectionTitle.copyWith(
          fontSize: 20,
          color: bloqueado ? AppColors.scoreD : AppColors.textPrimary,
        ),
      ),
    );
  }
}
 
class _BadgeScore extends StatelessWidget {
  const _BadgeScore({required this.score});
 
  final ScoreCliente? score;
 
  @override
  Widget build(BuildContext context) {
    final String rotulo;
    final Color fundo;
    final Color frente;
 
    if (score == null) {
      rotulo = 'NOVO';
      fundo = AppColors.border.withValues(alpha: 0.7);
      frente = AppColors.textPrimary;
    } else if (score == ScoreCliente.d) {
   
      rotulo = 'SCORE D';
      fundo = AppColors.scoreD.withValues(alpha: 0.12);
      frente = AppColors.scoreD;
    } else {
      rotulo = 'SCORE ${score!.name.toUpperCase()}';
      fundo = AppColors.corDoScore(score!);
      frente = AppColors.textoContrastante(fundo);
    }
 
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm + 2,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: fundo,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: frente, shape: BoxShape.circle),
          ),
          const SizedBox(width: AppSpacing.xs + 1),
          Text(rotulo, style: AppTextStyles.badge.copyWith(color: frente)),
        ],
      ),
    );
  }
}
 