import 'package:costeira/core/config/ws_constantes.dart';
import 'package:costeira/features/movimentacoes/troca_categoria/domain/entities/troca_categoria_upsert_animal_entity.dart';
import 'package:costeira/features/movimentacoes/troca_categoria/domain/entities/troca_categoria_upsert_entity.dart';

class TrocaCategoriaUpsertRequestModel {
  const TrocaCategoriaUpsertRequestModel._(this.data);

  final Map<String, dynamic> data;

  factory TrocaCategoriaUpsertRequestModel.create(
    TrocaCategoriaUpsertEntity troca,
  ) {
    return TrocaCategoriaUpsertRequestModel._(
      _mutablePayload(troca)..addAll(_animaisPayload(troca)),
    );
  }

  factory TrocaCategoriaUpsertRequestModel.update(
    TrocaCategoriaUpsertEntity troca,
  ) {
    return TrocaCategoriaUpsertRequestModel._(
      _mutablePayload(troca)..addAll({'id': troca.id}),
    );
  }

  static Map<String, dynamic> _mutablePayload(TrocaCategoriaUpsertEntity troca) {
    return {
      'token': WSConstantes.token,
      'app_users_id': troca.appUsersId,
      'app_fazendas_id': troca.appFazendasId,
      'data': troca.data,
      if (troca.catgDestino != null) 'catg_destino': troca.catgDestino,
      if (troca.appAnimaisSubcategoriasId != null)
        'app_animais_subcategorias_id': troca.appAnimaisSubcategoriasId,
      if (troca.condicaoAtual != null) 'condicao_atual': troca.condicaoAtual,
      if (troca.appPotreirosId != null) 'app_potreiros_id': troca.appPotreirosId,
      if (troca.appAnimaisLotesId != null)
        'app_animais_lotes_id': troca.appAnimaisLotesId,
      if (troca.obs != null) 'obs': troca.obs,
    }..removeWhere((key, value) => value == null);
  }

  static Map<String, dynamic> _animaisPayload(TrocaCategoriaUpsertEntity troca) {
    if (troca.animaisIds.isNotEmpty) {
      return {'animais': troca.animaisIds};
    }
    if (troca.animais.isEmpty) {
      return const {};
    }
    return {
      'animais': troca.animais.map(_animalToJson).toList(growable: false),
    };
  }

  static Map<String, dynamic> _animalToJson(
    TrocaCategoriaUpsertAnimalEntity animal,
  ) {
    return {'id': animal.id};
  }
}