<!-- bloco-saas-standards v11 — início (copiado do saas-standards; não editar à mão). ADICIONADO no topo do CLAUDE.md do repo; o conteúdo local continua abaixo. -->
Este repositório segue os padrões de `saas-standards` (fonte única da verdade).
**Em conflito entre este bloco e o conteúdo local abaixo, o bloco vence** (ex.: fluxo, PR, revisão, merge).

- **Fluxograma primeiro:** toda feature nova **ou mudança de comportamento** passa pelo fluxograma antes do design. Depois: pesquisa → protótipo em HTML → código. O fluxograma é fluxo/dados/conexões/toques, não visual.
- **Git é a única via de escrita em produção;** MCP é leitura/rascunho.
- **Tudo por PR em português, com revisor independente; nunca push na `main`.** Quem dá o merge é o **orquestrador** (sessão do `saas-standards`), com a CI verde; PR que apaga dado em produção precisa do ok do Jean antes. Esta sessão abre o PR e para; não mergeia.
- **Alinhamento perfeito:** o PR escreve a doc no estado de **depois do merge** ("saiu", "concluída", nunca "aberto" sobre si mesmo); o último PR de um trabalho fecha tudo; Issues e índice são atualizados logo depois do merge.
- **Transversal é ADR; local é DEC; ADR vence DEC.**
- **Banco:** mora no projeto de cada um no Dokploy, no Postgres do modelo "n8n with Postgres", num banco separado do banco do n8n (ADR 0012). **Sem Supabase.** Mudança de banco só por plano aprovado — não migre nem adapte por conta própria.
- **Tarefas do Jean:** a lista única do que o Jean faz à mão é a Issue "Tarefas do Jean" do `saas-standards` (saas-standards#2, ADR 0015); só o orquestrador escreve nela. A sessão não mantém lista própria: termina cada resultado com "O que o Jean faz à mão", só o obrigatório, passo a passo.
- **GitHub Actions econômico (ADR 0016):** todo workflow de PR com `concurrency` e `cancel-in-progress` (a publicação e a cópia não cancelam), `timeout-minutes`, `paths` nos testes pesados (os de tela só quando mexe em tela; PR só de `docs/` roda só a conferência leve), o leve antes do pesado, cache, só `ubuntu-latest` e rotina agendada no mínimo necessário.
- **Recurso compartilhado: pare e pergunte.** A VPS da Hostinger e o Dokploy são de todos os projetos (ADR 0011); dentro deles, cada projeto tem o seu n8n, banco e Evolution, sem nada dividido entre projetos. A "Central RXSync" é o painel admin do RXSync e **fica**.
<!-- bloco-saas-standards v11 — fim -->

# Instruções para o Claude neste repositório

O Toada é um app para quem quer evoluir na academia, com uma IA que age como personal trainer o tempo todo. O produto
está em [`docs/produto/visao.md`](docs/produto/visao.md). Este repositório (privado) guarda os documentos, os
workflows do n8n, o SQL e os scripts. O site, que no começo é o próprio app em HTML, fica no `BlushingMoonlight/toada`
(público, GitHub Pages).

## Como trabalhar

- O dono, Jean, trabalha **só pelo iPad**. Toda entrega é um **pull request em português**, pequeno e fácil de ler no
  iPad, no modelo [`.github/pull_request_template.md`](.github/pull_request_template.md).
- **Nunca** faça merge nem push direto na `main`. Esta sessão abre o PR, roda os conferidores, abre um revisor
  independente e para. **Quem faz o Merge é o orquestrador** (a sessão do `saas-standards`), com a CI verde e o revisor
  sem bloqueio (ADR 0008, DEC-094). PR que apaga dado em produção precisa do ok do Jean antes do Merge.
- **O revisor pelo risco (ADR 0017, item 11):** Sonnet no PR simples (texto, documento, CI, tela sem dado de saúde);
  Opus no que mexe em dado de saúde, de 14 a 17, lei (Política, Termos, LGPD), segurança ou apaga dado. Nunca o Fable.
- Diagramas em Mermaid dentro do Markdown (o GitHub mostra no iPad). Nada de imagem que o Jean não consiga abrir.
- Tudo o que você não souber vai para "Questões abertas para o Jean", no fim do documento, e não para dentro do texto
  como se estivesse decidido.

## Primeiro o fluxo, depois o design

O método é o centro do projeto ([`docs/fluxo/LEIA-ME.md`](docs/fluxo/LEIA-ME.md)):

1. **O fluxo, sem visual.** Quem usa, o que precisa resolver, em que ordem as informações aparecem, onde é o lugar
   natural, quantos toques do início até lá. Nos documentos de `docs/fluxo/` **não** se escreve cor, fonte, tamanho,
   ícone nem nome de componente visual (cartão, modal, carrossel, aba).
2. **O encaixe**: em que ponto da árvore ([`docs/fluxo/arvore.md`](docs/fluxo/arvore.md)) a tela ou a ação entra, com
   os nomes do dicionário ([`docs/fluxo/dados.md`](docs/fluxo/dados.md)).
3. **Só então o visual** (layout, UI, UX e UX writing), que começa na Fase 2, depois que o Jean aprovar a Fase 1.
   Layout passa pela pesquisa e pela prancheta em HTML antes do código (ADR 0004 do `saas-standards`, DEC-115): uma
   prancheta por seção no `toada` (`prototipo/pranchetas/`), ajustes em lote, e as telas reais nascem da prancheta
   aprovada pelo Jean ([`docs/design/pranchetas.md`](docs/design/pranchetas.md)).

Todo PR que muda tela, ação ou texto que a pessoa lê mostra a árvore e os toques (seção "Fluxo e design" do modelo).

**A lista de funcionalidades (DEC-026):** [`docs/fluxo/funcionalidades.md`](docs/fluxo/funcionalidades.md) é a lista
única de tudo o que o Toada faz. Todo PR que acrescenta, tira ou muda uma funcionalidade atualiza a lista no mesmo PR.

**O esqueleto é completo (DEC-010):** nos documentos de fluxo não existe "fica para depois". Tudo o que o Toada faz fica
desenhado; o que não entra na primeira entrega é marcado com a ordem de implementação (`docs/fluxo/arvore.md`).

## Nomes e pastas

- `n8n/`: um arquivo por workflow. Nome do workflow `NN - Área - Nome`, e o arquivo com o mesmo nome
  (`10 - Conta - Entrar.json`). Nós em português, começando pelo que fazem ("Ler perfil"). Nos textos, cite o workflow
  pelo número ("o workflow 20"). Faixas de número em
  [`docs/fluxo/arquitetura.md`](docs/fluxo/arquitetura.md) (DEC-030): 00 Sistema, 10 Conta, 20 Personal, 30 Comida,
  40 Treino, 50 Avisos, 60 Evolução, 70 Administrador. Falha de workflow avisa **só** na área do
  administrador (DEC-018).
- `sql/`: numerado `NNN_assunto.sql` (`001_perfil.sql`), sempre o próximo número livre. **Um arquivo aplicado nunca é
  editado**: para corrigir, crie outro. Cada arquivo começa com um cabeçalho (o que é, quem usa, se pode rodar de novo)
  e tem um comentário por coluna.
- **n8n e GitHub (DEC-005):** a Action "Cópia diária do n8n" grava os workflows em `n8n/`, e a Action "Publicar no
  banco e no n8n" publica, no Merge, os workflows alterados e aplica os `sql/` novos pelo workflow 00 ("Aplicar SQL").
  Antes de editar um workflow, peça uma cópia nova do n8n e trabalhe em cima dela; nunca edite só na tela do n8n o
  que está no repositório. A regra fica no banco, numa função do esquema `toada`, e o workflow só a chama (DEC-106); o
  `scripts/conferir_n8n.mjs` cobra o padrão dos workflows e dos SQL (Action "Conferir n8n e SQL").
- **Infraestrutura (DEC-003, DEC-110):** o banco é o banco `toada` do Postgres que vem com o modelo "n8n with
  Postgres", no projeto **toada** do Dokploy, na VPS da Hostinger em São Paulo (ADR 0012 do `saas-standards`), separado
  do banco do próprio n8n. O usuário `toada_n8n` é o dono do banco e do esquema `toada`, e o n8n entra por ele pelo nome
  interno do serviço; sem porta pública e sem Adminer. O app só chega ao banco pelo n8n, e a entrada é a própria, pelo
  n8n. A cópia é o backup da VPS inteira da Hostinger, com a restauração testada. **Sem Supabase** (saiu em 01/12/2026).
  O n8n e o Traefik (HTTPS) ficam no mesmo projeto. O passo a passo está em [`docs/fase3/plano.md`](docs/fase3/plano.md).
- `scripts/`: scripts de apoio (conferências, geração de listas). Cada um explica no topo o que faz e como rodar.
- `docs/`: `produto/` (o que é o Toada), `fluxo/` (o esqueleto: dados, telas, jornadas, IA, motor, arquitetura),
  `pesquisa/` (design, concorrentes, ciência, técnica, regulação, marca).

## Decisões, questões e Issues

- Toda decisão entra em [`docs/decisoes.md`](docs/decisoes.md) como `DEC-NNN` (o próximo número no topo), no mesmo PR
  que a aplica. Decisão que muda outra marca a antiga como "substituída por DEC-NNN".
- **Para achar uma decisão, leia o índice** [`docs/decisoes-indice.md`](docs/decisoes-indice.md) (só as que valem, uma
  linha cada) e busque o trecho (`## DEC-NNN`) no `decisoes.md`; nunca o arquivo inteiro (ADR 0017, item 9). O índice é
  gerado: depois de mexer no `decisoes.md`, rode `node scripts/indice_decisoes.mjs` (a "Conferir a Fase 2" acusa).
- Perguntas para o Jean ficam no fim de cada documento e, juntas, em
  [`docs/questoes-abertas.md`](docs/questoes-abertas.md). Quando ele responde, a resposta vira `DEC-NNN` e a questão
  sai da lista.
- **Issues só neste repositório.** O `toada` é público.

## Dados de saúde são sensíveis

Peso, medidas, fotos, alimentação, restrições, lesões, gravidez, sono e treinos são **dados pessoais sensíveis**
(LGPD, art. 11). Por isso:

- nunca coloque dado de usuário, token, senha ou chave em PR, Issue, commit, log ou no repositório `toada`;
- peça só o que é usado, e diga para que é usado; a pessoa vê, corrige e apaga tudo;
- **a partir de 14 anos (DEC-012):** de 14 a 17, o modo adolescente (sem perda de peso nem déficit, sem fotos do
  corpo, configuração mais protetiva, ECA Digital); nunca escreva algo que valha para adultos sem conferir a faixa;
- a Dani (a IA, DEC-041) nunca se apresenta como nutricionista nem como profissional de educação física, nunca promete resultado e
  segue os limites de [`docs/pesquisa/regulacao.md`](docs/pesquisa/regulacao.md) (sinais de risco: pausa, não sugere
  números e indica um profissional).

## Fases

- **Fase 1** (fechada): estrutura, pesquisa e esqueleto completo (`docs/fluxo/`), DEC-001 a DEC-035.
- **Fase 2** (fechada, DEC-092): juntar fluxo e design (visual, UI, UX e UX writing), DEC-036 a DEC-092. Regras na seção
  abaixo; a conferência (`scripts/conferir_fase2.mjs`, Action "Conferir a Fase 2") continua em todo PR.
- **Fase 3** (a atual): o servidor (o n8n e o banco no Dokploy, DEC-110), a IA de verdade e as telas reais, pelo plano
  de [`docs/fase3/plano.md`](docs/fase3/plano.md). A rodada de pranchetas fechou (as 7 seções aprovadas e aplicadas,
  DEC-115 a DEC-122), e a entrega 1 segue em 28 PRs, em 5 grupos (DEC-123).

## Fase 2: design (DEC-039)

- **O fluxo manda.** As telas, as ações principais, a ordem das informações e os toques são os de `docs/fluxo/`. O
  design decide **como** mostrar, nunca **o quê**. Se o design precisar mudar o fluxo (uma tela, uma ação, um toque), a
  mudança entra primeiro em `docs/fluxo/`, com DEC nova, no mesmo par de PRs. Nada muda calado.
- **Sem servidor.** Nada de n8n, banco nem IA de verdade. As telas são HTML estático com dados de exemplo inventados
  (a Ana de `jornadas.md`, um adolescente de 15 anos com a mãe, o Jean no administrador).
- **Onde fica cada coisa:** os protótipos, os tokens e os componentes no `toada` (público, `prototipo/` com `noindex`
  e fora do sitemap); os documentos de design (`docs/design/`) e as capturas (`docs/design/capturas/`) aqui.
- **Os tokens são a única fonte** de cor, tamanho de fonte, espaço, raio, sombra e tempo de animação
  (`toada/assets/design/tokens.css`). O `verificar_design.mjs` bloqueia valor fora dos tokens, alvo menor que 44 px,
  contraste abaixo do mínimo, texto abaixo de 12 px e palavra proibida.
- **Capturas** de cada tela em 390 px (iPhone) e 820 px (iPad), em claro e escuro, feitas com Playwright e linkadas na
  descrição do PR, para o Jean ver no iPad.
- **Estados:** cada tela com o caso normal, vazio, erro e, onde existir, o de 14 a 17 anos.
- **PR em par:** quando a entrega mexe no `toada` e no `toada-sistema`, os dois PRs se citam e dizem a ordem do Merge.
- **Toda entrega termina com os links dos PRs em ordem de Merge**, dizendo qual repositório entra primeiro quando houver
  par; o orquestrador confere e dá o Merge nessa ordem.
- **Jurídico:** o Jean é formado em Direito; o que antes ia "ao advogado" é **tarefa jurídica do Jean** (DEC-036),
  menos a revisão geral de dados e saúde (Q-006), que vai a um advogado antes do primeiro usuário de verdade (DEC-110).
