import 'package:cesta_basica_lopez_mobile/core/services/servico_localizacao.dart';
import 'package:cesta_basica_lopez_mobile/features/rota/presentation/mapa_rota.dart';
import 'package:cesta_basica_lopez_mobile/features/rota/presentation/mapa_rota_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

class _LocalizacaoFalsa implements ServicoLocalizacao {
  _LocalizacaoFalsa({this.permite = true});

  final bool permite;
  final pedidos = <bool>[];

  @override
  Future<LatLng?> obter({required bool pedirPermissao}) async {
    pedidos.add(pedirPermissao);
    return pedirPermissao && permite ? const LatLng(-24.72, -53.74) : null;
  }
}

void main() {
  const pontos = [
    (nome: 'Ana', posicao: LatLng(-24.71, -53.74)),
    (nome: 'Bruno Lima', posicao: LatLng(-24.73, -53.75)),
  ];

  Future<void> abrir(WidgetTester tester, _LocalizacaoFalsa servico) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          servicoLocalizacaoProvider.overrideWithValue(servico),
          camadaMapaProvider.overrideWithValue(
            (context) => const SizedBox.shrink(),
          ),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: ListView(children: const [MapaRota(pontos: pontos)]),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('só pede permissão ao tocar no botão', (tester) async {
    final servico = _LocalizacaoFalsa();
    await abrir(tester, servico);
    expect(find.text('AN'), findsOneWidget);
    expect(find.text('BL'), findsOneWidget);
    expect(find.byIcon(Icons.person), findsNothing);
    expect(servico.pedidos, [false]);

    await tester.tap(find.byTooltip('Mostrar minha localização'));
    await tester.pumpAndSettle();
    expect(servico.pedidos, [false, true]);
    expect(find.byIcon(Icons.person), findsOneWidget);
    expect(find.textContaining('Localização indisponível'), findsNothing);
  });

  testWidgets('sem permissão mostra o aviso e mantém os clientes', (
    tester,
  ) async {
    await abrir(tester, _LocalizacaoFalsa(permite: false));
    expect(find.textContaining('Localização indisponível'), findsNothing);

    await tester.tap(find.byTooltip('Mostrar minha localização'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Localização indisponível'), findsOneWidget);
    expect(find.text('AN'), findsOneWidget);
    expect(find.text('BL'), findsOneWidget);
  });

  testWidgets('abre o mapa ampliado', (tester) async {
    await abrir(tester, _LocalizacaoFalsa());
    await tester.tap(find.byTooltip('Ampliar mapa'));
    await tester.pumpAndSettle();
    expect(find.text('Mapa da rota'), findsOneWidget);
    expect(find.text('AN'), findsOneWidget);
    expect(find.text('BL'), findsOneWidget);
    expect(find.byTooltip('Ampliar mapa'), findsNothing);
  });
}
