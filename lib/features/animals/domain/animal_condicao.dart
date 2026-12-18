/// Condição atual do animal (campo `condicao_atual` da API).
///
/// Não confundir com `status`, que continua sendo usado nos fluxos de
/// movimentação e baixa (comprado, morte, abigeato, consumo...).
///
/// Combinações válidas Categoria → Fase → Condição (COMBINACOES_VALIDAS do
/// backend). A chave é o ID da fase (subcategoria).
abstract final class AnimalCondicao {
  static const String engorda = 'engorda';
  static const String descarte = 'descarte';
  static const String vazia = 'vazia';
  static const String prenhe = 'prenhe';
  static const String cut = 'cut';
  static const String parida = 'parida';
  static const String reproducao = 'reproducao';

  static const Map<String, String> _rotulos = {
    engorda: 'Engorda',
    descarte: 'Descarte',
    vazia: 'Vazia',
    prenhe: 'Prenha',
    cut: 'CUT',
    parida: 'Parida',
    reproducao: 'Reprodução',
  };

  static const Map<int, List<String>> _porFase = {
    // Fêmea · Novilha · Matriz
    10: [engorda, descarte, vazia, prenhe],
    // Fêmea · Vaca · Matriz
    11: [descarte, cut, engorda, prenhe, vazia, parida],
    // Macho · Novilho · Terminação
    4: [engorda],
    // Macho · Boi · Terminação
    5: [engorda],
    // Macho · Touro · Reprodutor
    6: [reproducao, descarte, engorda],
  };

  /// Condições permitidas para a fase (subcategoria). Vazio = sem status.
  static List<String> opcoes(int? faseId) =>
      faseId == null ? const [] : (_porFase[faseId] ?? const []);

  static bool temOpcoes(int? faseId) => opcoes(faseId).isNotEmpty;

  /// Rótulo exibido na tela (ex.: `prenhe` → "Prenha").
  static String? rotulo(String? codigo) {
    final normalizado = codigo?.trim().toLowerCase();
    if (normalizado == null || normalizado.isEmpty) return null;
    return _rotulos[normalizado] ?? _capitalizar(normalizado);
  }

  /// Mantém o valor só se for válido para a fase; senão `null`.
  static String? normalizar(int? faseId, String? codigo) {
    final normalizado = codigo?.trim().toLowerCase();
    if (normalizado == null || normalizado.isEmpty) return null;
    return opcoes(faseId).contains(normalizado) ? normalizado : null;
  }

  static String _capitalizar(String valor) =>
      valor[0].toUpperCase() + valor.substring(1);
}
