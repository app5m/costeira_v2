import 'package:costeira/core/api/api_client.dart';
import 'package:costeira/core/config/ws_constantes.dart';
import 'package:costeira/features/movimentacoes/mortes/domain/entities/causa_morte_entity.dart';

/// Lista as causas de morte ativas (`movimentacoes/listarCausasMorte`).
class CausasMorteApi {
  CausasMorteApi([ApiClient? client]) : _client = client ?? ApiClient.instance;

  final ApiClient _client;

  static List<CausaMorteEntity>? _cache;

  Future<List<CausaMorteEntity>> listar({bool force = false}) async {
    final cached = _cache;
    if (!force && cached != null && cached.isNotEmpty) {
      return cached;
    }
    final response = await _client.post(
      WSConstantes.movimentacoesListarCausasMorte,
      data: {'token': WSConstantes.token},
    );
    final first = response is List && response.isNotEmpty
        ? response.first
        : response;
    final data = first is Map ? first['data'] : null;
    final causas = <CausaMorteEntity>[
      if (data is List)
        for (final item in data)
          if (item is Map && int.tryParse('${item['id']}') != null)
            CausaMorteEntity(
              id: int.parse('${item['id']}'),
              nome: '${item['nome'] ?? ''}'.trim(),
            ),
    ];
    if (causas.isNotEmpty) {
      _cache = causas;
    }
    return causas;
  }
}
