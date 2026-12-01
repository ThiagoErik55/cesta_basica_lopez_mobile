import 'package:material_ui/material_ui.dart';
 
import '../../../core/domain/enums.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import 'widgets/cliente_busca_campo.dart';
import 'widgets/cliente_card.dart';
import 'widgets/cliente_filtro_chips.dart';
 
class ClientesLayoutMock extends StatefulWidget {
  const ClientesLayoutMock({super.key});
 
  @override
  State<ClientesLayoutMock> createState() => _ClientesLayoutMockState();
}
 
class _ClienteMock {
  const _ClienteMock({
    required this.nome,
    required this.endereco,
    required this.statusTexto,
    required this.statusIcone,
    required this.statusCor,
    this.score,
    this.bloqueado = false,
  });
 
  final String nome;
  final String endereco;
  final String statusTexto;
  final IconData statusIcone;
  final Color statusCor;
  final ScoreCliente? score;
  final bool bloqueado;
}
 
class _ClientesLayoutMockState extends State<ClientesLayoutMock> {
  static final List<_ClienteMock> _clientes = [
    _ClienteMock(
      nome: 'Mercadinho São João',
      endereco: 'Av. Brasil, 1250 - Centro',
      statusTexto: 'Última compra há 5 dias',
      statusIcone: Icons.arrow_upward,
      statusCor: AppColors.statusEmDia,
      score: ScoreCliente.a,
    ),
    _ClienteMock(
      nome: 'Padaria Pão Quente',
      endereco: 'Rua das Flores, 88 - Bairro Alto',
      statusTexto: 'Vencimento próximo',
      statusIcone: Icons.calendar_today_outlined,
      statusCor: AppColors.statusAtencao,
      score: ScoreCliente.b,
    ),
    _ClienteMock(
      nome: 'Supermercado Silva',
      endereco: 'Estrada Velha, Km 2 - Zona Rural',
      statusTexto: 'Sem histórico',
      statusIcone: Icons.info_outline,
      statusCor: AppColors.textPrimary,
    ),
    _ClienteMock(
      nome: 'Distribuidora Leste',
      endereco: 'Rodovia 101, Galpão 4',
      statusTexto: 'Bloqueado para faturamento',
      statusIcone: Icons.link_off,
      statusCor: AppColors.statusInadimplente,
      score: ScoreCliente.d,
      bloqueado: true,
    ),
  ];
 
  String _busca = '';
  ClienteFiltro? _filtro;
 
  bool _passaFiltro(_ClienteMock c) => switch (_filtro) {
    null => true,
    ClienteFiltro.bonsPagadores => c.score == ScoreCliente.a,
    ClienteFiltro.atencao =>
      c.score == ScoreCliente.b || c.score == ScoreCliente.c,
    ClienteFiltro.inadimplentes => c.score == ScoreCliente.d || c.bloqueado,
  };
 
  @override
  Widget build(BuildContext context) {
    final termo = _busca.trim().toLowerCase();
    final lista = _clientes
        .where(_passaFiltro)
        .where((c) => termo.isEmpty || c.nome.toLowerCase().contains(termo))
        .toList();
 
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: ClienteBuscaCampo(
                onChanged: (t) => setState(() => _busca = t),
                onMicrofone: null,
              ),
            ),
            ClienteFiltroChips(
              selecionado: _filtro,
              onChanged: (f) => setState(() => _filtro = f),
            ),
            const SizedBox(height: AppSpacing.md),
            Expanded(
              child: lista.isEmpty
                  ? const Center(child: Text('Nenhum cliente encontrado'))
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.md,
                        0,
                        AppSpacing.md,
                        AppSpacing.lg,
                      ),
                      itemCount: lista.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.md),
                      itemBuilder: (_, i) {
                        final c = lista[i];
                        return ClienteCard(
                          nome: c.nome,
                          endereco: c.endereco,
                          statusTexto: c.statusTexto,
                          statusIcone: c.statusIcone,
                          statusCor: c.statusCor,
                          score: c.score,
                          bloqueado: c.bloqueado,
                         
                          onTap: () {},
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
 