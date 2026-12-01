import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/services/servico_localizacao.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/texto.dart';
import 'mapa_rota_providers.dart';

typedef PontoCliente = ({String nome, LatLng posicao});

/// Casas dos clientes da rota e posição de quem usa o aparelho. A versão
/// reduzida não se move, para não atrapalhar a rolagem da tela.
class MapaRota extends ConsumerStatefulWidget {
  const MapaRota({required this.pontos, this.expandido = false, super.key});

  final List<PontoCliente> pontos;
  final bool expandido;

  @override
  ConsumerState<MapaRota> createState() => _MapaRotaState();
}

class _MapaRotaState extends ConsumerState<MapaRota> {
  static const double _altura = 220;

  final _mapa = MapController();
  bool _pronto = false;
  bool _buscando = false;
  bool _indisponivel = false;
  LatLng? _usuario;

  CameraFit get _enquadramento => CameraFit.coordinates(
    coordinates: [for (final p in widget.pontos) p.posicao, ?_usuario],
    padding: const EdgeInsets.all(AppSpacing.xl + AppSpacing.md),
    maxZoom: 16,
  );

  @override
  void initState() {
    super.initState();
    unawaited(_localizar(pedirPermissao: false));
  }

  @override
  void didUpdateWidget(MapaRota antigo) {
    super.didUpdateWidget(antigo);
    if (!listEquals(antigo.pontos, widget.pontos)) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _enquadrar());
    }
  }

  @override
  void dispose() {
    _mapa.dispose();
    super.dispose();
  }

  void _enquadrar() {
    if (mounted && _pronto) _mapa.fitCamera(_enquadramento);
  }

  Future<void> _localizar({required bool pedirPermissao}) async {
    if (_buscando) return;
    _buscando = true;
    LatLng? posicao;
    try {
      posicao = await ref
          .read(servicoLocalizacaoProvider)
          .obter(pedirPermissao: pedirPermissao);
    } catch (e) {
      debugPrint('Erro ao obter a localização: ${e.runtimeType}');
    }
    if (!mounted) return;
    setState(() {
      _buscando = false;
      _usuario = posicao ?? _usuario;
      _indisponivel = pedirPermissao && posicao == null;
    });
    if (posicao != null) _enquadrar();
  }

  void _expandir() => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => Scaffold(
        appBar: AppBar(title: const Text('Mapa da rota')),
        body: MapaRota(pontos: widget.pontos, expandido: true),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final mapa = Stack(
      children: [
        FlutterMap(
          mapController: _mapa,
          options: MapOptions(
            initialCameraFit: _enquadramento,
            maxZoom: 19,
            interactionOptions: InteractionOptions(
              flags: widget.expandido
                  ? InteractiveFlag.all & ~InteractiveFlag.rotate
                  : InteractiveFlag.none,
            ),
            onMapReady: () => _pronto = true,
          ),
          children: [
            ref.watch(camadaMapaProvider)(context),
            MarkerLayer(
              markers: [
                for (final p in widget.pontos)
                  _marcador(
                    p.posicao,
                    p.nome,
                    AppColors.primary,
                    Text(
                      iniciaisDoNome(p.nome),
                      textScaler: TextScaler.noScaling,
                      style: AppTextStyles.badge.copyWith(
                        color: AppColors.textoContrastante(AppColors.primary),
                      ),
                    ),
                  ),
                if (_usuario case final posicao?)
                  _marcador(
                    posicao,
                    'Você está aqui',
                    AppColors.primaryDark,
                    Icon(
                      Icons.person,
                      size: AppSpacing.md + AppSpacing.xs,
                      color: AppColors.textoContrastante(AppColors.primaryDark),
                    ),
                  ),
              ],
            ),
            const SimpleAttributionWidget(
              source: Text('OpenStreetMap', style: AppTextStyles.caption),
            ),
          ],
        ),
        Positioned(
          top: AppSpacing.sm,
          right: AppSpacing.sm,
          child: Column(
            children: [
              if (!widget.expandido)
                _BotaoMapa(
                  icone: Icons.fullscreen,
                  dica: 'Ampliar mapa',
                  onPressed: _expandir,
                ),
              _BotaoMapa(
                icone: Icons.my_location,
                dica: 'Mostrar minha localização',
                onPressed: () => _localizar(pedirPermissao: true),
              ),
            ],
          ),
        ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.expandido)
          Expanded(child: mapa)
        else
          Container(
            height: _altura,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            ),
            foregroundDecoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              border: Border.all(color: AppColors.primaryDark, width: 2),
            ),
            child: mapa,
          ),
        if (_indisponivel)
          const Padding(
            padding: EdgeInsets.all(AppSpacing.sm),
            child: Text(
              'Localização indisponível. Verifique o GPS e a permissão.',
              style: AppTextStyles.caption,
            ),
          ),
      ],
    );
  }

  Marker _marcador(LatLng posicao, String nome, Color cor, Widget conteudo) =>
      Marker(
        point: posicao,
        width: AppSpacing.xl + AppSpacing.xs,
        height: AppSpacing.xl + AppSpacing.xs,
        child: Tooltip(
          message: nome,
          triggerMode: TooltipTriggerMode.tap,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: cor,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.surface, width: 2),
            ),
            child: Center(child: conteudo),
          ),
        ),
      );
}

class _BotaoMapa extends StatelessWidget {
  const _BotaoMapa({
    required this.icone,
    required this.dica,
    required this.onPressed,
  });

  final IconData icone;
  final String dica;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton.filled(
      tooltip: dica,
      style: IconButton.styleFrom(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.primaryDark,
      ),
      icon: Icon(icone),
      onPressed: onPressed,
    );
  }
}
