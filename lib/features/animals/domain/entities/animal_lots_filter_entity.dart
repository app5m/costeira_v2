class AnimalLotsFilterEntity {
  const AnimalLotsFilterEntity({
    required this.appUsersId,
    this.appFazendasId,
    this.appPotreirosId,
    this.id,
    this.nome,
  });

  final int appUsersId;
  final int? appFazendasId;
  final int? appPotreirosId;
  final int? id;
  final String? nome;
}
