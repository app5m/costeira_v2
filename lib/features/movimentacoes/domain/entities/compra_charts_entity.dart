class CompraMonthlyValueEntity {
  const CompraMonthlyValueEntity({
    required this.year,
    required this.month,
    required this.value,
    required this.valueRaw,
  });

  final int year;
  final int month;
  final String value;
  final double valueRaw;
}

class CompraChartsEntity {
  const CompraChartsEntity({
    required this.totalComprado,
    required this.kgTotais,
    required this.precoMedio,
    this.precoMedioKg = 'R\$ 0,00',
    this.precoMedioCabeca = 'R\$ 0,00',
    required this.totalCabecas,
    required this.valorTotalMesAMes,
  });

  final String totalComprado;
  final double kgTotais;
  final String precoMedio;

  /// Valor total ÷ quilos totais.
  final String precoMedioKg;

  /// Valor total ÷ total de cabeças.
  final String precoMedioCabeca;

  final int totalCabecas;
  final List<CompraMonthlyValueEntity> valorTotalMesAMes;

  static const empty = CompraChartsEntity(
    totalComprado: 'R\$ 0,00',
    kgTotais: 0,
    precoMedio: 'R\$ 0,00',
    totalCabecas: 0,
    valorTotalMesAMes: [],
  );
}
