import 'package:costeira/core/config/ws_constantes.dart';
import 'package:costeira/core/storage/sub_user_payload.dart';
import 'package:costeira/features/animals/domain/entities/animal_lots_filter_entity.dart';

class AnimalLotsFilterRequestModel {
  const AnimalLotsFilterRequestModel._(this.data);

  final Map<String, dynamic> data;

  factory AnimalLotsFilterRequestModel.fromEntity(
    AnimalLotsFilterEntity filter,
  ) {
    return AnimalLotsFilterRequestModel._(
      withOwnerUser({
        'token': WSConstantes.token,
        'app_users_id': filter.appUsersId,
        'app_fazendas_id': filter.appFazendasId,
        'app_potreiros_id': filter.appPotreirosId,
        'id': filter.id,
        'nome': filter.nome,
      }..removeWhere((key, value) => value == null)),
    );
  }
}
