import 'package:costeira/features/financeiro/domain/apropriacao_insumo.dart';
import 'package:costeira/features/financeiro/domain/financeiro_mock.dart';
import 'package:costeira/features/financeiro/presentation/widgets/financeiro_ui.dart';
import 'package:costeira/theme/colors.dart';
import 'package:flutter/material.dart';

class ApropriacoesInsumosSection extends StatelessWidget {
  const ApropriacoesInsumosSection({super.key, required this.aoVerTodas});

  final VoidCallback aoVerTodas;

  @override
  Widget build(BuildContext context) {
    final loja = FinanceiroEscopo.of(context);
    if (loja.controlaEstoqueInsumos == false) {
      return const SizedBox.shrink();
    }
    final lista = loja.apropriacoesInsumos.take(3).toList();
    final total = loja.totalApropriacoesInsumos;

    return CartaoBranco(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Apropriações de insumos',
                  style: TextStyle(
                    fontFamily: 'Montserrat',
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (total > lista.length)
                TextButton(
                  onPressed: aoVerTodas,
                  child: const Text('Ver todas'),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (loja.carregandoApropriacoesInsumos)
            const LoadingFinanceiro(altura: 64, rotulo: 'Carregando…')
          else if (lista.isEmpty)
            const Text(
              'Nenhuma apropriação de insumo neste mês.',
              style: TextStyle(
                fontFamily: 'Montserrat',
                fontSize: 13,
                color: Color(0xFF8692A8),
              ),
            )
          else
            for (final item in lista) ApropriacaoInsumoTile(item: item),
        ],
      ),
    );
  }
}

class ApropriacaoInsumoTile extends StatelessWidget {
  const ApropriacaoInsumoTile({super.key, required this.item});

  final ApropriacaoInsumo item;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Insumo ${item.insumoId} · lote ${item.loteId}',
                  style: const TextStyle(
                    fontFamily: 'Montserrat',
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${item.dataConsumo} · qtd ${item.quantidade}',
                  style: const TextStyle(
                    fontFamily: 'Montserrat',
                    fontSize: 12,
                    color: Color(0xFF8692A8),
                  ),
                ),
              ],
            ),
          ),
          Text(
            item.custoTexto,
            style: TextStyle(
              fontFamily: 'Montserrat',
              fontWeight: FontWeight.w700,
              color: item.custoApropriado == null
                  ? const Color(0xFF8692A8)
                  : MyColors.colorPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
