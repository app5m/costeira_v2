import 'package:costeira/features/financeiro/domain/financeiro_mock.dart';
import 'package:costeira/features/financeiro/domain/pendencia_produtivo.dart';
import 'package:costeira/features/financeiro/presentation/widgets/financeiro_ui.dart';
import 'package:costeira/theme/colors.dart';
import 'package:flutter/material.dart';

class PendenciasProdutivoSection extends StatelessWidget {
  const PendenciasProdutivoSection({
    super.key,
    required this.aoVerTodas,
    required this.onConfirmar,
    required this.onBaixa,
    required this.onConfirmarRevisao,
  });

  final VoidCallback aoVerTodas;
  final Future<void> Function(PendenciaProdutivo) onConfirmar;
  final Future<void> Function(PendenciaProdutivo, TituloPendenciaProdutivo) onBaixa;
  final Future<void> Function(PendenciaProdutivo) onConfirmarRevisao;

  @override
  Widget build(BuildContext context) {
    final loja = FinanceiroEscopo.of(context);
    final lista = loja.pendenciasProdutivo.take(3).toList();
  final total = loja.totalPendenciasProdutivo;

    return CartaoBranco(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Text(
                      'Pendências do Produtivo',
                      style: TextStyle(
                        fontFamily: 'Montserrat',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (total > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0x1400823A),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '$total',
                          style: const TextStyle(
                            fontFamily: 'Montserrat',
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: MyColors.colorPrimary,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (total > lista.length)
                TextButton(onPressed: aoVerTodas, child: const Text('Ver todas')),
            ],
          ),
          const SizedBox(height: 8),
          if (loja.carregandoPendenciasProdutivo)
            const LoadingFinanceiro(altura: 64, rotulo: 'Carregando fila…')
          else if (lista.isEmpty)
            const Text(
              'Nenhuma pendência do produtivo.',
              style: TextStyle(
                fontFamily: 'Montserrat',
                fontSize: 13,
                color: Color(0xFF8692A8),
              ),
            )
          else
            for (final item in lista) ...[
              PendenciaProdutivoTile(
                item: item,
                onConfirmar: () => onConfirmar(item),
                onBaixa: (titulo) => onBaixa(item, titulo),
                onConfirmarRevisao: () => onConfirmarRevisao(item),
              ),
              const SizedBox(height: 8),
            ],
        ],
      ),
    );
  }
}

class PendenciaProdutivoTile extends StatelessWidget {
  const PendenciaProdutivoTile({
    super.key,
    required this.item,
    required this.onConfirmar,
    required this.onBaixa,
    required this.onConfirmarRevisao,
  });

  final PendenciaProdutivo item;
  final VoidCallback onConfirmar;
  final ValueChanged<TituloPendenciaProdutivo> onBaixa;
  final VoidCallback onConfirmarRevisao;

  @override
  Widget build(BuildContext context) {
    final cor = item.entrada ? MyColors.colorPrimary : const Color(0xFFC62828);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE8E8E8)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                item.ehRevisao ? Icons.edit_note_outlined : Icons.sync_alt,
                size: 16,
                color: cor,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${item.rotuloOrigem} #${item.origemId}',
                  style: const TextStyle(
                    fontFamily: 'Montserrat',
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
              Text(
                item.rotuloOperacao,
                style: TextStyle(
                  fontFamily: 'Montserrat',
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: item.ehRevisao ? const Color(0xFFB8860B) : const Color(0xFF6B6B6B),
                ),
              ),
            ],
          ),
          if (item.criadoEm.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              item.criadoEm,
              style: const TextStyle(
                fontFamily: 'Montserrat',
                fontSize: 11,
                color: Color(0xFF8692A8),
              ),
            ),
          ],
          const SizedBox(height: 8),
          for (final titulo in item.titulos) ...[
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        titulo.descricao,
                        style: const TextStyle(
                          fontFamily: 'Montserrat',
                          fontSize: 12,
                        ),
                      ),
                      if ((titulo.dataVencimento ?? '').isNotEmpty)
                        Text(
                          'Venc. ${titulo.dataVencimento}',
                          style: const TextStyle(
                            fontFamily: 'Montserrat',
                            fontSize: 11,
                            color: Color(0xFF8692A8),
                          ),
                        ),
                    ],
                  ),
                ),
                Text(
                  reais(titulo.valor),
                  style: const TextStyle(
                    fontFamily: 'Montserrat',
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            if (item.titulos.length > 1 && titulo != item.titulos.last)
              const Divider(height: 12),
          ],
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (item.ehRevisao)
                OutlinedButton(
                  onPressed: onConfirmarRevisao,
                  child: const Text('Confirmar revisão'),
                )
              else ...[
                OutlinedButton(
                  onPressed: onConfirmar,
                  child: const Text('Confirmar lançamento'),
                ),
                for (final titulo in item.titulos)
                  TextButton(
                    onPressed: () => onBaixa(titulo),
                    child: Text(
                      item.entrada ? 'Marcar recebido' : 'Marcar pago',
                    ),
                  ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}