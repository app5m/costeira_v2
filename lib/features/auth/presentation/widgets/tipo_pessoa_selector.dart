import 'package:costeira/core/config/ws_constantes.dart';
import 'package:costeira/theme/colors.dart';
import 'package:flutter/material.dart';

/// Seleção Pessoa física / Pessoa jurídica (padrão dos chips do app).
class TipoPessoaSelector extends StatelessWidget {
  const TipoPessoaSelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Tipo de pessoa',
          style: TextStyle(
            color: Color(0xFF313131),
            fontSize: 14,
            fontWeight: FontWeight.w400,
            height: 1.5,
            letterSpacing: 0.1,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _Chip(
                label: 'Pessoa física',
                selected: value == WSConstantes.tipoPessoaFisica,
                onTap: () => onChanged(WSConstantes.tipoPessoaFisica),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _Chip(
                label: 'Pessoa jurídica',
                selected: value == WSConstantes.tipoPessoaJuridica,
                onTap: () => onChanged(WSConstantes.tipoPessoaJuridica),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 52,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFD9EDE1) : const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? MyColors.colorPrimary : const Color(0xFFE2E2E2),
            width: selected ? 2 : 1,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: selected ? MyColors.colorPrimary : const Color(0xFF5A5A5A),
            fontSize: 13,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
