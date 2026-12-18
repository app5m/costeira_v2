import 'package:costeira/features/movimentacoes/vendas/domain/entities/venda_gmd_entity.dart';

class VendaGmdModel {
  const VendaGmdModel._();

  /// `gmd_venda`: tipo, gmd_kg_dia e animais (mapa indexado pelo id do animal).
  /// `animais` tambem aceita lista com `id` por item.
  static VendaGmdEntity? maybeFromJson(dynamic json) {
    if (json is! Map) return null;
    final map = Map<String, dynamic>.from(json);
    final rawAnimais = map['animais'];
    final animais = <VendaGmdAnimalEntity>[];
    if (rawAnimais is Map) {
      rawAnimais.forEach((key, value) {
        if (value is! Map) return;
        animais.add(_animal(Map<String, dynamic>.from(value), idFallback: key));
      });
    } else if (rawAnimais is List) {
      for (final value in rawAnimais) {
        if (value is! Map) continue;
        animais.add(_animal(Map<String, dynamic>.from(value)));
      }
    }
    return VendaGmdEntity(
      tipo: map['tipo']?.toString(),
      gmdKgDia: _toDouble(map['gmd_kg_dia']),
      animais: List.unmodifiable(animais),
    );
  }

  static VendaGmdAnimalEntity _animal(
    Map<String, dynamic> a, {
    Object? idFallback,
  }) {
    return VendaGmdAnimalEntity(
      animalId:
          int.tryParse(
            (a['id'] ?? a['animal_id'] ?? idFallback)?.toString() ?? '',
          ) ??
          0,
      brinco: a['brinco']?.toString(),
      gmdKgDia: _toDouble(a['gmd_kg_dia']),
      dataReferencia: a['data_referencia']?.toString(),
      pesoReferenciaKg: _toDouble(a['peso_referencia_kg']),
      pesoVendaKg: _toDouble(a['peso_venda_kg']),
      qtdDias: int.tryParse(a['qtd_dias']?.toString() ?? ''),
    );
  }

  static double? _toDouble(dynamic value) {
    if (value == null) return null;
    return double.tryParse(value.toString().replaceAll(',', '.'));
  }
}
