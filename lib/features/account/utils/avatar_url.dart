import 'package:costeira/core/config/ws_constantes.dart';

/// Versão global do avatar: muda após novo upload para furar o cache de imagem.
abstract final class AvatarCache {
  static int? version;
  static void bump() => version = DateTime.now().millisecondsSinceEpoch;
}

/// Converte o `avatar` do perfil em URL completa (ou null se vazio).
///
/// Aceita `http(s)://`, `//host/...`, `/caminho`, `caminho/relativo` e só o
/// nome do arquivo (resolvido em `WSConstantes.avatarBase`).
/// [version] adiciona cache-buster (ex.: após novo upload).
String? resolveAvatarUrl(String? avatar, {Object? version}) {
  version ??= AvatarCache.version;
  final raw = (avatar ?? '').trim();
  if (raw.isEmpty || raw.toLowerCase() == 'null') return null;

  final origin = Uri.parse(WSConstantes.urlBase).origin;
  String url;
  if (raw.startsWith('http://') || raw.startsWith('https://')) {
    url = raw;
  } else if (raw.startsWith('//')) {
    url = '${Uri.parse(WSConstantes.urlBase).scheme}:$raw';
  } else if (raw.startsWith('/')) {
    url = '$origin$raw';
  } else if (raw.contains('/')) {
    url = '$origin/$raw';
  } else {
    // A API devolve só o nome do arquivo (ex.: "abc123.jpg").
    url = '${WSConstantes.avatarBase}/$raw';
  }

  if (version == null) return url;
  final separator = url.contains('?') ? '&' : '?';
  return '$url${separator}v=$version';
}
