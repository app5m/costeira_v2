import 'package:costeira/core/api/api_exception.dart';
import 'package:costeira/features/relatorios/domain/relatorio_models.dart';
import 'package:costeira/features/relatorios/infra/data/relatorios_pdf_download_result.dart';

Future<RelatorioPdfBaixado> baixarRelatorioPdf(
  RelatorioArquivoPdf arquivo,
) async {
  throw ApiException('Download de PDF indisponível nesta plataforma.');
}
