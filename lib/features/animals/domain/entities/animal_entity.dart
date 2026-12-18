import 'package:costeira/features/animals/domain/entities/animal_category_entity.dart';
import 'package:costeira/features/animals/domain/entities/animal_reference_entity.dart';

class AnimalEntity {
  const AnimalEntity({
    required this.id,
    required this.appUsersId,
    required this.appAnimaisCategoriasId,
    this.appAnimaisSubcategoriasId,
    this.utBasesRaciaisId,
    this.appAnimaisLotesId,
    this.appPotreirosId,
    required this.sexo,
    this.brinco,
    this.peso,
    this.ultimoPeso,
    this.createAt,
    this.updateAt,
    this.ultimaPesagem,
    this.obs,
    this.status,
    this.condicaoAtual,
    this.categoria,
    this.subcategoria,
    this.baseRacial,
    this.lote,
    this.potreiro,
    this.idLocal,
    this.syncStatus,
    this.pendingAction,
    this.isLocalOnly = false,
    this.subUsuarioNome,
  });

  final int id;
  final int appUsersId;
  final int appAnimaisCategoriasId;
  final int? appAnimaisSubcategoriasId;
  final int? utBasesRaciaisId;
  final int? appAnimaisLotesId;
  final int? appPotreirosId;
  final int sexo;
  final String? brinco;
  final double? peso;
  final AnimalUltimoPeso? ultimoPeso;
  final String? createAt;
  final String? updateAt;
  final String? ultimaPesagem;
  final String? obs;
  final String? status;

  /// Condição atual do animal ativo (ex.: prenhe, vazia, engorda).
  final String? condicaoAtual;
  final AnimalCategoryEntity? categoria;
  final AnimalReferenceEntity? subcategoria;
  final AnimalReferenceEntity? baseRacial;
  final AnimalReferenceEntity? lote;
  final AnimalReferenceEntity? potreiro;
  final String? idLocal;
  final String? syncStatus;
  final String? pendingAction;
  final bool isLocalOnly;
  final String? subUsuarioNome;
}

class AnimalUltimoPeso {
  const AnimalUltimoPeso({
    required this.rows,
    this.dataBr,
    this.peso,
    this.qtdDias,
  });

  final int rows;
  final String? dataBr;
  final double? peso;
  final int? qtdDias;

  bool get temPesagem => rows > 0 && peso != null;
}
