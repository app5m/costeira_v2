import 'package:costeira/features/financeiro/domain/financeiro_mock.dart';
import 'package:costeira/features/financeiro/presentation/pages/pendencias_produtivo_actions.dart';
import 'package:costeira/features/financeiro/presentation/widgets/financeiro_ui.dart';
import 'package:costeira/features/financeiro/presentation/widgets/pendencias_produtivo_section.dart';
import 'package:costeira/theme/colors.dart';
import 'package:flutter/material.dart';

class PendenciasProdutivoPage extends StatelessWidget {
  const PendenciasProdutivoPage({super.key, required this.aoVoltar});

  final VoidCallback aoVoltar;

  @override
  Widget build(BuildContext context) {
    final loja = FinanceiroEscopo.of(context);
    return Scaffold(
      backgroundColor: fundoFinanceiro,
      appBar: AppBar(
        backgroundColor: MyColors.colorPrimary,
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: aoVoltar),
        title: Text(
          'Pendências do Produtivo (${loja.totalPendenciasProdutivo})',
          style: const TextStyle(fontFamily: 'Montserrat', fontSize: 15),
        ),
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
          children: [
            const ContextoFinanceiroFiltros(mostrarAno: false),
            const SizedBox(height: 12),
            if (loja.carregandoPendenciasProdutivo && loja.pendenciasProdutivo.isEmpty)
              const LoadingFinanceiro(altura: 160, rotulo: 'Carregando…')
            else if (loja.pendenciasProdutivo.isEmpty)
              const CartaoBranco(
                child: Text(
                  'Nenhuma pendência do produtivo nesta fazenda.',
                  style: TextStyle(fontFamily: 'Montserrat', color: Color(0xFF8692A8)),
                ),
              )
            else
              for (final item in loja.pendenciasProdutivo)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: CartaoBranco(
                    child: PendenciaProdutivoTile(
                      item: item,
                      onConfirmar: () => executarConfirmarPendenciaProdutivo(context, loja, item),
                      onBaixa: (titulo) =>
                          executarBaixaPendenciaProdutivo(context, loja, item, titulo),
                      onConfirmarRevisao: () =>
                          executarConfirmarRevisaoProdutivo(context, loja, item),
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}