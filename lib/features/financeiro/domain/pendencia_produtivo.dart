class TituloPendenciaProdutivo {
  const TituloPendenciaProdutivo({
    required this.id,
    required this.componente,
    required this.descricao,
    required this.valor,
    this.dataVencimento,
  });

  final int id;
  final String componente;
  final String descricao;
  final double valor;
  final String? dataVencimento;

  factory TituloPendenciaProdutivo.fromMap(Map<String, dynamic> map) {
    return TituloPendenciaProdutivo(
      id: int.tryParse(map['id']?.toString() ?? '') ?? 0,
      componente: map['componente']?.toString() ?? '',
      descricao: map['descricao']?.toString() ?? '',
      valor: double.tryParse(map['valor']?.toString() ?? '') ?? 0,
      dataVencimento: map['data_vencimento']?.toString(),
    );
  }
}

class PendenciaProdutivo {
  const PendenciaProdutivo({
    required this.id,
    required this.origem,
    required this.origemId,
    required this.operacao,
    required this.criadoEm,
    required this.dados,
    required this.titulos,
  });

  final int id;
  final String origem;
  final int origemId;
  final String operacao;
  final String criadoEm;
  final Map<String, dynamic> dados;
  final List<TituloPendenciaProdutivo> titulos;

  bool get ehVenda => origem.contains('venda');
  bool get ehCompra => origem.contains('compra');
  bool get ehRevisao => operacao == 'update' || operacao == 'delete';

  bool get entrada => ehVenda;

  String get rotuloOrigem {
    if (origem.contains('venda_animais')) return 'Venda de animais';
    if (origem.contains('compra_animais')) return 'Compra de animais';
    return origem;
  }

  String get rotuloOperacao => switch (operacao) {
        'insert' => 'Novo lançamento',
        'update' => 'Correção',
        'delete' => 'Cancelamento',
        _ => operacao,
      };

  double get valorTotal =>
      titulos.fold<double>(0, (s, t) => s + t.valor);

  int? get movimentacaoId =>
      int.tryParse(dados['movimentacao_id']?.toString() ?? '');

  bool get requerAvisoEstorno =>
      ehRevisao && titulos.isNotEmpty && dados['tem_baixa'] == true;

  factory PendenciaProdutivo.fromMap(Map<String, dynamic> map) {
    final titulosRaw = map['titulos'];
    final titulos = titulosRaw is List
        ? [
            for (final item in titulosRaw)
              if (item is Map)
                TituloPendenciaProdutivo.fromMap(
                  Map<String, dynamic>.from(item),
                ),
          ].where((t) => t.id > 0).toList(growable: false)
        : const <TituloPendenciaProdutivo>[];

    return PendenciaProdutivo(
      id: int.tryParse(map['id']?.toString() ?? '') ?? 0,
      origem: map['origem']?.toString() ?? '',
      origemId: int.tryParse(map['origem_id']?.toString() ?? '') ?? 0,
      operacao: map['operacao']?.toString() ?? 'insert',
      criadoEm: map['criado_em']?.toString() ?? '',
      dados: map['dados'] is Map
          ? Map<String, dynamic>.from(map['dados'] as Map)
          : const {},
      titulos: titulos,
    );
  }
}