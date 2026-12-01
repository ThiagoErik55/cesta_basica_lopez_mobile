import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// Cesta que se enche de itens enquanto os dados carregam. O ciclo se
/// repete: não representa uma porcentagem real.
class CestaCarregando extends StatefulWidget {
  const CestaCarregando({super.key});

  @override
  State<CestaCarregando> createState() => _CestaCarregandoState();
}

class _CestaCarregandoState extends State<CestaCarregando>
    with SingleTickerProviderStateMixin {
  late final _controle = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controle
        ..stop()
        ..value = _PintorCesta.inicioSaida;
    } else if (!_controle.isAnimating) {
      _controle.repeat();
    }
  }

  @override
  void dispose() {
    _controle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Carregando',
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.sm,
        children: [
          RepaintBoundary(
            child: CustomPaint(
              size: _PintorCesta.tamanho,
              painter: _PintorCesta(_controle),
            ),
          ),
          Text(
            'Enchendo sua cesta...',
            textAlign: TextAlign.center,
            style: AppTextStyles.body.copyWith(color: AppColors.primaryDark),
          ),
        ],
      ),
    );
  }
}

class _PintorCesta extends CustomPainter {
  _PintorCesta(this.progresso) : super(repaint: progresso);

  final Animation<double> progresso;

  static const tamanho = Size(120, 112);
  static const inicioSaida = 0.85;
  static const double _queda = 48;

  static final _itens = <void Function(Canvas, Paint, Paint)>[
    _pao,
    _leite,
    _garrafa,
    _lata,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final t = progresso.value;
    final saida = ((t - inicioSaida) / (1 - inicioSaida)).clamp(0.0, 1.0);

    for (final (i, desenhar) in _itens.indexed) {
      final entrada = ((t - 0.05 - i * 0.16) / 0.2).clamp(0.0, 1.0);
      if (entrada == 0) continue;
      final opacidade = (entrada * 3).clamp(0.0, 1.0) * (1 - saida);
      canvas
        ..save()
        ..translate(0, -_queda * (1 - Curves.bounceOut.transform(entrada)));
      desenhar(
        canvas,
        Paint()
          ..color = (i.isEven ? AppColors.primary : AppColors.primaryDark)
              .withValues(alpha: opacidade),
        Paint()
          ..color = AppColors.surface.withValues(alpha: opacidade)
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 2,
      );
      canvas.restore();
    }
    _cesta(canvas);
  }

  static RRect _bloco(double x, double y, double l, double a, double raio) =>
      RRect.fromRectAndRadius(Rect.fromLTWH(x, y, l, a), Radius.circular(raio));

  static void _pao(Canvas canvas, Paint cheio, Paint traco) {
    canvas
      ..save()
      ..translate(30, 48)
      ..rotate(-0.3)
      ..drawRRect(_bloco(-8, -26, 16, 54, 8), cheio);
    for (final y in [-14.0, -4.0, 6.0]) {
      canvas.drawLine(Offset(-3, y + 3), Offset(3, y - 3), traco);
    }
    canvas.restore();
  }

  static void _leite(Canvas canvas, Paint cheio, Paint traco) {
    canvas
      ..drawPath(
        Path()
          ..moveTo(42, 74)
          ..lineTo(42, 40)
          ..lineTo(47, 30)
          ..lineTo(57, 30)
          ..lineTo(62, 40)
          ..lineTo(62, 74)
          ..close(),
        cheio,
      )
      ..drawLine(const Offset(44, 41), const Offset(60, 41), traco);
  }

  static void _garrafa(Canvas canvas, Paint cheio, Paint traco) {
    canvas
      ..drawRRect(_bloco(70, 22, 6, 18, 2), cheio)
      ..drawRRect(_bloco(65, 36, 16, 38, 6), cheio)
      ..drawLine(const Offset(68, 50), const Offset(78, 50), traco);
  }

  static void _lata(Canvas canvas, Paint cheio, Paint traco) {
    canvas
      ..drawRRect(_bloco(84, 46, 18, 28, 4), cheio)
      ..drawLine(const Offset(87, 52), const Offset(99, 52), traco);
  }

  static void _cesta(Canvas canvas) {
    final cheio = Paint()..color = AppColors.primary;
    final traco = Paint()
      ..color = AppColors.surface
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3;
    canvas
      ..drawPath(
        Path()
          ..moveTo(16, 70)
          ..lineTo(104, 70)
          ..lineTo(97, 102)
          ..quadraticBezierTo(96, 108, 90, 108)
          ..lineTo(30, 108)
          ..quadraticBezierTo(24, 108, 23, 102)
          ..close(),
        cheio,
      )
      ..drawRRect(_bloco(8, 62, 104, 12, 6), cheio)
      ..drawLine(const Offset(18, 76), const Offset(102, 76), traco);
    for (final (topo, base) in [
      (36.0, 39.0),
      (52.0, 53.0),
      (68.0, 67.0),
      (84.0, 81.0),
    ]) {
      canvas.drawLine(Offset(topo, 84), Offset(base, 99), traco);
    }
  }

  @override
  bool shouldRepaint(_PintorCesta antigo) => antigo.progresso != progresso;
}
