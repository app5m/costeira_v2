# Migração iPhone Duo — documento de continuidade

Documento central para retomar e concluir a migração **sem depender de conversas anteriores**.
Última revisão: 23/12/2026, sobre o código de `b5fe1eb`.

**Retomando o trabalho? Leia tudo e siga a seção G.**

Índice: [A. Projeto](#a-identificação-do-projeto) · [B. Escopo](#b-regras-obrigatórias-de-escopo) · [C. Estado](#c-estado-atual) · [D. L0–L5](#d-histórico-de-l0-a-l5) · [E. L6–L9](#e-plano-de-continuidade-l6l9) · [F. Pendências](#f-limitações-e-pendências-conhecidas) · [G. Retomada](#g-protocolo-de-retomada-autônoma) · [H. Conclusão](#h-critérios-de-conclusão-da-migração) · [Anexos](#anexo-1--como-testar-as-poses)

---

## A. Identificação do projeto

- **Aplicativo:** Costeira (`name: costeira`, versão `1.0.18+20`).
- **Repositório:** `origin` = `https://github.com/app5m/costeira_v2.git`. Existe também o remoto `costeira_old`: **não enviar nada para ele**.
- **Stack:** Flutter 3.41.9, Dart 3.11.5 (pubspec `^3.9.2`), `flutter_modular` 6.4.1, `dio`, Hive (cache offline e fila de sync), Firebase (mobile).
- **iOS:** deployment 15.0; `TARGETED_DEVICE_FAMILY = 1,2`; iPhone em retrato e paisagem (esquerda e direita); sem trava de orientação no Dart.
- **Estrutura:** um módulo (`lib/app/app_module.dart`); telas em `lib/features/`; resquícios em `lib/views/`. Mobile e Web se separam por `kIsWeb`, não por largura.
- **Shell mobile:** `lib/features/base/pages/main_navigation_page.dart`. Abas vêm da API (quantidade variável).
- **Objetivo da migração:** o app mobile funcionar no iPhone Duo fechado, aberto e na transição entre os dois, mantendo a aparência nos iPhones convencionais.
- **Abrangência:** iPhone Duo e iPhones convencionais. Android, iPad, Web e desktop não fazem parte.

### Poses de referência

Medidas lógicas usadas nos testes. São **provisórias**: vieram da auditoria L0 e não foram confirmadas em aparelho.

| Sigla | Pose | Tamanho | Insets | Útil (largura) |
|---|---|---|---|---|
| FR | Duo fechado retrato | 466×678 | direita 84, base 34 | 382 |
| FPE | Duo fechado paisagem esquerda | 678×466 | esquerda 84, base 34 | 594 |
| FPD | Duo fechado paisagem direita | 678×466 | direita 84, base 34 | 594 |
| AR | Duo aberto retrato | 669×951 | topo 82, base 34 | 669 |
| AP | Duo aberto paisagem | 951×669 | direita 84, base 34 | 867 |
| REF | iPhone convencional | 390×844 | topo 47, base 34 | 390 |

"FP" = FPE e FPD. "Poses obrigatórias" = as seis. Meio aberto (vinco de 40 pt) está fora do escopo atual.

---

## B. Regras obrigatórias de escopo

1. Trabalhar **somente** na compatibilidade mobile com iPhone Duo.
2. **Preservar integralmente** a experiência dos iPhones convencionais.
3. Não alterar Web, desktop, backend, APIs, banco de dados, payloads, cache offline, regras de negócio ou arquitetura (Modular, rotas, `kIsWeb`, binds, tema).
4. Não adicionar nem atualizar dependências sem autorização.
5. Não aproveitar a migração para refatorar, modernizar ou corrigir coisas não relacionadas.
6. Preservar funcionalidades, campos, validações, callbacks e navegação.
7. Sem redesign para tablet no Duo aberto: o objetivo é não quebrar.
8. Não mudar o breakpoint de 760 do shell do Financeiro.
9. Não mexer em `Info.plist` nem no deployment target sem necessidade comprovada e autorização.
10. Não editar arquivos órfãos (`views/navigationscreen/home/home.dart`, `views/navigationscreen/indicadores/*`, `Modulos/protetoresecarga.dart`, `Modulos/postreiros.dart`).
11. Não usar `if (iPhoneDuo)`: decidir por insets, constraints, altura ou teclado.
12. Não fazer merge em `main`, abrir PR, apagar branches ou reescrever commits publicados sem autorização.

### Decisões que exigem aprovação do usuário
- **V4** (onboarding em duas colunas beira redesign).
- **L9** (rotas condicionais), incluindo `/sync`, que muda o visual também no iPhone.
- Qualquer mudança visível no iPhone convencional, inclusive proteger a base sem inset lateral ou corrigir bugs que já existiam nele.
- Descartar um item pendente.

---

## C. Estado atual

| Item | Valor |
|---|---|
| Branch de trabalho | `feature/iphone-duo-migration` |
| Commit de referência (L1–L5) | `b5fe1eba6ac5dcdd87c75ae3125eb1a35e795892` — `feat(iphone-duo): implementa migração até L5` |
| Base | `99ea3d7` (`add ajustes`) |
| `main` e `origin/main` | `99ea3d7`, não alteradas |
| Push do commit de referência | feito; branch local e remota estavam iguais em 23/12/2026 |
| PR / merge | nenhum |
| Concluídas | L0 (diagnóstico), L1–L5 (implementação aprovada em testes de widget, com as limitações da seção F) |
| Pendentes | L6, L7, L8, L9, itens sem lote (E.5) e validação final (E.6) |

Revisões deste documento podem estar em commits posteriores, só de documentação. Conferir com `git log b5fe1eb..HEAD --stat`.

**Atenção à numeração:** a auditoria L0 propôs outra divisão de lotes. Vale a deste documento, definida no diagnóstico feito depois da L3. "L5 Financeiro" da L0 virou L4; "L6/L7/L8" da L0 não correspondem a L6/L7/L8 daqui.

### Linha de base de verificação (23/12/2026)

- `flutter test`: **87 passam, 1 falha** (`test/features/financeiro/financeiro_web_ui_test.dart`, "financeiro deixa de ser módulo em desenvolvimento na web").
- `flutter analyze` (projeto inteiro): **33 problemas, 0 erros** (20 warnings e 13 infos). Warnings em `financeiro_mock.dart`, `relatorio_detalhe_page.dart`, `financeiro_relatorios_web.dart`, `indicadores_conteudo.dart`, `indicador_ui.dart`, `pastagens_nutricao_suplemento.dart`, `protetoresecarga.dart` e `extras.dart`.
- Qualquer número pior que esse é regressão.

---

## D. Histórico de L0 a L5

O commit `b5fe1eb` tem 67 arquivos: 66 `.dart` (65 modificados e 1 novo) e este documento. Lista oficial:

```bash
git show --name-status b5fe1eb
```

Os resultados de teste abaixo vêm dos relatórios de cada lote. **Todos os testes de layout eram temporários e foram removidos**; não podem ser reexecutados.

### L0 — Auditoria inicial (só leitura)

- **Objetivo:** mapear arquitetura, riscos de layout e lotes.
- **Alterações:** nenhuma.
- **Conclusão central:** há dois modos de falha no Duo.
  - A) Tela sem `SafeArea`: o conteúdo entra na coluna de 84 pt.
  - B) Tela com `SafeArea` e largura `MediaQuery.size.width - N`: `size.width` é a janela inteira e o card estoura.
- **Não validado:** nada foi executado; medidas provisórias.

### L1 — Shell e navegação

- **Objetivo:** proteger o shell contra o inset lateral.
- **Arquivos (3):** `features/base/pages/main_navigation_page.dart`, `core/components/primary_app_bar.dart`, `features/dashboard/presentation/widgets/dashboard_quick_actions.dart`.
- **Alterações:** `SafeArea(top: false, bottom: false)` no `PageView` e no `_emptyNavScaffold`; título da `PrimarySectionAppBar` com 1 linha e reticências; overlay de ações rápidas com `20 + padding` nas laterais.
- **Decisões:** a proteção fica no shell; Dashboard, Fazendas e Manejos não receberam `SafeArea` próprio. Bottom bar, drawer e FAB não mudaram (já respeitam os insets).
- **Testes:** `flutter analyze` e `git diff --check`. **Nenhum teste de widget.**
- **Não validado:** shell, drawer e ações rápidas em execução; altura das ações rápidas em FP (ver E.5).

### L2 — Autenticação

- **Objetivo:** welcome, código 2FA e aguardando aprovação sem corte nas poses baixas.
- **Arquivos (3):** `features/auth/presentation/pages/welcome_page.dart`, `validation_code_page.dart`, `pending_approval.dart`.
- **Alterações:**
  - Welcome: `LayoutBuilder`, folha `maxWidth - 40` com rolagem e `CustomMultiChildLayout`, que sobe o logo quando a sobreposição com a folha passa de 16 pt (no REF é 13,5: fica igual).
  - 2FA: altura pela área útil; com altura < 360 usa `reverse: false` e espaçamento compacto; < 200 usa modo ainda mais justo (PIN no iPhone em paisagem com teclado).
  - Pending: `SingleChildScrollView` + `ConstrainedBox` + `IntrinsicHeight`.
- **Decisões:** no 2FA, o teclado é lido por `MediaQuery.viewInsetsOf` no contexto da página. `View.of` foi descartado porque não reconstrói ao mudar o teclado. `flow_page_scaffold.dart` (login, cadastro, recuperar senha) ficou intacto.
- **Testes:** pump temporário de Welcome e Pending em FR, 678×466 e REF sem exceção; 7/7 para as duas correções (Welcome e 2FA); poses AR, AP e iPhone 844×390 conferidas no 2FA e Welcome aberto conferido. `analyze` limpo.
- **Limitações:** em FP o logo reduz de 181 para ~135 pt e encosta no topo útil; no iPhone em paisagem com teclado o PIN encosta na base visível.
- **Não validado:** login, cadastro e recuperação em FP com teclado.

### L3 — Animais, Tarefas e Movimentações

- **Objetivo:** eliminar larguras calculadas pela janela e proteger telas e sheets sem `SafeArea`.
- **Animais (3):** `features/animals/presentation/pages/animals/animal_list.dart`, `dados.dart`, `lotes/lotes_page.dart`.
  - Cards e botões com `double.infinity` + margem 20; `dados.dart` usa `LayoutBuilder`; sheets de exclusão com `useSafeArea` e `isScrollControlled`.
  - Testes: 15/15 (FR, FP, AP, REF).
- **Tarefas (2):** `features/tasks/presentation/pages/task_page.dart`, `widgets/task_responsaveis_tab.dart`.
  - Resumo com `Expanded` (vão de 40 mantido); cards `double.infinity`.
  - Testes: 10/10 (FR, FPE, FPD, AP, REF × 2 abas).
- **Movimentações (21), em `features/movimentacoes/`:**
  - Larguras: `movimentacoes.dart`, listas de `compras`, `vendas`, `nascimentos`, `mortes`, `trocas`, e `graficosmorte.dart`.
  - `SafeArea(top: false)`: `abortos`, `abigeatos`, `consumo`, os três formulários, os quatro detalhes, `transferencias_fazenda_page`, `abigeato_animais_page`, `consumo_animais_page`.
  - Sheets de exclusão das 8 listas: `isScrollControlled` + rolagem (antes, Excluir e Cancelar ficavam inacessíveis em FP).
  - `movimentacao_date_filter_sheet.dart`: rolagem e espaçamento compacto com altura < 500 (botão Limpar cortado em 28 px).
  - Testes: 100/100 (20 superfícies × 5 poses) e 15/15 no filtro de datas; `analyze` limpo.
- **Decisões:** gráficos de abortos, abigeatos e consumo herdam o `SafeArea` do pai (não duplicar). `DetailTroca` mostra dados mock: problema funcional, fora do escopo.
- **Limitações:** nos sheets com `useSafeArea`, a base não é protegida; os cards de resumo de Tarefas podem ter alturas diferentes (já era assim).
- **Não validado:** AR.

### L4 — Financeiro (F1–F9)

- **Objetivo:** corrigir o Financeiro nativo.
- **Arquivos (21), em `features/financeiro/presentation/`:** `financeiro_shell_page.dart`, `widgets/financeiro_ui.dart` e, em `pages/`: `acerto_parceria`, `apropriacoes_insumos`, `baixa_titulo_parceria`, `contas`, `contrato_detalhe`, `despesa_parceria_animais`, `despesa_parceria_detalhe`, `despesa_parceria_form`, `despesas_parceria`, `entrada_parceria`, `investidores`, `lancamento_animais`, `lancamento_form`, `lancamentos`, `pendencias_produtivo`, `relatorio_detalhe`, `venda_parceria_animais`, `venda_parceria_form`, `vendas_parceria` (todos `_page.dart`).

| Item | Correção |
|---|---|
| F1 | Menu lateral: `ColoredBox` → `Material` (evita "No Material widget found"). |
| F2 | `SafeArea(top: false, bottom: false)` no shell e nas páginas; ramo `embeddedInDialog` (Web) intacto; menu e miolo não somam o inset duas vezes. |
| F3 | Sheet "Cadastrar comprador" rola acima do teclado. |
| F4 | Teclado + altura < 500: rodapé compacto, botões lado a lado. |
| F5 | Quatro `AlertDialog` com `scrollable: true`. |
| F6 | Altura < 500: busca e filtros rolam com a lista; botão fixo. |
| F7 | Sheet "Ano agrícola" rola até o último ano. |
| F8 | Mesma árvore com e sem menu lateral (`Expanded` com `ValueKey('miolo')`): estado preservado ao dobrar. |
| F9 | Sheet de filtros com `SafeArea` e rolagem. |

- **Decisões:** não desfazer a estrutura estável do F8; compactação de F4/F6 desligada na Web; `RodapeAcoesFinanceiro` é usado por contas, `lancamento_form` e lançamentos.
- **Testes:** 189/189 temporários. Complementar 26/26: filtro "A pagar" preservado no fold (com prova de que falha sem o F8) e AR sem overflow para menu, 4 abas, listas, formulários de lançamento, conta, investidor e saldo, e detalhes de lançamento e contrato.
- **Limitações:** o teste prova o estado do filtro, não a lista filtrada; diálogo "Inativar conta" não testado; sheets de estorno e modais de `lancamento_form` não testados com teclado.
- **Não validado:** em AR, relatórios e telas de parceria (do contrato, só o detalhe).
- **Não executado:** F10 e itens "baixos" (ver E.5).

### L5 — Telas pushed (A1–A7) e Manejos (M1–M2)

- **Objetivo:** proteger telas empilhadas e tornar o acordeão de manejos acessível.
- **Arquivos (13):** `core/components/safe_area_pushed.dart` (novo) e, em `features/`: `cadastros/…/parceiros_list_page.dart`, `relatorios/…/relatorios_page.dart`, `indicadores/…/indicadores_page.dart`, `notifications/…/notification_page.dart`, `admin_clientes/…/selecionar_cliente_page.dart`, `usuarios/…/sub_usuario_form_page.dart`, `usuarios/…/sub_usuarios_list_page.dart`, `manejos_animais/…/manejo_animal_sessao_page.dart`, `manejo_campo_page.dart`, `manejo_reprodutivo_page.dart`, `manejo_editar_page.dart`, `manejos_animais_page.dart`.
- **Alterações:**
  - `SafeAreaPushed`: não protege o topo e só protege a base **quando há inset lateral**.
  - Parceiros: dropdown de fazenda com `isExpanded` só quando há inset lateral.
  - Indicadores: só o detalhe recebeu `SafeArea` (as listas com `ListTile` já se protegem).
  - Form de subusuário: só a lista (o `FormStickyFooter` já tem `SafeArea`).
  - M2: acordeão com altura máxima = espaço livre e rolagem própria. É aba do shell: sem `SafeArea`.
- **Testes:** 185/185 (FR, FPE, FPD, AP, REF), com teclado no subusuário, na seleção de cliente e nos campos editáveis dos manejos. Sem o fix, falhavam 41 de 60 (grupo A) e 89 de 125 (grupo B). No REF, posição e tamanho dos controles ficaram iguais ao código anterior.
- **Não validado:** AR; campos condicionais da sessão com teclado.
- **Não executado:** M3 e itens "baixos".

---

## E. Plano de continuidade L6–L9

Origem: diagnóstico **estático**, feito após a L3. Linhas são aproximadas e alturas são estimativas. **Reproduzir cada problema em teste de widget antes de corrigir**; se não reproduzir, registrar e descartar com justificativa.

**Critérios de aceite comuns a todas as etapas:**
- nenhuma exceção de overflow nas seis poses (não descartar com `takeException` sem asserção);
- ações e campos tocáveis e dentro dos insets; rolagem até o fim;
- campo focado visível com teclado, onde houver campo;
- REF sem mudança de geometria;
- `analyze` sem problema novo e `flutter test` igual à linha de base;
- nada de Web, API ou domínio no diff.

Alturas de teclado usadas como premissa nos testes: FR 260, FP 200, AR/AP 300, REF 336.

### E.1 — L6: sheets e filtros (S1–S5) · prioridade 1

- **Objetivo:** todo sheet fora do Financeiro abre inteiro ou rola até o fim.

| Item | Arquivo (em `lib/features/`) | Problema identificado | Abordagem esperada |
|---|---|---|---|
| S1 | `dashboard/presentation/pages/dashboard.dart` (~550–624) | Sheet "Período" ~399 px; máximo 262 (FP) e 381 (FR); "Selecionar datas" inalcançável | `isScrollControlled` + rolagem |
| S2 | `potreiros/presentation/pages/potreiros/potreiros_page.dart` (~113–253), `climate_and_rain/presentation/pages/climate_page.dart` (~110–253), `insumos/presentation/pages/estoque_insumos.dart` (~478–643, dois) | Sheets de exclusão ~340 px em 228 úteis (FP; FR no limite); Excluir/Cancelar cortados | Mesmo padrão dos sheets de exclusão da L3 |
| S3 | `estoque_insumos.dart` (~74–128) | Filtro de tipo mede 89 + 56×N; estoura em FP (N≥3), FR (N≥5), AP (N≥6) | `isScrollControlled` + rolagem |
| S4 | `indicadores/presentation/widgets/indicador_ui.dart` (~1284–1530) | Filtro 492–548 px em 466; ignora teclado; "Aplicar" e "Dias" cobertos | `Flexible`/rolagem + `viewInsets` |
| S5 | `climate_and_rain/presentation/widgets/climate_filter_sheet.dart` (~93–193) | ~488 px em 466; "Limpar" cortado | Rolagem |

- **Testes:** abrir cada sheet nas seis poses; último item e botões tocáveis; S3 com vários tipos; S4 com teclado; REF sem mudança.
- **Dependências:** padrão de sheet da L3. S4 é acoplado a `indicadores_page.dart` (L5): testar os dois juntos. S5 é aberto por `climate_page.dart`, que também tem item em S2.

### E.2 — L7: seletores compartilhados (C1–C4) · prioridade 2

- **Objetivo:** menus e modais de seleção utilizáveis em telas baixas e ao dobrar/desdobrar.

| Item | Arquivo (em `lib/`) | Problema identificado | Abordagem esperada |
|---|---|---|---|
| C1 | `core/components/app_select_overlay.dart` (~117–142) | Com `adaptiveMenuPlacement: false`, abre 260 px sempre para baixo e ignora teclado | Posicionamento adaptativo com altura < 700, descontando `viewInsets` |
| C2 | `features/potreiros/presentation/widgets/potreiro_selector.dart` (~170–268) | ~360 px fixos; em FP mostra um item e estoura com teclado | Altura flexível |
| C3 | `core/components/adaptive_selection_modal.dart` (~25–35) | Sem `useSafeArea`; lista longa passa sob o topo de 82 em AR | `useSafeArea` |
| C4 | `app_select_overlay.dart` | Overlay mantém o tamanho antigo ao dobrar/desdobrar | Fechar quando `MediaQuery.sizeOf` mudar |

- **Callers:** C1 — animais, insumos, manejos, todas as movimentações, pastagem, potreiros, sanitários, tarefas, financeiro (já adaptativo). C2 — cadastro/edição de animal e forms de venda, compra, aborto, transferência e troca. C3 — cerca de 30 pontos.
- **Riscos:** alto. C1 também muda iPhones com altura < 700 (SE): só pode agir onde o menu hoje é cortado.
- **Testes:** campos no topo e na base, com e sem teclado; lista longa em AR; troca de tamanho com overlay aberto; regressão dos callers de L3, L4 e L5.
- **Dependências:** vem depois de L6. Não editar as telas já aprovadas, salvo regressão comprovada.

### E.3 — L8: ajustes visuais (M3, V1–V4, C5) · prioridade 3

- **Objetivo:** corrigir proporções ruins que não impedem o uso.

| Item | Arquivo | Problema identificado | Abordagem esperada |
|---|---|---|---|
| M3 | `manejo_animal_sessao_page.dart`, `manejo_reprodutivo_page.dart` | Grid fixo de 3 colunas; tiles até ~303 px (FP, AP) | `GridView.extent` |
| V1 | `dados_potreiros.dart` (~138/370/476), `graphics_climate_page.dart` (~355), `graficos_insumo.dart` (~193/380), `estoque_insumos.dart` (~1014), `cargaanimal.dart` (~109/158), botão Excluir de S2 | `size.width - N` dentro de `SafeArea`: não estoura, mas cola nas bordas | `double.infinity` + margem 20 |
| V2 | `dados_potreiros.dart` (~163) | Mapa de 468 px em FP | `maxHeight` 300 |
| V3 | `relatorios_page.dart` (~347–352) | KPIs ~455×337 em AP | `maxCrossAxisExtent` |
| C5 | `core/components/form_accordion.dart` + footer | Com teclado em FP sobra ~95 px no subusuário; afeta compra e venda | Diagnosticar antes (ex.: rodapé compacto como no F4) |
| V4 | `auth/presentation/pages/onboarding.view.dart` (~120–150) | Foto a ~58 px em FP e cortada em AP | Duas colunas — **precisa de aprovação** |

- **Testes:** geometria no REF antes e depois; teclado em subusuário, compra e venda.
- **Dependências:** M3 e V3 tocam telas da L5; C5 toca componente compartilhado; V1 combina com S2 (fazer depois de L6).

### E.4 — L9: rotas condicionais · prioridade 4 · depende de aprovação

Só abrem se o menu do backend enviar o caminho (`lib/core/menus/menu_action_resolver.dart`, `lib/core/menus/menu_access.dart`). **Primeiro confirmar quais o backend envia.**

| Rota | Arquivo (em `lib/`) | Problema identificado |
|---|---|---|
| `/extras` | `views/navigationscreen/Menu/extras/extras.dart` (~62–188) | Sheet "Desativar conta" estoura ~100 px em FP; lista sem `SafeArea`; larguras `size.width - N`. Crítico se a rota estiver ativa |
| `/modules` | `views/navigationscreen/Menu/Modulos/modulos.dart` | Sem `SafeArea`; várias larguras `size.width - 60` |
| `/my-account` | `views/navigationscreen/Menu/minhaconta.dart` | Sem `SafeArea` lateral |
| `/sync` | `core/offline/presentation/pages/sync_page.dart` | Sem `Scaffold`, `AppBar` ou `SafeArea`, em qualquer iPhone |

- **Telas filhas de `/modules`, não diagnosticadas a fundo:** `features/sanitarios/presentation/pages/` (`sanitarios`, `planejamento`, `execucao`, `graficos_execucoes`) e `features/pastagem_nutricao_suplemento/presentation/pages/` (hub, `manejo/manejos`, `manejo/graficos_manejo`, `suplementacao/suplementos`, `suplementacao/graficos_suplemento`). Usam `size.width - N` e têm sheets. Os formulários abertos por ações rápidas (`add_planejamento`, `add_suplemento`) já têm `SafeArea`, mas não foram testados.
- **Testes:** poses, rolagem, sheets; REF sem mudança (exceto o que for aprovado para `/sync`).
- **Dependências:** reaproveitar os padrões de L6 (sheets) e L8 (larguras).

### E.5 — Itens sem lote: diagnosticar antes de concluir

Apareceram na auditoria L0 ou nos relatórios e **não entraram em nenhum lote**. Cada um deve ser testado e então corrigido (no lote mais próximo) ou descartado com justificativa.

| # | Item | Onde | Com o lote |
|---|---|---|---|
| X1 | Ações rápidas não têm rolagem: com vários itens em FP (466 de altura), o topo pode sair da tela **sem lançar overflow** | `dashboard_quick_actions.dart` | L6 |
| X2 | `size.width - N` fora da lista do V1 | `climate_page.dart` (~409), `potreiros_page.dart` (~415), `estoque_insumos.dart` (~655/709/887), `potreiros_e_carga_animal.dart` (~65), `graficos_insumo.dart` (~283) | L8 |
| X3 | Métricas do dashboard com fonte 26 em card de ~170 pt | `dashboard.dart` | L8 |
| X4 | Linha de chips parciais com título e dois botões em 382 | `manejo_animal_sessao_page.dart` (`_chipsParcial`) | L8 |
| X5 | Clima só compacta abaixo de 320 | `climate_page.dart` | L8 |
| X6 | F10: cabeçalho fixo deixa 172–216 px de lista em FP | `contrato_detalhe_page.dart` (~156–263) | L8 |
| X7 | Confirmação de exclusão ~254 px em 262 | `manejos_animais_page.dart` | L6 |
| X8 | Dropdowns sem `isExpanded` e textos sem `Flexible` no Financeiro | `baixa_titulo_parceria_page`, `lancamento_form_page`, `lancamento_animais_page`, `lancamentos_page`, `pendencias_produtivo` | L8 |
| X9 | Margens curtas com fonte ampliada | `dashboard.dart` (~399), `parceiros_list_page.dart` (~97–170), `menu_page.dart` (~431) | L8 |
| X10 | Legenda de gráfico; alterar senha com teclado; login/cadastro com teclado em FP; `coming_soon_page` com texto longo; drawer direito aplica inset esquerdo | `graficos_insumo.dart`, `updatepassword.dart`, `flow_page_scaffold.dart`, `coming_soon_page.dart`, `main_navigation_page.dart` | L8 |
| X11 | Abas/telas nunca testadas em widget: Fazendas, Dashboard, Menu, "Meus dados" (aba Fazenda) | — | validação final |

### E.6 — Validação final

- **Objetivo:** confirmar em execução o que os testes de widget não provam.
- **Como:** simulador do iPhone Duo (se o Xcode disponível tiver) ou aparelho; mais um iPhone convencional.
  ```bash
  flutter devices
  flutter run -d <id>
  ```
- **Conferir:** insets reais contra a tabela da seção A; todas as poses; dobrar/desdobrar no shell, numa lista com filtro, num formulário com texto digitado, com drawer, sheet e diálogo abertos, e no Financeiro; iPhone em retrato e paisagem.
- **Fluxos mínimos:** splash, welcome, login, 2FA, pending, dashboard, fazendas, animais, movimentações (lista e formulário), manejos (sessão), perfil, notificações, tarefas, potreiros, clima, estoque, indicadores, relatórios, financeiro (4 abas e um lançamento).
- **Se não houver simulador nem aparelho:** a migração **não** pode ser declarada validada; registrar e avisar o usuário.

---

## F. Limitações e pendências conhecidas

### Validação
- **Nenhum teste em aparelho ou simulador.**
- **Nenhuma validação visual** (só geometria e exceções em teste de widget).
- **Testes de layout temporários foram removidos.** Os 24 arquivos `*_test.dart` do repositório não cobrem o Duo.
- **Não há teste de regressão permanente para o Duo.** Criar um é recomendável, com autorização.
- Insets do Duo provisórios; vinco/meio aberto não tratado (o projeto não usa `displayFeatures`).
- Leitor de tela e fonte ampliada não testados.
- iPhone convencional em paisagem praticamente não testado (só o 2FA).

### Cobertura por pose
| Área | FR/FP/AP | AR |
|---|---|---|
| L1 shell | sem teste de widget | sem teste |
| L2 auth | parcial (2FA e Welcome mais cobertos) | 2FA e Welcome conferidos; Pending não |
| L3 | testado | não testado |
| L4 | testado | parcial (sem relatórios e parcerias) |
| L5 | testado | não testado |

### Problemas conhecidos
- **Dropdown de parceiros:** com nome longo de fazenda, overflow de 181–189 px no iPhone convencional (anterior à L5; corrigido só com inset lateral).
- **Sessão de manejo:** o botão final pode ficar sob o home indicator no iPhone.
- **Subusuário (C5):** lista com 95 px em FP com teclado.
- **Sessão de manejo:** campos condicionais não testados com teclado.
- **Financeiro:** "Inativar conta", sheets de estorno e modais de `lancamento_form` não testados (os dois últimos, com teclado).
- **Sheets de Animais/Lotes:** base não protegida (`useSafeArea` deixa `bottom: false`).
- **Teste Web** `financeiro_web_ui_test.dart`: falha também no HEAD anterior à migração.
- **Warnings preexistentes:** ver seção C.
- **Bugs já existentes no iPhone, fora do escopo:** FAB cobre ações do último item em `potreiros_page` (~271) e `climate_page` (~267); `DetailTroca` mostra dados mock.

### Observação sobre o diff
Parte do tamanho do commit é reindentação (envolver widgets e reformatação nas telas de auth). Use `git show -w b5fe1eb` para revisar só o conteúdo. Não rodar `dart format` em arquivos inteiros: aumenta o diff sem necessidade.

---

## G. Protocolo de retomada autônoma

Seguir **nesta ordem**:

1. **Ler integralmente** este documento.
2. **Verificar o Git:**
   ```bash
   git fetch origin
   git status -sb
   git switch feature/iphone-duo-migration   # se o working tree permitir
   git rev-list --left-right --count HEAD...origin/feature/iphone-duo-migration
   git log --oneline -5
   git log --oneline b5fe1eb..origin/main     # a main avançou?
   ```
3. **Alterações locais não documentadas:** se houver, não reverter nem commitar; identificar e perguntar ao usuário. Se a `main` avançou, informar e combinar como integrar antes de editar.
4. **Linha de base:** `flutter pub get`, `flutter analyze`, `flutter test`; comparar com a seção C. Conferir que `pubspec.lock` não mudou.
5. **Inspecionar o código** antes de modificar. O documento pode estar desatualizado; o código é a verdade.
6. **Identificar a próxima etapa** pendente (tabela em G.1).
7. **Diagnosticar** a etapa: reproduzir cada item em teste temporário; incluir os itens E.5 ligados a ela.
8. **Respeitar** a seção B e as decisões da seção D.
9. **Implementar em grupos coerentes**, sem parar entre pequenas alterações. Parar apenas nos casos de "Decisões que exigem aprovação" ou diante de bloqueio real.
10. **Testar** nas seis poses + REF, com teclado onde houver campo; `analyze` nos arquivos tocados; `git diff --check`; revisar o diff; remover testes temporários.
11. **Comparar** com os critérios de aceite da etapa.
12. **Atualizar este documento:** tabela G.1, seções C, D (novo lote), E.5 e F.
13. **Só declarar a migração concluída** com todos os critérios da seção H.

**Commit e push:** somente com autorização do usuário na sessão. Quando autorizado: um commit por etapa, mensagem em português (ex.: `feat(iphone-duo): implementa L6 sheets e filtros`), adicionando arquivos por lista explícita, só na branch da migração.

### G.1 — Progresso (atualizar a cada etapa)

| Etapa | Estado | Evidência / commit |
|---|---|---|
| L0–L5 | concluídas, sem validação em aparelho | `b5fe1eb` |
| L6 | pendente ← **próxima** | |
| L7 | pendente | |
| L8 | pendente | |
| L9 | pendente (depende de aprovação) | |
| E.5 (X1–X11) | pendente | |
| Validação final (E.6) | pendente | |

### G.2 — Pedido sugerido para a nova sessão

> Leia integralmente `IPHONE_DUO_MIGRATION_STATUS.md` e siga a seção G. Execute as etapas pendentes em ordem, a partir da L6, sem pedir aprovação entre subetapas. Pare apenas nas decisões listadas na seção B. Você está autorizado a fazer um commit por etapa e push na branch `feature/iphone-duo-migration`. Não faça merge em `main` nem abra PR.

(Ajustar as autorizações conforme desejado.)

---

## H. Critérios de conclusão da migração

- [ ] L6, L7, L8 e L9 concluídas **ou** descartadas com justificativa registrada e aprovada.
- [ ] Itens X1–X11 diagnosticados e resolvidos ou descartados com justificativa.
- [ ] Sem regressão nos iPhones convencionais (retrato e paisagem).
- [ ] Compatibilidade validada em FR, FPE, FPD, AR e AP, e na transição fechado/aberto.
- [ ] Insets reais confirmados e validação em simulador ou aparelho (E.6).
- [ ] `flutter analyze` sem problema novo; `flutter test` sem falha nova.
- [ ] Pendências e limitações restantes documentadas na seção F.
- [ ] Revisão final do diff (`git diff -w 99ea3d7...HEAD`): só compatibilidade mobile; nada de Web, backend, API ou domínio.
- [ ] Sem arquivos temporários no repositório.
- [ ] Branch sincronizada com `origin`; usuário informado. Merge em `main` e PR só com autorização.

---

## Anexo 1 — Como testar as poses

Os testes anteriores foram apagados. Este é o esqueleto do método usado. **O trecho foi reescrito para este documento e não foi executado nesta forma.**

```dart
void aplicar(WidgetTester tester, Size size, EdgeInsets pad, {double teclado = 0}) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  tester.view.viewPadding = FakeViewPadding(
      left: pad.left, top: pad.top, right: pad.right, bottom: pad.bottom);
  // Com teclado aberto, o padding inferior do sistema some.
  tester.view.padding = FakeViewPadding(
      left: pad.left, top: pad.top, right: pad.right,
      bottom: teclado > 0 ? 0 : pad.bottom);
  tester.view.viewInsets = FakeViewPadding(bottom: teclado);
  addTearDown(tester.view.reset);
}
```

Para montar telas reais:
- Hive: abrir em memória as caixas `api_cache` e `sync_queue` (`Hive.openBox(nome, bytes: Uint8List(0))`).
- `SharedPreferences.setMockInitialValues` com `user_session` e `selected_farm_id`.
- Simular o canal do `connectivity_plus`.
- `ApiClient` falso que responde por caminho, registrado num `Module` de teste com os datasources e use cases reais; montar com `ModularApp` + `MaterialApp`; `Modular.destroy()` no `tearDown`.
- Abas: montar dentro de `Scaffold(appBar, bottomNavigationBar, body: SafeArea(top: false, bottom: false, child: …))` para imitar o shell.

Armadilhas já encontradas:
- listas preguiçosas: rolar até o widget existir antes de procurá-lo;
- `FormAccordion` mostra o título em maiúsculas;
- campos `readOnly` abrem seletor ao toque: filtrar antes de digitar;
- `Checkbox` dentro de `IgnorePointer` não é "hit-testable": tocar no tile;
- a sessão de manejo só lista animais depois de escolher categoria, piquete ou lote;
- usar nomes longos nos dados falsos;
- para provar que o teste pega o bug, rodá-lo também contra o código anterior numa cópia em `/tmp` (ao copiar, não excluir pastas `web` de dentro de `lib/`).

## Anexo 2 — Padrões adotados (resumo)

| Situação | Padrão |
|---|---|
| Aba do shell | Nada: herda o inset do `body` do shell |
| Tela pushed nova | `SafeAreaPushed` (`lib/core/components/safe_area_pushed.dart`) |
| Páginas do Financeiro (L4) | `SafeArea(top: false, bottom: false)` |
| Telas de Movimentações (L3) | `SafeArea(top: false)` |
| Largura de card/botão | `double.infinity`, `Expanded` ou `LayoutBuilder`; nunca `size.width - N` |
| Sheet | `isScrollControlled: true` + `SafeArea` + rolagem; `viewInsets.bottom` se houver campo |
| Diálogo com campo | `AlertDialog(scrollable: true)` |
| Tela baixa (altura < 500) | Cabeçalho fixo rola com a lista; espaçamentos compactos |
| Fechado ↔ aberto | Mesma árvore de widgets; `key` estável no conteúdo principal |
