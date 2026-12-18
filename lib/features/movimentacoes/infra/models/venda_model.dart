import 'package:costeira/core/storage/sub_usuario_nome.dart';
import 'package:costeira/features/movimentacoes/infra/models/venda_animal_model.dart';
import 'package:costeira/features/movimentacoes/infra/models/venda_destino_model.dart';
import 'package:costeira/features/movimentacoes/infra/models/venda_gmd_model.dart';
import 'package:costeira/features/movimentacoes/vendas/domain/entities/venda_entity.dart';

class VendaModel extends VendaEntity {
  const VendaModel({
    required super.id,
    required super.appUsersId,
    required super.appMovimentacoesCategoriasId,
    required super.data,
    required super.qtdAnimais,
    super.appFazendasId,
    super.pesoMedio,
    super.pesoTotal,
    super.valorTotal,
    super.valorTotalRaw,
    super.valorUnitario,
    super.valorUnitarioRaw,
    super.valorFrete,
    super.valorComissao,
    super.comprador,
    super.idComprador,
    super.municipio,
    super.obs,
    super.dataCadastro,
    super.updateAt,
    super.animais,
    super.destinos,
    super.subUsuarioNome,
    super.gmdVenda,
  });

  factory VendaModel.fromJson(Map<String, dynamic> json) {
    final animais = (json['animais'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map(
          (item) => VendaAnimalModel.fromJson(Map<String, dynamic>.from(item)),
        )
        .toList(growable: false);
    final destinos = (json['destinos'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map(
          (item) => VendaDestinoModel.fromJson(Map<String, dynamic>.from(item)),
        )
        .toList(growable: false);

    return VendaModel(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      appUsersId: int.tryParse(json['app_users_id']?.toString() ?? '') ?? 0,
      appMovimentacoesCategoriasId:
          int.tryParse(
            json['app_movimentacoes_categorias_id']?.toString() ?? '',
          ) ??
          0,
      data: json['data']?.toString() ?? '',
      qtdAnimais: int.tryParse(json['qtd_animais']?.toString() ?? '') ?? 0,
      appFazendasId: int.tryParse(json['app_fazendas_id']?.toString() ?? ''),
      pesoMedio: _toDouble(json['peso_medio']),
      pesoTotal: _toDouble(json['peso_total']),
      valorTotal: json['valor_total']?.toString(),
      valorTotalRaw: _toDouble(json['valor_total_raw']),
      valorUnitario: json['valor_unitario']?.toString(),
      valorUnitarioRaw: _toDouble(json['valor_unitario_raw']),
      valorFrete: json['valor_frete']?.toString(),
      valorComissao: json['valor_comissao']?.toString(),
      comprador: json['comprador']?.toString(),
      idComprador: int.tryParse(json['id_comprador']?.toString() ?? ''),
      municipio: json['municipio']?.toString(),
      obs: json['obs']?.toString(),
      dataCadastro: json['data_cadastro']?.toString(),
      updateAt: json['update_at']?.toString(),
      animais: animais,
      destinos: destinos,
      subUsuarioNome: subUsuarioNome(json),
      gmdVenda: VendaGmdModel.maybeFromJson(json['gmd_venda']),
    );
  }

  static double? _toDouble(dynamic value) {
    return double.tryParse(value?.toString() ?? '');
  }
}
