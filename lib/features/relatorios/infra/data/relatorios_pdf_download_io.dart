import 'dart:io';

import 'package:costeira/core/api/api_exception.dart';
import 'package:costeira/features/relatorios/domain/relatorio_models.dart';
import 'package:costeira/features/relatorios/infra/data/relatorios_pdf_download_result.dart';
import 'package:dio/dio.dart';

Future<RelatorioPdfBaixado> baixarRelatorioPdf(
  RelatorioArquivoPdf arquivo,
) async {
  final url = arquivo.url.trim();
  if (url.isEmpty) {
    throw ApiException('URL do PDF inválida.');
  }
  final dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 60),
      responseType: ResponseType.bytes,
    ),
  );
  final response = await dio.get<List<int>>(url);
  final bytes = response.data;
  if (bytes == null || bytes.isEmpty) {
    throw ApiException('PDF vazio ou indisponível.');
  }
  final nome = arquivo.nome.trim().isEmpty
      ? 'relatorio.pdf'
      : arquivo.nome.trim();
  final file = File('${Directory.systemTemp.path}/$nome');
  await file.writeAsBytes(bytes, flush: true);
  return RelatorioPdfBaixado(nome: nome, caminho: file.path);
}
