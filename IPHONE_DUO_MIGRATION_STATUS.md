# Migração iPhone Duo — status

## Estado atual

- **Projeto:** Costeira (Flutter). Escopo: mobile.
- **Situação:** migração concluída e aprovada até a L5. L6–L9 apenas mapeadas.
- **Branch:** `feature/iphone-duo-migration`
- **Base:** `99ea3d7` (`add ajustes`, `main`).
- **Commit de referência:** o commit que criou este arquivo (`feat(iphone-duo): implementa migração até L5`). Para obter o hash:

  ```bash
  git log --diff-filter=A --format='%H %s' -- IPHONE_DUO_MIGRATION_STATUS.md
  ```

- **Validação:** análise estática e testes de widget. **Não houve teste em aparelho nem em simulador, nem validação visual.**

## Poses de referência

Tamanhos lógicos usados nos testes.

| Pose | Tamanho | Insets |
|---|---|---|
| Duo fechado retrato | 466×678 | direita 84, base 34 |
| Duo fechado paisagem esquerda | 678×466 | esquerda 84, base 34 |
| Duo fechado paisagem direita | 678×466 | direita 84, base 34 |
| Duo aberto retrato | 669×951 | topo 82, base 34 |
| Duo aberto paisagem | 951×669 | direita 84, base 34 |
| iPhone convencional | 390×844 | topo 47, base 34 |

O Duo aberto retrato só foi coberto na validação complementar da L4.

## Etapas concluídas

| Etapa | Conteúdo |
|---|---|
| L0 | Auditoria inicial (poses, insets, mapa de problemas). |
| L1 | Shell e navegação: `main_navigation_page`, atalhos do dashboard, título da `PrimarySectionAppBar`. |
| L2 | Autenticação: boas-vindas, código de validação, aguardando aprovação. |
| L3 | Animais, Tarefas e Movimentações, incluindo sheets de exclusão e o filtro de datas. |
| L4 | Financeiro F1–F9. |
| L5 | Telas pushed A1–A7 e Manejos M1–M2. |

## Decisões técnicas

### SafeArea e insets laterais
- O Duo tem inset lateral de 84; o iPhone em retrato tem 0.
- Abas do shell herdam o inset lateral do `body` de `MainNavigationPage`. **Não adicionar `SafeArea` nas abas.**
- Largura vem das constraints (`double.infinity`, `Expanded`, `LayoutBuilder`), não de `MediaQuery.size.width`, que continua sendo a janela inteira.

### Telas pushed
- Proteger só o `body`; a `AppBar` cuida do topo. Verificar antes se o pai ou o filho já tem `SafeArea`.
- L4 usa `SafeArea(top: false, bottom: false)` nas páginas do Financeiro. L3 usa `SafeArea(top: false)`.
- L5 introduziu `SafeAreaPushed` (`lib/core/components/safe_area_pushed.dart`): base protegida **apenas quando há inset lateral**. Usar este componente nas próximas telas pushed.

### Preservação do iPhone convencional
- Ajustes condicionados a inset lateral, altura baixa ou teclado, para não mudar o 390×844.
- Na L5, posição e tamanho dos controles no 390×844 foram comparados com o código anterior nos testes de widget e ficaram iguais.
- Bugs que já existiam no iPhone ficaram fora, salvo autorização.

### Teclado, sheets e diálogos
- Sheets: `isScrollControlled: true`, `SafeArea` e rolagem. Somar `viewInsets.bottom` quando há campo de texto.
- Diálogos com `TextField`: `AlertDialog(scrollable: true)`.
- Telas baixas (altura < 500): cabeçalho fixo passa a rolar com a lista, e o rodapé do Financeiro compacta com o teclado aberto.

### Transição fechado/aberto
- Manter a mesma árvore de widgets nas duas larguras. No shell do Financeiro, o miolo fica num `Expanded` com `key` estável, com ou sem menu lateral, preservando aba, busca, filtros e scroll.

### Restrições de escopo adotadas
- Sem redesign para tablet no Duo aberto.
- Sem mudança em regras de negócio, campos, validações, navegação, APIs, backend, banco, domínio ou arquitetura.
- Sem alteração de telas Web. Componentes compartilhados com a Web só mudam de forma inócua sem insets (exceção: `scrollable: true` vale também nos diálogos Web).
- Sem atualização de dependências.

## Pendências conhecidas

- **Dropdown de parceiros:** com nome longo de fazenda, overflow de 181–189 px no iPhone. Anterior à L5; corrigido só quando há inset lateral.
- **Sessão de manejo:** o botão final pode ficar sob o home indicator no iPhone.
- **Formulário de subusuário (C5):** lista com 95 px em paisagem fechada com teclado.
- **Sessão de manejo:** campos condicionais (dependem de escolha prévia) não testados com teclado.
- **Leitor de tela e fonte ampliada:** não testados.
- **Duo aberto retrato:** telas de parceria e relatórios do Financeiro não entraram todos na validação complementar (do contrato, só o detalhe). L3 e L5 não foram validadas nessa pose.
- **Financeiro:** diálogo "Inativar conta" não testado; sheets de estorno e modais de `lancamento_form` não testados com teclado.
- **Financeiro F10** (`contrato_detalhe_page`, lista curta em paisagem fechada) e itens "Baixos": não executados.
- **Teste Web** `test/features/financeiro/financeiro_web_ui_test.dart` ("financeiro deixa de ser módulo em desenvolvimento na web"): falha também no HEAD limpo.
- **Warnings preexistentes:** `unused_field` em `relatorio_detalhe_page.dart`.
- **Sem testes de regressão no repositório:** os testes de layout de cada lote eram temporários e foram removidos.

## Próximas etapas (não executadas)

Origem: diagnóstico estático. Linhas são aproximadas; reproduzir cada problema em teste de widget antes de corrigir.

Poses abaixo: **FR** fechado retrato, **FP** fechado paisagem, **AR** aberto retrato, **AP** aberto paisagem.

### L6 — Sheets e filtros (prioridade 1)

| Item | Arquivo | Problema | Correção prevista |
|---|---|---|---|
| S1 | `lib/features/dashboard/presentation/pages/dashboard.dart` (~550–624) | Sheet "Período" ~399 px; "Selecionar datas" inalcançável em FP e FR | `isScrollControlled` + rolagem |
| S2 | `lib/features/potreiros/presentation/pages/potreiros/potreiros_page.dart`, `lib/features/climate_and_rain/presentation/pages/climate_page.dart`, `lib/features/insumos/presentation/pages/estoque_insumos.dart` (dois) | Sheets de exclusão ~340 px em 228 úteis; botões cortados | Igual a S1 |
| S3 | `estoque_insumos.dart` (~74–128) | Filtro de tipo cresce com o número de tipos | Igual a S1 |
| S4 | `lib/features/indicadores/presentation/widgets/indicador_ui.dart` (~1284–1530) | Filtro 492–548 px em 466; ignora teclado | `Flexible` + `viewInsets` |
| S5 | `lib/features/climate_and_rain/presentation/widgets/climate_filter_sheet.dart` | ~488 px em 466; "Limpar" cortado | Rolagem |

- **Dependências:** S4 é acoplado a `indicadores_page.dart` (alterado na L5). S5 é aberto por `climate_page.dart`.
- **Riscos:** altura do sheet no iPhone; sheet de indicadores compartilhado com o caller.
- **Testes:** abrir cada sheet nas poses; último item e botões tocáveis; teclado em S4; iPhone sem mudança.

### L7 — Seletores compartilhados (prioridade 2)

| Item | Arquivo | Problema | Correção prevista |
|---|---|---|---|
| C1 | `lib/core/components/app_select_overlay.dart` | Com `adaptiveMenuPlacement: false`, menu de 260 px abre sempre para baixo e ignora teclado | Posicionamento adaptativo quando altura < 700 |
| C2 | `lib/features/potreiros/presentation/widgets/potreiro_selector.dart` | ~360 px fixos; overflow com teclado em FP | Altura flexível |
| C3 | `lib/core/components/adaptive_selection_modal.dart` | Sem `useSafeArea`; lista longa passa sob o topo em AR | `useSafeArea` |
| C4 | `app_select_overlay.dart` | Overlay mantém o tamanho ao dobrar/desdobrar | Fechar quando o tamanho da tela mudar |

- **Dependências:** usados por Animais, Tarefas, Movimentações e Financeiro (lotes aprovados).
- **Riscos:** alto. C1 também muda iPhones com altura < 700 (SE). C3 tem cerca de 30 pontos de chamada.
- **Testes:** regressão dos callers de L3 e L4; campos no topo e na base; com e sem teclado; troca de tamanho com o overlay aberto.

### L8 — Ajustes visuais e responsividade (prioridade 3)

| Item | Arquivo | Problema / correção |
|---|---|---|
| M3 | `manejo_animal_sessao_page.dart`, `manejo_reprodutivo_page.dart` | Grid fixo de 3 colunas; avaliar `GridView.extent` |
| V1 | `dados_potreiros.dart`, `graphics_climate_page.dart`, `graficos_insumo.dart`, `estoque_insumos.dart`, `cargaanimal.dart` | `size.width - N` cola cards nas bordas; usar `double.infinity` + margem 20 |
| V2 | `dados_potreiros.dart` (~163) | Mapa de 468 px em FP; limitar a ~300 |
| V3 | `relatorios_page.dart` | KPIs muito grandes em AP; `maxCrossAxisExtent` |
| C5 | `lib/core/components/form_accordion.dart` + footer | Pouco espaço com teclado em FP; afeta subusuário, compra e venda |
| V4 | `lib/features/auth/presentation/pages/onboarding.view.dart` | Foto reduzida ou cortada; duas colunas beira redesign, **precisa de aprovação** |

- **Baixos, só se confirmados:** legenda em `graficos_insumo.dart`; `views/navigationscreen/Menu/updatepassword.dart` com teclado; login/registro com teclado em FP; margens curtas em `dashboard.dart`, `parceiros_list_page.dart` e `menu_page.dart`; `coming_soon_page.dart`; drawer direito em `main_navigation_page.dart`.
- **Dependências:** M3 e V3 tocam telas alteradas na L5; C5 toca componente compartilhado.
- **Riscos:** mudança visual no iPhone.
- **Testes:** comparar geometria no 390×844 antes e depois; teclado em sub-usuário, compra e venda.

### L9 — Rotas condicionais (prioridade 4, depende de aprovação)

Só abrem se o menu do backend enviar o caminho (`lib/core/menus/menu_action_resolver.dart`).

| Rota | Arquivo | Problema |
|---|---|---|
| `/extras` | `lib/views/navigationscreen/Menu/extras/extras.dart` | Sheet "Desativar conta" estoura em FP; lista sem `SafeArea`. Crítico se a rota estiver ativa |
| `/modules` | `lib/views/navigationscreen/Menu/Modulos/modulos.dart` | Sem `SafeArea` lateral |
| `/my-account` | `lib/views/navigationscreen/Menu/minhaconta.dart` | Sem `SafeArea` lateral |
| `/sync` | `lib/core/offline/presentation/pages/sync_page.dart` | Sem `Scaffold`, `AppBar` ou `SafeArea` em qualquer iPhone |

- **Telas filhas** de Extras/Módulos (sanitários, pastagem, suplementos, manejos legados): ainda não auditadas a fundo.
- **Riscos:** `/sync` muda o visual também no iPhone.
- **Testes:** confirmar quais rotas o backend envia; depois poses, rolagem e sheets.

## Roteiro para retomada

1. Atualizar e abrir a branch:

   ```bash
   git fetch origin
   git switch feature/iphone-duo-migration
   git pull --ff-only
   flutter pub get
   ```

2. Verificar se a `main` avançou desde `99ea3d7` e, se avançou, decidir como integrar antes de editar.
3. Rodar `flutter analyze` e `flutter test` (esperado: apenas a falha Web já conhecida).
4. Começar pela **L6**. Não repetir L0–L5.
5. Por item: reproduzir em teste de widget nas poses, corrigir, repetir o teste, comparar o iPhone 390×844.
6. Aprovação ao fim de cada lote.
