import 'package:costeira/core/components/app_select_overlay.dart';
import 'package:costeira/core/components/app_snack.dart';
import 'package:costeira/core/components/adaptive_selection_modal.dart';
import 'package:costeira/core/components/custom_button.dart';
import 'package:costeira/features/animals/presentation/widgets/animal_lot_selector.dart';
import 'package:costeira/features/animals/presentation/web/animal_lot_add_web_dialog.dart';
import 'package:costeira/features/movimentacoes/abortos/domain/aborto_lancamento_modo.dart';
import 'package:costeira/features/movimentacoes/abortos/presentation/page_controllers/aborto_form_page_controller.dart';
import 'package:costeira/features/movimentacoes/domain/entities/aborto_entity.dart';
import 'package:costeira/features/potreiros/presentation/widgets/potreiro_selector.dart';
import 'package:costeira/features/potreiros/presentation/web/potreiro_add_web_dialog.dart';
import 'package:costeira/theme/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_modular/flutter_modular.dart';

class AbortoFormPage extends StatefulWidget {
  const AbortoFormPage({super.key, this.aborto});

  final AbortoEntity? aborto;

  @override
  State<AbortoFormPage> createState() => _AbortoFormPageState();
}

class _AbortoFormPageState extends State<AbortoFormPage> {
  final AbortoFormPageController _pageController =
      Modular.get<AbortoFormPageController>();

  @override
  void initState() {
    super.initState();
    _pageController.init(aborto: widget.aborto);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final result = await _pageController.submit();
    if (!mounted) {
      return;
    }
    if (result.isSuccess) {
      Navigator.pop(context, {'success': true, 'message': result.message});
      return;
    }
    AppSnackBar.show(context: context, message: result.message, isError: true);
  }

  Future<void> _selectDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 10),
      lastDate: DateTime(now.year + 10),
    );
    if (picked == null) {
      return;
    }
    _pageController.dataController.text =
        '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
  }

  Future<void> _openPotreiroSelection() async {
    final result = await showAdaptiveSelectionModal<PotreiroSelectionResult>(
      context: context,
      title: 'Selecionar potreiro',
      builder: (embeddedInDialog) => PotreiroSelectionSheet(
        potreiros: _pageController.potreiros,
        initialSelectedPotreiroId: _pageController.selectedPotreiroId,
        isLoading: _pageController.isLoading,
        errorMessage: _pageController.errorMessage,
        embeddedInDialog: embeddedInDialog,
      ),
    );

    if (!mounted || result == null) {
      return;
    }

    if (result.shouldAddPotreiro) {
      final created = await openPotreiroAdd(context);
      if (created?['success'] == true) {
        await _pageController.reloadPotreiros();
        if (mounted) {
          await _openPotreiroSelection();
        }
      }
      return;
    }
    await _pageController.onPotreiroChanged(result.selectedPotreiroId);
  }

  Future<void> _openLotSelection() async {
    final result = await showAdaptiveSelectionModal<AnimalLotSelectionResult>(
      context: context,
      title: 'Selecionar lote',
      builder: (embeddedInDialog) => AnimalLotSelectionSheet(
        lots: _pageController.lotsForSelection,
        initialSelectedLotId: _pageController.selectedLotId,
        isLoading: _pageController.isLoading,
        errorMessage: _pageController.errorMessage,
        embeddedInDialog: embeddedInDialog,
      ),
    );

    if (!mounted || result == null) {
      return;
    }

    if (result.shouldAddLot) {
      final created = await openAnimalLotAdd(context);
      if (created?['success'] == true) {
        await _pageController.reloadLots();
        if (mounted) {
          await _openLotSelection();
        }
      }
      return;
    }
    await _pageController.onLotChanged(result.selectedLotId);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pageController,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: MyColors.colorPrimary,
            leading: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
            ),
            title: Text(
              _pageController.isEdit ? 'Editar aborto' : 'Adicionar aborto',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontFamily: 'Montserrat',
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          body: SafeArea(
            top: false,
            child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!_pageController.isEdit) ...[
                  _buildModoToggle(),
                  const SizedBox(height: 18),
                ],
                if (_pageController.isEdit) ...[
                  PotreiroSelectorField(
                    label: 'Potreiro',
                    value: _pageController.selectedPotreiroLabel,
                    onTap: _openPotreiroSelection,
                    isLoading: _pageController.isLoading,
                    errorMessage: _pageController.errorMessage,
                  ),
                  AnimalLotSelectorField(
                    label: 'Lote',
                    value: _pageController.selectedLotLabel,
                    onTap: _openLotSelection,
                    isLoading: _pageController.isLoading,
                    errorMessage: null,
                  ),
                ],
                if (_pageController.isComBrinco) ...[
                  PotreiroSelectorField(
                    label: 'Potreiro',
                    value: _pageController.selectedPotreiroLabel,
                    onTap: _openPotreiroSelection,
                    isLoading: _pageController.isLoading,
                    errorMessage: _pageController.errorMessage,
                  ),
                  AnimalLotSelectorField(
                    label: 'Lote',
                    value: _pageController.selectedLotLabel,
                    onTap: () async {
                      if (_pageController.selectedPotreiroId == null) {
                        return;
                      }
                      await _openLotSelection();
                    },
                    isLoading: _pageController.isLoading,
                    errorMessage: null,
                  ),
                  _buildComBrincoHint(),
                  if (_pageController.showMaeSelect &&
                      !_pageController.hasMaes &&
                      !_pageController.isLoading)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 18),
                      child: Text(
                        'Nenhuma fêmea prenhe neste potreiro/lote.',
                        style: TextStyle(
                          color: Color(0xFF8C8C8C),
                          fontSize: 13,
                        ),
                      ),
                    ),
                  if (_pageController.showMaeSelect && _pageController.hasMaes)
                    _buildMaeSelect(),
                ],
                if (_pageController.isSemBrinco) ...[
                  PotreiroSelectorField(
                    label: 'Potreiro',
                    value: _pageController.selectedPotreiroLabel,
                    onTap: _openPotreiroSelection,
                    isLoading: _pageController.isLoading,
                    errorMessage: _pageController.errorMessage,
                  ),
                  AnimalLotSelectorField(
                    label: 'Lote',
                    value: _pageController.selectedLotLabel,
                    onTap: _openLotSelection,
                    isLoading: _pageController.isLoading,
                    errorMessage: null,
                  ),
                  _buildQuantidadeField(),
                ],
                _buildDateField(),
                _buildObsField(),
                if (_pageController.errorMessage != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _pageController.errorMessage!,
                    style: const TextStyle(color: Colors.red, fontSize: 12),
                  ),
                ],
                const SizedBox(height: 20),
                CustomButton(
                  onPressed: _submit,
                  text: _pageController.isEdit ? 'Salvar' : 'Adicionar',
                  enabled:
                      !_pageController.isLoading && _pageController.isFormValid,
                  isLoading: _pageController.isLoading,
                ),
                const SizedBox(height: 80),
              ],
            ),
          ),
          ),
        );
      },
    );
  }

  Widget _buildModoToggle() {
    final comSelected =
        _pageController.modo == AbortoLancamentoModo.comBrinco;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Tipo de registro',
          style: TextStyle(
            color: Color(0xFF313131),
            fontSize: 14,
            fontFamily: 'Montserrat',
            fontWeight: FontWeight.w400,
            height: 1.50,
          ),
        ),
        const SizedBox(height: 8),
        _ChoiceRow(
          leftLabel: 'Com brinco',
          rightLabel: 'Sem brinco',
          leftSelected: comSelected,
          onLeft: () =>
              _pageController.setModo(AbortoLancamentoModo.comBrinco),
          onRight: () =>
              _pageController.setModo(AbortoLancamentoModo.semBrinco),
        ),
      ],
    );
  }

  Widget _buildComBrincoHint() {
    return const Padding(
      padding: EdgeInsets.only(bottom: 18),
      child: Text(
        'Só aparecem lotes com pelo menos uma fêmea prenhe neste potreiro.',
        style: TextStyle(color: Color(0xFF8C8C8C), fontSize: 12),
      ),
    );
  }

  Widget _buildMaeSelect() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Brinco da mãe',
          style: TextStyle(
            color: Color(0xFF313131),
            fontSize: 14,
            fontFamily: 'Montserrat',
          ),
        ),
        const SizedBox(height: 6),
        AppSelectOverlay<int>(
          value: _pageController.selectedMaeId,
          placeholder: _pageController.selectedMaeLabel,
          options: _pageController.maes
              .map(
                (animal) => AppSelectOption<int>(
                  value: animal.id,
                  label: animal.brinco!.trim(),
                ),
              )
              .toList(growable: false),
          onChanged: _pageController.onMaeChanged,
        ),
        const SizedBox(height: 18),
      ],
    );
  }

  Widget _buildQuantidadeField() {
    return _FieldContainer(
      label: 'Quantidade de abortos',
      child: TextField(
        controller: _pageController.quantidadeAbortosController,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: _inputDecoration('Ex: 3'),
      ),
    );
  }

  Widget _buildDateField() {
    return _FieldContainer(
      label: 'Data do aborto',
      child: TextField(
        controller: _pageController.dataController,
        readOnly: true,
        onTap: _selectDate,
        decoration: _inputDecoration('00/00/0000'),
      ),
    );
  }

  Widget _buildObsField() {
    return _FieldContainer(
      label: 'Observações',
      child: TextField(
        controller: _pageController.obsController,
        minLines: 3,
        maxLines: 5,
        decoration: _inputDecoration('Ex: Registro de aborto'),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: const Color(0xFFEBEBEB),
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide.none,
      ),
    );
  }
}

class _FieldContainer extends StatelessWidget {
  const _FieldContainer({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF313131),
            fontSize: 14,
            fontFamily: 'Montserrat',
            fontWeight: FontWeight.w400,
            height: 1.50,
          ),
        ),
        const SizedBox(height: 6),
        child,
        const SizedBox(height: 18),
      ],
    );
  }
}

class _ChoiceRow extends StatelessWidget {
  const _ChoiceRow({
    required this.leftLabel,
    required this.rightLabel,
    required this.leftSelected,
    this.onLeft,
    this.onRight,
  });

  final String leftLabel;
  final String rightLabel;
  final bool leftSelected;
  final VoidCallback? onLeft;
  final VoidCallback? onRight;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ChoiceChip(
            label: leftLabel,
            selected: leftSelected,
            onTap: onLeft,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _ChoiceChip(
            label: rightLabel,
            selected: !leftSelected,
            onTap: onRight,
          ),
        ),
      ],
    );
  }
}

class _ChoiceChip extends StatelessWidget {
  const _ChoiceChip({required this.label, required this.selected, this.onTap});

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 52,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFD9EDE1) : const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? MyColors.colorPrimary : const Color(0xFFE2E2E2),
            width: selected ? 2 : 1,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: selected ? MyColors.colorPrimary : const Color(0xFF5A5A5A),
            fontSize: 13,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
      ),
    );
  }
}