import 'package:costeira/core/api/api_client.dart';
import 'package:costeira/core/config/ws_constantes.dart';

class ReferenciaPesagem {
  const ReferenciaPesagem({
    required this.pesoAnterior,
    required this.dataAnterior,
    required this.qtdDias,
    this.origem,
  });

  final double? pesoAnterior;
  final String? dataAnterior;
  final int qtdDias;
  final String? origem;

  bool get disponivel =>
      pesoAnterior != null && qtdDias > 0 && (dataAnterior?.trim().isNotEmpty ?? false);

  factory ReferenciaPesagem.fromJson(Map<dynamic, dynamic> json) {
    return ReferenciaPesagem(
      pesoAnterior: double.tryParse('${json['peso_anterior'] ?? ''}'),
      dataAnterior: '${json['data_anterior'] ?? ''}'.trim().isEmpty
          ? null
          : '${json['data_anterior']}'.trim(),
      qtdDias: int.tryParse('${json['qtd_dias'] ?? 0}') ?? 0,
      origem: '${json['origem'] ?? ''}'.trim().isEmpty
          ? null
          : '${json['origem']}'.trim(),
    );
  }
}

class ReferenciaPesagemApi {
  ReferenciaPesagemApi([ApiClient? client]) : _client = client ?? ApiClient.instance;

  final ApiClient _client;

  Future<ReferenciaPesagem?> fetch({
    required int appUsersId,
    required int appFazendasId,
    required int appAnimaisId,
    required String data,
    int? manejoId,
  }) async {
    final response = await _client.post(
      WSConstantes.manejosReferenciaPesagem,
      data: {
        'token': WSConstantes.token,
        'app_users_id': appUsersId,
        'app_fazendas_id': appFazendasId,
        'app_animais_id': appAnimaisId,
        'data': data,
        if (manejoId != null) 'id': manejoId,
      },
    );
    final first = response is List && response.isNotEmpty
        ? response.first
        : response;
    if (first is! Map) {
      return null;
    }
    final dataList = first['data'];
    if (dataList is List && dataList.isNotEmpty && dataList.first is Map) {
      return ReferenciaPesagem.fromJson(dataList.first as Map);
    }
    if (first['peso_anterior'] != null || first['qtd_dias'] != null) {
      return ReferenciaPesagem.fromJson(first);
    }
    return null;
  }
}
