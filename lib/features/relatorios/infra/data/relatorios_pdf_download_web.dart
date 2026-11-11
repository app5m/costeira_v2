// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'dart:typed_data';

import 'package:costeira/core/api/api_exception.dart';
import 'package:costeira/features/relatorios/domain/relatorio_models.dart';
import 'package:costeira/features/relatorios/infra/data/relatorios_pdf_download_result.dart';
import 'package:dio/dio.dart';

Future<RelatorioPdfBaixado> baixarRelatorioPdf(
  RelatorioArquivoPdf arquivo,
) async {
  final urlArquivo = arquivo.url.trim();
  if (urlArquivo.isEmpty) {
    throw ApiException('URL do PDF inválida.');
  }
  final dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 60),
      responseType: ResponseType.bytes,
    ),
  );
  final response = await dio.get<List<int>>(urlArquivo);
  final bytes = response.data;
  if (bytes == null || bytes.isEmpty) {
    throw ApiException('PDF vazio ou indisponível.');
  }
  final nome = arquivo.nome.trim().isEmpty
      ? 'relatorio.pdf'
      : arquivo.nome.trim();
  final blob = html.Blob([Uint8List.fromList(bytes)], 'application/pdf');
  final blobUrl = html.Url.createObjectUrlFromBlob(blob);
  final anchor = html.AnchorElement(href: blobUrl)
    ..download = nome
    ..style.display = 'none';
  html.document.body?.append(anchor);
  anchor.click();
  anchor.remove();
  html.Url.revokeObjectUrl(blobUrl);
  return RelatorioPdfBaixado(nome: nome);
}
