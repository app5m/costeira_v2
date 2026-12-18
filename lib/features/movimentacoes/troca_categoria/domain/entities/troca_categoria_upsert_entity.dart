import 'package:costeira/features/movimentacoes/troca_categoria/domain/entities/troca_categoria_upsert_animal_entity.dart';

class TrocaCategoriaUpsertEntity {
  const TrocaCategoriaUpsertEntity({
    this.id,
    this.appUsersId,
    this.appFazendasId,
    required this.data,
    this.catgDestino,
    this.appAnimaisSubcategoriasId,
    this.condicaoAtual,
    this.appPotreirosId,
    this.appAnimaisLotesId,
    this.obs,
    this.animaisIds = const [],
    this.animais = const [],
  });

  final int? id;
  final int? appUsersId;
  final int? appFazendasId;
  final String data;
  final int? catgDestino;
  final int? appAnimaisSubcategoriasId;
  final String? condicaoAtual;
  final int? appPotreirosId;
  final int? appAnimaisLotesId;
  final String? obs;

  /// IDs para o contrato novo (`animais: [1,2]`).
  final List<int> animaisIds;

  /// Mantido para cache offline legado.
  final List<TrocaCategoriaUpsertAnimalEntity> animais;

  TrocaCategoriaUpsertEntity copyWith({
    int? id,
    int? appUsersId,
    int? appFazendasId,
    String? data,
    int? catgDestino,
    int? appAnimaisSubcategoriasId,
    String? condicaoAtual,
    int? appPotreirosId,
    int? appAnimaisLotesId,
    String? obs,
    List<int>? animaisIds,
    List<TrocaCategoriaUpsertAnimalEntity>? animais,
  }) {
    return TrocaCategoriaUpsertEntity(
      id: id ?? this.id,
      appUsersId: appUsersId ?? this.appUsersId,
      appFazendasId: appFazendasId ?? this.appFazendasId,
      data: data ?? this.data,
      catgDestino: catgDestino ?? this.catgDestino,
      appAnimaisSubcategoriasId:
          appAnimaisSubcategoriasId ?? this.appAnimaisSubcategoriasId,
      condicaoAtual: condicaoAtual ?? this.condicaoAtual,
      appPotreirosId: appPotreirosId ?? this.appPotreirosId,
      appAnimaisLotesId: appAnimaisLotesId ?? this.appAnimaisLotesId,
      obs: obs ?? this.obs,
      animaisIds: animaisIds ?? this.animaisIds,
      animais: animais ?? this.animais,
    );
  }
}