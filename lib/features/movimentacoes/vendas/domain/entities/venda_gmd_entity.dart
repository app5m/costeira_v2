/// GMD (kg/dia) gravado pela API na venda. `null` = indisponivel.
class VendaGmdAnimalEntity {
  const VendaGmdAnimalEntity({
    required this.animalId,
    this.brinco,
    this.gmdKgDia,
    this.dataReferencia,
    this.pesoReferenciaKg,
    this.pesoVendaKg,
    this.qtdDias,
  });

  final int animalId;
  final String? brinco;
  final double? gmdKgDia;
  final String? dataReferencia;
  final double? pesoReferenciaKg;
  final double? pesoVendaKg;
  final int? qtdDias;
}

class VendaGmdEntity {
  const VendaGmdEntity({this.tipo, this.gmdKgDia, this.animais = const []});

  final String? tipo;
  final double? gmdKgDia;
  final List<VendaGmdAnimalEntity> animais;

  /// GMD do animal na venda (casa por id, senao por brinco).
  VendaGmdAnimalEntity? animal({required int id, String? brinco}) {
    for (final item in animais) {
      if (item.animalId == id) return item;
    }
    final key = brinco?.trim();
    if (key == null || key.isEmpty) return null;
    for (final item in animais) {
      if (item.brinco?.trim() == key) return item;
    }
    return null;
  }
}

const gmdIndisponivel = 'Indisponível';

/// "1,25 kg/dia" ou "Indisponível" quando nulo.
String formatarGmdKgDia(double? gmd) {
  if (gmd == null || gmd.isNaN || gmd.isInfinite) return gmdIndisponivel;
  return '${gmd.toStringAsFixed(2).replaceAll('.', ',')} kg/dia';
}
