# Fase 3: o plano

Escrito em 21/11/2026, no fechamento da Fase 2 (DEC-092). Atualizado em 30/11/2026: o Merge é do orquestrador (DEC-094).
Atualizado em 01/12/2026: o item 1 da entrega 1, o sistema (DEC-106); a trilha de design, com as telas reais nascendo da
prancheta aprovada (DEC-115); e o banco no Postgres do Dokploy, com a saída do Supabase (DEC-110) e o fuso do n8n (passo 2.8).
Atualizado em 05/12/2026: a rodada de pranchetas fechou, com as 7 seções aprovadas e aplicadas (DEC-122), e a entrega 1
começou, dividida em PRs (abaixo, "A entrega 1 em PRs"). A lista do que o Jean faz à mão é a [saas-standards#2](https://github.com/BlushingMoonlight/saas-standards/issues/2) (ADR 0015); aqui fica o detalhe de cada tarefa. A Fase 3 põe o Toada de
pé: o servidor (o n8n e o banco no Dokploy), a IA de verdade e as telas reais, desenhadas nas pranchetas em HTML a
partir do protótipo. **Este documento não começa o código:** diz o que entra em cada entrega, em que ordem, como se testa e o que
o Jean precisa fazer antes da entrega 1.

## O que a Fase 3 recebe pronto

- **O fluxo** (`docs/fluxo/`): a árvore, as jornadas, o dicionário de dados, o motor, a IA, o pedido de acesso (a assinatura saiu, DEC-150), o
  administrador, a arquitetura (os workflows de 00 a 78, as tabelas e os webhooks) e os 18 cenários de personas.
- **O desenho** (`docs/design/` e o protótipo no `toada`): 385 telas em HTML, com os estados, as versões de 14 a
  17, os tokens e os componentes. Cada tela declara o seu código da árvore (`data-tela`).
- **A conferência** (`scripts/conferir_fase2.mjs`): continua rodando em todo PR. Na Fase 3, ela segue conferindo o
  protótipo, que é a base das telas reais (DEC-115).
- **A trilha de design** (DEC-109 e DEC-115): a pesquisa de 01/12/2026 (`docs/pesquisa/design.md`, seção 9) e as pranchetas em HTML
  (`docs/design/pranchetas.md`), uma seção da árvore por vez. **As 7 seções foram aprovadas pelo Jean e aplicadas no
  protótipo (DEC-116 a DEC-122, de 03 a 05/12/2026):** o desenho das telas reais está pronto.
- **A base técnica** (`conhecimento/`): 47 protocolos em rascunho, esperando o CRN e o CREF (Q-155).

## Como cada entrega trabalha

```mermaid
flowchart LR
    A["SQL novo<br/>sql/NNN_assunto.sql"] --> B["Workflows<br/>n8n/NN - Área - Nome.json"]
    B --> C["Telas reais<br/>da prancheta aprovada"]
    C --> D["Testes<br/>cenários e jornadas"]
    D --> E["Merge do orquestrador, com a CI verde<br/>a Action publica no banco e no n8n"]
```

1. **SQL primeiro.** As tabelas da entrega, num arquivo novo `sql/NNN_assunto.sql` (o próximo número livre), com o
   cabeçalho (o que é, quem usa, se pode rodar de novo) e um comentário por coluna. Um arquivo aplicado nunca é editado.
   No Merge, a Action "Publicar no banco e no n8n" manda o SQL ao workflow 00, que aplica numa transação no banco do
   Postgres do Dokploy (DEC-005 e DEC-110).
2. **Os workflows.** Antes de editar um que já existe, uma cópia nova do n8n (Action "Cópia diária do n8n"). Um arquivo
   por workflow em `n8n/`, com o nome `NN - Área - Nome`. Todo webhook começa pelo porteiro (03); toda falha vai ao 01 e
   aparece só no administrador (DEC-018).
3. **As telas reais**, no `toada`, a partir da **prancheta aprovada** da seção (DEC-115 e DEC-116), já aplicada nas telas do
   protótipo daquela seção: o desenho aprovado, a mesma tela
   da árvore (o mesmo `data-tela`), os textos de `voz.md` e os tokens, com as chamadas aos webhooks de `arquitetura.md`
   no lugar dos dados de exemplo. Todas as seções estão aprovadas (DEC-122); uma mudança de layout depois daqui passa
   de novo por uma prancheta antes da tela real. O `verificar_design.mjs` vale também para as telas reais.
4. **Os testes**, antes do Merge (ver "Os testes", abaixo).
5. **PR em par** (`toada` e `toada-sistema`), em português, com a ordem do Merge e os links dos PRs no fim. A sessão
   abre os PRs, roda os conferidores e o revisor e para; o orquestrador confere e dá o Merge com a CI verde (DEC-094).
   PR que apaga dado em produção espera o ok do Jean.

## As entregas

A ordem é a de `arvore.md` e `arquitetura.md` (DEC-010, DEC-027, DEC-084). Cada entrega só começa depois do Merge da
anterior e de o Jean testar num iPhone e num iPad de verdade (Q-060).

| Entrega | O que a pessoa ganha | Workflows | SQL (proposta de arquivos) |
| --- | --- | --- | --- |
| **1. Base** | O começo (com 14 a 17 e o responsável), o Hoje, a conversa com a Dani, a comida (foto, código, busca, repetir, texto), a água, as metas e o "Por que", a segurança, os avisos básicos, Você e privacidade, o pedido de acesso e a área do administrador | 00 a 04; 10 a 16; 20 a 24; 30 a 36; 50 a 52; 75 a 78 | `001_sistema` (os SQL aplicados, o estado dos workflows, as falhas, os textos fixos); `003_base_tecnica`; `004_conta`; `005_entrar`; o do administrador; depois o corpo e a saúde, os objetivos e as metas, a comida e a água, o personal e os avisos (DEC-123; a assinatura saiu, DEC-150) |
| **2. Musculação** | Os planos, o treino de hoje, o treino em andamento, o fim do treino, o histórico, o exercício, o plano da semana, o ciclo e o deload, o teste de campo | 40, 41 e 44 | `037_treino` (planos, dias, sessões, séries, a carga sugerida; o catálogo de exercícios veio no `003_base_tecnica`); o ciclo, o deload e o teste de campo no `038_ciclo_treino` (DEC-235 a DEC-237). Em PRs empilhados (DEC-230) |
| **3. Corrida, caminhada e bike** | Os planos até 21 km, o preparo do dia (água, sal e comida), registrar a atividade, o clima. A Polar inteira: conectar com o consentimento, o treino importado, a regra que junta, a análise da sessão, os padrões de risco, desconectar | 42 e 63; 43, 45, 47, 48 e 49 | `013_atividades_clima`; `014_relogios` (conexões, tokens cifrados numa tabela separada, treinos importados, amostras, dados do dia) |
| **4. Evolução** | O peso pela tendência, as medidas e a bioimpedância, a gordura estimada, a força, a corrida e a bike, o resumo e o ajuste da semana, os exames (e os do adolescente, pelo responsável), o retorno do mês e o relatório, os testes, os itens do Modo profissional | 60 a 62; 64 a 66; o Modo profissional no 35, 36 e 40 | `015_evolucao` (pesagens e medidas, se não vieram na 1); `016_exames`; `017_testes_retorno` |
| **5. Voz** | Registrar falando; entrar com a Apple ou o Google | a voz no 30; Apple e Google no 10 | — (as tabelas da 1 bastam) |
| ~~**6. Zepp**~~ | Saiu (DEC-203): a parceria da Zepp só aceita empresa, e o Toada não tem CNPJ; quem usa Amazfit registra à mão | — (o 46 e a parte da Zepp no 43 e no 49 não são construídos) | — |

### Entrega 1, em mais detalhe

É a maior, porque leva junto tudo o que as outras usam. A ordem dentro dela:

1. **O sistema (00 a 04):** a ligação com o GitHub de pé, antes de qualquer outro workflow (DEC-005). **Feito em
   01/12/2026 (DEC-106; o primeiro deploy corrigido pela DEC-107):** o `001_sistema.sql`, os workflows 00 a 03, as Actions "Publicar no banco e no n8n" e "Cópia
   diária do n8n" e o conferidor `conferir_n8n.mjs`. A regra fica no banco; o porteiro (03) passou a conferir a
   sessão com o `004_conta` (PR 3, DEC-125). O 04, que publica `conhecimento/` (só o que está `aprovado` vale para o motor e para a
   Dani), entrou com o `003_base_tecnica` (PR 2, DEC-124): o item 1 está fechado.
2. **A conta (10 a 15):** entrar pelo código, o começo, os consentimentos, meus dados, excluir e o responsável.
3. **O administrador (75 a 78):** cedo, porque é o único lugar das falhas (DEC-018). A entrada com o código e o lembrar
   aparelho, o Hoje do administrador com "O servidor não respondeu" e as rotinas paradas.
4. **O personal (20 a 24)** e **a comida (30 a 36):** o Hoje, a conversa, a foto, as metas e o "Por que".
5. **Os avisos (50 a 52).** A assinatura (70 e 71) saiu: o Toada é gratuito e só por convite (DEC-150).

### As telas reais

- **Onde:** no `toada`, na pasta `app/` (DEC-132), servida pelo GitHub Pages em
  `https://blushingmoonlight.github.io/toada/app/`, sem domínio próprio, de vez (DEC-015, DEC-103, DEC-203). O protótipo
  continua em `prototipo/`, com `noindex`.
- **Como:** cada tela real nasce da tela **aprovada na prancheta** (`docs/design/pranchetas.md`), com o mesmo `data-tela`
  do protótipo, os mesmos tokens e os mesmos componentes; o HTML do protótipo serve de base só no que a prancheta não
  mudou. Os números de exemplo
  viram chamadas aos webhooks (`arquitetura.md`, "Webhooks que o app chama"). O `prototipo.js` não
  vai para o app; o `toada.js` (datas e tema) vai.
- **O que entra junto:** o manifesto e o service worker (para instalar na Tela de Início e receber Web Push), a sessão
  por token guardado no aparelho e mandado no cabeçalho, a fila do que foi registrado sem internet.
- **O caminho `/toada/` (DEC-103):** o manifesto com `start_url` e `scope` relativos (`./`), o service worker
  registrado por caminho relativo (o escopo fica no `/toada/`), e todos os links e arquivos com caminho relativo, como
  já é no protótipo. Nenhum caminho começa na raiz do domínio.

## A entrega 1 em PRs (DEC-123)

Com o desenho pronto (DEC-122), a entrega 1 começou em 05/12/2026, na ordem de "Entrega 1, em mais detalhe". São
**28 PRs em 5 grupos**. Cada PR tem como base o ramo do anterior no mesmo repositório (o Merge segue a ordem da lista), passa pelo
`verificar_design.mjs`, pelo `conferir_fase2.mjs`, pelo `conferir_n8n.mjs`, pelos testes do que ele muda e pelo revisor
independente. Quando o PR tem tela, ele vem em par: o `toada-sistema` (o SQL e os workflows) primeiro, o `toada` (as
telas reais) depois. É o contrário da Fase 2, em que o `toada` entrava primeiro: agora a tela real chama um webhook
que precisa estar no ar antes dela.

Os SQL seguem o próximo número livre, na ordem em que entram (a coluna "SQL" da tabela de "As entregas" é a lista dos
assuntos, não dos números): `003_base_tecnica`, `004_conta`, `005_entrar` (DEC-126), `006_limite_ip` (DEC-129), `007_corpo_saude_objetivos` (a parte que o começo grava, no PR 6, DEC-130), `008_restricoes_como_o_app` (a `restricoes` igual ao motor do app, DEC-134; entrou logo depois do PR 6, antes do 5 e do 7), `009_privacidade` (os consentimentos, os meus dados e a exclusão, no PR 8, DEC-135), `010_responsavel` (o convite, a entrada e a confirmação do responsável, no PR 10, DEC-137), `011_responsavel_ajustes` (R3 a R5, o tempo de uso e os 90 dias, no PR 11a, DEC-143), `012_responsavel_respostas` (as respostas Q-198 a Q-204, no PR 11c, DEC-145), `013_admin_entrada` (a entrada do administrador, no PR 12, DEC-147), `014_acesso` (o pedido de acesso, no PR 14, DEC-150), `015_acesso_chave` (o resumo do e-mail com chave secreta, DEC-156), `016_admin_telas` (o resto do administrador, no PR 15, DEC-157), `017_amostras` (as Amostras dos protocolos e as telas de Protocolos, no PR 16, DEC-158), `018_responsavel_aviso` (o aviso da pausa e da volta ao responsável, DEC-160), e depois o resto do corpo e da saúde e as
metas, a comida e a água, o personal e os avisos. O catálogo `exercicios` entra no `003_base_tecnica`
(vem de `conhecimento/`, como os protocolos), e a `amostras_plano` entrou com o 78, no `017_amostras` (PR 16).

| Grupo | PRs | O que entra |
| --- | --- | --- |
| **1. O sistema** (item 1) | 1 e 2 | 1: a auditoria das tarefas do Jean e este plano. 2: o workflow 04 e o `003_base_tecnica` (`protocolos`, `trechos_protocolo`, `exercicios`), com a publicação de `conhecimento/` no Merge |
| **2. A conta** (item 2) | 3 a 11 | 3: o `004_conta` (as tabelas da conta, o porteiro de verdade e a limpeza das sessões e dos códigos). 4 e 5: o 10 (entrar pelo código no e-mail) e a base do app real (o manifesto, o service worker, a sessão, a fila sem internet) com as telas da entrada. 6 e 7: o `007_corpo_saude_objetivos` (o corpo, a saúde e os objetivos que o começo grava, com o modo de 14 a 17 anos, DEC-130) e o 11 (o começo), e as telas do Começo. 8 e 9: o 12, o 13 e o 14 (consentimentos, meus dados, excluir) e as telas de privacidade de Você. 10 e 11: o `010_responsavel` e a primeira metade do 15 (o convite, a entrada do responsável, a área e a confirmação; aos 18, a limpeza encerra o vínculo) e as telas deles (o passo 17, V12, a entrada e a confirmação, R e R2). 11a e 11b: a segunda metade do 15 (as permissões, os avisos, o tempo de uso, encerrar e excluir pelo responsável) e as telas de R3 a R5; o par foi dividido em dois (DEC-137). O fluxo deles está na árvore (DEC-139, decidido pela DEC-140), com o e-mail novo do "Desfazer" (DEC-141) e as respostas às Q-196 e Q-197 (DEC-142); o servidor deles é o `011_responsavel_ajustes` e o resto do 15, com o 13, o 14 e o 02 (DEC-143) |
| **3. O administrador** (item 3) | 12 a 16 | 12 e 13: o `013_admin_entrada` e o 75 (a entrada do administrador, com o e-mail do segredo `ADMIN_EMAIL` pelo 00, DEC-146 e DEC-147) e as telas da entrada. 14 e 15: o 76 e o 77 (as telas, as ações e o custo de IA), o pedido de acesso (o `014_acesso`, o workflow 16 e o 10 só com e-mail aceito, DEC-150) e as telas do administrador (com os Pedidos de acesso, AQ) e o passo 1 do app. 16: o 78 (os protocolos e os cenários) e a Action "Rodar os cenários" |
| **4. O personal e a comida** (item 4) | 17 a 24 | 17, 17b e 18: o SQL das metas com o 34 (metas, "Mudar meta" e "Por que este número"; saiu no PR 17, `sql/021`, DEC-174), no PR 17b, o que a entrega 1 usa do resto do corpo e da saúde: a cintura, as lesões, o histórico de peso e o alerta de segurança (saiu, `sql/022` e o 11, DEC-175; as medidas de E6, a bioimpedância e os testes ficam com as entregas 2 e 4; o corpo, a saúde do começo e os objetivos já entraram no PR 6, DEC-130); e as telas das metas, da cintura e de V6 no PR 18 (saíram, com a Comida provisória até o registro, DEC-177). Antes do 19, a gravação da IA fora do Brasil (o passo 3b, a V10, a R1 e a R3; saiu, `sql/023`, DEC-179). 19 e 20: o SQL do personal, com o 21 (segurança) e o 24 (base) no PR 19a (saiu, `sql/024`, DEC-180), o 23 (Hoje, sem IA) no PR 19c (saiu, `sql/025`, DEC-181), o 20 (conversa), o 22 (propostas) e o 79 (o ensaio da Dani) no PR 19b (saiu, `sql/031`, DEC-188, com a J3, a J8, a J10 e a J11 da DEC-187; o 20 e o 79 ligados no PR da credencial "Anthropic (Toada)", DEC-193), e as telas do Hoje e da conversa no PR 20 (saíram, DEC-211; o 20 abre o app, e a trava da DEC-201 foi cumprida: o Jean aprovou a seção 7 do `voz.md` em 09/12/2026, e a publicação é o `sql/042`, DEC-215). 21 e 22: o SQL da comida e da água, com o 30 a 33, e as telas de registrar: o PR 21a saiu (`sql/026` e `sql/027`, a base da TACO com as medidas do IBGE, o 30 e o 33, DEC-182; a foto, o 31, saiu num PR próprio, `sql/032`, DEC-190, com a credencial desde a DEC-193 e desligado até o ensaio das 50 fotos); as telas de registrar saíram no PR 22 (C, C2/C3, C6, C7 e V4, DEC-183); o 21b saiu, em par com a tela C4 (`sql/028`, o 32, o código de barras pelo Open Food Facts, com o crédito da ODbL, DEC-184). 23 e 24: o 35 e o 36 (ideias e nutrientes) e as telas deles; o 36 saiu, em par com a tela C10 (`sql/029`, os grupos e o sal da semana, DEC-185); o 35 e a C9 esperam a regra dos alergênicos, que o CRN escreve (DEC-198) |
| **5. Os avisos** (item 5) | 25 e 26 | 25 e 26: o SQL dos avisos, com o 50 a 52, e as telas dos avisos com a inscrição no aparelho (o service worker e o Web Push). Os PRs 27 e 28 (a assinatura) saíram (DEC-150) |

**O que o Jean faz à mão para a entrega 1** (o detalhe; a lista é a saas-standards#2): o fuso do n8n (passo 2.8),
antes do primeiro workflow com horário novo; a credencial do Resend no n8n, antes do PR 4 (feita em 05/12/2026: o
Jean criou a chave sozinho, no Resend e no n8n, passo 5); a chave da Anthropic no n8n (a credencial "Anthropic (Toada)", seção 5), com o PR que troca o id dela, liga o 20 e o 79 e roda o "Ensaio da Dani" (DEC-188), antes do PR 20; as chaves VAPID do Web Push não são mais tarefa dele (o banco as sorteia, DEC-212); e o teste no iPhone e no iPad no fim da entrega (Q-060). Os protocolos só valem depois do CRN e do CREF (Q-155): até lá, entram no banco em
rascunho, e o motor e a Dani usam as fórmulas de `motor.md` e as regras fixas.

### O site de apresentação (DEC-151)

Uma trilha à parte, que não trava a entrega 1: o fluxo do site (a árvore e os toques), a pesquisa
(`docs/pesquisa/site.md`), o protótipo em HTML para o Jean aprovar e só então o código na raiz do `toada` (o
`robots.txt`, o `sitemap.xml`, o JSON-LD e os guias, um PR por guia). O "Pedir para entrar" do site chama o workflow 16,
que entrou no PR 14 (com o `014_acesso`, a nota do 10 e a primeira parte do 76: o Hoje e os Pedidos de acesso); o
protótipo do site não fala com o servidor. O site de verdade entrou na raiz do `toada` em 06/12/2026, ligado ao 16,
com a Política de Privacidade aprovada (DEC-152, DEC-159); os guias seguem, um PR por guia.

## A entrega 3 em PRs (DEC-250 a DEC-254)

Em paralelo com as entregas 1, 2 e 4, a partir de 09/12/2026, para os amigos do Jean começarem na sexta, 11/12. Os
números reservados: DEC-250 a DEC-269 e Q-285 a Q-289; os workflows 42, 43, 45, 47, 48, 49 e 63.
O que não depende de ninguém vem primeiro; a Polar, por último, e a entrega sai sem ela se ela não fechar (DEC-254).
Em 09/12/2026, o orquestrador passou a Polar (os workflows 43, 45, 47, 48 e 49, as linhas E3-4 a E3-6 abaixo) para a
sessão F; esta entrega fica com os planos, o preparo do dia, o registro à mão e o clima (o 42 e o 63).

| PR | O quê | `toada-sistema` | `toada` |
| --- | --- | --- | --- |
| E3-1 | As decisões do encaixe e o passo a passo da Polar ([ligar-polar.md](ligar-polar.md)) | DEC-250 a DEC-254, Q-285 a Q-287 | — |
| E3-2 | Registrar a atividade à mão, os planos até 21 km e o preparo do dia | `sql/039_atividades`, o 42 | T5 e T6 |
| E3-3 | O clima e a cidade | `sql/040_clima`, o 63 | a cidade em T5, a Política |
| E3-4 | (sessão F) A Polar: conectar e desconectar | um `sql/` dos relógios, o 43 | V9, V9a e V9b |
| E3-5 | (sessão F) A Polar: o treino importado, a regra que junta e a conferência diária | um `sql/` dos treinos importados, o 45, o 47 e o 49 | T6 ("É o mesmo?") |
| E3-6 | (sessão F) A análise da sessão e os padrões de risco | um `sql/` da análise, o 48 | T11 |

O número do `sql/` é o próximo livre, na ordem em que os PRs ficam prontos (a publicação não aceita número pulado;
pedido do orquestrador em 09/12/2026): a musculação com o `sql/037` e o `038`, esta entrega com o `039` (E3-2) e o `040`
(E3-3), e a base com o `041` em diante; o Merge da entrega 3 vem depois do `037` e do `038`.

## Os testes

| Teste | O que confere | Quando |
| --- | --- | --- |
| **Cenários** (Action "Rodar os cenários", `scripts/rodar_cenarios.mjs`; as amostras vão ao workflow 78 no Merge) | Os 18 cenários de `cenarios.md` (em `cenarios/cenarios.json`): cada persona entra no motor e o resultado bate com o esperado (gasto, metas, proteína, água, limites, alertas), com a margem escrita no cenário. Os `[limite]` não têm margem. Desde o PR 16, 17 cenários com o que o motor do Começo já calcula; o resto entra com cada grupo, e o teste pendente de uma questão do Jean não segura o Merge (DEC-158) | Em todo PR que muda `conhecimento/`, `cenarios/` ou o script; antes do Merge. A mudança no motor (o `app/motor.js` do `toada` e, depois, os workflows 21, 34, 35, 36, 40, 44, 47, 48 e 61) aparece no passo 5 da publicação, que fica vermelho, ou pelo "Run workflow" (DEC-158) |
| **Jornadas** | As 24 jornadas clicadas nas telas reais, com a mesma conta de toques do protótipo (o `conferir_fase2.mjs` estendido às telas reais) | Em todo PR de tela |
| **Design** | O `verificar_design.mjs`: tokens, contraste, alvos, texto, um botão principal, datas e palavras | Em todo PR do `toada` |
| **Segurança** | Os limites fixos (motor.md), as mensagens fixas (voz.md, seção 7; ia.md, seção 9) e as regras de 14 a 17: um teste por limite, sempre por cima do protocolo | Em todo PR que muda o 21 ou um texto fixo |
| **Webhooks** | Cada webhook sem sessão é recusado pelo porteiro; nenhum devolve dado de outra pessoa; o administrador nunca devolve conteúdo de saúde | Em todo PR de workflow |
| **No aparelho** | O Jean instala no iPhone e no iPad, faz as jornadas da entrega e liga os avisos (Q-060) | Antes do Merge de cada entrega |

Os cenários usam só as personas inventadas; nenhum teste usa dado de pessoa real.

## Antes da entrega 1: o que o Jean faz

O detalhe de cada passo. A lista do que o Jean faz à mão é a [saas-standards#2](https://github.com/BlushingMoonlight/saas-standards/issues/2) (ADR 0015); aqui fica o detalhe de cada tarefa. Nenhum destes passos põe senha, token ou chave no GitHub fora dos
segredos das Actions, nem em PR, Issue ou commit. Os passos 1 a 4 estão feitos (01/12/2026; o 2 com a DEC-110, o banco
no Postgres do Dokploy), menos o fuso do n8n (2.8); falta o 5, conta a conta, com a entrega que usa cada uma, e o 6,
antes do primeiro usuário de verdade.

### 1. O nome e os endereços (DEC-102, DEC-103)

O app se chama **Toada** (DEC-102). **Sem domínio, de vez** (DEC-103, DEC-203): o Toada é só para os amigos do Jean,
sem CNPJ, sem venda, sem marca no INPI, sem @ e sem domínio. O app fica como PWA no GitHub Pages, e a API no endereço
automático do Dokploy.

1. **O app:** `https://blushingmoonlight.github.io/toada/` (o GitHub Pages do repositório `toada`, passo 4.3).
2. **A API:** o endereço automático que o Dokploy deu ao n8n,
   `https://toada-n8nwithpostgres-21aa04-187-127-49-110.sslip.io`, com o HTTPS do Traefik. É esse endereço que está no
   `N8N_HOST`, no `WEBHOOK_URL` e no segredo `N8N_URL` (aqui e no `toada`). Ele fica só aqui (repositório privado) e
   nunca fica escrito no `toada` (público): a Action "Publicar o site" do `toada` lê o segredo `N8N_URL` de lá e grava o
   endereço no `assets/config.js` só no que vai para o Pages (passo 4.3); no repositório, o arquivo fica com a API vazia,
   e o `verificar_design.mjs` recusa endereço de servidor escrito no `toada`.
3. **A VPS** (Q-061, respondida em 01/12/2026): é a mesma do RXSync, na Hostinger, em **São Paulo**. O n8n, que passa
   os dados de saúde, fica no Brasil, como o banco do app, na mesma VPS (DEC-110): nenhum dos dois é transferência
   internacional. A VPS é compartilhada com o RXSync: o que mexe nela é recurso compartilhado (bloco do
   `saas-standards`).

### 2. O banco no Postgres do Dokploy e o n8n (DEC-110) — feito em 01/12/2026, menos o 2.8

O banco do app é o banco `toada` do Postgres do modelo "n8n with Postgres", no projeto **toada** do Dokploy (ADR 0012
do `saas-standards`), separado do banco do próprio n8n, **sem porta pública e sem Adminer**. Feito em 01/12/2026: o
usuário `toada_n8n`, dono do banco e do esquema `toada`; a credencial "Banco do Toada" no n8n; e o Merge do PR da
DEC-110, que aplicou o `001_sistema.sql` e o `002_falha_webcrypto_resolvida.sql` pelo workflow 00. O Supabase, usado de
30/11 a 01/12/2026, saiu (DEC-110).

1. **Dokploy:** o projeto **toada**, do modelo "n8n with Postgres". O mesmo Postgres guarda dois bancos separados: o do
   próprio n8n (credenciais, execuções) e o `toada` (os dados do app). No Compose, o serviço do Postgres não tem
   `ports:`, só a rede interna.

Os passos 2 a 5 (o usuário, a credencial, o Merge e a conferência) foram feitos em 01/12/2026; o passo a passo ficou
no histórico deste arquivo, no PR #96.

6. **A cópia (DEC-110):** o backup da VPS inteira da Hostinger, com a restauração testada, e o snapshot do dia antes de
   mudança grande. Não há plano de banco a assinar.
7. **n8n:** a versão fixa **2.40.5**, o fuso de Brasília (`GENERIC_TIMEZONE=America/Sao_Paulo`),
   `EXECUTIONS_DATA_SAVE_ON_SUCCESS=none`, `EXECUTIONS_DATA_PRUNE=true` e `NODE_FUNCTION_ALLOW_BUILTIN=crypto` (o
   `crypto` do Node nos Code nodes, para conferir a prova do GitHub, DEC-108), no endereço do passo 1.2, com o HTTPS do
   Traefik. A `N8N_ENCRYPTION_KEY` fica guardada fora da VPS.
   - **Como uma variável entra no n8n do Toada:** o modelo "n8n with Postgres" lista as variáveis uma a uma no
     `environment:` do serviço `n8n`, no próprio Compose. A aba Environment do Dokploy só chega ao n8n quando o Compose
     a cita com `${NOME}` (ex.: `- GENERIC_TIMEZONE=${GENERIC_TIMEZONE}`); o que vale é o que o `environment:` diz.
     Então: Dokploy › projeto
     **toada** › o serviço Compose › a aba do Compose (o editor do `docker-compose.yml`) › dentro de `n8n:` ›
     `environment:`, acrescentar a linha (ex.: `- NODE_FUNCTION_ALLOW_BUILTIN=crypto`) › **Save** › **Deploy**. Conferir
     que a imagem continua fixa em `n8nio/n8n:2.40.5` (o modelo vem com `latest`). O task runner do n8n 2.x roda dentro
     do mesmo serviço, então a variável basta ali.
8. **O fuso do n8n: arrumação, com o orquestrador** (o detalhe; a lista é a saas-standards#2). Na aba Environment do
   projeto **toada** no Dokploy está `GENERIC_TIMEZONE=Europe/Berlin` (o padrão do modelo), e o item 7 pede
   `America/Sao_Paulo`; o `TZ` do serviço `n8n` também vai para `America/Sao_Paulo`. Todo workflow com horário fixa o
   fuso de Brasília no próprio `settings.timezone` e é conferido pelo `conferir_n8n.mjs`, com ou sem esta arrumação.
   - **O que já está certo:** os workflows 00 a 03 fixam o fuso de Brasília em `settings.timezone`
     (`America/Sao_Paulo`), e o fuso do workflow vence o `GENERIC_TIMEZONE`. A publicação manda o `timezone` ao n8n e
     republica o workflow se ele estiver diferente lá (`scripts/n8n_api.mjs`, DEC-108). O único gatilho com hora é o do
     02 (Limpeza): todo dia às 3h30 no fuso do workflow, ou seja, **3h30 de Brasília** (6h30 em UTC), mesmo com Berlim
     no Dokploy. O `001_sistema.sql` grava a última rodada com `AT TIME ZONE 'America/Sao_Paulo'`, sem depender do n8n.
   - **Por que corrigir mesmo assim:** o `GENERIC_TIMEZONE` é o fuso de qualquer workflow que não diga o seu (um
     criado na tela do n8n, por exemplo) e o fuso padrão que a tela mostra. Com Brasília lá também, um esquecimento não
     vira um horário quatro horas errado (cinco no horário de verão da Europa).
   - **O passo a passo (o Jean, uma vez):**
     1. Fora das 3h30 e sem nenhuma Action "Publicar no banco e no n8n" rodando (GitHub › `toada-sistema` ›
        **Actions**). Não precisa do snapshot: nada no banco muda.
     2. Dokploy › projeto **toada** › o serviço Compose (o "n8n with Postgres") › a aba do Compose (o editor do
        `docker-compose.yml`) › dentro de `n8n:` › `environment:`, procurar a linha do `GENERIC_TIMEZONE`:
        - se ela diz `- GENERIC_TIMEZONE=Europe/Berlin` (ou outro fuso escrito ali), trocar por
          `- GENERIC_TIMEZONE=America/Sao_Paulo`;
        - se ela diz `- GENERIC_TIMEZONE=${GENERIC_TIMEZONE}`, deixar a linha como está (o valor vem da aba
          Environment, passo 3);
        - se não há a linha, acrescentar `- GENERIC_TIMEZONE=America/Sao_Paulo` junto das outras do `environment:`
          do `n8n:` (não no do Postgres).
        - o mesmo com a linha do `TZ`: `- TZ=America/Sao_Paulo` (trocar, ou acrescentar se não houver).
     3. Na aba **Environment** do mesmo serviço, trocar `GENERIC_TIMEZONE=Europe/Berlin` por
        `GENERIC_TIMEZONE=America/Sao_Paulo`, para as duas telas dizerem o mesmo (mesmo quando o Compose não lê esta aba).
     4. Antes de salvar, conferir que nada mais mudou no Compose: a imagem continua `n8nio/n8n:2.40.5`, e seguem lá o
        `NODE_FUNCTION_ALLOW_BUILTIN=crypto`, o `EXECUTIONS_DATA_SAVE_ON_SUCCESS=none` e o
        `EXECUTIONS_DATA_PRUNE=true`.
     5. **Save** (no editor do Compose e na aba Environment) › **Deploy**. O n8n reinicia em alguns segundos; nesse
        tempo, os webhooks não respondem. O Postgres e os dois bancos (o do n8n e o `toada`) ficam como estão: **nenhum
        dado é apagado**.
   - **O que conferir depois:**
     1. O n8n abre e pede a entrada de sempre; em **Overview**, os workflows 00 a 03 continuam ligados.
     2. Abrir o 02 › **⋯** › **Settings** › **Timezone**: ele continua `America/Sao_Paulo`. Abrir a lista do campo
        (sem mudar nada): a primeira opção agora diz "Default - America/Sao_Paulo". Fechar sem salvar (o X no canto).
     3. Em **Executions**, na manhã seguinte: o 02 rodou com sucesso às 3h30 (a lista mostra a hora no fuso do iPad,
        o de Brasília).
     4. Se o n8n não abrir depois do Deploy: Dokploy › o serviço Compose › **Logs** do `n8n`, e chamar o orquestrador
        com a mensagem (sem copiar nenhuma senha ou chave que apareça ali).

### 3. O n8n — feito em 01/12/2026

1. A conta de dono do n8n, com a autenticação em dois fatores.
2. A **chave da API** (Configurações › n8n API), no segredo `N8N_API_KEY` (passo 4).
3. O conector **"n8n Toada"** no Claude, só para ler: o orquestrador confere os workflows por ele. Nenhum workflow fica
   com "Available in MCP" (DEC-106).
4. As credenciais (o valor fica só no n8n, nunca no repositório; os workflows as citam pelo nome e pelo id de
   `scripts/credenciais.json`, DEC-163):
   - **"Banco do Toada"** (Postgres): o nome interno do serviço do Postgres no Compose (o mesmo `DB_POSTGRESDB_HOST`
     do n8n), porta 5432, banco `toada`, usuário `toada_n8n`, SSL `disable` (DEC-110, passo 2.3);
   - **"Token do deploy (GitHub)"** (Header Auth, cabeçalho `X-Deploy-Token`, o valor do `DEPLOY_TOKEN`): a que o
     Webhook do workflow 00 confere (DEC-106), criada pelo Jean antes do primeiro deploy;
   - as outras entram com a entrega que as usa: a "Anthropic (Toada)" (do tipo Anthropic, DEC-186), o envio de e-mail (a chave do Resend, DEC-111); a VAPID do Web Push fica no banco
     (DEC-212), e o Asaas saiu (DEC-150).

### 4. O GitHub — feito em 01/12/2026

1. No `toada-sistema`, os segredos das Actions (DEC-005): `N8N_URL` (o endereço do passo 1.2), `N8N_API_KEY` (passo
   3.2) e `DEPLOY_TOKEN` (um texto aleatório longo, o mesmo da credencial "Token do deploy (GitHub)"; o Jean guarda uma
   cópia no Bitwarden).
2. A proteção da `main`: o `toada-sistema` é privado, e o plano grátis do GitHub não deixa proteger; no `toada`
   (público) dá para ligar (Merge só por PR, com "Verificar design" passando). Ligar ou não é decisão do Jean, marcada
   para antes da fase dos agentes autônomos (ADR 0007; o detalhe, e a lista é a saas-standards#2); até lá,
   a regra "nunca push na `main`" do `CLAUDE.md` faz esse papel.
3. O GitHub Pages do `toada` publicado pela Action "Publicar o site" (`.github/workflows/publicar-site.yml`) a cada
   Merge na `main`, sem domínio próprio, com HTTPS: `https://blushingmoonlight.github.io/toada/` (DEC-103). Em Settings ›
   Pages do `toada`, a origem é "GitHub Actions"; o segredo `N8N_URL` do `toada` tem o mesmo endereço do passo 1.2.

### 5. As contas de fora

O detalhe; a lista é a saas-standards#2.

- **Anthropic (a IA, DEC-186):** a IA do Toada é só o Claude, pela API, usada como é, sem pedido de retenção zero. A
  transferência vale só pelo consentimento do art. 33, VIII (o passo 3b do começo), que saiu no código antes do PR 19
  (o 3b, a V10, a R1 e a R3; `sql/023` e os workflows 11, 12 e 15, DEC-179); a trava do `sql/019` e do
  `conferir_n8n.mjs` não deixa nada ir à Anthropic sem ele. **O que o Jean faz, antes do PR 19b:**
  1. No Console da Anthropic, na conta dele, cria uma chave **só do Toada** (por exemplo, "Toada n8n") e põe crédito.
     Sem crédito, a Dani mostra que volta logo e o aviso chega à área do administrador; nada quebra.
  2. No n8n do Toada, cria a credencial do tipo **Anthropic**, com o nome exato **"Anthropic (Toada)"**, e cola a
     chave ali, direto. A chave nunca passa pelo chat, pelo GitHub nem por um arquivo.
  3. Avisa o orquestrador: ele lê o id da credencial pelo conector "n8n Toada", e o PR que primeiro a usar põe o id
     em `scripts/credenciais.json` (DEC-163).
  4. Confere os preços de partida na tela Custo de IA (o `sql/030`) com a página de preços da Anthropic e muda ali se
     algum estiver diferente (nível 2).
  A credencial foi criada em 09/12/2026. O que falta para ligar a Dani e a foto, em ordem e passo a passo, está em
  [ligar-dani-e-foto.md](ligar-dani-e-foto.md).
- **E-mail de envio (DEC-111):** o Resend, com o domínio **duartecavalheiro.com**, que o Jean já tem verificado, de vez
  (DEC-203: o Toada não tem domínio próprio). O Jean criou a chave sozinho no Resend ("Toada n8n (envio)", só envio) e a
  gravou direto no n8n como a credencial "Resend (Toada)" em 05/12/2026, antes do PR 4 da entrega 1 (o workflow 10); ela
  não passou pelo orquestrador nem por chat. O workflow a cita pelo nome.
- **Polar** (antes da Polar da entrega 3): o passo a passo em [ligar-polar.md](ligar-polar.md) (a credencial
  "Polar AccessLink (Toada)", o endereço de retorno na tela Apps conectados e o segredo `POLAR_CLIENT_ID` no
  `toada-sistema`, DEC-300). A Zepp saiu (DEC-203).

### 6. Antes do primeiro usuário de verdade

O detalhe; a lista é a saas-standards#2.

1. **A restauração do backup da VPS testada** (DEC-110): o banco do app vai junto com a cópia da VPS inteira da
   Hostinger. Nenhum usuário de verdade entra antes de uma restauração de teste dar certo.
2. ~~O e-mail do código no domínio do Toada~~: saiu (DEC-203). O Toada não terá domínio, e o e-mail fica no
   duartecavalheiro.com (DEC-111).
3. As tarefas jurídicas de `questoes-abertas.md` que valem antes do primeiro usuário de verdade: a revisão geral de dados e saúde (Q-006)
   com um advogado (DEC-110); o Resend na Política de Privacidade e, se for o caso, nas cláusulas-padrão (DEC-111);
   a Política que nomeia o encarregado de dados, o próprio Jean (DEC-199); a conferência, pelo advogado na Q-006, dos
   textos fixos de segurança que o Jean aprovou (DEC-201, DEC-215); e a licença do n8n para os tokens dos relógios (Q-173, antes
   da entrega 3). A aferição de idade (só o código no e-mail, DEC-202) e o que o responsável vê (DEC-200) já estão
   decididos.
4. ~~**A seção 7 do `voz.md` revisada antes do PR 20 (DEC-201).**~~ Concluída: o Jean aprovou em 09/12/2026 as
   mensagens fixas de segurança (7.2 a 7.15; a 7.1 já estava, DEC-071) e as listas de palavras de risco, com palavras
   novas no sofrimento e no transtorno alimentar, e elas saíram publicadas no `sql/042` (DEC-215). O PR 20 (as telas
   do Hoje e da conversa) não espera mais por esta trava.
5. **A versão 2 do consentimento da IA antes da Dani abrir (DEC-186, DEC-198).** O PR 20 não abre a Dani para quem deu o
   consentimento da IA fora do Brasil na versão 1, que citava a OpenAI: a porta passa a pedir a versão 2, e a pessoa
   autoriza de novo. De 14 a 17, a Dani segue fechada até a chave `ia_14_a_17` ligar, no PR que puser o system prompt
   de segurança infantil da Anthropic (DEC-198).
6. **O "Tentar de novo" sem mensagem em dobro (DEC-193, DEC-210):** saiu no PR do reenvio (`sql/041` e o workflow 20).
   A `toada.mensagens` tem o `id_local`, único por pessoa, e o app manda o mesmo no reenvio, como as refeições e a água.
   No reenvio, a mensagem já gravada é aproveitada (não se grava outra nem conta de novo no teto do dia); já
   respondida, o 20 devolve a resposta gravada sem chamar a IA; sem resposta, só então chama a IA, e só se ela ainda for a
   última mensagem da pessoa (senão, `reenvio_antigo`, e o app oferece mandar como mensagem nova). A tela da
   conversa (o PR 20) manda o `id_local`, e a descrição do PR 20 repete este item.

## Questões abertas para o Jean

As Q-175 a Q-179, a Q-181, a Q-182 e a Q-185 foram respondidas (DEC-095 a DEC-099, DEC-101, DEC-102 e DEC-105), e a
Q-061 também (a VPS fica em São Paulo). A Q-180 (o Supabase como operador) saiu com o Supabase (DEC-110), e a Q-184
(o e-mail dos códigos) virou a DEC-111. A Q-183 (a marca, o @ e o domínio) saiu com a DEC-203: o Toada é só para os
amigos do Jean, sem marca, sem @ e sem domínio. Nenhuma fica aberta aqui.
