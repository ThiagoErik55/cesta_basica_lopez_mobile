import 'package:flutter/widgets.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

/// Posição da casa pelo id do cliente. Fica vazio até a equipe definir como
/// a posição é coletada e gravada (modelo lógico, seções 7.4 e 7.5).
final posicaoClientesProvider = Provider<Map<String, LatLng>>(
  (ref) => const {},
);

/// Imagem de fundo do mapa.
final camadaMapaProvider = Provider<WidgetBuilder>(
  (ref) =>
      (context) => TileLayer(
        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
        userAgentPackageName:
            'br.com.cestabasicalopez.cesta_basica_lopez_mobile',
      ),
);
