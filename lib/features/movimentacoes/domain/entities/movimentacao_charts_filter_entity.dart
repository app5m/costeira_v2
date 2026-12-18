class MovimentacaoChartsFilterEntity {
  const MovimentacaoChartsFilterEntity({
    required this.appUsersId,
    required this.month,
    this.appFazendasId,
  });

  final int appUsersId;
  final int? appFazendasId;
  final DateTime month;

  String get mesAno =>
      '${month.month.toString().padLeft(2, '0')}/${month.year}';
}
