import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/simulator_provider.dart';
import '../../../core/theme/app_theme.dart';

class InputCard extends ConsumerStatefulWidget {
  const InputCard({super.key});

  @override
  ConsumerState<InputCard> createState() => _InputCardState();
}

class _InputCardState extends ConsumerState<InputCard> {
  late final TextEditingController _principalCtrl;
  late final TextEditingController _monthlyCtrl;
  late final TextEditingController _yearsCtrl;
  late final TextEditingController _rateCtrl;

  @override
  void initState() {
    super.initState();
    final inputs = ref.read(simInputsProvider);
    _principalCtrl = TextEditingController(text: inputs.principal.toString());
    _monthlyCtrl = TextEditingController(text: inputs.monthly.toString());
    _yearsCtrl = TextEditingController(text: inputs.years.toString());
    _rateCtrl = TextEditingController(text: inputs.avgRate.toString());
  }

  @override
  void dispose() {
    _principalCtrl.dispose();
    _monthlyCtrl.dispose();
    _yearsCtrl.dispose();
    _rateCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _Card(
      title: '条件を入力',
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _NumField(
                  label: '初期投資額',
                  controller: _principalCtrl,
                  prefix: '¥',
                  isDecimal: false,
                  onChanged: (v) {
                    final n = int.tryParse(v);
                    if (n != null) ref.read(simInputsProvider.notifier).setPrincipal(n);
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _NumField(
                  label: '毎月の積立額',
                  controller: _monthlyCtrl,
                  prefix: '¥',
                  isDecimal: false,
                  onChanged: (v) {
                    final n = int.tryParse(v);
                    if (n != null) ref.read(simInputsProvider.notifier).setMonthly(n);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _NumField(
                  label: '運用年数',
                  controller: _yearsCtrl,
                  suffix: '年',
                  isDecimal: false,
                  onChanged: (v) {
                    final n = int.tryParse(v);
                    if (n != null) ref.read(simInputsProvider.notifier).setYears(n);
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _NumField(
                  label: '目標平均年利',
                  controller: _rateCtrl,
                  suffix: '%',
                  isDecimal: true,
                  onChanged: (v) {
                    final n = double.tryParse(v);
                    if (n != null) ref.read(simInputsProvider.notifier).setAvgRate(n);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NumField extends StatelessWidget {
  const _NumField({
    required this.label,
    required this.controller,
    required this.onChanged,
    required this.isDecimal,
    this.prefix,
    this.suffix,
  });

  final String label;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final bool isDecimal;
  final String? prefix;
  final String? suffix;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      keyboardType: TextInputType.numberWithOptions(decimal: isDecimal),
      inputFormatters: [
        if (isDecimal)
          FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*'))
        else
          FilteringTextInputFormatter.digitsOnly,
      ],
      style: GoogleFonts.jetBrainsMono(
        fontSize: 17,
        fontWeight: FontWeight.w500,
        color: AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        labelText: label,
        prefixText: prefix,
        suffixText: suffix,
        prefixStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 15),
        suffixStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
      ),
    );
  }
}

// 共通カードシェル
class _Card extends StatelessWidget {
  const _Card({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
        boxShadow: const [BoxShadow(color: Color(0x0A000000), blurRadius: 4, offset: Offset(0, 1))],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary, letterSpacing: 0.8),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

