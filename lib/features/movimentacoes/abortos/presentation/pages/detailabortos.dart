import 'package:costeira/features/movimentacoes/abortos/presentation/helpers/aborto_display_labels.dart';
import 'package:costeira/features/movimentacoes/domain/entities/aborto_entity.dart';
import 'package:costeira/theme/colors.dart';
import 'package:flutter/material.dart';

class DetailAbortos extends StatelessWidget {
  const DetailAbortos({super.key, required this.aborto});

  final AbortoEntity aborto;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: MyColors.colorPrimary,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
        ),
        title: const Text(
          'Detalhes do aborto',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontFamily: 'Montserrat',
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          children: [
            _InfoField(label: 'Data', value: aborto.data),
            _InfoField(
              label: 'Tipo de lançamento',
              value: abortoTipoLancamentoLabel(aborto),
            ),
            _InfoField(label: 'Potreiro', value: aborto.potreiro?.nome),
            _InfoField(label: 'Lote', value: aborto.lote?.nome),
            _InfoField(label: 'Quantidade', value: abortoQuantidadeDetalhe(aborto)),
            _InfoField(label: 'Peso medio', value: _formatKg(aborto.pesoMedio)),
            _InfoField(label: 'Peso total', value: _formatKg(aborto.pesoTotal)),
            _InfoField(label: 'Observações', value: aborto.obs, maxLines: 4),
            const SizedBox(height: 32),
          ],
        ),
      ),
      ),
    );
  }

  String? _formatKg(double? value) {
    if (value == null) {
      return null;
    }
    return '${value.toStringAsFixed(2)} kg';
  }
}

class _InfoField extends StatelessWidget {
  const _InfoField({required this.label, this.value, this.maxLines = 1});

  final String label;
  final String? value;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final text = value?.trim().isNotEmpty == true ? value!.trim() : '-';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            label,
            style: const TextStyle(
              color: Color(0xFF313131),
              fontSize: 14,
              fontFamily: 'Montserrat',
              fontWeight: FontWeight.w400,
              height: 1.50,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 16),
          decoration: BoxDecoration(
            color: const Color(0xFFEBEBEB),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            text,
            maxLines: maxLines,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFF313131),
              fontSize: 14,
              fontFamily: 'Montserrat',
              fontWeight: FontWeight.w400,
              height: 1.50,
            ),
          ),
        ),
        const SizedBox(height: 18),
      ],
    );
  }
}
