import 'package:costeira/core/config/ws_constantes.dart';
import 'package:costeira/core/storage/sub_user_payload.dart';
import 'package:costeira/features/movimentacoes/nascimento/domain/entities/nascimento_upsert_entity.dart';

class NascimentoUpsertRequestModel {
  const NascimentoUpsertRequestModel._(this.data);

  final Map<String, dynamic> data;

  factory NascimentoUpsertRequestModel.create(
    NascimentoUpsertEntity nascimento,
  ) {
    final brincoMae = nascimento.brincoMae?.trim();
    if (brincoMae != null && brincoMae.isNotEmpty) {
      return NascimentoUpsertRequestModel._(
        withSubUser(
          {
            'token': WSConstantes.token,
            'app_users_id': nascimento.appUsersId,
            'app_fazendas_id': nascimento.appFazendasId,
            'data': nascimento.data,
            'brinco_mae': brincoMae,
            'brinco_cria': nascimento.brincoCria,
            'sexo': nascimento.sexo,
            'peso_total': nascimento.pesoTotal,
            'obs': nascimento.obs,
          }..removeWhere((key, value) => value == null),
        ),
      );
    }

    return NascimentoUpsertRequestModel._(
      withSubUser(
        {
          'token': WSConstantes.token,
          'app_users_id': nascimento.appUsersId,
          'app_fazendas_id': nascimento.appFazendasId,
          'data': nascimento.data,
          'app_potreiros_id': nascimento.appPotreirosId,
          'app_animais_lotes_id': nascimento.appAnimaisLotesId,
          'qtd_machos': nascimento.qtdMachos,
          'qtd_femeas': nascimento.qtdFemeas,
          'peso_total': nascimento.pesoTotal,
          'obs': nascimento.obs,
        }..removeWhere((key, value) => value == null),
      ),
    );
  }

  factory NascimentoUpsertRequestModel.update(
    NascimentoUpsertEntity nascimento,
  ) {
    return NascimentoUpsertRequestModel._(
      withSubUser(
        {
          'token': WSConstantes.token,
          'app_users_id': nascimento.appUsersId,
          'app_fazendas_id': nascimento.appFazendasId,
          'id': nascimento.id,
          'app_potreiros_id': nascimento.appPotreirosId,
          'app_animais_lotes_id': nascimento.appAnimaisLotesId,
          'data': nascimento.data,
          'peso_total': nascimento.pesoTotal,
          'obs': nascimento.obs,
        }..removeWhere((key, value) => value == null),
      ),
    );
  }
}
