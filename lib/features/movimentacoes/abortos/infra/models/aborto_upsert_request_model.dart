import 'package:costeira/core/config/ws_constantes.dart';
import 'package:costeira/features/movimentacoes/abortos/domain/entities/aborto_upsert_entity.dart';

class AbortoUpsertRequestModel {
  const AbortoUpsertRequestModel._(this.data);

  final Map<String, dynamic> data;

  factory AbortoUpsertRequestModel.create(AbortoUpsertEntity aborto) {
    final brinco = aborto.brincoMae?.trim();
    if (brinco != null && brinco.isNotEmpty) {
      return AbortoUpsertRequestModel._({
        'token': WSConstantes.token,
        'app_users_id': aborto.appUsersId,
        'app_fazendas_id': aborto.appFazendasId,
        'data': aborto.data,
        'brinco_mae': brinco,
        'obs': aborto.obs,
      }..removeWhere((key, value) => value == null));
    }

    return AbortoUpsertRequestModel._({
      'token': WSConstantes.token,
      'app_users_id': aborto.appUsersId,
      'app_fazendas_id': aborto.appFazendasId,
      'data': aborto.data,
      'app_potreiros_id': aborto.appPotreirosId,
      'app_animais_lotes_id': aborto.appAnimaisLotesId,
      'quantidade_abortos': aborto.quantidadeAbortos,
      'obs': aborto.obs,
    }..removeWhere((key, value) => value == null));
  }

  factory AbortoUpsertRequestModel.update(AbortoUpsertEntity aborto) {
    return AbortoUpsertRequestModel._(
      _baseData(aborto)..addAll({'id': aborto.id}),
    );
  }

  static Map<String, dynamic> _baseData(AbortoUpsertEntity aborto) {
    return {
      'token': WSConstantes.token,
      'app_users_id': aborto.appUsersId,
      'app_fazendas_id': aborto.appFazendasId,
      'data': aborto.data,
      'app_potreiros_id': aborto.appPotreirosId,
      'app_animais_lotes_id': aborto.appAnimaisLotesId,
      'obs': aborto.obs,
    }..removeWhere((key, value) => value == null);
  }
}