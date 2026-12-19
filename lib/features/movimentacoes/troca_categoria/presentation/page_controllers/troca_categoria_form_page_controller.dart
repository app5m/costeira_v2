import 'package:costeira/core/api/api_exception.dart';
import 'package:costeira/core/common/get_list/domain/entities/list_category_entity.dart';
import 'package:costeira/core/common/get_list/domain/entities/list_subcategory_entity.dart';
import 'package:costeira/core/common/get_list/presentation/controllers/get_list_controller.dart';
import 'package:costeira/core/storage/session_storage.dart';
import 'package:costeira/features/animals/domain/animal_condicao.dart';
import 'package:costeira/features/animals/domain/entities/animal_entity.dart';
import 'package:costeira/features/animals/domain/entities/animal_lot_entity.dart';
import 'package:costeira/features/animals/presentation/controllers/list_animal_lots_controller.dart';
import 'package:costeira/features/animals/presentation/controllers/list_animals_controller.dart';
import 'package:costeira/features/animals/presentation/page_controllers/page_action_result.dart';
import 'package:costeira/features/fazendas/domain/usecases/resolve_current_farm_id.dart';
import 'package:costeira/features/movimentacoes/domain/entities/troca_categoria_entity.dart';
import 'package:costeira/features/movimentacoes/troca_categoria/domain/entities/opcao_troca_categoria_entity.dart';
import 'package:costeira/features/movimentacoes/troca_categoria/domain/entities/troca_categoria_upsert_entity.dart';
import 'package:costeira/features/movimentacoes/troca_categoria/domain/exceptions/troca_categoria_animais_invalidos_exception.dart';
import 'package:costeira/features/movimentacoes/troca_categoria/domain/troca_categoria_opcoes_resolver.dart';
import 'package:costeira/features/movimentacoes/troca_categoria/infra/data/opcoes_troca_categoria_api.dart';
import 'package:costeira/features/movimentacoes/troca_categoria/presentation/controllers/add_troca_categoria_controller.dart';
import 'package:costeira/features/movimentacoes/troca_categoria/presentation/controllers/edit_troca_categoria_controller.dart';
import 'package:costeira/features/potreiros/domain/entities/potreiro_entity.dart';
import 'package:costeira/features/potreiros/presentation/controllers/list_potreiros_controller.dart';
import 'package:flutter/material.dart';

class TrocaCategoriaFormPageController extends ChangeNotifier {
  TrocaCategoriaFormPageController(
    this._addController,
    this._editController,
    this._animalsController,
    this._getListController,
    this._lotsController,
    this._potreirosController,
    this._resolveCurrentFarmId,
  ) {
    _addController.addListener(notifyListeners);
    _editController.addListener(notifyListeners);
    _animalsController.addListener(notifyListeners);
    _getListController.addListener(notifyListeners);
    _lotsController.addListener(notifyListeners);
    _potreirosController.addListener(notifyListeners);
    dataController.addListener(notifyListeners);
    obsController.addListener(notifyListeners);
    animalFilterController.addListener(notifyListeners);
  }

  final AddTrocaCategoriaController _addController;
  final EditTrocaCategoriaController _editController;
  final ListAnimalsController _animalsController;
  final GetListController _getListController;
  final ListAnimalLotsController _lotsController;
  final ListPotreirosController _potreirosController;
  final ResolveCurrentFarmId _resolveCurrentFarmId;
  final OpcoesTrocaCategoriaApi _opcoesApi = OpcoesTrocaCategoriaApi();

  final TextEditingController dataController = TextEditingController();
  final TextEditingController obsController = TextEditingController();
  final TextEditingController animalFilterController = TextEditingController();

  TrocaCategoriaEntity? _editingTroca;
  int? selectedCategoriaDestinoId;
  int? selectedFaseId;
  String? selectedCondicaoAtual;
  int? selectedPotreiroId;
  int? selectedLoteId;
  List<AnimalEntity> _selectedAnimais = const [];
  List<ListCategoryEntity> _categorias = const [];
  List<OpcaoTrocaCategoriaEntity> _opcoesTroca = const [];
  Map<int, String> _animaisInvalidosMotivos = const {};
  String? _opcoesError;

  bool get isEdit => _editingTroca != null;
  bool get isLoading =>
      _addController.isLoading ||
      _editController.isLoading ||
      _animalsController.isLoading ||
      _getListController.isLoading ||
      _lotsController.isLoading ||
      _potreirosController.isLoading;
  String? get errorMessage =>
      _opcoesError ??
      _addController.errorMessage ??
      _editController.errorMessage ??
      _animalsController.errorMessage ??
      _getListController.errorMessage ??
      _lotsController.errorMessage ??
      _potreirosController.errorMessage;

  List<AnimalEntity> get animais => _animalsController.animals;
  List<ListCategoryEntity> get categorias => _categorias;
  List<AnimalLotEntity> get lotes => _lotsController.lots;
  List<PotreiroEntity> get potreiros => _potreirosController.potreiros;
  List<AnimalEntity> get selectedAnimais => _selectedAnimais;
  Map<int, String> get animaisInvalidosMotivos => _animaisInvalidosMotivos;

  bool get _requiresPotreiroLote =>
      isEdit || selectedCategoriaDestinoId != null;

  bool get _hasAnimalLevelChange =>
      selectedCategoriaDestinoId != null ||
      selectedFaseId != null ||
      selectedCondicaoAtual != null;

  bool get isFormValid {
    if (dataController.text.trim().isEmpty) {
      return false;
    }
    if (!isEdit && _selectedAnimais.isEmpty) {
      return false;
    }
    if (isEdit) {
      return selectedPotreiroId != null &&
          selectedLoteId != null &&
          selectedCategoriaDestinoId != null;
    }
    if (!_hasAnimalLevelChange) {
      return false;
    }
    if (_requiresPotreiroLote &&
        (selectedPotreiroId == null || selectedLoteId == null)) {
      return false;
    }
    return true;
  }

  String get selectedPotreiroLabel =>
      _findPotreiroName(selectedPotreiroId) ??
      _editingTroca?.potreiro?.nome ??
      'Selecionar potreiro';
  String get selectedLoteLabel =>
      _findLoteName(selectedLoteId) ??
      _editingTroca?.lote?.nome ??
      'Selecionar lote';
  String get selectedCategoriaDestinoLabel {
    if (selectedCategoriaDestinoId == null) {
      return 'Não alterar categoria';
    }
    return _findCategoriaName(selectedCategoriaDestinoId) ??
        _editingTroca?.animais.firstOrNull?.catgDestino?.nome ??
        'Selecionar categoria';
  }

  String get selectedFaseLabel {
    if (selectedFaseId == null) {
      return 'Não alterar fase';
    }
    return _findFaseName(selectedFaseId) ?? 'Fase $selectedFaseId';
  }

  String get selectedCondicaoLabel {
    if (selectedCondicaoAtual == null) {
      return 'Não alterar status';
    }
    return AnimalCondicao.rotulo(selectedCondicaoAtual) ??
        selectedCondicaoAtual!;
  }

  List<ListCategoryEntity> get categoriasDestinoPermitidas {
    final ids = _destinosPermitidosIds.toSet();
    if (ids.isEmpty) {
      return const [];
    }
    return _categorias
        .where((item) => ids.contains(item.id))
        .toList(growable: false);
  }

  List<ListSubcategoryEntity> get fasesPermitidas {
    final ids = _fasesPermitidas.map((item) => item.id).toSet();
    if (ids.isEmpty) {
      return const [];
    }
    final map = <int, ListSubcategoryEntity>{};
    for (final categoria in _categorias) {
      for (final sub in categoria.subcategorias) {
        if (ids.contains(sub.id)) {
          map[sub.id] = sub;
        }
      }
    }
    return _fasesPermitidas
        .map(
          (fase) =>
              map[fase.id] ??
              ListSubcategoryEntity(id: fase.id, nome: 'Fase ${fase.id}'),
        )
        .toList(growable: false);
  }

  List<String> get condicoesPermitidas =>
      TrocaCategoriaOpcoesResolver.condicoesParaFase(
        _fasesPermitidas,
        selectedFaseId,
      );

  bool get showCondicaoSelect =>
      selectedFaseId != null && condicoesPermitidas.isNotEmpty;

  List<int> get _destinosPermitidosIds {
    if (isEdit) {
      return _categorias.map((item) => item.id).toList(growable: false);
    }
    return TrocaCategoriaOpcoesResolver.destinosPermitidos(
      opcoes: _opcoesTroca,
      categoriasOrigemIds: _selectedAnimais.map(
        (a) => a.appAnimaisCategoriasId,
      ),
    );
  }

  List<OpcaoTrocaCategoriaFaseEntity> get _fasesPermitidas {
    if (isEdit) {
      return const [];
    }
    return TrocaCategoriaOpcoesResolver.fasesPermitidas(
      opcoes: _opcoesTroca,
      categoriasOrigemIds: _selectedAnimais.map(
        (a) => a.appAnimaisCategoriasId,
      ),
      categoriaDestinoId: selectedCategoriaDestinoId,
    );
  }

  List<AnimalEntity> get filteredAnimais {
    final filter = animalFilterController.text.trim().toLowerCase();
    if (filter.isEmpty) {
      return animais;
    }
    return animais
        .where((animal) {
          final brinco = animal.brinco?.toLowerCase() ?? '';
          return brinco.contains(filter);
        })
        .toList(growable: false);
  }

  Future<void> init({TrocaCategoriaEntity? troca}) async {
    _editingTroca = troca;
    _animaisInvalidosMotivos = const {};
    if (troca != null) {
      dataController.text = troca.data;
      obsController.text = troca.obs ?? '';
      selectedPotreiroId = troca.appPotreirosId ?? troca.potreiro?.id;
      selectedLoteId = troca.appAnimaisLotesId ?? troca.lote?.id;
      selectedCategoriaDestinoId = troca.animais.firstOrNull?.catgDestino?.id;
    }

    try {
      await Future.wait([
        _loadCategorias(),
        _lotsController.load(appPotreirosId: selectedPotreiroId),
        _potreirosController.load(),
        if (!isEdit)
          _animalsController.load(
            appPotreirosId: selectedPotreiroId,
            appAnimaisLotesId: selectedLoteId,
          ),
        if (!isEdit) _loadOpcoesTroca(),
      ]);
    } catch (_) {}
    _sanitizeSelections();
    notifyListeners();
  }

  Future<void> reloadAnimais() => _animalsController.reload();

  Future<void> reloadLotes() =>
      _lotsController.load(appPotreirosId: selectedPotreiroId);

  Future<void> reloadPotreiros() => _potreirosController.load();

  Future<void> _loadOpcoesTroca() async {
    _opcoesError = null;
    final user = await SessionStorage.getUserSession();
    if (user == null) {
      _opcoesError = 'Usuário não autenticado.';
      return;
    }
    final farmId = await _resolveCurrentFarmId(userId: user.id);
    if (farmId == null) {
      _opcoesError = 'Selecione uma fazenda.';
      return;
    }
    try {
      _opcoesTroca = await _opcoesApi.listar(
        appUsersId: user.id,
        appFazendasId: farmId,
      );
    } on ApiException catch (error) {
      _opcoesError = error.message;
    }
  }

  Future<void> _loadCategorias() async {
    final categories = <int, ListCategoryEntity>{};
    for (final sexo in const [1, 2]) {
      final result = await _getListController.load(sexo);
      for (final category in result?.animaisCategorias ?? const []) {
        categories[category.id] = category;
      }
    }
    _categorias = categories.values.toList(growable: false);
  }

  void onCategoriaDestinoChanged(int? value) {
    selectedCategoriaDestinoId = value;
    _sanitizeSelections();
    notifyListeners();
  }

  void onFaseChanged(int? value) {
    selectedFaseId = value;
    if (value == null) {
      selectedCondicaoAtual = null;
    } else if (selectedCondicaoAtual != null &&
        !condicoesPermitidas.contains(selectedCondicaoAtual)) {
      selectedCondicaoAtual = null;
    }
    notifyListeners();
  }

  void onCondicaoAtualChanged(String? value) {
    selectedCondicaoAtual = value == null
        ? null
        : AnimalCondicao.normalizar(selectedFaseId, value);
    notifyListeners();
  }

  Future<void> onPotreiroChanged(int? value) async {
    selectedPotreiroId = value;
    selectedLoteId = null;
    notifyListeners();
    try {
      await Future.wait([
        _lotsController.load(appPotreirosId: value),
        if (!isEdit) _animalsController.load(appPotreirosId: value),
      ]);
    } catch (_) {}
    _syncSelectedAnimaisComLista();
    notifyListeners();
  }

  Future<void> onLoteChanged(int? value) async {
    selectedLoteId = value;
    if (value != null) {
      final lote = lotes.where((item) => item.id == value).firstOrNull;
      final potreiroDoLote = lote?.appPotreirosId;
      if (potreiroDoLote != null &&
          potreiroDoLote > 0 &&
          selectedPotreiroId != potreiroDoLote) {
        selectedPotreiroId = potreiroDoLote;
        try {
          await _lotsController.load(appPotreirosId: potreiroDoLote);
        } catch (_) {}
      }
    }
    notifyListeners();
    if (isEdit) {
      return;
    }
    try {
      await _animalsController.load(
        appPotreirosId: selectedPotreiroId,
        appAnimaisLotesId: value,
      );
    } catch (_) {}
    _syncSelectedAnimaisComLista();
    notifyListeners();
  }

  void _syncSelectedAnimaisComLista() {
    if (isEdit || _selectedAnimais.isEmpty) {
      return;
    }
    final ids = animais.map((item) => item.id).toSet();
    _selectedAnimais = _selectedAnimais
        .where((item) => ids.contains(item.id))
        .toList(growable: false);
    _sanitizeSelections();
  }

  void toggleAnimal(AnimalEntity animal) {
    if (isEdit) {
      return;
    }
    final isSelected = _selectedAnimais.any((item) => item.id == animal.id);
    _selectedAnimais = isSelected
        ? _selectedAnimais
              .where((item) => item.id != animal.id)
              .toList(growable: false)
        : [..._selectedAnimais, animal];
    _animaisInvalidosMotivos = const {};
    _sanitizeSelections();
    notifyListeners();
  }

  bool isAnimalSelected(int animalId) {
    return _selectedAnimais.any((item) => item.id == animalId);
  }

  String? motivoAnimalInvalido(int animalId) =>
      _animaisInvalidosMotivos[animalId];

  Future<PageActionResult> submit() async {
    final validation = _validateForm();
    if (validation != null) {
      return validation;
    }

    final entity = TrocaCategoriaUpsertEntity(
      id: _editingTroca?.id,
      data: dataController.text.trim(),
      catgDestino: selectedCategoriaDestinoId,
      appAnimaisSubcategoriasId: selectedFaseId,
      condicaoAtual: selectedCondicaoAtual,
      appPotreirosId: selectedPotreiroId,
      appAnimaisLotesId: selectedLoteId,
      obs: _emptyToNull(obsController.text),
      animaisIds: isEdit
          ? const []
          : _selectedAnimais.map((animal) => animal.id).toList(growable: false),
    );

    try {
      _animaisInvalidosMotivos = const {};
      final result = isEdit
          ? await _editController.submit(entity)
          : await _addController.submit(entity);
      if (result == null) {
        return PageActionResult(
          isSuccess: false,
          message: isEdit
              ? 'Nao foi possivel atualizar a troca.'
              : 'Nao foi possivel salvar a troca.',
        );
      }
      return PageActionResult(
        isSuccess: result.isSuccess,
        message: result.message,
      );
    } on TrocaCategoriaAnimaisInvalidosException catch (error) {
      _animaisInvalidosMotivos = {
        for (final item in error.animaisInvalidos) item.id: item.motivo,
      };
      notifyListeners();
      return PageActionResult(
        isSuccess: false,
        message: _formatAnimaisInvalidosMessage(error),
      );
    } on ApiException catch (error) {
      return PageActionResult(isSuccess: false, message: error.message);
    } catch (_) {
      return PageActionResult(
        isSuccess: false,
        message:
            errorMessage ??
            (isEdit
                ? 'Nao foi possivel atualizar a troca.'
                : 'Nao foi possivel salvar a troca.'),
      );
    }
  }

  void _sanitizeSelections() {
    if (isEdit) {
      return;
    }
    if (_selectedAnimais.isEmpty) {
      selectedCategoriaDestinoId = null;
      selectedFaseId = null;
      selectedCondicaoAtual = null;
      return;
    }
    final destinos = _destinosPermitidosIds.toSet();
    if (selectedCategoriaDestinoId != null &&
        !destinos.contains(selectedCategoriaDestinoId)) {
      selectedCategoriaDestinoId = null;
    }
    final faseIds = _fasesPermitidas.map((item) => item.id).toSet();
    if (selectedFaseId != null && !faseIds.contains(selectedFaseId)) {
      selectedFaseId = null;
      selectedCondicaoAtual = null;
    }
    if (selectedCondicaoAtual != null &&
        !condicoesPermitidas.contains(selectedCondicaoAtual)) {
      selectedCondicaoAtual = null;
    }
  }

  PageActionResult? _validateForm() {
    if (dataController.text.trim().isEmpty) {
      return const PageActionResult(
        isSuccess: false,
        message: 'Informe a data da troca.',
      );
    }
    if (!isEdit && _selectedAnimais.isEmpty) {
      return const PageActionResult(
        isSuccess: false,
        message: 'Selecione pelo menos um animal.',
      );
    }
    if (!isEdit && !_hasAnimalLevelChange) {
      return const PageActionResult(
        isSuccess: false,
        message:
            'Informe categoria de destino, fase e/ou status para aplicar a troca.',
      );
    }
    if (_requiresPotreiroLote && selectedPotreiroId == null) {
      return const PageActionResult(
        isSuccess: false,
        message: 'Selecione o potreiro.',
      );
    }
    if (_requiresPotreiroLote && selectedLoteId == null) {
      return const PageActionResult(
        isSuccess: false,
        message: 'Selecione o lote.',
      );
    }
    if (isEdit && selectedCategoriaDestinoId == null) {
      return const PageActionResult(
        isSuccess: false,
        message: 'Selecione a categoria de destino.',
      );
    }
    if (selectedFaseId == null && selectedCondicaoAtual != null) {
      return const PageActionResult(
        isSuccess: false,
        message: 'Selecione a fase antes do status.',
      );
    }
    if (selectedCondicaoAtual != null &&
        !condicoesPermitidas.contains(selectedCondicaoAtual)) {
      return const PageActionResult(
        isSuccess: false,
        message: 'Status inválido para a fase selecionada.',
      );
    }
    return null;
  }

  String _formatAnimaisInvalidosMessage(
    TrocaCategoriaAnimaisInvalidosException error,
  ) {
    final linhas = error.animaisInvalidos.map((item) {
      final brinco = item.brinco?.trim();
      final rotulo = brinco != null && brinco.isNotEmpty
          ? brinco
          : 'ID ${item.id}';
      return '$rotulo: ${item.motivo}';
    });
    return '${error.message}\n${linhas.join('\n')}';
  }

  String? _findPotreiroName(int? id) {
    if (id == null) return null;
    try {
      return potreiros.firstWhere((item) => item.id == id).nome;
    } catch (_) {
      return null;
    }
  }

  String? _findLoteName(int? id) {
    if (id == null) return null;
    try {
      return lotes.firstWhere((item) => item.id == id).nome;
    } catch (_) {
      return null;
    }
  }

  String? _findCategoriaName(int? id) {
    if (id == null) return null;
    try {
      return categorias.firstWhere((item) => item.id == id).nome;
    } catch (_) {
      return null;
    }
  }

  String? _findFaseName(int? id) {
    if (id == null) return null;
    for (final categoria in _categorias) {
      for (final sub in categoria.subcategorias) {
        if (sub.id == id) {
          return sub.nome;
        }
      }
    }
    return null;
  }

  String? _emptyToNull(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  @override
  void dispose() {
    _addController.removeListener(notifyListeners);
    _editController.removeListener(notifyListeners);
    _animalsController.removeListener(notifyListeners);
    _getListController.removeListener(notifyListeners);
    _lotsController.removeListener(notifyListeners);
    _potreirosController.removeListener(notifyListeners);
    dataController.dispose();
    obsController.dispose();
    animalFilterController.dispose();
    super.dispose();
  }
}
