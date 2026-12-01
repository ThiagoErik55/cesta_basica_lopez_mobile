import 'package:flutter/material.dart';

import '../../../core/navigation/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/connection_badge.dart';
import '../../../core/widgets/section_header.dart';
import '../../auth/presentation/logout_button.dart';
import 'saldo_dia_secao.dart';
import 'seletor_dia.dart';

/// Aba financeira (RF27, RF29): saldo do dia do vendedor (KAN-51) e
/// acesso ao painel (KAN-52), ao relatório semanal por linha (KAN-53),
/// às despesas (KAN-50) e ao controle de promissórias (KAN-34).
class FinanceiroScreen extends StatelessWidget {
  const FinanceiroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Financeiro'),
        actions: const [
          LogoutButton(),
          Padding(
            padding: EdgeInsets.only(right: AppSpacing.md),
            child: Center(child: ConnectionBadge()),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: const [
          SeletorDia(),
          SizedBox(height: AppSpacing.sm),
          SaldoDiaSecao(),
          SizedBox(height: AppSpacing.lg),
          SectionHeader(titulo: 'Controles'),
          SizedBox(height: AppSpacing.sm),
          _CardAtalho(
            icone: Icons.insights_outlined,
            titulo: 'Painel financeiro',
            rota: AppRoutes.painelFinanceiro,
          ),
          SizedBox(height: AppSpacing.sm),
          _CardAtalho(
            icone: Icons.stacked_bar_chart_outlined,
            titulo: 'Relatório semanal',
            rota: AppRoutes.relatorioSemanal,
          ),
          SizedBox(height: AppSpacing.sm),
          _CardAtalho(
            icone: Icons.local_gas_station_outlined,
            titulo: 'Despesas',
            rota: AppRoutes.despesas,
          ),
          SizedBox(height: AppSpacing.sm),
          _CardAtalho(
            icone: Icons.receipt_long_outlined,
            titulo: 'Promissórias',
            rota: AppRoutes.promissorias,
          ),
          SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }
}

class _CardAtalho extends StatelessWidget {
  const _CardAtalho({
    required this.icone,
    required this.titulo,
    required this.rota,
  });

  final IconData icone;
  final String titulo;
  final String rota;

  static const double _tamanho = AppSpacing.lg + AppSpacing.xl;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: () => Navigator.of(context).pushNamed(rota),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: _tamanho,
                  alignment: Alignment.center,
                  color: AppColors.primary,
                  child: Icon(
                    icone,
                    color: AppColors.textoContrastante(AppColors.primary),
                  ),
                ),
                Expanded(
                  child: Container(
                    constraints: const BoxConstraints(minHeight: _tamanho),
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    child: Text(titulo, style: AppTextStyles.cardTitle),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.only(right: AppSpacing.md),
                  child: Icon(Icons.chevron_right),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
