import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatadores.dart';
import '../domain/agregacao_financeira.dart';

enum _Medida {
  faturamento('Faturamento'),
  despesas('Despesas'),
  lucro('Lucro líquido');

  const _Medida(this.rotulo);

  final String rotulo;

  int valor(TotaisFinanceiros t) => switch (this) {
    faturamento => t.faturamento,
    despesas => t.despesas,
    lucro => t.lucroLiquido,
  };

  Color cor(int valor) => switch (this) {
    faturamento => AppColors.primary,
    despesas => AppColors.primaryDark,
    lucro => valor < 0 ? AppColors.statusInadimplente : AppColors.scoreA,
  };
}

/// Evolução diária do período (KAN-52): uma medida por vez, em colunas.
class GraficoEvolucao extends StatefulWidget {
  const GraficoEvolucao({required this.serie, super.key});

  final List<PontoDia> serie;

  @override
  State<GraficoEvolucao> createState() => _GraficoEvolucaoState();
}

class _GraficoEvolucaoState extends State<GraficoEvolucao>
    with SingleTickerProviderStateMixin {
  static const double _altura = 220;

  late final _entrada = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  ScrollPosition? _rolagem;
  double _alturaTela = 0;
  bool _semAnimacao = false;
  _Medida _medida = _Medida.faturamento;
  int? _escolhido;

  /// Sem escolha do usuário, mostra o último dia com valor na medida.
  int get _indice {
    final ultimo = widget.serie.length - 1;
    if (_escolhido case final i?) return math.min(i, ultimo);
    final comValor = widget.serie.lastIndexWhere(
      (p) => _medida.valor(p.totais) != 0,
    );
    return comValor < 0 ? ultimo : comValor;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _alturaTela = MediaQuery.sizeOf(context).height;
    _semAnimacao = MediaQuery.disableAnimationsOf(context);
    _rolagem?.removeListener(_agendarAnimacao);
    _rolagem = Scrollable.maybeOf(context)?.position;
    _rolagem?.addListener(_agendarAnimacao);
    if (_semAnimacao) {
      _entrada.value = 1;
    } else {
      _agendarAnimacao();
    }
  }

  @override
  void dispose() {
    _rolagem?.removeListener(_agendarAnimacao);
    _entrada.dispose();
    super.dispose();
  }

  void _agendarAnimacao() {
    if (!_entrada.isDismissed) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => _animarSeVisivel());
  }

  void _animarSeVisivel() {
    if (!mounted || !_entrada.isDismissed) return;
    final area = context.findRenderObject();
    if (area is! RenderBox || !area.hasSize) return;
    final meio = area.localToGlobal(Offset(0, area.size.height / 2)).dy;
    if (meio < _alturaTela) _entrada.forward();
  }

  void _trocarMedida(_Medida medida) {
    setState(() => _medida = medida);
    if (!_semAnimacao) _entrada.forward(from: 0);
  }

  void _selecionar(int indice) {
    final novo = indice.clamp(0, widget.serie.length - 1);
    if (novo == _indice) return;
    HapticFeedback.selectionClick();
    setState(() => _escolhido = novo);
  }

  @override
  Widget build(BuildContext context) {
    final serie = widget.serie;
    if (serie.isEmpty) return const SizedBox.shrink();
    final indice = _indice;
    final dia = formatarData(serie[indice].dia);
    final valores = [for (final p in serie) _medida.valor(p.totais)];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SeletorMedida(medida: _medida, onTrocar: _trocarMedida),
            const SizedBox(height: AppSpacing.md),
            Text(dia, style: AppTextStyles.caption),
            TweenAnimationBuilder<int>(
              tween: IntTween(end: valores[indice]),
              duration: Duration(milliseconds: _semAnimacao ? 0 : 260),
              builder: (context, valor, _) => FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  formatarCentavos(valor),
                  style: AppTextStyles.moneyLarge,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            if (valores.every((v) => v == 0))
              const SizedBox(
                height: _altura,
                child: Center(
                  child: Text(
                    'Nenhum valor neste período',
                    style: AppTextStyles.caption,
                  ),
                ),
              )
            else
              Semantics(
                label:
                    'Gráfico de ${_medida.rotulo} por dia. '
                    '$dia: ${formatarCentavos(valores[indice])}',
                onIncrease: () => _selecionar(indice + 1),
                onDecrease: () => _selecionar(indice - 1),
                child: _grafico(valores, indice),
              ),
          ],
        ),
      ),
    );
  }

  Widget _grafico(List<int> valores, int indice) {
    final escala = _Escala(valores);
    final texto = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3);
    final eixo =
        escala.marcas
            .map((m) => _pintarTexto(_rotuloEixo(m), texto).width)
            .reduce(math.max) +
        AppSpacing.sm;

    return LayoutBuilder(
      builder: (context, limites) {
        final passo = (limites.maxWidth - eixo) / valores.length;
        void tocar(Offset posicao) =>
            _selecionar(((posicao.dx - eixo) / passo).floor());
        return MouseRegion(
          onHover: (e) => tocar(e.localPosition),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTapUp: (d) => tocar(d.localPosition),
            onHorizontalDragStart: (d) => tocar(d.localPosition),
            onHorizontalDragUpdate: (d) => tocar(d.localPosition),
            child: AnimatedBuilder(
              animation: _entrada,
              builder: (context, _) => CustomPaint(
                size: Size(limites.maxWidth, _altura),
                painter: _PintorColunas(
                  dias: [for (final p in widget.serie) p.dia],
                  valores: valores,
                  medida: _medida,
                  escala: escala,
                  larguraEixo: eixo,
                  indice: indice,
                  progresso: _entrada.value,
                  escalaTexto: texto,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SeletorMedida extends StatelessWidget {
  const _SeletorMedida({required this.medida, required this.onTrocar});

  final _Medida medida;
  final ValueChanged<_Medida> onTrocar;

  @override
  Widget build(BuildContext context) {
    const destaque = AppColors.primaryDark;
    return SegmentedButton<_Medida>(
      expandedInsets: EdgeInsets.zero,
      showSelectedIcon: false,
      style: SegmentedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        foregroundColor: AppColors.textPrimary,
        selectedBackgroundColor: destaque,
        selectedForegroundColor: AppColors.textoContrastante(destaque),
        side: const BorderSide(color: AppColors.border),
        textStyle: AppTextStyles.cardSubtitle,
      ),
      segments: [
        for (final m in _Medida.values)
          ButtonSegment(
            value: m,
            label: FittedBox(fit: BoxFit.scaleDown, child: Text(m.rotulo)),
          ),
      ],
      selected: {medida},
      onSelectionChanged: (s) => onTrocar(s.first),
    );
  }
}

/// Limites e marcas do eixo em valores redondos, sempre com o zero.
class _Escala {
  factory _Escala(List<int> valores) {
    final maior = math.max(0, valores.reduce(math.max));
    final menor = math.min(0, valores.reduce(math.min));
    final bruto = math.max((maior - menor) / 4, 1);
    final potencia = math.pow(10, (math.log(bruto) / math.ln10).floor());
    final multiplo = [
      1,
      2,
      5,
      10,
    ].firstWhere((m) => m * potencia >= bruto, orElse: () => 10);
    // No mínimo R$ 1,00 entre as marcas, que não mostram centavos.
    final passo = math.max(100, (multiplo * potencia).round());
    return _Escala._(
      minimo: (menor / passo).floor() * passo,
      maximo: (maior / passo).ceil() * passo,
      passo: passo,
    );
  }

  const _Escala._({
    required this.minimo,
    required this.maximo,
    required this.passo,
  });

  final int minimo;
  final int maximo;
  final int passo;

  Iterable<int> get marcas sync* {
    for (var m = minimo; m <= maximo; m += passo) {
      yield m;
    }
  }
}

String _rotuloEixo(int centavos) {
  final reais = centavos.abs() / 100;
  final sinal = centavos < 0 ? '-' : '';
  if (reais < 1000) return '${sinal}R\$ ${reais.round()}';
  final mil = (reais / 1000)
      .toStringAsFixed(1)
      .replaceAll('.0', '')
      .replaceAll('.', ',');
  return '${sinal}R\$ $mil mil';
}

TextPainter _pintarTexto(
  String texto,
  TextScaler escala, {
  bool destaque = false,
}) => TextPainter(
  text: TextSpan(
    text: texto,
    style: destaque
        ? AppTextStyles.caption.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
          )
        : AppTextStyles.caption,
  ),
  textAlign: TextAlign.center,
  textDirection: TextDirection.ltr,
  textScaler: escala,
)..layout();

class _PintorColunas extends CustomPainter {
  _PintorColunas({
    required this.dias,
    required this.valores,
    required this.medida,
    required this.escala,
    required this.larguraEixo,
    required this.indice,
    required this.progresso,
    required this.escalaTexto,
  });

  final List<DateTime> dias;
  final List<int> valores;
  final _Medida medida;
  final _Escala escala;
  final double larguraEixo;
  final int indice;
  final double progresso;
  final TextScaler escalaTexto;

  static const _semana = ['seg', 'ter', 'qua', 'qui', 'sex', 'sáb', 'dom'];

  String _rotuloDia(DateTime d) {
    final data =
        '${d.day.toString().padLeft(2, '0')}/'
        '${d.month.toString().padLeft(2, '0')}';
    return dias.length <= 7 ? '${_semana[d.weekday - 1]}\n$data' : data;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final alturaRotulo = _pintarTexto(
      _rotuloDia(dias.first),
      escalaTexto,
    ).height;
    const topo = AppSpacing.sm;
    final base = size.height - alturaRotulo - AppSpacing.sm;
    final fator = (base - topo) / (escala.maximo - escala.minimo);
    double y(num valor) => base - (valor - escala.minimo) * fator;

    final passo = (size.width - larguraEixo) / valores.length;
    double centro(int i) => larguraEixo + (i + 0.5) * passo;

    final larguraDestaque = passo.clamp(AppSpacing.xs, AppSpacing.xl * 2);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(
          centro(indice) - larguraDestaque / 2,
          topo,
          centro(indice) + larguraDestaque / 2,
          base,
        ),
        const Radius.circular(AppSpacing.xs),
      ),
      Paint()..color = AppColors.primaryLight.withValues(alpha: 0.4),
    );

    for (final marca in escala.marcas) {
      canvas.drawLine(
        Offset(larguraEixo, y(marca)),
        Offset(size.width, y(marca)),
        Paint()
          ..color = marca == 0 ? AppColors.textSecondary : AppColors.border
          ..strokeWidth = 1,
      );
      final rotulo = _pintarTexto(_rotuloEixo(marca), escalaTexto);
      rotulo.paint(
        canvas,
        Offset(
          larguraEixo - AppSpacing.sm - rotulo.width,
          y(marca) - rotulo.height / 2,
        ),
      );
    }

    final largura = math.min(passo * 0.65, AppSpacing.lg);
    final raio = Radius.circular(math.min(largura / 2, AppSpacing.xs));
    for (final (i, valor) in valores.indexed) {
      if (valor == 0) continue;
      final inicio = i / valores.length * 0.5;
      final crescimento = Curves.easeOutCubic.transform(
        ((progresso - inicio) / 0.5).clamp(0.0, 1.0),
      );
      final ponta = y(valor * crescimento);
      final positivo = valor > 0;
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTRB(
            centro(i) - largura / 2,
            math.min(ponta, y(0)),
            centro(i) + largura / 2,
            math.max(ponta, y(0)),
          ),
          topLeft: positivo ? raio : Radius.zero,
          topRight: positivo ? raio : Radius.zero,
          bottomLeft: positivo ? Radius.zero : raio,
          bottomRight: positivo ? Radius.zero : raio,
        ),
        Paint()
          ..color = medida.cor(valor).withValues(alpha: i == indice ? 1 : 0.6),
      );
    }

    final intervalo = dias.length <= 7 ? 1 : (dias.length / 5).ceil();
    for (var i = 0; i < dias.length; i += intervalo) {
      final rotulo = _pintarTexto(
        _rotuloDia(dias[i]),
        escalaTexto,
        destaque: i == indice,
      );
      final x = math.min(
        centro(i) - rotulo.width / 2,
        size.width - rotulo.width,
      );
      rotulo.paint(canvas, Offset(x, base + AppSpacing.sm));
    }
  }

  @override
  bool shouldRepaint(_PintorColunas antigo) =>
      antigo.valores != valores ||
      antigo.medida != medida ||
      antigo.indice != indice ||
      antigo.progresso != progresso ||
      antigo.escalaTexto != escalaTexto;
}
