import 'package:costeira/features/movimentacoes/domain/entities/nascimento_entity.dart';
import 'package:costeira/theme/colors.dart';
import 'package:flutter/material.dart';

class DetailNascimento extends StatelessWidget {
  const DetailNascimento({super.key, required this.nascimento});

  final NascimentoEntity nascimento;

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
          'Detalhes do nascimento',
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
            _InfoField(label: 'Data', value: nascimento.data),
            _InfoField(label: 'Piquete', value: nascimento.potreiro?.nome),
            _InfoField(label: 'Lote', value: nascimento.lote?.nome),
            _InfoField(label: 'Quantidade', value: '${nascimento.qtdAnimais}'),
            _InfoField(
              label: 'Machos',
              value: nascimento.qtdMachos?.toString(),
            ),
            _InfoField(
              label: 'Fêmeas',
              value: nascimento.qtdFemeas?.toString(),
            ),
            _InfoField(label: 'Peso médio', value: _formatKg(nascimento.pesoMedio)),
            _InfoField(label: 'Peso total', value: _formatKg(nascimento.pesoTotal)),
            _InfoField(label: 'Observações', value: nascimento.obs, maxLines: 4),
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
            ),
          ),
        ),
        const SizedBox(height: 18),
      ],
    );
  }
}
