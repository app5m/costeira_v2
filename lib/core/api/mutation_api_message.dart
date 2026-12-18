import 'package:costeira/core/api/api_exception.dart';
import 'package:costeira/core/api/api_response_utils.dart';
import 'package:costeira/core/constants/revisao_financeira_messages.dart';
import 'package:costeira/core/models/api_message.dart';
import 'package:costeira/core/utils/app_logger.dart';

/// Contrato padrão de mutação (`status` + `msg`), com revisão financeira pendente.
ApiMessage parseMutationApiMessage(
  dynamic response, {
  required String operationName,
  required String expectedSuccessMessage,
}) {
  final map = responseAsMap(response);
  final hasMutationContract =
      map.containsKey('status') || map.containsKey('msg');

  if (!hasMutationContract) {
    AppLogger.error(
      'MUTATION: $operationName RETORNOU CONTRATO INVALIDO RAW=$response',
    );
    throw ApiException(
      'Resposta inesperada da API ao executar $operationName.',
    );
  }

  final message = ApiMessage.fromResponse(response);
  if (!message.isSuccess) {
    if (message.revisaoFinanceiraPendente) {
      return ApiMessage(
        status: '01',
        message: kRevisaoFinanceiraSolicitacaoMensagem,
        revisaoFinanceiraPendente: true,
      );
    }
    throw ApiException(message.message);
  }

  if (message.message.trim().isEmpty) {
    return ApiMessage(
      status: message.status,
      message: expectedSuccessMessage,
    );
  }
  return message;
}