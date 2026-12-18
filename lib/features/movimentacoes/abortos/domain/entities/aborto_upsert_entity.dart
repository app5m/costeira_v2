import 'package:costeira/features/movimentacoes/abortos/domain/entities/aborto_upsert_animal_entity.dart';

class AbortoUpsertEntity {
  const AbortoUpsertEntity({
    this.id,
    this.appUsersId,
    this.appFazendasId,
    this.appPotreirosId,
    this.appAnimaisLotesId,
    required this.data,
    this.obs,
    this.brincoMae,
    this.quantidadeAbortos,
    this.animais = const [],
  });

  final int? id;
  final int? appUsersId;
  final int? appFazendasId;
  final int? appPotreirosId;
  final int? appAnimaisLotesId;
  final String data;
  final String? obs;
  final String? brincoMae;
  final int? quantidadeAbortos;
  final List<AbortoUpsertAnimalEntity> animais;

  AbortoUpsertEntity copyWith({
    int? id,
    int? appUsersId,
    int? appFazendasId,
    int? appPotreirosId,
    int? appAnimaisLotesId,
    String? data,
    String? obs,
    String? brincoMae,
    int? quantidadeAbortos,
    List<AbortoUpsertAnimalEntity>? animais,
  }) {
    return AbortoUpsertEntity(
      id: id ?? this.id,
      appUsersId: appUsersId ?? this.appUsersId,
      appFazendasId: appFazendasId ?? this.appFazendasId,
      appPotreirosId: appPotreirosId ?? this.appPotreirosId,
      appAnimaisLotesId: appAnimaisLotesId ?? this.appAnimaisLotesId,
      data: data ?? this.data,
      obs: obs ?? this.obs,
      brincoMae: brincoMae ?? this.brincoMae,
      quantidadeAbortos: quantidadeAbortos ?? this.quantidadeAbortos,
      animais: animais ?? this.animais,
    );
  }
}