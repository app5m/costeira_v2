import 'package:br_validators/validators/br_validators.dart';
import 'package:costeira/app/app_routes.dart';
import 'package:costeira/core/api/api_exception.dart';
import 'package:costeira/core/components/app_buttons.dart';
import 'package:costeira/core/components/app_form_field.dart';
import 'package:costeira/core/components/flow_page_scaffold.dart';
import 'package:costeira/features/auth/models/register_draft.dart';
import 'package:costeira/features/auth/repositories/auth_repository.dart';
import 'package:costeira/features/auth/presentation/widgets/tipo_pessoa_selector.dart';
import 'package:costeira/core/config/ws_constantes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';

class RegisterCompanyPage extends StatefulWidget {
  const RegisterCompanyPage({super.key});

  @override
  State<RegisterCompanyPage> createState() => _RegisterCompanyPageState();
}

class _RegisterCompanyPageState extends State<RegisterCompanyPage> {
  final _formKey = GlobalKey<FormState>();
  final _cnpjController = TextEditingController();
  final _nomeFantasiaController = TextEditingController();
  final _razaoSocialController = TextEditingController();
  final _inscricaoEstadualController = TextEditingController();
  final _authRepository = AuthRepository();
  final _cnpjMaskFormatter = MaskTextInputFormatter(
    mask: '##.###.###/####-##',
    filter: {'#': RegExp(r'\d')},
  );
  int _tipoPessoa = WSConstantes.tipoPessoaJuridica;
  bool _isLookingUpCnpj = false;
  bool _isCnpjApproved = false;
  String? _cnpjMessage;
  bool _cnpjMessageIsError = false;
  String _lastLookedUpCnpj = '';
  int _cnpjLookupRequestId = 0;

  @override
  void dispose() {
    _cnpjController.dispose();
    _nomeFantasiaController.dispose();
    _razaoSocialController.dispose();
    _inscricaoEstadualController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FlowPageScaffold(
      title: 'Cadastrar',
      subtitle: _isFisica
          ? 'Informe o tipo de pessoa para iniciar o cadastro.'
          : 'Informe os dados da empresa para iniciar o cadastro.',
      body: Form(
        key: _formKey,
        onChanged: () => setState(() {}),
        child: Column(
          children: [
            TipoPessoaSelector(
              value: _tipoPessoa,
              onChanged: (value) => setState(() => _tipoPessoa = value),
            ),
            const SizedBox(height: 20),
            if (!_isFisica) ...[
              _buildCnpjField(),
              const SizedBox(height: 16),
              AppFormField(
                label: 'Nome fantasia',
                hintText: 'Nome fantasia',
                controller: _nomeFantasiaController,
                validator: _requiredField,
              ),
              const SizedBox(height: 16),
              AppFormField(
                label: 'Razão social',
                hintText: 'Razão social',
                controller: _razaoSocialController,
                validator: _requiredField,
              ),
              const SizedBox(height: 16),
              AppFormField(
                label: 'Inscrição estadual',
                hintText: '000.000.000',
                controller: _inscricaoEstadualController,
              ),
            ],
          ],
        ),
      ),
      footer: PrimaryButton(
        label: 'Avancar',
        isLoading: !_isFisica && _isLookingUpCnpj,
        onPressed: _canSubmit ? _submit : null,
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_isFisica) {
      await Modular.to.pushNamed(
        AppRoutes.registerResponsible,
        arguments: const RegisterDraft(
          tipoPessoa: WSConstantes.tipoPessoaFisica,
        ),
      );
      return;
    }

    final draft = RegisterDraft(
      cnpj: _cleanDocument(_cnpjController.text),
      nomeFantasia: _nomeFantasiaController.text.trim(),
      razaoSocial: _razaoSocialController.text.trim(),
      ie: _inscricaoEstadualController.text.trim(),
    );

    await Modular.to.pushNamed(AppRoutes.registerResponsible, arguments: draft);
  }

  String? _requiredField(String? value) {
    if ((value ?? '').trim().isEmpty) {
      return 'Campo obrigatorio';
    }
    return null;
  }

  String? _validateCnpj(String? value) {
    final cleanValue = _cleanDocument(value ?? '');
    if (cleanValue.isEmpty) {
      return 'Campo obrigatorio';
    }
    if (cleanValue.length < 14) {
      return null;
    }
    if (!BRValidators.validateCNPJ(cleanValue)) {
      return 'CNPJ invalido';
    }
    return null;
  }

  Widget _buildCnpjField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'CNPJ',
          style: TextStyle(
            color: Color(0xFF313131),
            fontSize: 14,
            fontWeight: FontWeight.w400,
            height: 1.5,
            letterSpacing: 0.1,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _cnpjController,
          keyboardType: TextInputType.number,
          inputFormatters: [_cnpjMaskFormatter],
          autovalidateMode: AutovalidateMode.onUserInteraction,
          validator: _validateCnpj,
          onChanged: _handleCnpjChanged,
          style: const TextStyle(
            color: Color(0xFF313131),
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            hintText: '00.000.000/0000-00',
            hintStyle: const TextStyle(
              color: Color(0xFF8C8C8C),
              fontSize: 14,
              fontWeight: FontWeight.w400,
              height: 1.5,
              letterSpacing: 0.1,
            ),
            suffixIcon: _isLookingUpCnpj
                ? const Padding(
                    padding: EdgeInsets.all(14),
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : _isCnpjApproved
                ? const Icon(Icons.check_circle, color: Colors.green)
                : null,
          ),
        ),
        if (_cnpjMessage != null) ...[
          const SizedBox(height: 6),
          Text(
            _cnpjMessage!,
            style: TextStyle(
              color: _cnpjMessageIsError ? Colors.red : Colors.green,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ],
    );
  }

  void _handleCnpjChanged(String value) {
    final cleanValue = _cleanDocument(value);

    if (cleanValue.length < 14) {
      setState(() {
        _isCnpjApproved = false;
        _isLookingUpCnpj = false;
        _cnpjMessage = null;
        _cnpjMessageIsError = false;
        _lastLookedUpCnpj = '';
      });
      return;
    }

    if (!BRValidators.validateCNPJ(cleanValue)) {
      setState(() {
        _isCnpjApproved = false;
        _isLookingUpCnpj = false;
        _cnpjMessage = 'CNPJ invalido.';
        _cnpjMessageIsError = true;
        _lastLookedUpCnpj = cleanValue;
      });
      return;
    }

    if (_lastLookedUpCnpj != cleanValue) {
      _lookupCnpjData(cleanValue);
    }
  }

  Future<void> _lookupCnpjData(String cleanValue) async {
    final requestId = ++_cnpjLookupRequestId;

    setState(() {
      _isLookingUpCnpj = true;
      _isCnpjApproved = false;
      _cnpjMessage = null;
      _cnpjMessageIsError = false;
    });

    try {
      final result = await _authRepository.lookupCnpj(_cnpjController.text.trim());
      if (!mounted || requestId != _cnpjLookupRequestId) {
        return;
      }

      if (result.nomeFantasia.isNotEmpty) {
        _nomeFantasiaController.text = result.nomeFantasia;
      }
      if (result.razaoSocial.isNotEmpty) {
        _razaoSocialController.text = result.razaoSocial;
      }
      if (result.inscricaoEstadual.isNotEmpty) {
        _inscricaoEstadualController.text = result.inscricaoEstadual;
      }

      setState(() {
        _lastLookedUpCnpj = cleanValue;
        _isLookingUpCnpj = false;
        _isCnpjApproved = true;
        _cnpjMessage = result.situacaoCadastral.isEmpty
            ? 'CNPJ validado com sucesso.'
            : 'CNPJ ${result.situacaoCadastral}.';
        _cnpjMessageIsError = false;
      });
    } on ApiException catch (error) {
      if (!mounted || requestId != _cnpjLookupRequestId) {
        return;
      }

      setState(() {
        _lastLookedUpCnpj = cleanValue;
        _isLookingUpCnpj = false;
        _isCnpjApproved = false;
        _cnpjMessage = error.message;
        _cnpjMessageIsError = true;
      });
    }
  }

  bool get _isFisica => _tipoPessoa == WSConstantes.tipoPessoaFisica;

  bool get _canSubmit =>
      _isFisica ||
      _validateCnpj(_cnpjController.text) == null &&
      _cleanDocument(_cnpjController.text).length == 14 &&
      _isCnpjApproved &&
      _requiredField(_nomeFantasiaController.text) == null &&
      _requiredField(_razaoSocialController.text) == null;

  String _cleanDocument(String value) {
    return value.replaceAll(RegExp(r'\D'), '');
  }
}

typedef Cadastro = RegisterCompanyPage;
