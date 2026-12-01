import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/cliente/presentation/clientes_screen.dart';
import '../../features/financeiro/presentation/financeiro_screen.dart';
import '../../features/produto/presentation/produtos_screen.dart';
import '../../features/rota/presentation/agenda_screen.dart';
import '../../features/rota/presentation/recomendados_para_visitar.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'app_routes.dart';
import 'navigation_provider.dart';

/// Casca de navegação principal do app (KAN-10): bottom navigation com
/// quatro abas de conteúdo, preservadas em memória via [IndexedStack],
/// mais um botão de ação central para Nova Venda.
///
/// Nova Venda não é uma quinta aba: é um fluxo com começo e fim (um
/// pedido é aberto, preenchido e fechado), então o botão central
/// empilha uma rota nova sobre a navegação (Navigator.pushNamed) em vez
/// de virar uma posição do IndexedStack — trocar de aba não deveria
/// abandonar silenciosamente uma venda em andamento.
class MainShell extends ConsumerWidget {
  const MainShell({super.key});

  static const List<Widget> _abas = [
    // O bloco de recomendados (KAN-48) preenche o slot da agenda (KAN-47).
    AgendaScreen(recomendados: RecomendadosParaVisitar()),
    ClientesScreen(),
    ProdutosScreen(),
    FinanceiroScreen(),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final abaAtual = ref.watch(abaSelecionadaProvider);
    final navegacao = ref.read(abaSelecionadaProvider.notifier);

    return Scaffold(
      body: _AbasAnimadas(indice: abaAtual, abas: _abas),
      floatingActionButtonLocation: const _CentroRebaixado(),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primaryDark,
        foregroundColor: AppColors.textoContrastante(AppColors.primaryDark),
        onPressed: () => Navigator.of(context).pushNamed(AppRoutes.novaVenda),
        child: const Icon(Icons.shopping_cart),
      ),
      bottomNavigationBar: BottomAppBar(
        color: AppColors.surface,
        child: Row(
          children: [
            _ItemNavegacao(
              icone: Icons.calendar_today_outlined,
              rotulo: 'Agenda',
              selecionado: abaAtual == 0,
              onTap: () => navegacao.selecionar(0),
            ),
            _ItemNavegacao(
              icone: Icons.people_outline,
              rotulo: 'Clientes',
              selecionado: abaAtual == 1,
              onTap: () => navegacao.selecionar(1),
            ),
            const Spacer(),
            _ItemNavegacao(
              icone: Icons.inventory_2_outlined,
              rotulo: 'Produtos',
              selecionado: abaAtual == 2,
              onTap: () => navegacao.selecionar(2),
            ),
            _ItemNavegacao(
              icone: Icons.attach_money,
              rotulo: 'Financeiro',
              selecionado: abaAtual == 3,
              onTap: () => navegacao.selecionar(3),
            ),
          ],
        ),
      ),
    );
  }
}

class _CentroRebaixado extends FloatingActionButtonLocation {
  const _CentroRebaixado();

  @override
  Offset getOffset(ScaffoldPrelayoutGeometry geometria) =>
      FloatingActionButtonLocation.centerDocked.getOffset(geometria) +
      const Offset(0, AppSpacing.lg);
}

class _AbasAnimadas extends StatefulWidget {
  const _AbasAnimadas({required this.indice, required this.abas});

  final int indice;
  final List<Widget> abas;

  @override
  State<_AbasAnimadas> createState() => _AbasAnimadasState();
}

class _AbasAnimadasState extends State<_AbasAnimadas>
    with SingleTickerProviderStateMixin {
  late final _controle = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
    value: 1,
  );
  late final _animacao = _controle.drive(
    CurveTween(curve: Curves.easeOutCubic),
  );
  double _direcao = 1;

  @override
  void didUpdateWidget(_AbasAnimadas antigo) {
    super.didUpdateWidget(antigo);
    if (antigo.indice == widget.indice) return;
    _direcao = widget.indice > antigo.indice ? 1 : -1;
    if (!MediaQuery.disableAnimationsOf(context)) _controle.forward(from: 0);
  }

  @override
  void dispose() {
    _controle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _animacao,
      child: SlideTransition(
        position: _animacao.drive(
          Tween(begin: Offset(0.06 * _direcao, 0), end: Offset.zero),
        ),
        child: IndexedStack(index: widget.indice, children: widget.abas),
      ),
    );
  }
}

class _ItemNavegacao extends StatelessWidget {
  const _ItemNavegacao({
    required this.icone,
    required this.rotulo,
    required this.selecionado,
    required this.onTap,
  });

  final IconData icone;
  final String rotulo;
  final bool selecionado;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cor = selecionado ? AppColors.primary : AppColors.textSecondary;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xs),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icone, color: cor),
              const SizedBox(height: AppSpacing.xs),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  rotulo,
                  style: AppTextStyles.caption.copyWith(color: cor),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
