import 'package:costeira/core/api/api_client.dart';
import 'package:costeira/core/config/ws_constantes.dart';
import 'package:costeira/features/movimentacoes/troca_categoria/domain/entities/opcao_troca_categoria_entity.dart';

/// Grafo de transições (`movimentacoes/opcoesTrocaCategoria`).
class OpcoesTrocaCategoriaApi {
  OpcoesTrocaCategoriaApi([ApiClient? client])
      : _client = client ?? ApiClient.instance;

  final ApiClient _client;

  static List<OpcaoTrocaCategoriaEntity>? _cache;

  Future<List<OpcaoTrocaCategoriaEntity>> listar({
    required int appUsersId,
    required int appFazendasId,
    bool force = false,
  }) async {
    final cached = _cache;
    if (!force && cached != null && cached.isNotEmpty) {
      return cached;
    }

    final response = await _client.post(
      WSConstantes.movimentacoesOpcoesTrocaCategoria,
      data: {
        'token': WSConstantes.token,
        'app_users_id': appUsersId,
        'app_fazendas_id': appFazendasId,
      },
    );

    final first = response is List && response.isNotEmpty
        ? response.first
        : response;
    final data = first is Map ? first['data'] : null;
    final opcoes = <OpcaoTrocaCategoriaEntity>[
      if (data is List)
        for (final item in data)
          if (item is Map) _fromJson(item),
    ];

    if (opcoes.isNotEmpty) {
      _cache = opcoes;
    }
    return opcoes;
  }

  static OpcaoTrocaCategoriaEntity _fromJson(Map item) {
    final destinos = <int>[
      for (final id in item['categorias_destino'] as List<dynamic>? ?? const [])
        if (int.tryParse('$id') != null) int.parse('$id'),
    ];
    final fases = <OpcaoTrocaCategoriaFaseEntity>[
      for (final fase in item['fases'] as List<dynamic>? ?? const [])
        if (fase is Map && int.tryParse('${fase['id']}') != null)
          OpcaoTrocaCategoriaFaseEntity(
            id: int.parse('${fase['id']}'),
            condicoes: [
              for (final cond
                  in fase['condicoes'] as List<dynamic>? ?? const [])
                if ('$cond'.trim().isNotEmpty) '$cond'.trim().toLowerCase(),
            ],
          ),
    ];
    return OpcaoTrocaCategoriaEntity(
      categoriaId: int.parse('${item['categoria_id']}'),
      categoriasDestino: destinos,
      fases: fases,
    );
  }
}