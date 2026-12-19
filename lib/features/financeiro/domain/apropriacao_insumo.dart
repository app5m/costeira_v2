class ApropriacaoInsumo {
  const ApropriacaoInsumo({
    required this.origem,
    required this.origemId,
    required this.criadoEm,
    required this.insumoId,
    required this.loteId,
    required this.quantidade,
    required this.dataConsumo,
    this.custoApropriado,
  });

  final String origem;
  final int origemId;
  final String criadoEm;
  final int insumoId;
  final int loteId;
  final double quantidade;
  final String dataConsumo;
  final double? custoApropriado;

  String get custoTexto {
    final custo = custoApropriado;
    if (custo == null) {
      return 'Custo indisponível';
    }
    return 'R\$ ${custo.toStringAsFixed(2).replaceAll('.', ',')}';
  }

  factory ApropriacaoInsumo.fromMap(Map<String, dynamic> map) {
    final custoRaw = map['custo_apropriado'];
    return ApropriacaoInsumo(
      origem: map['origem']?.toString() ?? '',
      origemId: int.tryParse(map['origem_id']?.toString() ?? '') ?? 0,
      criadoEm: map['criado_em']?.toString() ?? '',
      insumoId: int.tryParse(map['insumo_id']?.toString() ?? '') ?? 0,
      loteId: int.tryParse(map['lote_id']?.toString() ?? '') ?? 0,
      quantidade: double.tryParse(map['quantidade']?.toString() ?? '') ?? 0,
      dataConsumo: map['data_consumo']?.toString() ?? '',
      custoApropriado: custoRaw == null
          ? null
          : double.tryParse(custoRaw.toString()),
    );
  }
}
