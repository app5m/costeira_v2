import 'package:costeira/features/financeiro/domain/financeiro_mock.dart';
import 'package:costeira/features/financeiro/presentation/widgets/apropriacoes_insumos_section.dart';
import 'package:costeira/features/financeiro/presentation/widgets/financeiro_ui.dart';
import 'package:costeira/theme/colors.dart';
import 'package:flutter/material.dart';

class ApropriacoesInsumosPage extends StatelessWidget {
  const ApropriacoesInsumosPage({super.key, required this.aoVoltar});

  final VoidCallback aoVoltar;

  @override
  Widget build(BuildContext context) {
    final loja = FinanceiroEscopo.of(context);
    return Scaffold(
      backgroundColor: fundoFinanceiro,
      appBar: AppBar(
        backgroundColor: MyColors.colorPrimary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: aoVoltar,
        ),
        title: Text(
          'Apropriações de insumos (${loja.totalApropriacoesInsumos})',
          style: const TextStyle(fontFamily: 'Montserrat', fontSize: 15),
        ),
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
          children: [
            if (loja.carregandoApropriacoesInsumos &&
                loja.apropriacoesInsumos.isEmpty)
              const LoadingFinanceiro(altura: 160, rotulo: 'Carregando…')
            else if (loja.apropriacoesInsumos.isEmpty)
              const CartaoBranco(
                child: Text(
                  'Nenhuma apropriação de insumo neste mês.',
                  style: TextStyle(
                    fontFamily: 'Montserrat',
                    color: Color(0xFF8692A8),
                  ),
                ),
              )
            else
              for (final item in loja.apropriacoesInsumos)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: CartaoBranco(child: ApropriacaoInsumoTile(item: item)),
                ),
          ],
        ),
      ),
    );
  }
}
