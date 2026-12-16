import 'package:costeira/app/app_routes.dart';
import 'package:costeira/core/components/app_snack.dart';
import 'package:costeira/core/storage/session_storage.dart';
import 'package:costeira/core/storage/sub_user_payload.dart';
import 'package:costeira/features/fazendas/domain/entities/fazenda_entity.dart';
import 'package:costeira/features/fazendas/domain/entities/fazenda_filter_entity.dart';
import 'package:costeira/features/fazendas/domain/usecases/get_fazendas_usecase.dart';
import 'package:costeira/features/fazendas/domain/usecases/resolve_current_farm_id.dart';
import 'package:costeira/features/fazendas/presentation/web/fazenda_form_web_dialog.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';

/// Resolve a fazenda atual do usuário logado (null se não houver).
Future<FazendaEntity?> resolveFazendaDadosCadastrais() async {
  final session = await SessionStorage.getUserSession();
  if (session == null || session.id <= 0) return null;

  final userId = sessionAccountUserId(session.id);
  try {
    final farmId = await Modular.get<ResolveCurrentFarmId>()(userId: userId);
    final listed = await Modular.get<GetFazendasUsecase>()(
      FazendaFilterEntity(appUsersId: userId),
    );
    if (farmId != null && farmId > 0) {
      for (final item in listed.data) {
        if (item.id == farmId) return item;
      }
    }
    return listed.data.isEmpty ? null : listed.data.first;
  } catch (_) {
    return null;
  }
}

/// Abre edição dos dados cadastrais básicos da fazenda atual (APP + web).
Future<bool> openFazendaDadosCadastrais(BuildContext context) async {
  final session = await SessionStorage.getUserSession();
  if (session == null || session.id <= 0) {
    if (context.mounted) {
      AppSnackBar.show(
        context: context,
        message: 'Usuário não autenticado.',
        isError: true,
      );
    }
    return false;
  }

  try {
    final farm = await resolveFazendaDadosCadastrais();
    if (farm == null) {
      if (context.mounted) {
        AppSnackBar.show(
          context: context,
          message: 'Nenhuma fazenda disponível para editar.',
          isError: true,
        );
      }
      return false;
    }

    if (!context.mounted) return false;

    if (kIsWeb) {
      final result = await showDialog<Map<String, dynamic>?>(
        context: context,
        barrierDismissible: false,
        builder: (_) => FazendaFormWebDialog(fazenda: farm),
      );
      return result?['success'] == true;
    }

    final result = await Modular.to.pushNamed<Map<String, dynamic>?>(
      AppRoutes.fazendasEdit,
      arguments: farm,
    );
    return result?['success'] == true;
  } catch (_) {
    if (context.mounted) {
      AppSnackBar.show(
        context: context,
        message: 'Não foi possível abrir os dados cadastrais.',
        isError: true,
      );
    }
    return false;
  }
}
