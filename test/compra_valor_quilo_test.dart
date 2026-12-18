import 'package:costeira/features/movimentacoes/compras/domain/compra_valor_quilo.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('valor por quilo = valor / peso', () {
    expect(
      formatarValorPorQuilo(valor: 2400, peso: 300).replaceAll('\u00a0', ' '),
      'R\$ 8,00/kg',
    );
    expect(
      formatarValorPorQuilo(valor: 1000, peso: 30).replaceAll('\u00a0', ' '),
      'R\$ 33,33/kg',
    );
  });

  test('peso ausente ou zero = Indisponível', () {
    expect(formatarValorPorQuilo(valor: 1000, peso: null), 'Indisponível');
    expect(formatarValorPorQuilo(valor: 1000, peso: 0), 'Indisponível');
    expect(formatarValorPorQuilo(valor: null, peso: 10), 'Indisponível');
  });
}
