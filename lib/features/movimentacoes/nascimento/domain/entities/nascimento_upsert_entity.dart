class NascimentoUpsertEntity {
  const NascimentoUpsertEntity({
    this.id,
    this.appUsersId,
    this.appFazendasId,
    this.appPotreirosId,
    this.appAnimaisLotesId,
    required this.data,
    this.pesoTotal,
    this.obs,
    this.sexo,
    this.brincoMae,
    this.brincoCria,
    this.qtdMachos,
    this.qtdFemeas,
  });

  final int? id;
  final int? appUsersId;
  final int? appFazendasId;
  final int? appPotreirosId;
  final int? appAnimaisLotesId;
  final String data;
  final String? pesoTotal;
  final String? obs;
  final int? sexo;
  final String? brincoMae;
  final String? brincoCria;
  final int? qtdMachos;
  final int? qtdFemeas;

  NascimentoUpsertEntity copyWith({
    int? id,
    int? appUsersId,
    int? appFazendasId,
    int? appPotreirosId,
    int? appAnimaisLotesId,
    String? data,
    String? pesoTotal,
    String? obs,
    int? sexo,
    String? brincoMae,
    String? brincoCria,
    int? qtdMachos,
    int? qtdFemeas,
  }) {
    return NascimentoUpsertEntity(
      id: id ?? this.id,
      appUsersId: appUsersId ?? this.appUsersId,
      appFazendasId: appFazendasId ?? this.appFazendasId,
      appPotreirosId: appPotreirosId ?? this.appPotreirosId,
      appAnimaisLotesId: appAnimaisLotesId ?? this.appAnimaisLotesId,
      data: data ?? this.data,
      pesoTotal: pesoTotal ?? this.pesoTotal,
      obs: obs ?? this.obs,
      sexo: sexo ?? this.sexo,
      brincoMae: brincoMae ?? this.brincoMae,
      brincoCria: brincoCria ?? this.brincoCria,
      qtdMachos: qtdMachos ?? this.qtdMachos,
      qtdFemeas: qtdFemeas ?? this.qtdFemeas,
    );
  }
}
