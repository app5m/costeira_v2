import 'package:costeira/features/animals/domain/animal_condicao.dart';
import 'package:costeira/features/animals/domain/entities/animal_upsert_entity.dart';
import 'package:costeira/features/animals/infra/models/animal_upsert_request_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('opcoes por fase seguem COMBINACOES_VALIDAS', () {
    expect(AnimalCondicao.opcoes(10), ['engorda', 'descarte', 'vazia', 'prenhe']);
    expect(AnimalCondicao.opcoes(11), [
      'descarte',
      'cut',
      'engorda',
      'prenhe',
      'vazia',
      'parida',
    ]);
    expect(AnimalCondicao.opcoes(4), ['engorda']);
    expect(AnimalCondicao.opcoes(5), ['engorda']);
    expect(AnimalCondicao.opcoes(6), ['reproducao', 'descarte', 'engorda']);
    for (final semStatus in [1, 2, 3, 7, 8, 9]) {
      expect(AnimalCondicao.opcoes(semStatus), isEmpty);
    }
    expect(AnimalCondicao.opcoes(null), isEmpty);
  });

  test('rotulos e normalizacao', () {
    expect(AnimalCondicao.rotulo('prenhe'), 'Prenha');
    expect(AnimalCondicao.rotulo('cut'), 'CUT');
    expect(AnimalCondicao.rotulo(null), isNull);
    expect(AnimalCondicao.normalizar(10, 'cut'), isNull);
    expect(AnimalCondicao.normalizar(11, 'CUT'), 'cut');
    expect(AnimalCondicao.normalizar(7, 'prenhe'), isNull);
  });

  test('payload de cadastro envia condicao_atual e fazenda', () {
    final data = AnimalUpsertRequestModel.create(
      const AnimalUpsertEntity(
        appUsersId: 450,
        appFazendasId: 451,
        appAnimaisCategoriasId: 6,
        appAnimaisSubcategoriasId: 10,
        sexo: 2,
        brinco: 'X',
        condicaoAtual: 'prenhe',
      ),
    ).data;
    expect(data['condicao_atual'], 'prenhe');
    expect(data['app_fazendas_id'], 451);
    expect(data.containsKey('status'), isFalse);
  });

  test('payload de edicao envia condicao_atual null para limpar', () {
    final data = AnimalUpsertRequestModel.update(
      const AnimalUpsertEntity(
        id: 1,
        appUsersId: 450,
        appAnimaisCategoriasId: 5,
        sexo: 2,
      ),
    ).data;
    expect(data.containsKey('condicao_atual'), isTrue);
    expect(data['condicao_atual'], isNull);
  });
}
