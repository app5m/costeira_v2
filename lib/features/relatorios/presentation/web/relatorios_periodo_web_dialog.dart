import 'package:costeira/core/components/web_dialog_frame.dart';
import 'package:costeira/features/relatorios/presentation/relatorios_controller.dart';
import 'package:costeira/features/relatorios/presentation/widgets/relatorio_ui.dart';
import 'package:flutter/material.dart';

class RelatoriosPeriodoWebDialog extends StatefulWidget {
  const RelatoriosPeriodoWebDialog({super.key, required this.controller});

  final RelatoriosController controller;

  @override
  State<RelatoriosPeriodoWebDialog> createState() =>
      _RelatoriosPeriodoWebDialogState();
}

class _RelatoriosPeriodoWebDialogState
    extends State<RelatoriosPeriodoWebDialog> {
  late DateTime _dataDe;
  late DateTime _dataAte;

  DateTime get _hoje {
    final agora = DateTime.now();
    return DateTime(agora.year, agora.month, agora.day);
  }

  DateTime get _minimo => DateTime(_hoje.year - 10);
  DateTime get _maximo => DateTime(_hoje.year + 2, 12, 31);

  @override
  void initState() {
    super.initState();
    final hoje = _hoje;
    _dataDe = _clamp(
      widget.controller.dataDe ?? DateTime(hoje.year, hoje.month, 1),
      _minimo,
      _maximo,
    );
    _dataAte = _clamp(widget.controller.dataAte ?? hoje, _dataDe, _maximo);
  }

  DateTime _clamp(DateTime valor, DateTime inicio, DateTime fim) {
    if (valor.isBefore(inicio)) return inicio;
    if (valor.isAfter(fim)) return fim;
    return valor;
  }

  Future<void> _selecionar({required bool inicio}) async {
    final selecionada = await showDatePicker(
      context: context,
      initialDate: inicio ? _dataDe : _dataAte,
      firstDate: inicio ? _minimo : _dataDe,
      lastDate: _maximo,
      helpText: inicio ? 'Data início' : 'Data fim',
    );
    if (selecionada == null || !mounted) return;
    setState(() {
      if (inicio) {
        _dataDe = selecionada;
        if (_dataAte.isBefore(_dataDe)) _dataAte = _dataDe;
      } else {
        _dataAte = selecionada;
      }
    });
  }

  Future<void> _aplicar() async {
    final controller = widget.controller;
    Navigator.of(context).pop(true);
    controller.setDatas(_dataDe, _dataAte);
    await controller.aplicarPeriodoPersonalizado();
  }

  @override
  Widget build(BuildContext context) {
    return WebDialogFrame(
      title: 'Período personalizado',
      width: 540,
      maxHeight: 420,
      bodyPadding: const EdgeInsets.fromLTRB(28, 10, 28, 24),
      footer: Padding(
        padding: const EdgeInsets.fromLTRB(28, 16, 28, 24),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            OutlinedButton(
              onPressed: () => Navigator.of(context).pop(false),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(120, 46),
                foregroundColor: RelatorioCores.verde,
              ),
              child: const Text('Cancelar'),
            ),
            const SizedBox(width: 12),
            ElevatedButton(
              onPressed: _aplicar,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(120, 46),
                elevation: 0,
                backgroundColor: RelatorioCores.verde,
                foregroundColor: Colors.white,
              ),
              child: const Text('Aplicar'),
            ),
          ],
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 430;
          final campos = [
            _CampoData(
              rotulo: 'Data inicial',
              data: _dataDe,
              onTap: () => _selecionar(inicio: true),
            ),
            _CampoData(
              rotulo: 'Data final',
              data: _dataAte,
              onTap: () => _selecionar(inicio: false),
            ),
          ];
          if (compact) {
            return Column(
              children: [campos.first, const SizedBox(height: 16), campos.last],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: campos.first),
              const SizedBox(width: 14),
              Expanded(child: campos.last),
            ],
          );
        },
      ),
    );
  }
}

class _CampoData extends StatelessWidget {
  const _CampoData({
    required this.rotulo,
    required this.data,
    required this.onTap,
  });

  final String rotulo;
  final DateTime data;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final valor =
        '${data.day.toString().padLeft(2, '0')}/${data.month.toString().padLeft(2, '0')}/${data.year}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(rotulo, style: tituloSecaoRelatorio),
        const SizedBox(height: 7),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: const Color(0xFFF4F4F4),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFE0E2DE)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    valor,
                    style: const TextStyle(
                      fontFamily: 'Montserrat',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: RelatorioCores.texto,
                    ),
                  ),
                ),
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 17,
                  color: RelatorioCores.verde,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
