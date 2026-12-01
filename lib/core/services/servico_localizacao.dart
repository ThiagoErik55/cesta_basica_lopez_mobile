import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

/// Posição atual do aparelho. É usada só na tela: não é gravada nem logada.
class ServicoLocalizacao {
  const ServicoLocalizacao();

  /// Devolve `null` se o GPS está desligado ou se não há permissão. Só
  /// abre o pedido de permissão com [pedirPermissao].
  Future<LatLng?> obter({required bool pedirPermissao}) async {
    if (!await Geolocator.isLocationServiceEnabled()) return null;
    var permissao = await Geolocator.checkPermission();
    if (permissao == LocationPermission.denied && pedirPermissao) {
      permissao = await Geolocator.requestPermission();
    }
    if (permissao != LocationPermission.always &&
        permissao != LocationPermission.whileInUse) {
      return null;
    }
    final posicao = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        timeLimit: Duration(seconds: 15),
      ),
    );
    return LatLng(posicao.latitude, posicao.longitude);
  }
}

final servicoLocalizacaoProvider = Provider<ServicoLocalizacao>(
  (ref) => const ServicoLocalizacao(),
);
