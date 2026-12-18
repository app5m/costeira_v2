import 'package:costeira/core/api/api_exception.dart';
import 'package:costeira/features/movimentacoes/troca_categoria/domain/entities/troca_categoria_animal_invalido_entity.dart';

class TrocaCategoriaAnimaisInvalidosException extends ApiException {
  TrocaCategoriaAnimaisInvalidosException({
    required String message,
    required this.animaisInvalidos,
  }) : super(message);

  final List<TrocaCategoriaAnimalInvalidoEntity> animaisInvalidos;
}