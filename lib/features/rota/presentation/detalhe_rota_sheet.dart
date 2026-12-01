import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/cesta_carregando.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/empty_state.dart';
import '../../cliente/data/cliente_model.dart';
import '../domain/cadastro_rota.dart';
import 'mapa_rota.dart';
import 'mapa_rota_providers.dart';
import 'rota_form_sheet.dart';
import 'rota_providers.dart';
import 'titulo_com_tag.dart';

/// Abre o detalhe da rota: dados, quantidade e nomes dos clientes
/// associados (somente leitura).
///
/// [aoAssociarClientes] é o ponto de extensão da KAN-46: ela liga o botão
/// "Associar clientes". Sem ele, o botão aparece desabilitado.
Future<void> mostrarDetalheRota(
  BuildContext context,
  String rotaId, {
  VoidCallback? aoAssociarClientes,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) =>
      DetalheRotaSheet(rotaId: rotaId, aoAssociarClientes: aoAssociarClientes),
);

class DetalheRotaSheet extends ConsumerStatefulWidget {
  const DetalheRotaSheet({
    required this.rotaId,
    this.aoAssociarClientes,
    super.key,
  });

  final String rotaId;

  /// KAN-46 liga este callback; até lá o botão fica desabilitado.
  final VoidCallback? aoAssociarClientes;

  @override
  ConsumerState<DetalheRotaSheet> createState() => _DetalheRotaSheetState();
}

class _DetalheRotaSheetState extends ConsumerState<DetalheRotaSheet> {
  bool _tentouExcluir = false;

  Future<void> _excluir(ItemRota item) async {
    final navegador = Navigator.of(context);
    final mensageiro = ScaffoldMessenger.of(context);

    if (motivoBloqueioExclusaoRota(item.clientes) != null) {
      setState(() => _tentouExcluir = true);
      return;
    }
    final confirmado = await confirmar(
      context,
      titulo: 'Excluir rota',
      mensagem: 'Excluir a rota "${item.rota.nome}"? Ela some da lista.',
      textoConfirmar: 'Excluir',
      destrutiva: true,
    );
    if (!confirmado || !mounted) return;

    try {
      final sincronizado = await ref
          .read(salvarRotaProvider.notifier)
          .excluir(item.rota.id);
      navegador.pop();
      mensageiro.showSnackBar(
        SnackBar(
          content: Text(
            sincronizado
                ? 'Rota excluída.'
                : 'Rota excluída. Será sincronizado quando houver conexão.',
          ),
        ),
      );
    } on StateError catch (e) {
      // Um cliente foi associado enquanto o diálogo estava aberto.
      mensageiro.showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      debugPrint('Erro ao excluir rota: $e');
      mensageiro.showSnackBar(
        const SnackBar(
          content: Text('Não foi possível excluir a rota. Tente de novo.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Em tempo real: renomear ou associar cliente com o detalhe aberto
    // atualiza esta tela.
    final item = ref
        .watch(itensRotaProvider)
        .value
        ?.where((i) => i.rota.id == widget.rotaId)
        .firstOrNull;

    if (item == null) {
      return const SizedBox(
        height: 240,
        child: Center(
          child: EmptyState(
            icone: Icons.map_outlined,
            titulo: 'Rota não encontrada',
            descricao: 'Ela pode ter sido excluída.',
          ),
        ),
      );
    }

    final rota = item.rota;
    final clientes = ref.watch(clientesDasRotasProvider);
    final posicoes = ref.watch(posicaoClientesProvider);
    final pontos = <PontoCliente>[
      for (final c in clientes.value ?? const <ClienteModel>[])
        if (posicoes[c.id] case final posicao?
            when !c.deleted && c.rotaId == rota.id)
          (nome: c.nome, posicao: posicao),
    ];
    // Observado para o provider (autoDispose) continuar vivo durante a
    // exclusão, e para bloquear toques repetidos enquanto grava.
    final salvando = ref.watch(salvarRotaProvider).isLoading;
    final bloqueio = motivoBloqueioExclusaoRota(item.clientes);

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      maxChildSize: 0.95,
      builder: (context, scroll) => Stack(
        children: [
          ListView(
            controller: scroll,
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              // Espaço para o botão não cobrir o último cliente.
              AppSpacing.xl * 3,
            ),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppSpacing.xs,
                      children: [
                        Text(rota.nome, style: AppTextStyles.screenTitle),
                        Text(
                          '${rota.linhaAtendimento.rotulo} · ${rota.codigo}',
                          style: AppTextStyles.cardSubtitle,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Editar',
                    color: AppColors.primaryDark,
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () => mostrarFormularioRota(context, rota: rota),
                  ),
                  IconButton(
                    tooltip: 'Excluir',
                    color: AppColors.statusInadimplente,
                    icon: const Icon(Icons.delete_outline),
                    onPressed: salvando ? null : () => _excluir(item),
                  ),
                ],
              ),
              if (_tentouExcluir && bloqueio != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    bloqueio,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.statusInadimplente,
                    ),
                  ),
                ),
              ],
              if (pontos.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                MapaRota(pontos: pontos),
              ],
              const SizedBox(height: AppSpacing.lg),
              TituloComTag(
                titulo: 'Clientes da rota',
                tag: item.clientes?.toString(),
                estilo: AppTextStyles.sectionTitle,
              ),
              const SizedBox(height: AppSpacing.sm),
              clientes.when(
                data: (lista) {
                  final nomes = nomesDosClientesDaRota(rota.id, lista);
                  if (nomes.isEmpty) {
                    return const EmptyState(
                      icone: Icons.people_outline,
                      titulo: 'Nenhum cliente nesta rota',
                      descricao: 'Os clientes associados aparecem aqui.',
                    );
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final nome in nomes)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.xs,
                          ),
                          child: Text(nome, style: AppTextStyles.body),
                        ),
                    ],
                  );
                },
                loading: () => const Center(child: CestaCarregando()),
                error: (_, _) => const Text(
                  'Não foi possível carregar os clientes desta rota.',
                ),
              ),
            ],
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: AppSpacing.md,
            child: Center(
              child: FloatingActionButton(
                heroTag: null,
                tooltip: 'Associar clientes',
                shape: const CircleBorder(),
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.textoContrastante(AppColors.primary),
                onPressed: widget.aoAssociarClientes,
                child: const Icon(Icons.person_add_alt_1_outlined),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
