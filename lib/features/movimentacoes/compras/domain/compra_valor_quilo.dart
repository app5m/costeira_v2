import 'package:costeira/core/input_formatters/brazilian_currency_input_formatter.dart';
import 'package:costeira/features/movimentacoes/domain/entities/compra_entity.dart';

/// Texto exibido quando não dá para calcular o valor por quilo.
const String valorPorQuiloIndisponivel = 'Indisponível';

/// Valor por quilo: `valor / peso`. Peso ausente ou zero → "Indisponível".
String formatarValorPorQuilo({double? valor, double? peso}) {
  if (valor == null || peso == null || peso <= 0 || valor <= 0) {
    return valorPorQuiloIndisponivel;
  }
  return '${BrazilianCurrency.format(valor / peso)}/kg';
}

/// Compra salva por cabeça: `valor_total_raw ÷ peso_total`.
String? valorPorQuiloDaCompra(CompraEntity compra) {
  if (compra.tipoCompra == 'kg') {
    return null;
  }
  return formatarValorPorQuilo(
    valor: compra.valorTotalRaw,
    peso: compra.pesoTotal,
  );
}
