import 'package:costeira/features/movimentacoes/domain/entities/aborto_entity.dart';

String abortoTipoLancamentoLabel(AbortoEntity aborto) {
  final tipo = aborto.tipoLancamento?.trim().toLowerCase();
  if (tipo == 'coletivo') {
    return 'Coletivo (sem brinco)';
  }
  if (tipo == 'individual') {
    return 'Individual (com brinco)';
  }
  if (tipo != null && tipo.isNotEmpty) {
    return tipo;
  }
  if ((aborto.quantidadeAbortos ?? 0) > 0) {
    return 'Coletivo (sem brinco)';
  }
  return 'Individual (com brinco)';
}

String abortoListTitle(AbortoEntity aborto) {
  if (aborto.tipoLancamento?.toLowerCase() == 'coletivo') {
    final q = aborto.quantidadeAbortos ?? 0;
    return q == 1 ? '1 aborto coletivo' : '$q abortos coletivos';
  }
  final count = aborto.qtdAnimais > 0
      ? aborto.qtdAnimais
      : aborto.animais.length;
  if (count == 0 && (aborto.quantidadeAbortos ?? 0) > 0) {
    final q = aborto.quantidadeAbortos!;
    return q == 1 ? '1 aborto coletivo' : '$q abortos coletivos';
  }
  return count == 1 ? '1 animal' : '$count animais';
}

String abortoQuantidadeDetalhe(AbortoEntity aborto) {
  if (aborto.tipoLancamento?.toLowerCase() == 'coletivo') {
    final q = aborto.quantidadeAbortos ?? 0;
    return q == 1 ? '1 aborto' : '$q abortos';
  }
  final count = aborto.qtdAnimais > 0
      ? aborto.qtdAnimais
      : aborto.animais.length;
  return count == 1 ? '1 animal' : '$count animais';
}