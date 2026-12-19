import 'package:costeira/features/movimentacoes/troca_categoria/domain/entities/opcao_troca_categoria_entity.dart';

/// Interseção de destinos/fases/condições para multi-seleção.
abstract final class TrocaCategoriaOpcoesResolver {
  static List<int> destinosPermitidos({
    required List<OpcaoTrocaCategoriaEntity> opcoes,
    required Iterable<int> categoriasOrigemIds,
  }) {
    final ids = categoriasOrigemIds.toSet();
    if (ids.isEmpty) {
      return const [];
    }
    List<int>? acumulado;
    for (final categoriaId in ids) {
      final opcao = _opcaoPorCategoria(opcoes, categoriaId);
      if (opcao == null) {
        return const [];
      }
      acumulado = acumulado == null
          ? List<int>.from(opcao.categoriasDestino)
          : _intersect(acumulado, opcao.categoriasDestino);
      if (acumulado.isEmpty) {
        return const [];
      }
    }
    return acumulado ?? const [];
  }

  static List<OpcaoTrocaCategoriaFaseEntity> fasesPermitidas({
    required List<OpcaoTrocaCategoriaEntity> opcoes,
    required Iterable<int> categoriasOrigemIds,
    int? categoriaDestinoId,
  }) {
    if (categoriaDestinoId != null) {
      return _opcaoPorCategoria(opcoes, categoriaDestinoId)?.fases ?? const [];
    }
    final ids = categoriasOrigemIds.toSet();
    if (ids.isEmpty) {
      return const [];
    }
    final maps = <int, List<OpcaoTrocaCategoriaFaseEntity>>{};
    for (final categoriaId in ids) {
      final opcao = _opcaoPorCategoria(opcoes, categoriaId);
      if (opcao == null) {
        return const [];
      }
      maps[categoriaId] = opcao.fases;
    }
    final first = maps.values.first;
    var resultado = List<OpcaoTrocaCategoriaFaseEntity>.from(first);
    for (final fases in maps.values.skip(1)) {
      resultado = _intersectFases(resultado, fases);
      if (resultado.isEmpty) {
        return const [];
      }
    }
    return resultado;
  }

  static List<String> condicoesParaFase(
    List<OpcaoTrocaCategoriaFaseEntity> fases,
    int? faseId,
  ) {
    if (faseId == null) {
      return const [];
    }
    for (final fase in fases) {
      if (fase.id == faseId) {
        return fase.condicoes;
      }
    }
    return const [];
  }

  static OpcaoTrocaCategoriaEntity? _opcaoPorCategoria(
    List<OpcaoTrocaCategoriaEntity> opcoes,
    int categoriaId,
  ) {
    for (final opcao in opcoes) {
      if (opcao.categoriaId == categoriaId) {
        return opcao;
      }
    }
    return null;
  }

  static List<int> _intersect(List<int> a, List<int> b) {
    final setB = b.toSet();
    return a.where(setB.contains).toList(growable: false);
  }

  static List<OpcaoTrocaCategoriaFaseEntity> _intersectFases(
    List<OpcaoTrocaCategoriaFaseEntity> a,
    List<OpcaoTrocaCategoriaFaseEntity> b,
  ) {
    final porIdB = {for (final f in b) f.id: f};
    final out = <OpcaoTrocaCategoriaFaseEntity>[];
    for (final faseA in a) {
      final faseB = porIdB[faseA.id];
      if (faseB == null) {
        continue;
      }
      final condA = faseA.condicoes;
      final condB = faseB.condicoes;
      final condicoes = condA.isEmpty && condB.isEmpty
          ? const <String>[]
          : _intersectStrings(condA, condB);
      out.add(
        OpcaoTrocaCategoriaFaseEntity(id: faseA.id, condicoes: condicoes),
      );
    }
    return out;
  }

  static List<String> _intersectStrings(List<String> a, List<String> b) {
    if (a.isEmpty) {
      return List<String>.from(b);
    }
    if (b.isEmpty) {
      return List<String>.from(a);
    }
    final setB = b.map((e) => e.toLowerCase()).toSet();
    return a
        .where((item) => setB.contains(item.toLowerCase()))
        .toList(growable: false);
  }
}
