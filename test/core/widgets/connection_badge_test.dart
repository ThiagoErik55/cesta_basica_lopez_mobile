import 'package:cesta_basica_lopez_mobile/core/providers/conectividade_provider.dart';
import 'package:cesta_basica_lopez_mobile/core/widgets/connection_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final (conectado, icone, dica) in [
    (true, Icons.wifi, 'Online'),
    (false, Icons.wifi_off, 'Offline'),
  ]) {
    testWidgets('mostra o ícone de $dica', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            conectividadeProvider.overrideWith(
              (ref) => Stream.value(conectado),
            ),
          ],
          child: const MaterialApp(home: Scaffold(body: ConnectionBadge())),
        ),
      );
      await tester.pump();
      expect(find.byIcon(icone), findsOneWidget);
      expect(find.byTooltip(dica), findsOneWidget);
    });
  }
}
