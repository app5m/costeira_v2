import 'package:costeira/core/api/api_client.dart';
import 'package:costeira/core/api/api_exception.dart';
import 'package:costeira/core/components/app_snack.dart';
import 'package:costeira/features/financeiro/domain/chave_idempotencia.dart';
import 'package:costeira/features/financeiro/infra/financeiro_api.dart';
import 'package:costeira/theme/colors.dart';
import 'package:flutter/material.dart';

class ControlaEstoqueInsumosSwitch extends StatefulWidget {
  const ControlaEstoqueInsumosSwitch({super.key});

  @override
  State<ControlaEstoqueInsumosSwitch> createState() =>
      _ControlaEstoqueInsumosSwitchState();
}

class _ControlaEstoqueInsumosSwitchState extends State<ControlaEstoqueInsumosSwitch> {
  final _api = FinanceiroApi(ApiClient.instance);
  bool? _ativo;
  bool _carregando = true;
  bool _salvando = false;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    setState(() => _carregando = true);
    try {
      final mapa = await _api.contextoFinanceiro();
      final flag = mapa['controla_estoque_insumos'];
      _ativo = flag is bool ? flag : flag?.toString() == '1';
    } catch (_) {
      _ativo ??= true;
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  Future<void> _salvar(bool value) async {
    setState(() => _salvando = true);
    try {
      final ok = await _api.configurarEstoqueInsumos(
        controlaEstoque: value,
        motivo: value
            ? 'Ativar controle de estoque de insumos'
            : 'Desativar controle de estoque de insumos',
        chave: ChaveIdempotencia.nova('estoque-insumos'),
      );
      if (!mounted) return;
      setState(() => _ativo = ok);
      AppSnackBar.show(
        context: context,
        message: 'Controle de insumos atualizado.',
        isError: false,
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      AppSnackBar.show(context: context, message: error.message);
      await _carregar();
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_carregando) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: LinearProgressIndicator(minHeight: 2),
      );
    }
    final ativo = _ativo ?? true;
    return SwitchListTile.adaptive(
      contentPadding: EdgeInsets.zero,
      title: const Text(
        'Controlar estoque de insumos',
        style: TextStyle(
          fontFamily: 'Montserrat',
          fontWeight: FontWeight.w600,
          fontSize: 14,
          color: Color(0xFF313131),
        ),
      ),
      subtitle: const Text(
        'Ligado: compras entram pelo estoque e manejos consomem saldo. '
        'Desligado: compras viram lançamento financeiro (rubrica Compra de insumo para o rebanho).',
        style: TextStyle(
          fontFamily: 'Montserrat',
          fontSize: 12,
          color: Color(0xFF6B6B6B),
        ),
      ),
      value: ativo,
      activeColor: MyColors.colorPrimary,
      onChanged: _salvando ? null : (v) => _salvar(v),
    );
  }
}