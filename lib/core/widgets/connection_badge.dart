import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/conectividade_provider.dart';
import '../theme/app_colors.dart';

class ConnectionBadge extends ConsumerWidget {
  const ConnectionBadge({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final conectado = ref.watch(conectividadeProvider).value ?? false;
    return Tooltip(
      message: conectado ? 'Online' : 'Offline',
      triggerMode: TooltipTriggerMode.tap,
      child: Icon(
        conectado ? Icons.wifi : Icons.wifi_off,
        color: conectado ? AppColors.online : AppColors.offline,
      ),
    );
  }
}
