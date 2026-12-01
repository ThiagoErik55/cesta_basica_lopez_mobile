import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/navigation/app_routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatadores.dart';
import '../../../core/widgets/cesta_carregando.dart';
import '../../../core/widgets/connection_badge.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/score_badge.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../core/providers/regra_bloqueio_provider.dart';
import '../../rota/domain/associacao_rota.dart';
import '../../rota/presentation/alterar_rota_cliente_sheet.dart';
import '../../rota/presentation/rota_providers.dart';
import '../../venda/presentation/promissorias_providers.dart';
import '../data/cliente_model.dart';
import '../domain/bloqueio_cliente.dart';
import 'cliente_providers.dart';
import 'credito_cliente_form.dart';
import 'historico_cliente_secoes.dart';

/// Detalhes do cliente (KAN-17): dados cadastrais, status de pagamento e
/// situação financeira (somente leitura). Os dados cadastrais são
/// editados pelo botão da AppBar; score, limite e bloqueio, na seção
/// Crédito (KAN-20). Os históricos de compras e pagamentos (KAN-18,
/// KAN-19) vêm das vendas e parcelas reais (KAN-33).
///
/// Recebe o id do cliente como argumento da rota.
class DetalhesClienteScreen extends ConsumerWidget {
  const DetalhesClienteScreen({required this.clienteId, super.key});

  final String clienteId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cliente = ref.watch(clientePorIdProvider(clienteId));
    final carregado = cliente.value;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cliente'),
        actions: [
          if (carregado != null)
            IconButton(
              tooltip: 'Editar',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () =>
                  Navigator.of(context)
                      .pushNamed(AppRoutes.editarCliente, arguments: carregado),
            ),
          const Padding(
            padding: EdgeInsets.only(right: AppSpacing.md),
            child: Center(child: ConnectionBadge()),
          ),
        ],
      ),
      body: cliente.when(
        data: (c) => c == null
            ? const Center(
                child: EmptyState(
                  icone: Icons.person_off_outlined,
                  titulo: 'Cliente não encontrado',
                  descricao: 'Ele pode ter sido removido.',
                ),
              )
            : _Detalhes(cliente: c),
        loading: () => const Center(child: CestaCarregando()),
        error: (error, stackTrace) {
          debugPrint('Erro ao carregar cliente $clienteId: $error');
          return const Center(
            child: EmptyState(
              icone: Icons.error_outline,
              titulo: 'Erro ao carregar cliente',
              descricao: 'Verifique a conexão e tente novamente.',
            ),
          );
        },
      ),
    );
  }
}

class _Detalhes extends ConsumerWidget {
  const _Detalhes({required this.cliente});

  final ClienteModel cliente;

  /// Situação com o bloqueio automático (KAN-35). Usa as parcelas
  /// pendentes de todas as vendas do cliente, que são a fonte
  /// autoritativa; até carregarem, vale o resumo do próprio cliente.
  SituacaoCliente _situacao(WidgetRef ref) {
    final regra = ref.watch(regraBloqueioProvider);
    final itens = ref.watch(promissoriasProvider(cliente.id)).value;
    if (itens == null) {
      return situacaoDoClientePeloResumo(cliente, regra: regra);
    }
    final agora = DateTime.now();
    return situacaoDoCliente(
      cliente,
      avaliarBloqueio(
        cliente: cliente,
        parcelasPendentes: [
          for (final i in itens)
            for (final p in i.promissoria.parcelas)
              if (!p.pago) p,
        ],
        agora: agora,
        regra: regra,
      ),
      agora: agora,
    );
  }

  /// Nome da rota ativa do cliente. Rota excluída, inexistente ou texto
  /// livre antigo aparecem como "Sem rota". Enquanto as rotas carregam (ou
  /// se falharem) não dá para afirmar "sem rota" de quem tem `rotaId`.
  String _textoRota(WidgetRef ref) {
    final semValor = (cliente.rotaId ?? '').isEmpty;
    return ref
        .watch(rotasAtivasProvider)
        .when(
          data: (rotas) => nomeDaRota(cliente.rotaId, rotas) ?? 'Sem rota',
          loading: () => semValor ? 'Sem rota' : 'Carregando…',
          error: (_, _) => semValor ? 'Sem rota' : 'Indisponível',
        );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final situacao = _situacao(ref);
    final saldoVencido = situacao.bloqueio?.saldoVencido ?? 0;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Text(cliente.nome, style: AppTextStyles.screenTitle),
        const SizedBox(height: AppSpacing.xs),
        Text('Código ${cliente.codigo}', style: AppTextStyles.caption),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            ScoreBadge(cliente.score),
            const SizedBox(width: AppSpacing.sm),
            StatusBadge.pagamento(situacao.status),
          ],
        ),
        if (situacao.motivo != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            // Ex.: "Atraso de 23 dias · R$ 120,00 vencido".
            '${situacao.motivo}'
            '${situacao.bloqueio?.motivo == MotivoBloqueio.atrasoAcimaDoLimite && saldoVencido > 0 ? ' · ${formatarMoeda(saldoVencido)} vencido' : ''}',
            style: AppTextStyles.caption,
          ),
        ],
        const SizedBox(height: AppSpacing.lg),

        const SectionHeader(titulo: 'Dados cadastrais'),
        const SizedBox(height: AppSpacing.sm),
        _CardInformacoes(
          linhas: [
            ('CPF', cliente.cpf),
            ('Telefone', cliente.telefone),
            ('Endereço', cliente.endereco),
            ('Rota', _textoRota(ref)),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        SecondaryButton(
          texto: 'Alterar rota',
          onPressed: () => mostrarAlterarRotaDoCliente(context, cliente),
        ),
        const SizedBox(height: AppSpacing.lg),

        // Derivados das vendas e parcelas — só leitura.
        const SectionHeader(titulo: 'Situação financeira'),
        const SizedBox(height: AppSpacing.sm),
        _CardInformacoes(
          linhas: [
            ('Valor em aberto', formatarMoeda(cliente.valorEmAberto)),
            ('Próximo vencimento', formatarData(cliente.proximoVencimento)),
            (
              'Última compra',
              formatarData(cliente.ultimaCompra, vazio: 'Nenhuma'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),

        SecondaryButton(
          texto: 'Ver promissórias',
          onPressed: () =>
              Navigator.of(context)
                  .pushNamed(AppRoutes.promissorias, arguments: cliente.id),
        ),
        const SizedBox(height: AppSpacing.lg),

        HistoricoComprasSecao(clienteId: cliente.id),
        const SizedBox(height: AppSpacing.lg),
        HistoricoPagamentosSecao(clienteId: cliente.id),
        const SizedBox(height: AppSpacing.lg),

        const SectionHeader(titulo: 'Crédito'),
        const SizedBox(height: AppSpacing.sm),
        // A key recria o formulário quando o cliente é recarregado após
        // salvar, para os campos refletirem os valores gravados.
        CreditoClienteForm(key: ValueKey(cliente.updatedAt), cliente: cliente),
      ],
    );
  }
}

/// Card com pares rótulo/valor, um por linha.
class _CardInformacoes extends StatelessWidget {
  const _CardInformacoes({required this.linhas});

  final List<(String, String)> linhas;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          children: [
            for (final (i, (rotulo, valor)) in linhas.indexed) ...[
              if (i > 0) const SizedBox(height: AppSpacing.sm),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(rotulo, style: AppTextStyles.cardSubtitle),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    flex: 2,
                    child: Text(
                      valor,
                      style: AppTextStyles.body,
                      textAlign: TextAlign.end,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
