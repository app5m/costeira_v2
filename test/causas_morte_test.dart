import 'package:costeira/features/movimentacoes/mortes/domain/entities/morte_upsert_entity.dart';
import 'package:costeira/features/movimentacoes/mortes/domain/entities/morte_upsert_animal_entity.dart';
import 'package:costeira/features/movimentacoes/mortes/infra/models/morte_upsert_request_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('create envia causa e potreiro', () {
    final data = MorteUpsertRequestModel.create(
      const MorteUpsertEntity(
        appUsersId: 1,
        appFazendasId: 2,
        idCategoria: 3,
        appCausasMorteId: 3,
        appPotreirosId: 14,
        data: '14/12/2026',
        animais: [MorteUpsertAnimalEntity(id: 101)],
      ),
    ).data;
    expect(data['app_causas_morte_id'], 3);
    expect(data['app_potreiros_id'], 14);
    expect(data['animais'], [
      {'id': 101},
    ]);
  });

  test('create sem causa nao envia chaves nulas', () {
    final data = MorteUpsertRequestModel.create(
      const MorteUpsertEntity(appUsersId: 1, data: '14/12/2026'),
    ).data;
    expect(data.containsKey('app_causas_morte_id'), isFalse);
    expect(data.containsKey('app_potreiros_id'), isFalse);
  });
}
