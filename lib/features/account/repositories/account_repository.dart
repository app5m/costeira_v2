import 'package:costeira/core/config/ws_constantes.dart';
import 'package:costeira/core/platform/local_file.dart';
import 'package:costeira/core/api/api_client.dart';
import 'package:costeira/core/api/api_exception.dart';
import 'package:costeira/core/models/api_message.dart';
import 'package:costeira/core/api/api_response_utils.dart';
import 'package:costeira/core/storage/session_storage.dart';
import 'package:costeira/core/utils/app_logger.dart';
import 'package:costeira/features/account/models/account_profile.dart';
import 'package:costeira/features/account/models/profile_sub_user.dart';
import 'package:dio/dio.dart';

class AccountRepository {
  AccountRepository({ApiClient? client})
    : _client = client ?? ApiClient.instance;

  final ApiClient _client;

  Future<AccountProfile> fetchProfile({required int userId}) async {
    final response = await _client.post(
      WSConstantes.perfil,
      data: {'id_user': userId, 'token': WSConstantes.token},
    );
    final map = responseAsMap(response);
    AppLogger.success('PERFIL RAW RESPONSE=$map');
    if (map['id'] == null) {
      throw ApiException(map['msg']?.toString() ?? 'Perfil nao encontrado.');
    }
    final subUser = ProfileSubUser.fromProfile(map);
    AppLogger.info(
      'PERFIL DIFF keys=${map.keys.join(",")} id=${map['id']} '
      'app_users_id=${map['app_users_id']} '
      'app_sub_users_id=${map['app_sub_users_id']} '
      'vinculo=${map['vinculo']} '
      'tipo=${map['tipo']} tipo_pessoa=${map['tipo_pessoa']} '
      'mappedSub=${subUser.appSubUsersId} mappedOwner=${subUser.ownerUserId}',
    );
    final profile = AccountProfile.fromJson(map);
    final session = await SessionStorage.getUserSession();
    if (session != null && session.id == userId) {
      final grupo = session.isAdmin
          ? session.idGrupo
          : ((profile.idGrupo != null && profile.idGrupo! > 0)
                ? profile.idGrupo
                : session.idGrupo);
      await SessionStorage.saveUserSession(
        session.withSubUser(
          appSubUsersId: subUser.appSubUsersId,
          ownerUserId: subUser.ownerUserId,
          idGrupo: grupo,
        ),
      );
    }
    return profile;
  }

  Future<ApiMessage> deactivateAccount(int id) async {
    final response = await _client.post(
      WSConstantes.desativarConta,
      data: {'id': id, 'token': WSConstantes.token},
    );
    return ApiMessage.fromResponse(response);
  }

  Future<ApiMessage> updatePassword({
    required int id,
    required String password,
  }) async {
    final response = await _client.post(
      WSConstantes.updatePassword,
      data: {'id': id, 'password': password, 'token': WSConstantes.token},
    );
    return ApiMessage.fromResponse(response);
  }

  Future<ApiMessage> updateAvatar({
    required int userId,
    required String imagePath,
  }) async {
    final formData = FormData.fromMap({
      'id_user': userId.toString(),
      'url': await multipartFileFromPath(imagePath),
      'token': WSConstantes.token,
    });

    final response = await _client.post(
      WSConstantes.updateAvatar,
      formData: formData,
    );
    return ApiMessage.fromResponse(response);
  }

  Future<ApiMessage> updateUser({
    required int id,
    required int tipoPessoa,
    required String name,
    required String phone,
    required String birthDate,
    required String cpf,
  }) async {
    final response = await _client.post(
      WSConstantes.updateUser,
      data: {
        'id': id,
        'tipo_pessoa': tipoPessoa,
        'nome': name,
        'celular': phone,
        'data_nascimento': birthDate,
        'cpf': cpf,
        'token': WSConstantes.token,
      },
    );
    return ApiMessage.fromResponse(response);
  }
}
