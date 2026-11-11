import 'package:costeira/core/api/api_client.dart';
import 'package:costeira/core/api/api_exception.dart';
import 'package:costeira/core/common/get_list/domain/usecases/get_list_usecase.dart';
import 'package:costeira/core/components/app_snack.dart';
import 'package:costeira/features/fazendas/domain/usecases/resolve_current_farm_id.dart';
import 'package:costeira/features/relatorios/domain/relatorio_models.dart';
import 'package:costeira/features/relatorios/infra/data/relatorios_datasource.dart';
import 'package:costeira/features/relatorios/presentation/relatorios_controller.dart';
import 'package:costeira/features/relatorios/presentation/web/relatorios_periodo_web_dialog.dart';
import 'package:costeira/features/relatorios/presentation/widgets/relatorio_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:lucide_icons/lucide_icons.dart';

class RelatoriosWebPage extends StatefulWidget {
  const RelatoriosWebPage({super.key});

  @override
  State<RelatoriosWebPage> createState() => _RelatoriosWebPageState();
}

class _RelatoriosWebPageState extends State<RelatoriosWebPage> {
  late final RelatoriosController _controller;
  bool _restaurandoHub = false;

  @override
  void initState() {
    super.initState();
    _controller = RelatoriosController(
      datasource: RelatoriosDatasource(Modular.get<ApiClient>()),
      getList: Modular.get<GetListUsecase>(),
      fazenda: Modular.get<ResolveCurrentFarmId>(),
    );
    _controller.addListener(_atualizar);
    _controller.preparar();
  }

  void _atualizar() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller.removeListener(_atualizar);
    _controller.dispose();
    super.dispose();
  }

  Future<void> _recarregar() => _controller.carregar(so: _controller.aberta);

  Future<void> _voltarAoHub() async {
    _controller.fecharDetalhe();
    setState(() => _restaurandoHub = true);
    try {
      await _controller.carregar();
    } finally {
      if (mounted) setState(() => _restaurandoHub = false);
    }
  }

  Future<void> _escolherPeriodoPersonalizado() async {
    await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => RelatoriosPeriodoWebDialog(controller: _controller),
    );
  }

  Future<void> _exportar() async {
    final chave = _controller.aberta;
    if (chave == null) return;
    try {
      await _controller.exportarPdf(chave);
    } on ApiException catch (error) {
      if (!mounted) return;
      AppSnackBar.show(context: context, message: error.message);
    } catch (error) {
      if (!mounted) return;
      AppSnackBar.show(context: context, message: error.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFFF6F7F4),
      child: Column(
        children: [
          _toolbar(),
          const Divider(height: 1, color: Color(0xFFE7E4DD)),
          Expanded(child: _controller.aberta == null ? _hub() : _detalhe()),
        ],
      ),
    );
  }

  Widget _toolbar() {
    final bloco = _controller.blocoAberto;
    final emDetalhe = _controller.aberta != null;
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 720;
        return ColoredBox(
          color: Colors.white,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              compact ? 16 : 28,
              compact ? 16 : 22,
              compact ? 16 : 28,
              compact ? 16 : 22,
            ),
            child: Row(
              children: [
                if (emDetalhe) ...[
                  IconButton(
                    tooltip: 'Voltar',
                    onPressed: _restaurandoHub ? null : _voltarAoHub,
                    style: _iconeToolbarStyle(const Color(0xFF313131)),
                    icon: const Icon(LucideIcons.chevronLeft, size: 18),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        bloco?.titulo ?? 'Relatórios',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Montserrat',
                          fontSize: compact ? 16 : 19,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF252A27),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        bloco?.subtitulo ??
                            'Acompanhe os resultados da fazenda por categoria',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Montserrat',
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF7B827D),
                        ),
                      ),
                    ],
                  ),
                ),
                if (emDetalhe) ...[
                  if (compact)
                    IconButton(
                      tooltip: 'Exportar PDF',
                      onPressed: _controller.exportando ? null : _exportar,
                      style: _iconeToolbarStyle(RelatorioCores.verde),
                      icon: _iconeExportacao(),
                    )
                  else
                    ElevatedButton.icon(
                      onPressed: _controller.exportando ? null : _exportar,
                      style: ElevatedButton.styleFrom(
                        elevation: 0,
                        minimumSize: const Size(0, 40),
                        maximumSize: const Size(double.infinity, 40),
                        fixedSize: const Size.fromHeight(40),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        visualDensity: VisualDensity.compact,
                        backgroundColor: RelatorioCores.verde,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: RelatorioCores.verde
                            .withValues(alpha: 0.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      icon: _iconeExportacao(),
                      label: Text(
                        _controller.exportando
                            ? 'Gerando PDF…'
                            : 'Exportar PDF',
                        style: const TextStyle(
                          fontFamily: 'Montserrat',
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                          height: 1.1,
                        ),
                      ),
                    ),
                  const SizedBox(width: 8),
                ],
                IconButton(
                  tooltip: 'Atualizar',
                  onPressed: _controller.carregando ? null : _recarregar,
                  style: _iconeToolbarStyle(RelatorioCores.verde),
                  icon: _controller.carregando
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(LucideIcons.refreshCw, size: 16),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  ButtonStyle _iconeToolbarStyle(Color foreground) {
    return IconButton.styleFrom(
      foregroundColor: foreground,
      backgroundColor: const Color(0xFFF0F2ED),
      minimumSize: const Size(40, 40),
      maximumSize: const Size(40, 40),
      fixedSize: const Size(40, 40),
      padding: EdgeInsets.zero,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.compact,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    );
  }

  Widget _iconeExportacao() {
    if (_controller.exportando) {
      return const SizedBox(
        width: 16,
        height: 16,
        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
      );
    }
    return const Icon(Icons.picture_as_pdf_outlined, size: 18);
  }

  Widget _hub() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final chaves = _controller.lista.chavesVisiveis;
        final wide = constraints.maxWidth >= 720;
        final columns = constraints.maxWidth >= 1280
            ? 4
            : constraints.maxWidth >= 960
            ? 3
            : 2;
        final padding = EdgeInsets.fromLTRB(
          wide ? 28 : 16,
          wide ? 24 : 18,
          wide ? 28 : 16,
          32,
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _barraPeriodo(horizontalPadding: wide ? 28 : 16),
            if (_controller.erro != null)
              Padding(
                padding: EdgeInsets.fromLTRB(
                  wide ? 28 : 16,
                  0,
                  wide ? 28 : 16,
                  8,
                ),
                child: _ErroInline(texto: _controller.erro!),
              ),
            Expanded(
              child:
                  _restaurandoHub || (_controller.carregando && chaves.isEmpty)
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: RelatorioCores.verde,
                      ),
                    )
                  : chaves.isEmpty
                  ? RefreshIndicator(
                      color: RelatorioCores.verde,
                      onRefresh: _recarregar,
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: padding,
                        children: const [
                          SizedBox(height: 72),
                          Text(
                            'Nenhum relatório disponível neste período.',
                            textAlign: TextAlign.center,
                            style: subtituloRelatorio,
                          ),
                        ],
                      ),
                    )
                  : wide
                  ? GridView.builder(
                      padding: padding,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        mainAxisSpacing: 16,
                        crossAxisSpacing: 16,
                        mainAxisExtent: 154,
                      ),
                      itemCount: chaves.length,
                      itemBuilder: (context, index) {
                        final chave = chaves[index];
                        return _RelatorioHubCard(
                          bloco: _controller.lista.bloco(chave)!,
                          onTap: () => _controller.abrir(chave),
                        );
                      },
                    )
                  : ListView.separated(
                      padding: padding,
                      itemCount: chaves.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final chave = chaves[index];
                        return _RelatorioHubCard(
                          bloco: _controller.lista.bloco(chave)!,
                          onTap: () => _controller.abrir(chave),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _detalhe() {
    final chave = _controller.aberta!;
    final bloco = _controller.lista.bloco(chave);
    if (_controller.carregando && bloco == null) {
      return Column(
        children: [
          _barraPeriodo(horizontalPadding: 16),
          const Expanded(
            child: Center(
              child: CircularProgressIndicator(color: RelatorioCores.verde),
            ),
          ),
        ],
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 720;
        final horizontal = wide ? 28.0 : 16.0;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _barraPeriodo(horizontalPadding: horizontal),
            Expanded(
              child: RefreshIndicator(
                color: RelatorioCores.verde,
                onRefresh: _recarregar,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(horizontal, 4, horizontal, 40),
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (_controller.erro != null) ...[
                          const SizedBox(height: 10),
                          _ErroInline(texto: _controller.erro!),
                        ],
                        if (bloco == null) ...[
                          const SizedBox(height: 18),
                          const Text(
                            'Sem dados para este relatório.',
                            style: subtituloRelatorio,
                          ),
                        ] else
                          _conteudoDetalhe(bloco),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _conteudoDetalhe(RelatorioBloco bloco) {
    final inds = bloco.indicadoresVisiveis;
    final grafs = bloco.graficosVisiveis;
    final listas = bloco.listasVisiveis;
    final secoes = <_SecaoRelatorioWeb>[
      for (final entry in grafs.entries)
        _SecaoRelatorioWeb(
          titulo: rotuloGraficoRelatorio(entry.key),
          linhas: entry.value,
        ),
      for (final entry in listas.entries)
        _SecaoRelatorioWeb(
          titulo: rotuloListaRelatorio(entry.key),
          linhas: entry.value,
        ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final largura = constraints.maxWidth;
        final maximoColunasKpi = largura >= 1240
            ? 6
            : largura >= 960
            ? 4
            : largura >= 680
            ? 3
            : 2;
        final colunasKpi = inds.length == 1 && maximoColunasKpi >= 3
            ? 3
            : inds.length.clamp(1, maximoColunasKpi);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (inds.isNotEmpty) ...[
              const SizedBox(height: 18),
              const Text('Resumo', style: tituloSecaoRelatorio),
              const SizedBox(height: 10),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: colunasKpi,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  mainAxisExtent: 106,
                ),
                itemCount: inds.length,
                itemBuilder: (context, index) {
                  final entry = inds.entries.elementAt(index);
                  return CartaoKpiRelatorio(
                    titulo: rotuloIndicadorRelatorio(entry.key),
                    valor: entry.value,
                  );
                },
              ),
            ],
            if (secoes.isNotEmpty) ...[
              const SizedBox(height: 24),
              _GradeSecoesRelatorio(secoes: secoes),
            ],
            if (inds.isEmpty && secoes.isEmpty) ...[
              const SizedBox(height: 18),
              const Text(
                'API não retornou indicadores, gráficos nem listas neste período.',
                style: subtituloRelatorio,
              ),
            ],
            if (_controller.lista.limitacoes.isNotEmpty) ...[
              const SizedBox(height: 24),
              LimitacoesRelatorio(itens: _controller.lista.limitacoes),
            ],
          ],
        );
      },
    );
  }

  Widget _barraPeriodo({required double horizontalPadding}) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        horizontalPadding,
        18,
        horizontalPadding,
        14,
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            ChipPeriodoRelatorio(
              rotulo: 'Mês atual',
              ativo: _controller.periodo == TipoPeriodoRelatorio.mesAtual,
              onTap: () =>
                  _controller.setPeriodo(TipoPeriodoRelatorio.mesAtual),
            ),
            const SizedBox(width: 8),
            ChipPeriodoRelatorio(
              rotulo: 'Mês anterior',
              ativo: _controller.periodo == TipoPeriodoRelatorio.mesAnterior,
              onTap: () =>
                  _controller.setPeriodo(TipoPeriodoRelatorio.mesAnterior),
            ),
            const SizedBox(width: 8),
            ChipPeriodoRelatorio(
              rotulo: 'Ano-safra',
              ativo: _controller.periodo == TipoPeriodoRelatorio.anoAgricola,
              onTap: () =>
                  _controller.setPeriodo(TipoPeriodoRelatorio.anoAgricola),
            ),
            const SizedBox(width: 8),
            ChipPeriodoRelatorio(
              rotulo: 'Personalizado',
              ativo: _controller.periodo == TipoPeriodoRelatorio.personalizado,
              onTap: _escolherPeriodoPersonalizado,
            ),
          ],
        ),
      ),
    );
  }
}

class _GradeSecoesRelatorio extends StatelessWidget {
  const _GradeSecoesRelatorio({required this.secoes});

  final List<_SecaoRelatorioWeb> secoes;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < secoes.length; i++) ...[
          if (i > 0) const SizedBox(height: 24),
          secoes[i],
        ],
      ],
    );
  }
}

class _SecaoRelatorioWeb extends StatelessWidget {
  const _SecaoRelatorioWeb({required this.titulo, required this.linhas});

  final String titulo;
  final List<Map<String, dynamic>> linhas;

  @override
  Widget build(BuildContext context) {
    final linhasVisiveis = linhas.take(50).toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(titulo, style: tituloSecaoRelatorio)),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFE8EFE9),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${linhas.length} ${linhas.length == 1 ? 'registro' : 'registros'}',
                style: const TextStyle(
                  fontFamily: 'Montserrat',
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: RelatorioCores.verde,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 9),
        if (linhasVisiveis.isEmpty)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: RelatorioCores.cartao,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: RelatorioCores.linha),
            ),
            child: const Text(
              'Sem registros no período.',
              style: subtituloRelatorio,
            ),
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              const espacamento = 16.0;
              final maximoColunas = constraints.maxWidth >= 1200
                  ? 3
                  : constraints.maxWidth >= 680
                  ? 2
                  : 1;
              final colunas = linhasVisiveis.length.clamp(1, maximoColunas);
              final larguraCartao =
                  (constraints.maxWidth - espacamento * (colunas - 1)) /
                  colunas;

              return Wrap(
                spacing: espacamento,
                runSpacing: 12,
                children: [
                  for (final linha in linhasVisiveis)
                    SizedBox(
                      width: larguraCartao,
                      child: CartaoLinhaRelatorio(linha: linha),
                    ),
                ],
              );
            },
          ),
        if (linhas.length > 50) ...[
          const SizedBox(height: 8),
          Text('+ ${linhas.length - 50} itens', style: subtituloRelatorio),
        ],
      ],
    );
  }
}

class _RelatorioHubCard extends StatelessWidget {
  const _RelatorioHubCard({required this.bloco, required this.onTap});

  final RelatorioBloco bloco;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final nInd = bloco.indicadoresVisiveis.length;
    final nGraf = bloco.graficosVisiveis.length;
    final nList = bloco.listasVisiveis.length;
    final partes = <String>[
      if (nInd > 0) '$nInd indicadores',
      if (nGraf > 0) '$nGraf gráficos',
      if (nList > 0) '$nList listas',
    ];
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        hoverColor: const Color(0x071E7A42),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFDCE5DE)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0A17251C),
                blurRadius: 14,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0x141E7A42),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.assessment_outlined,
                  color: RelatorioCores.verde,
                  size: 21,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      bloco.titulo,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tituloRelatorio,
                    ),
                    const SizedBox(height: 5),
                    Text(
                      bloco.subtitulo,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: subtituloRelatorio,
                    ),
                    if (partes.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(partes.join(' · '), style: subtituloRelatorio),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right, color: RelatorioCores.verde),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErroInline extends StatelessWidget {
  const _ErroInline({required this.texto});

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Text(
      texto,
      style: const TextStyle(
        fontFamily: 'Montserrat',
        fontSize: 12,
        color: Color(0xFFC62828),
      ),
    );
  }
}
