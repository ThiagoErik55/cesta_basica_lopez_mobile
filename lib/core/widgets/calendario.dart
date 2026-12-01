import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import '../utils/formatadores.dart';

const _destaque = AppColors.primaryDark;
final _textoDestaque = AppColors.textoContrastante(_destaque);

Future<DateTime?> mostrarCalendario(
  BuildContext context, {
  required DateTime dataInicial,
  required DateTime primeiraData,
  required DateTime ultimaData,
  required String titulo,
}) => _abrirModal(
  context,
  _ModalDia(
    dataInicial: DateUtils.dateOnly(dataInicial),
    primeiraData: primeiraData,
    ultimaData: ultimaData,
    titulo: titulo,
  ),
);

Future<DateTimeRange?> mostrarCalendarioPeriodo(
  BuildContext context, {
  required DateTimeRange periodoInicial,
  required DateTime primeiraData,
  required DateTime ultimaData,
  required String titulo,
}) => _abrirModal(
  context,
  _ModalPeriodo(
    periodoInicial: DateUtils.datesOnly(periodoInicial),
    primeiraData: primeiraData,
    ultimaData: ultimaData,
    titulo: titulo,
  ),
);

Future<T?> _abrirModal<T>(BuildContext context, Widget modal) => showDialog<T>(
  context: context,
  animationStyle: MediaQuery.disableAnimationsOf(context)
      ? AnimationStyle.noAnimation
      : const AnimationStyle(
          duration: Duration(milliseconds: 300),
          reverseDuration: Duration(milliseconds: 220),
        ),
  builder: (context) {
    final animacao = ModalRoute.of(context)!.animation!
        .drive(CurveTween(curve: Curves.easeOutCubic));
    return SlideTransition(
      position: animacao.drive(
        Tween(begin: const Offset(0, 0.08), end: Offset.zero),
      ),
      child: ScaleTransition(
        scale: animacao.drive(Tween(begin: 0.9, end: 1)),
        child: DatePickerTheme(data: _temaCalendario, child: modal),
      ),
    );
  },
);

class _ModalDia extends StatefulWidget {
  const _ModalDia({
    required this.dataInicial,
    required this.primeiraData,
    required this.ultimaData,
    required this.titulo,
  });

  final DateTime dataInicial;
  final DateTime primeiraData;
  final DateTime ultimaData;
  final String titulo;

  @override
  State<_ModalDia> createState() => _ModalDiaState();
}

class _ModalDiaState extends State<_ModalDia> {
  late DateTime _data = widget.dataInicial;

  @override
  Widget build(BuildContext context) {
    return _Moldura(
      titulo: widget.titulo,
      cabecalho: Text(
        formatarData(_data),
        style: AppTextStyles.screenTitle.copyWith(color: _textoDestaque),
      ),
      calendario: CalendarDatePicker(
        initialDate: widget.dataInicial,
        firstDate: widget.primeiraData,
        lastDate: widget.ultimaData,
        onDateChanged: (data) => setState(() => _data = data),
      ),
      onSalvar: () => Navigator.of(context).pop(_data),
    );
  }
}

class _ModalPeriodo extends StatefulWidget {
  const _ModalPeriodo({
    required this.periodoInicial,
    required this.primeiraData,
    required this.ultimaData,
    required this.titulo,
  });

  final DateTimeRange periodoInicial;
  final DateTime primeiraData;
  final DateTime ultimaData;
  final String titulo;

  @override
  State<_ModalPeriodo> createState() => _ModalPeriodoState();
}

class _ModalPeriodoState extends State<_ModalPeriodo> {
  late DateTime _inicio = widget.periodoInicial.start;
  late DateTime _fim = widget.periodoInicial.end;
  bool _editandoFim = false;

  void _escolher(DateTime data) => setState(() {
    if (_editandoFim) {
      _fim = data;
      return;
    }
    // Trocar o ano também chama este método, antes da escolha do dia.
    _editandoFim = data.year == _inicio.year;
    _inicio = data;
    if (_fim.isBefore(data)) _fim = data;
  });

  @override
  Widget build(BuildContext context) {
    return _Moldura(
      titulo: widget.titulo,
      cabecalho: Row(
        spacing: AppSpacing.sm,
        children: [
          for (final (rotulo, data, ehFim) in [
            ('De', _inicio, false),
            ('Até', _fim, true),
          ])
            Expanded(
              child: _CampoData(
                rotulo: rotulo,
                data: data,
                selecionado: _editandoFim == ehFim,
                onTap: () => setState(() => _editandoFim = ehFim),
              ),
            ),
        ],
      ),
      calendario: CalendarDatePicker(
        key: ValueKey(_editandoFim),
        initialDate: _editandoFim ? _fim : _inicio,
        firstDate: _editandoFim ? _inicio : widget.primeiraData,
        lastDate: widget.ultimaData,
        onDateChanged: _escolher,
      ),
      onSalvar: () =>
          Navigator.of(context).pop(DateTimeRange(start: _inicio, end: _fim)),
    );
  }
}

class _CampoData extends StatelessWidget {
  const _CampoData({
    required this.rotulo,
    required this.data,
    required this.selecionado,
    required this.onTap,
  });

  final String rotulo;
  final DateTime data;
  final bool selecionado;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cor = selecionado ? AppColors.textPrimary : _textoDestaque;
    return Semantics(
      button: true,
      selected: selecionado,
      child: Material(
        color: selecionado ? AppColors.primaryLight : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          side: const BorderSide(color: AppColors.primaryLight),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(rotulo, style: AppTextStyles.caption.copyWith(color: cor)),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    formatarData(data),
                    style: AppTextStyles.cardTitle.copyWith(color: cor),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Moldura extends StatelessWidget {
  const _Moldura({
    required this.titulo,
    required this.cabecalho,
    required this.calendario,
    required this.onSalvar,
  });

  final String titulo;
  final Widget cabecalho;
  final Widget calendario;
  final VoidCallback onSalvar;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.surface,
      insetPadding: const EdgeInsets.all(AppSpacing.md),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                color: _destaque,
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.sm,
                  children: [
                    Text(
                      titulo,
                      style: AppTextStyles.body.copyWith(color: _textoDestaque),
                    ),
                    cabecalho,
                  ],
                ),
              ),
              calendario,
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  0,
                  AppSpacing.md,
                  AppSpacing.md,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      style: TextButton.styleFrom(foregroundColor: _destaque),
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Cancelar'),
                    ),
                    IconButton.filled(
                      tooltip: 'Salvar',
                      style: IconButton.styleFrom(
                        backgroundColor: _destaque,
                        foregroundColor: _textoDestaque,
                      ),
                      icon: const Icon(Icons.check),
                      onPressed: onSalvar,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final _temaCalendario = () {
  final fundo = WidgetStateProperty.resolveWith<Color?>(
    (estados) => estados.contains(WidgetState.selected) ? _destaque : null,
  );
  final texto = WidgetStateProperty.resolveWith<Color?>(
    (estados) => estados.contains(WidgetState.selected) ? _textoDestaque : null,
  );
  final textoHoje = WidgetStateProperty.resolveWith<Color?>((estados) {
    if (estados.contains(WidgetState.selected)) return _textoDestaque;
    if (estados.contains(WidgetState.disabled)) return null;
    return _destaque;
  });

  return DatePickerThemeData(
    dividerColor: AppColors.border,
    dayBackgroundColor: fundo,
    dayForegroundColor: texto,
    todayBackgroundColor: fundo,
    todayForegroundColor: textoHoje,
    todayBorder: BorderSide.none,
    yearBackgroundColor: fundo,
    yearForegroundColor: texto,
  );
}();
