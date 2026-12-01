import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

class CampoBento extends StatefulWidget {
  const CampoBento({
    required this.rotulo,
    required this.icone,
    required this.controller,
    this.validator,
    this.erro,
    this.dica,
    this.onChanged,
    this.prefixo,
    this.keyboardType = TextInputType.text,
    this.textCapitalization = TextCapitalization.none,
    this.textInputAction = TextInputAction.next,
    this.formatador,
    this.onSubmitted,
    this.destaque = false,
    super.key,
  });

  final String rotulo;
  final IconData icone;
  final TextEditingController controller;
  final FormFieldValidator<String>? validator;

  /// Erro controlado por quem usa o campo fora de um [Form].
  final String? erro;
  final String? dica;
  final ValueChanged<String>? onChanged;
  final String? prefixo;
  final TextInputType keyboardType;
  final TextCapitalization textCapitalization;
  final TextInputAction textInputAction;
  final TextInputFormatter? formatador;
  final VoidCallback? onSubmitted;
  final bool destaque;

  @override
  State<CampoBento> createState() => _CampoBentoState();
}

class _CampoBentoState extends State<CampoBento> {
  final _foco = FocusNode();

  @override
  void dispose() {
    _foco.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final enviar = widget.onSubmitted;
    return Card(
      child: InkWell(
        onTap: _foco.requestFocus,
        canRequestFocus: false,
        excludeFromSemantics: true,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.sm,
            children: [
              ExcludeSemantics(
                child: Row(
                  spacing: AppSpacing.sm,
                  children: [
                    Icon(widget.icone, color: AppColors.primary),
                    Expanded(
                      child: Text(widget.rotulo, style: AppTextStyles.caption),
                    ),
                  ],
                ),
              ),
              FormField<String>(
                validator: (_) =>
                    widget.validator?.call(widget.controller.text),
                builder: (campo) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      label: widget.rotulo,
                      child: TextField(
                        controller: widget.controller,
                        focusNode: _foco,
                        style: widget.destaque
                            ? AppTextStyles.screenTitle
                            : AppTextStyles.cardTitle,
                        minLines: 1,
                        maxLines: 2,
                        keyboardType: widget.keyboardType,
                        textCapitalization: widget.textCapitalization,
                        textInputAction: widget.textInputAction,
                        inputFormatters: [
                          FilteringTextInputFormatter.singleLineFormatter,
                          ?widget.formatador,
                        ],
                        onChanged: widget.onChanged,
                        onSubmitted: enviar == null ? null : (_) => enviar(),
                        decoration: InputDecoration(
                          isDense: true,
                          filled: false,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.xs,
                          ),
                          prefixText: widget.prefixo,
                          hintText: widget.dica,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: const UnderlineInputBorder(
                            borderSide: BorderSide(
                              color: AppColors.primary,
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (campo.errorText ?? widget.erro case final erro?)
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          erro,
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.statusInadimplente,
                          ),
                        ),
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
