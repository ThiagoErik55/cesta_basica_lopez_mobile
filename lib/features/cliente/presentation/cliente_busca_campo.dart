import 'package:material_ui/material_ui.dart';
 
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
 
class ClienteBuscaCampo extends StatelessWidget {
  const ClienteBuscaCampo({
    super.key,
    required this.onChanged,
    this.onMicrofone,
    this.controller,
  });
 
  final ValueChanged<String> onChanged;
 

  final VoidCallback? onMicrofone;
 
  final TextEditingController? controller;
 
  @override
  Widget build(BuildContext context) {
    final fundo = AppColors.border.withValues(alpha: 0.5);
    final borda = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      borderSide: BorderSide.none,
    );
 
    return TextField(
      controller: controller,
      onChanged: onChanged,
      style: AppTextStyles.body,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Buscar cliente por nome ou CNPJ...',
        hintStyle: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
        filled: true,
        fillColor: fundo,
        prefixIcon: const Icon(Icons.search, color: AppColors.textPrimary),
        suffixIcon: IconButton(
          onPressed: onMicrofone,
          icon: const Icon(Icons.mic, color: AppColors.textSecondary),
          tooltip: 'Buscar por voz',
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        border: borda,
        enabledBorder: borda,
        focusedBorder: borda,
      ),
    );
  }
}
 