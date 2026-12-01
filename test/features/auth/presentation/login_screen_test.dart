import 'package:cesta_basica_lopez_mobile/core/providers/conectividade_provider.dart';
import 'package:cesta_basica_lopez_mobile/core/theme/app_colors.dart';
import 'package:cesta_basica_lopez_mobile/core/theme/app_theme.dart';
import 'package:cesta_basica_lopez_mobile/features/auth/presentation/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final (tela, teclado) in [
    (const Size(412, 915), 0.0),
    (const Size(320, 568), 0.0),
    (const Size(412, 915), 350.0),
  ]) {
    testWidgets('card laranja em $tela com teclado de $teclado', (
      tester,
    ) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = tela
        ..viewInsets = FakeViewPadding(bottom: teclado);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            conectividadeProvider.overrideWith((ref) => Stream.value(true)),
          ],
          child: MaterialApp(theme: AppTheme.light, home: const LoginScreen()),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.ensureVisible(find.text('Entrar'));
      await tester.tap(find.text('Entrar'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Digite seu e-mail.'), findsOneWidget);
      expect(find.text('Digite sua senha.'), findsOneWidget);

      await tester.drag(find.byType(CustomScrollView), const Offset(0, -900));
      await tester.pumpAndSettle();
      final card = tester.getRect(
        find.byWidgetPredicate((w) {
          if (w is! DecoratedBox) return false;
          final d = w.decoration;
          return d is BoxDecoration &&
              d.color == AppColors.primary &&
              d.shape == BoxShape.rectangle;
        }),
      );
      expect(card.left, 5);
      expect(card.right, tela.width - 5);
      expect(card.bottom, moreOrLessEquals(tela.height - teclado));
    });
  }
}
