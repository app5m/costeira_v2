class CompraUpsertParcelaEntity {
  const CompraUpsertParcelaEntity({
    required this.dataVencimento,
    required this.valor,
  });

  /// `dd/MM/yyyy`
  final String dataVencimento;

  /// Decimal com ponto (`10.00`), conforme API de parcelas.
  final String valor;
}