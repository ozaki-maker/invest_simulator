import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/display_mode.dart';
import '../providers/simulator_provider.dart';
import '../../../core/theme/app_theme.dart';

class ModeSelector extends ConsumerWidget {
  const ModeSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(displayModeProvider);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
      ),
      padding: const EdgeInsets.all(3),
      child: Row(
        children: DisplayMode.values.map((m) {
          final selected = m == mode;
          final color = _modeColor(m);
          return Expanded(
            child: GestureDetector(
              onTap: () => ref.read(displayModeProvider.notifier).state = m,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 7),
                decoration: BoxDecoration(
                  color: selected ? AppColors.surface : Colors.transparent,
                  borderRadius: BorderRadius.circular(6),
                  boxShadow: selected
                      ? const [BoxShadow(color: Color(0x14000000), blurRadius: 4, offset: Offset(0, 1))]
                      : null,
                ),
                child: Text(
                  m.label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    color: selected ? color : AppColors.textMuted,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Color _modeColor(DisplayMode m) => switch (m) {
        DisplayMode.bear => AppColors.pessimistic,
        DisplayMode.neutral => AppColors.accent,
        DisplayMode.bull => AppColors.optimistic,
        DisplayMode.compare => AppColors.textPrimary,
      };
}
