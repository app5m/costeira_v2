import 'package:costeira/core/api/api_exception.dart';
import 'package:costeira/core/components/app_snack.dart';
import 'package:costeira/core/input_formatters/brazilian_currency_input_formatter.dart';
import 'package:costeira/features/financeiro/domain/financeiro_mock.dart';
import 'package:costeira/features/financeiro/domain/pendencia_produtivo.dart';
import 'package:costeira/features/financeiro/presentation/widgets/financeiro_ui.dart';
import 'package:flutter/material.dart';

Future<void> executarConfirmarPendenciaProdutivo(
  BuildContext context,
  FinanceiroLoja loja,
  PendenciaProdutivo item,
) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Confirmar lançamento?'),
      content: Text(
        'Aprovar ${item.titulos.length} título(s) de ${item.rotuloOrigem} #${item.origemId}.',
        style: const TextStyle(fontFamily: 'Montserrat', fontSize: 13),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Voltar')),
        TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Confirmar')),
      ],
    ),
  );
  if (ok != true || !context.mounted) return;
  try {
    await loja.confirmarPendenciaProdutivo(item);
    if (!context.mounted) return;
    AppSnackBar.show(context: context, message: 'Lançamento confirmado.', isError: false);
  } on ApiException catch (error) {
    if (!context.mounted) return;
    AppSnackBar.show(context: context, message: error.message);
  }
}

Future<void> executarBaixaPendenciaProdutivo(
  BuildContext context,
  FinanceiroLoja loja,
  PendenciaProdutivo item,
  TituloPendenciaProdutivo titulo,
) async {
  final contas = loja.contas.where((c) => c.ativa).toList();
  if (contas.isEmpty) {
    AppSnackBar.show(context: context, message: 'Cadastre uma conta ativa no Financeiro.');
    return;
  }
  int? contaId = contas.first.id;
  final valorCtrl = TextEditingController(text: BrazilianCurrency.format(titulo.valor));
  final dataCtrl = TextEditingController(text: _hoje());
  final motivoCtrl = TextEditingController();

  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setLocal) => AlertDialog(
        title: Text(item.entrada ? 'Registrar recebimento' : 'Registrar pagamento'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                titulo.descricao,
                style: const TextStyle(fontFamily: 'Montserrat', fontSize: 13),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                value: contaId,
                decoration: decoracaoCampo('Conta'),
                items: [
                  for (final c in contas)
                    DropdownMenuItem(value: c.id, child: Text(c.nome)),
                ],
                onChanged: (v) => setLocal(() => contaId = v),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: dataCtrl,
                decoration: decoracaoCampo('Data'),
                inputFormatters: [mascaraData()],
              ),
              const SizedBox(height: 8),
              TextField(
                controller: valorCtrl,
                decoration: decoracaoCampo('Valor'),
                keyboardType: tecladoMoeda,
                inputFormatters: [mascaraMoeda],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Voltar')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Confirmar')),
        ],
      ),
    ),
  );
  if (ok != true || contaId == null || !context.mounted) {
    valorCtrl.dispose();
    dataCtrl.dispose();
    motivoCtrl.dispose();
    return;
  }
  final data = dataCtrl.text.trim();
  final valor = BrazilianCurrency.parse(valorCtrl.text);
  valorCtrl.dispose();
  dataCtrl.dispose();
  motivoCtrl.dispose();
  if (valor == null || valor <= 0) {
    AppSnackBar.show(context: context, message: 'Informe o valor.');
    return;
  }
  try {
    await loja.registrarBaixaTituloPendencia(
      titulo: titulo,
      entrada: item.entrada,
      contaId: contaId!,
      data: data,
      valor: valor.toStringAsFixed(2),
    );
    if (!context.mounted) return;
    AppSnackBar.show(context: context, message: 'Baixa registrada.', isError: false);
  } on ApiException catch (error) {
    if (!context.mounted) return;
    AppSnackBar.show(context: context, message: error.message);
  }
}

Future<void> executarConfirmarRevisaoProdutivo(
  BuildContext context,
  FinanceiroLoja loja,
  PendenciaProdutivo item,
) async {
  final dataCtrl = TextEditingController(text: _hoje());
  final motivoCtrl = TextEditingController(text: '${item.rotuloOperacao} ${item.rotuloOrigem}');
  final avisoEstorno = item.requerAvisoEstorno ||
      (item.ehRevisao && item.titulos.isNotEmpty);

  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text('Confirmar ${item.rotuloOperacao.toLowerCase()}?'),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${item.rotuloOrigem} #${item.origemId}',
              style: const TextStyle(fontFamily: 'Montserrat', fontWeight: FontWeight.w600),
            ),
            if (avisoEstorno) ...[
              const SizedBox(height: 12),
              const Text(
                'Há pagamento ou recebimento a estornar antes de aplicar esta revisão.',
                style: TextStyle(
                  fontFamily: 'Montserrat',
                  fontSize: 12,
                  color: Color(0xFFB8860B),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 12),
            TextField(
              controller: dataCtrl,
              decoration: decoracaoCampo('Data'),
              inputFormatters: [mascaraData()],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: motivoCtrl,
              decoration: decoracaoCampo('Motivo'),
              maxLines: 2,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Voltar')),
        TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Confirmar')),
      ],
    ),
  );
  final data = dataCtrl.text.trim();
  final motivo = motivoCtrl.text.trim();
  dataCtrl.dispose();
  motivoCtrl.dispose();
  if (ok != true || !context.mounted) return;
  if (motivo.isEmpty) {
    AppSnackBar.show(context: context, message: 'Informe o motivo.');
    return;
  }
  try {
    await loja.confirmarRevisaoPendenciaProdutivo(
      item: item,
      data: data,
      motivo: motivo,
    );
    if (!context.mounted) return;
    AppSnackBar.show(context: context, message: 'Revisão confirmada.', isError: false);
  } on ApiException catch (error) {
    if (!context.mounted) return;
    AppSnackBar.show(context: context, message: error.message);
  }
}

String _hoje() {
  final agora = DateTime.now();
  return '${agora.day.toString().padLeft(2, '0')}/${agora.month.toString().padLeft(2, '0')}/${agora.year}';
}