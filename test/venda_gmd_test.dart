import 'package:costeira/features/movimentacoes/infra/models/venda_gmd_model.dart';
import 'package:costeira/features/movimentacoes/vendas/domain/entities/venda_gmd_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('formata GMD e indisponivel', () {
    expect(formatarGmdKgDia(1.256), '1,26 kg/dia');
    expect(formatarGmdKgDia(null), 'Indisponível');
  });

  test('parse gmd_venda com animais', () {
    final gmd = VendaGmdModel.maybeFromJson({
      'gmd_kg_dia': 1.5,
      'animais': {
        '7': {'gmd_kg_dia': 1.2, 'peso_referencia_kg': 390, 'qtd_dias': 30},
        '8': {'gmd_kg_dia': null},
      },
    })!;
    expect(gmd.gmdKgDia, 1.5);
    expect(gmd.animal(id: 7)?.gmdKgDia, 1.2);
    expect(gmd.animal(id: 7)?.qtdDias, 30);
    expect(gmd.animal(id: 8)?.gmdKgDia, isNull);
    expect(VendaGmdModel.maybeFromJson(null), isNull);
  });
}
