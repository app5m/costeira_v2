class OpcaoTrocaCategoriaFaseEntity {
  const OpcaoTrocaCategoriaFaseEntity({
    required this.id,
    this.condicoes = const [],
  });

  final int id;
  final List<String> condicoes;
}

class OpcaoTrocaCategoriaEntity {
  const OpcaoTrocaCategoriaEntity({
    required this.categoriaId,
    this.categoriasDestino = const [],
    this.fases = const [],
  });

  final int categoriaId;
  final List<int> categoriasDestino;
  final List<OpcaoTrocaCategoriaFaseEntity> fases;
}