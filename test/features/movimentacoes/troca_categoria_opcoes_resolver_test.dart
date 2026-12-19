import 'package:costeira/features/movimentacoes/troca_categoria/domain/entities/opcao_troca_categoria_entity.dart';
import 'package:costeira/features/movimentacoes/troca_categoria/domain/troca_categoria_opcoes_resolver.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final opcoes = [
    const OpcaoTrocaCategoriaEntity(
      categoriaId: 5,
      categoriasDestino: [6, 7],
      fases: [
        OpcaoTrocaCategoriaFaseEntity(id: 8, condicoes: []),
        OpcaoTrocaCategoriaFaseEntity(id: 9, condicoes: []),
      ],
    ),
    const OpcaoTrocaCategoriaEntity(
      categoriaId: 6,
      categoriasDestino: [7],
      fases: [
        OpcaoTrocaCategoriaFaseEntity(
          id: 10,
          condicoes: ['engorda', 'prenhe', 'vazia'],
        ),
      ],
    ),
  ];

  test('intersect destinos multi categoria', () {
    final destinos = TrocaCategoriaOpcoesResolver.destinosPermitidos(
      opcoes: opcoes,
      categoriasOrigemIds: [5, 6],
    );
    expect(destinos, [7]);
  });

  test('intersect fases e condicoes', () {
    final fases = TrocaCategoriaOpcoesResolver.fasesPermitidas(
      opcoes: opcoes,
      categoriasOrigemIds: [6],
    );
    expect(fases.single.id, 10);
    expect(TrocaCategoriaOpcoesResolver.condicoesParaFase(fases, 10), [
      'engorda',
      'prenhe',
      'vazia',
    ]);
  });

  test('fases pelo destino quando categoria destino muda', () {
    final fasesOrigem = TrocaCategoriaOpcoesResolver.fasesPermitidas(
      opcoes: opcoes,
      categoriasOrigemIds: [5],
    );
    expect(fasesOrigem.map((f) => f.id), [8, 9]);

    final fasesDestino = TrocaCategoriaOpcoesResolver.fasesPermitidas(
      opcoes: opcoes,
      categoriasOrigemIds: [5],
      categoriaDestinoId: 6,
    );
    expect(fasesDestino.single.id, 10);
  });
}
