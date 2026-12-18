import 'package:costeira/features/financeiro/domain/pendencia_produtivo.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('agrupa parcelas da mesma operação no modelo', () {
    final item = PendenciaProdutivo.fromMap({
      'id': 297,
      'origem': 'produtivo.compra_animais',
      'origem_id': 248,
      'operacao': 'insert',
      'criado_em': '17/12/2026',
      'dados': {'movimentacao_id': 248},
      'titulos': [
        {
          'id': 91,
          'componente': 'parcela_1',
          'descricao': 'Compra #248',
          'valor': '10.00',
          'data_vencimento': '20/12/2026',
        },
        {
          'id': 92,
          'componente': 'parcela_2',
          'descricao': 'Compra #248',
          'valor': '10.00',
          'data_vencimento': '30/12/2026',
        },
      ],
    });

    expect(item.titulos.length, 2);
    expect(item.valorTotal, 20);
    expect(item.rotuloOrigem, 'Compra de animais');
  });

  test('revisao update/delete flags', () {
    final upd = PendenciaProdutivo.fromMap({
      'id': 1,
      'origem': 'produtivo.venda_animais',
      'origem_id': 1,
      'operacao': 'update',
      'criado_em': '',
      'dados': {},
      'titulos': [],
    });
    expect(upd.ehRevisao, isTrue);
    expect(upd.rotuloOperacao, 'Correção');
  });
}