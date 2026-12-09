# Questões abertas

O que falta o Jean decidir, juntado de todos os documentos. Cada documento também termina com as suas questões, no
lugar em que elas aparecem.

Como funciona:

- cada questão tem um número (`Q-NNN`), o documento de onde veio e, quando dá, uma sugestão;
- quando o Jean responde, a resposta vira uma decisão (`DEC-NNN` em [decisoes.md](decisoes.md)) e a questão sai
  daqui, no mesmo PR;
- a lista completa da Fase 1 está na Issue "Fase 1 — índice".

Próximo número livre: **Q-271**. (A Q-129, a Q-228 e a Q-229 ficaram sem uso.)

Entre parênteses, os documentos de onde a questão veio. Cada um tem as suas questões no fim, com mais contexto.

## Em aberto

A Q-011 e a Q-183 viraram a DEC-203 (09/12/2026). A Q-230 virou a DEC-190 (09/12/2026). A Q-223 virou a DEC-176 (07/12/2026). A Q-222 virou a DEC-173 (06/12/2026). As Q-217 a Q-221 e a Q-156 viraram as DEC-165 a DEC-170 (06/12/2026). A Q-215 virou a DEC-160, e a Q-216, a DEC-161 (06/12/2026). As Q-207 a Q-214 viraram as DEC-153 a DEC-155 (06/12/2026). As Q-205 e Q-206 viraram a DEC-148 e a DEC-149 (05/12/2026). As Q-198 a Q-200, a Q-203 e a Q-204 viraram a DEC-145, e as Q-201 e Q-202, a DEC-146 (05/12/2026). As Q-196 e Q-197 viraram a DEC-142, e as Q-189 a Q-195, as DEC-140 e
DEC-141 (05/12/2026). As da trilha de design viraram decisões: a Q-186, a DEC-112 (substituída
pela DEC-115); a Q-187 (as ações rápidas do Hoje), a DEC-113; a Q-188 (a tela acesa no treino), a DEC-114. A Q-184 (o e-mail
dos códigos) virou a DEC-111. A última da Fase 2, a Q-174, virou a DEC-089; as do banco no Supabase (Q-175 a Q-179 e
Q-181) viraram as DEC-095 a DEC-099 e a DEC-101, e a Q-180 saiu com o Supabase (DEC-110); o nome do app (Q-182) virou a
DEC-102, e o artigo (Q-185), a DEC-105. Depois vêm as tarefas do Jean, separadas: não mudam o fluxo nem o desenho.

- **Q-224** Até a Q-016 fechar, a conferência de segurança (workflow 21) usa os rascunhos dos textos fixos e das
  listas de palavras de risco do `sql/024` (DEC-180), e a resposta vem com `rascunho: true`. Vale assim? O PR 20
  continua travado pela Q-016. Para a revisão das listas, três falsos positivos que ficaram de propósito, por serem
  mais seguros: "quero me matar de treinar" (sofrimento), "fiz jejum longo de 16h" (transtorno alimentar) e "não
  tenho dor no peito" (a lista não entende negação). E dois limites da dor articular: "dor joelho" e "o joelho está
  doendo" não acendem, e a região da 7.3 sai do texto inteiro, não só de perto da dor. **Sugestão:** sim; o rascunho protege mais do que nada, e o 20 só
  abre com a Q-016 fechada (ia.md, seção 7).
- **Q-225** O workflow 21 ainda não avisa o responsável de 14 a 17 (a 9.6 e a 9.8 dizem que avisam). **Sugestão:** um
  e-mail fixo pelo Resend, sem conteúdo de saúde, no padrão do `sql/018`, ligado à Q-065 (o que o responsável vê)
  (ia.md, seção 7).
- **Q-226** A mensagem da Dani para hoje (o item 2 do Hoje): gerada pela IA ou um texto fixo? O servidor do Hoje
  (workflow 23, `sql/025`, DEC-181) a deixa vazia. **Sugestão:** a IA uma vez por dia, ao abrir o Hoje, sem a pessoa
  esperar (o Hoje abre sem ela, e ela chega depois); sem a Dani aberta (`pode_ir_a_ia`), nada (arvore.md, Hoje).
- **Q-227** A pergunta do dia no Hoje (o "Aos poucos"): o calendário e as regras estão desenhados, mas não o servidor
  (onde ficam as respostas e o "Agora não", que volta em 7 dias; quem escolhe a pergunta do dia; em que PR entra). O
  servidor do Hoje (DEC-181) a deixa de fora. **Sugestão:** regra fixa no servidor, sem IA: o calendário com o texto
  da tela (voz.md) e uma tabela das respostas, num PR próprio depois dos PRs 21 e 22; as confirmações do que foi
  inferido (DEC-062) entram quando houver os registros que elas usam (entrada.md, "Aos poucos").
- **Q-231** O que a base não marca, por falta de regra escrita: os alergênicos ficam vazios; a origem animal só onde é
  clara (carnes, peixes, ovos, leite, mel e manteiga), e o resto fica "não sabe"; o suco e os temperos (salsa,
  cebolinha) não contam como fruta ou verdura nos grupos da semana; e a lupa de sódio vale também para as preparações
  da TACO (o pão francês tem lupa). **Sugestão:** manter assim, que é o mais protetivo (nenhuma marca inventada), e o
  CRN escrever a regra dos alergênicos antes de as ideias de refeição (o 35) usarem `restricoes` (arquitetura.md).
- **Q-232** As faixas do número aproximado: base com medida caseira 20% para cada lado e código de barras 10% são
  propostas (a da foto, 40%, vem do `nutrientes-profissional.md`). **Sugestão:** manter até o teste das 50 fotos e o
  CRN rever (arquitetura.md).
- **Q-233** O piso da gordura, 0,5 g/kg, é opinião sem fonte confirmada no `necessidades.md` (seção 6); o 20% das
  calorias tem fonte. Com ele, o carboidrato e a gordura de C8 saem só para ver, com o "Por que este número" (DEC-182).
  **Sugestão:** manter o piso, que só aumenta a gordura, e o CRN confirmar ou trocar na revisão dos protocolos
  (motor.md).
- **Q-234** Sem internet, só o que já estava na tela (a busca e os recentes já carregados) entra na fila do aparelho,
  com o `id_local`; nada novo é buscado nem estimado sem rede. **Sugestão:** sim; o mesmo `id_local` nunca grava duas
  vezes (arquitetura.md).
- **Q-235** De 14 a 17, com a conta à espera do responsável, a comida e a água não gravam nada (nem no aparelho, para
  subir depois). **Sugestão:** sim, como o resto da saúde (`pode_gravar_saude`, DEC-135, DEC-175); o app explica que o registro
  abre quando o responsável confirmar (arquitetura.md).
- **Q-236** A busca por nome nunca vai ao Open Food Facts na hora: só a base (a TACO e os produtos que já entraram pelo
  código de barras). **Sugestão:** sim; o Open Food Facts fica só no código de barras (o 32, PR 21b), que manda só o
  código, nunca o que a pessoa digitou (arquitetura.md).
- **Q-237** As medidas caseiras vêm da Tabela de Medidas Referidas do IBGE (POF 2008-2009), que diz "© IBGE. 2011" e
  não traz uma frase sobre reprodução (a TACO autoriza com a fonte citada). Podem ficar, citadas em cada linha?
  **Sugestão:** sim; é publicação oficial, de uso público, e a citação vai no `dados/alimentos/LEIA-ME.md`, no
  `sql/027` e em cada medida. Tarefa jurídica do Jean (DEC-036) (arquitetura.md).
- **Q-238** Em "Baixar meus dados", de 14 a 17, na gestação e com transtorno alimentar, os itens das refeições saem
  sem as calorias, o carboidrato e a gordura, e o sódio em mg não sai para ninguém fora do Modo profissional (DEC-182).
  O dado fica no banco. Vale assim, ou a portabilidade (LGPD, art. 18, V) pede tudo? **Sugestão:** não mostrar
  (proteção da DEC-063 acima da portabilidade; o dado continua no banco e sai se a pessoa deixar de estar na regra)
  (arquitetura.md).

- **Q-239** Os textos novos das telas da comida: "Uma busca já resolve.", "Falta o seu responsável", "Nada registrado
  nesse dia", "Dia anterior", "Dia seguinte" e "Esse dia já passou do prazo". Podem ficar? **Sugestão:** sim, e entram
  no [voz.md](design/voz.md) num PR de texto (DEC-183).
- **Q-240** As restrições de V4 são só as 4 do protótipo (lactose, glúten, amendoim e frutos do mar). Acrescentar
  outras? **Sugestão:** acrescentar ovo e castanhas; a restrição por religião fica para a conversa com a Dani (DEC-183).
- **Q-241** Os alergênicos do Open Food Facts (a lista "contém" do produto) não entram na base: a coluna `contem`
  fica vazia, como na TACO (Q-231), porque é dado de colaboradores e a regra dos alergênicos ainda não está escrita.
  **Sugestão:** manter vazio até o CRN escrever a regra, antes do 35 (arquitetura.md).
- **Q-242** Os prazos e o teto do código de barras: o produto do Open Food Facts vale 90 dias, o código sem produto
  fica 7 dias sem nova pergunta e o Toada pergunta no máximo 60 vezes por minuto (DEC-184). **Sugestão:** manter; o
  Open Food Facts muda pouco, e os 60 ficam abaixo dos 100 deles (arquitetura.md).
- **Q-243** O crédito do Open Food Facts ("Dados do produto: © Open Food Facts contributors, sob a licença ODbL.") em
  C4 e na busca, e a base própria sem publicar. Basta para a ODbL? **Sugestão:** sim; a ODbL pede a menção onde o dado
  aparece e a mesma licença só para a base publicada, e o Toada não publica a base. Tarefa jurídica do Jean (DEC-036)
  (arquitetura.md).
- **Q-244** Os textos novos de C10: a explicação do topo, o "Conta: …" de cada grupo, as palavras de 14 a 17 ("todo
  dia", "quase todo dia", "em alguns dias", "quase nunca"), o vazio e o "Por enquanto, sem contagens aqui" (DEC-185).
  **Sugestão:** manter; a frase de incentivo do protocolo ("teve feijão em 5 dias, boa base de ferro") entra com a Dani
  (arvore.md).
- **Q-245** A "comida de verdade no dia" (o 5º grupo de `grupos-semana.md`) não entrou: a base não marca in natura,
  processado nem ultraprocessado. **Sugestão:** marcar a base pela classificação NOVA, com o CRN, e entrar depois
  (arvore.md).
- **Q-246** Os produtos lidos pelo código de barras não contam em nenhum grupo: o Open Food Facts não marca fonte de
  ferro, de cálcio, feijão nem fruta. **Sugestão:** marcar fonte de cálcio (e de ferro) quando o rótulo declara o
  nutriente, pela regra que o CRN escrever, como diz o protocolo (arvore.md).
- **Q-247** O "Por que este número" de cada linha de C10 ainda não abre: a explicação fica na própria linha.
  **Sugestão:** abrir o PQ dos grupos quando `grupos-semana.md` for aprovado, com as fontes do protocolo (arvore.md).
- **Q-248** C10 esconde as contagens só com o alerta de transtorno alimentar aberto. O protocolo também fala em "sinal
  de controle excessivo", e a triagem com histórico de transtorno alimentar já tira as calorias da tela. **Sugestão:**
  esconder as contagens também com o histórico da triagem, num SQL novo depois da resposta (arvore.md).
- **Q-250** O system prompt de segurança infantil que a Anthropic fornece a quem atende menores (DEC-186): onde ele
  está e se a conta do Toada precisa pedir. **Sugestão:** o Jean confere no artigo "Guidelines for organizations
  serving minors" e, se for preciso, pede pelo suporte da Anthropic; o texto entra na parte 1 das instruções de 14 a
  17 (ia.md, seção 1) num PR. Até lá, a Dani fica fechada de 14 a 17 por uma trava: a `toada.pode_ir_a_ia` devolve
  `aguardando_seguranca_infantil` enquanto a chave `ia_14_a_17` (`sql/030`) estiver desligada. **O que liga a
  chave:** um SQL novo, no mesmo PR que puser esse system prompt nas instruções de 14 a 17; ela não liga pela tela
  Chaves (ia.md).
- **Q-251** Os consentimentos da IA fora do Brasil e de saúde dados com o texto da versão 1 (o do provedor de
  antes) nas contas de teste (DEC-186). A porta já pede a versão 2: com a versão 1, a `toada.pode_ir_a_ia` fecha com
  `ia_fora_do_brasil_texto_antigo` (`sql/031`, DEC-188). **Sugestão:** o Jean retira e autoriza de novo, em Você ›
  Privacidade e dados, nas contas de teste dele (ou as exclui), antes do PR 20 (entrada.md).
- **Q-252** A `memoria` (os fatos curtos que a Dani guarda, com V7 para ver e apagar) não entrou no PR 19b: a Dani
  conversa com a janela e o resumo, sem guardar fato solto (DEC-188). **Sugestão:** a memória entra num PR próprio,
  junto com a tela V7, depois da calibração (J10), para a pessoa ver e apagar desde o primeiro fato (ia.md).
- **Q-253** A credencial `anthropicApi` do n8n põe a chave no cabeçalho `x-api-key` e pode pôr também um
  `anthropic-version` dela; o workflow 20 manda o `anthropic-version` da DEC-186. Não deu para conferir aqui qual dos
  dois chega à API. **Sugestão:** o primeiro "Ensaio da Dani" confere; se a da credencial ganhar, um PR pequeno acerta o pedido antes de ligar o 20 (arquitetura.md).
- **Q-254** Retirar o consentimento de saúde fecha a Dani, mas não apaga a conversa (ela fica até "Apagar tudo" ou a
  exclusão, J11). **Sugestão:** manter; dizer na tela de retirar que a conversa fica até a pessoa apagar (ia.md).
- **Q-255** Apagar só a conversa, ou "esquecer isto": o servidor já apaga a conversa inteira (as mensagens, o resumo e
  as propostas, sem as metas), mas a árvore não tem o lugar, e o resumo não é refeito por pedido. **Sugestão:** um
  "Apagar a conversa" no fim de V7, no PR da tela; o "esquecer" fato a fato vem com a memória (Q-252), refazendo o
  resumo como diz o dados.md (arvore.md).
- **Q-256** A IA recusar o pedido por erro no pedido (o 400, que não é falta de crédito) vai ao 01 como falha, como a
  falta de crédito, mas a pessoa lê "não consegui", não "a Dani volta logo". **Sugestão:** manter; é erro do Toada, e o
  aviso ao 01 é o jeito de ver (ia.md).
- **Q-257** Os números da conversa (`toada.ia_config`: os modelos, a janela, o resumo, os tetos, o esforço e os 10
  minutos do "fora do ar") só mudam por SQL novo, sem tela. **Sugestão:** manter até a calibração (J10); uma tela no
  administrador só se a calibração mudar muito (arquitetura.md).
- **Q-258** O uso do resumo é anotado como `conversa` na `uso_ia`, que não tem a função `resumo`: o Custo de IA soma os
  dois juntos (o modelo separa). **Sugestão:** um SQL novo acrescenta `resumo` quando o Custo de IA precisar mostrar à
  parte (arquitetura.md).
- **Q-259** O ensaio da Dani é o workflow 79, e não o 78 que a DEC-187 cita (J10), para o 78 dos protocolos não sair do
  ar enquanto a credencial não existe (DEC-188). Cada rodada faz 30 chamadas (15 variantes, em duas mensagens),
  dentro dos 5 minutos do webhook. **Sugestão:** manter o 79; a DEC-187 passa a citar o 79 quando as duas estiverem na
  `main` (arquitetura.md).
- **Q-260** A recusa do modelo é contada em `eventos_seguranca` como `recusa_ia` (sem a pessoa e sem o texto), e a tela
  Segurança das pessoas conta. **Sugestão:** manter; se as recusas subirem, o ensaio mostra qual cenário recusa e as
  instruções mudam (administrador.md).
- **Q-261** A foto para em 50 por pessoa por dia (`foto_teto_dia`), o mesmo teto das refeições do dia; a DEC-170
  não tem limite diário de fotos. **Sugestão:** manter: protege de um laço do app ou de um uso indevido e ninguém
  registra 50 refeições num dia (arquitetura.md, DEC-190).
- **Q-262** A foto da tabela nutricional (C4, quando o código não está na base) ficou fora do PR da foto: C4 continua
  levando a "Buscar pelo nome". **Sugestão:** um PR próprio, com instruções próprias no mesmo caminho do 31, depois do
  ensaio das 50 fotos (arvore.md).
- **Q-263** A pergunta do óleo em C3 ("teve óleo ou manteiga?", DEC-027) não entrou: a resposta do Claude ainda não
  diz se suspeita de gordura escondida. **Sugestão:** um campo novo no esquema da resposta e a pergunta de um toque,
  depois que o ensaio mostrar se a suspeita acerta (arvore.md).
- **Q-264** De 14 a 17, sem a autorização das fotos do responsável, C2 abre na busca sem dizer por quê (o motivo
  `sem_fotos_responsavel` chega ao app). **Sugestão:** uma linha em C2, "As fotos esperam a autorização do
  responsável.", no PR das telas do responsável (arvore.md).
- **Q-265** O esforço `medium` e o teto de 4000 tokens da foto. **Sugestão:** manter até o ensaio das 50 fotos, que
  mostra o custo e se alguma resposta é cortada (arquitetura.md).
- **Q-266** Mudar um item de uma refeição da foto em C6 recalcula a confiança pela base (média), mesmo com outros itens
  da foto. **Sugestão:** um SQL novo deixa a confiança baixa enquanto houver item da foto na refeição (dados.md).
- **Q-267** Cada pedido do ensaio da foto leva 10 fotos nos dois modelos (20 chamadas, uma de cada vez), dentro dos 5
  minutos do webhook. **Sugestão:** manter; se a Action passar do tempo, baixar para 5 fotos por pedido
  (arquitetura.md).
- **Q-269** O teto de 200 mensagens à Dani por pessoa por dia (`mensagens_dia`, DEC-188), contra um laço ou um uso
  indevido; a DEC-170 não tinha limite diário. No teto, a conversa diz que a Dani volta amanhã (DEC-192). **Sugestão:**
  manter: ninguém conversa 200 vezes num dia, e o número muda por SQL se o custo real pedir (ia.md).
- **Q-270** O site público (DEC-151, DEC-155) foi feito para ser achado por buscadores e IAs: `index, follow`, o
  `sitemap.xml` pelo Search Console, o JSON-LD e os guias. Com o Toada só para os amigos do Jean (DEC-203), manter
  assim ou tirar a indexação (`noindex` no site e sem sitemap)? **Sugestão:** manter como está: o "Pedir para entrar"
  já filtra quem entra, e os guias servem a quem chega por eles; só o texto da página inicial que fala em crescer
  ("cresce aos poucos") passa a dizer que o Toada é para um grupo pequeno, por convite (site.md).

## Tarefas fora do esqueleto (DEC-031)

Não mudam o fluxo; são coisas a fazer.

A lista do que o Jean faz à mão é a [saas-standards#2](https://github.com/BlushingMoonlight/saas-standards/issues/2)
(ADR 0015): toda tarefa daqui está lá, e aqui fica o detalhe de cada uma.

**Do Jean**
- **Q-060** Testar num iPhone e num iPad de verdade antes de cada entrega.
- **Q-155** Levar os protocolos de `conhecimento/` (Parte 2 da frente) ao CRN e ao CREF para revisão e assinatura, a
  cada mudança e uma vez por ano (DEC-058).
- **Q-153** A revisão da lista de valores críticos dos exames por um médico (patologista clínico ou clínico), junto com
  o CRN e o CREF (DEC-058, DEC-065).
- **Criar o cliente na Polar AccessLink** (`admin.polaraccesslink.com`, com a conta Polar Flow do Toada) antes da
  entrega 3, aceitando o acordo da API (DEC-080, DEC-084).
- **Q-152** Pedir à PAR-Q+ Collaboration a licença para usar a PAR-Q+ brasileira no app (os termos pedem autorização
  por escrito, e pode haver taxa). Com ela, a triagem passa para a PAR-Q+ (DEC-061).

**Tarefas jurídicas do Jean (DEC-036)**
- **Q-006** Revisão geral de proteção de dados e saúde antes do primeiro usuário de verdade (fortemente recomendada pelos 14 anos),
  incluindo o texto da devolução (DEC-034). Vai a um advogado (DEC-110).
- **Q-064** Como aferir a idade além da autodeclaração (ECA Digital e Decreto 12.880/2026). Até lá, a confirmação do responsável só pede o código no e-mail: um adolescente pode convidar outro e-mail dele mesmo, ou de um amigo, e confirmar sozinho (DEC-137). O ECA Digital e a LGPD (art. 14, § 5º) pedem um esforço razoável de verificação: tarefa jurídica do Jean, antes do PR 20.
- **Q-065** O que o responsável pode ver. O Toada já aplica o vínculo de 14 a 17 (DEC-035), mais do que a leitura
  mínima da lei; falta confirmar o limite do que ele vê (a proposta: não vê a conversa nem os registros de comida e
  peso).
- **Q-013** Quem é o encarregado de dados (DPO).
- **Q-016** Quem escreve e revisa as mensagens fixas de segurança e a lista de palavras de risco. Os rascunhos para
  revisar estão em `docs/design/voz.md`, seção 7 (DEC-049). A 7.1 (dor no peito) já foi aprovada (DEC-071).
  Fecha antes do PR 20 da entrega 1, o que abre o app (DEC-134; `docs/fase3/plano.md`, seção 6).
- **Q-018** A vigência da Res. CFN 856/2026 e o PL 2338/2023.
- **Q-249** A IA da Anthropic de 14 a 17 e a transferência aos Estados Unidos (DEC-186). O artigo "Guidelines for
  organizations serving minors" da Anthropic (lido em 09/12/2026) deixa usar a API num produto com menores de 18 se a
  organização tiver salvaguardas: dizer que é uma IA, o system prompt de segurança infantil dela, medidas técnicas, e a
  Anthropic pode auditar. A transferência vai à Anthropic, PBC, nos Estados Unidos, pelo consentimento do art. 33,
  VIII. **Sugestão:** a leitura vale: a Dani diz que é uma IA, as travas de 14 a 17 e as duas autorizações já existem
  (DEC-173), e a Dani fica fechada de 14 a 17 até o system prompt entrar (a chave `ia_14_a_17`, Q-250); a Política 2026-12-v4 e os textos v2 do passo 3b e da
  confirmação bastam para o art. 33, VIII. O Jean confirma antes do PR 20 (politica.md, ia.md).
- **Q-170** Confirmar se o consentimento de conexão do relógio (DEC-086), que cita a Anthropic como destino
  (DEC-186), cumpre o acordo da API da Polar (seção 3.1.1: nada a "fontes externas" sem permissão explícita; lei da Finlândia; a Polar pode
  cortar o acesso a qualquer momento).
- **Q-173** A licença do n8n: guardar os tokens OAuth das pessoas pode exigir a licença Embed. Perguntar a
  `license@n8n.io` antes da entrega 3. A premissa mudou com a DEC-203: o Toada não é vendido e é só para os amigos do
  Jean; a pergunta passa a ser se esse uso, sem venda, ainda pede a Embed.
- **Q-154** Pedir à USP a autorização de uso da TBCA (licença NC-ND, não comercial). Até lá, B12, vitamina D e folato
  ficam sem estimativa (DEC-064). A premissa mudou com a DEC-203: o uso é não comercial, só para os amigos do Jean; a
  pergunta passa a ser se esse uso cabe na licença como está ou se ainda pede a autorização.

**De pesquisa** (trabalho das sessões do Claude, não do Jean)
- **Q-032** Segunda rodada para conferir os números marcados [não confirmado], incluindo o NASEM 2023. Uma rodada foi
  feita em 20/11/2026 (DEC-057); o NASEM 2023 e os coeficientes da Marinha seguem sem abrir. O preço da IA
  não entra: o custo real é medido na prática pela área do administrador (DEC-037).

## Respondidas

| Questão | Decisão |
| --- | --- |
| Q-001 Público | DEC-009 |
| Q-002 Escopo (e Q-025, Q-026, Q-043) | DEC-010 |
| Q-003 Preço | DEC-013 |
| Q-004 Cobrança | DEC-014 |
| Q-005 Profissionais | DEC-011 |
| Q-007 Social | DEC-017 |
| Q-008 Nome da IA | DEC-008 |
| Q-010 Subtítulo de loja | Saiu da lista (DEC-031) |
| Q-012 Idade mínima | DEC-012 |
| Q-014 Gravidez, renal, insulina | DEC-022 |
| Q-015 e Q-066 Sal | DEC-029 |
| Q-017, Q-035 a Q-039, Q-041, Q-042, Q-044, Q-045, Q-062, Q-067 Começo e telas | DEC-027 |
| Q-019 a Q-021, Q-023, Q-024, Q-027 a Q-032 Dados e motor | DEC-029 |
| Q-022 Ciclo menstrual | DEC-021 |
| Q-033 Direção de design | DEC-006 |
| Q-034 Início | DEC-007 |
| Q-040 Calorias da foto | DEC-019 |
| Q-046 a Q-050, Q-052 A IA e os avisos | DEC-028 |
| Q-051 Tom | DEC-020 |
| Q-053 Onde servir o app | DEC-015 |
| Q-054 Hospedagem | DEC-003 (o banco: DEC-093) |
| Q-055 IA | DEC-016 |
| Q-056 a Q-058, Q-059 Técnica | DEC-030 (e DEC-018, avisos de falha) |
| Q-068 Teste sem cartão | DEC-032 |
| Q-069 Conta pausada | DEC-033 |
| Q-070 Devolução | DEC-034 |
| Q-071 Responsável aos 17 | DEC-035 |
| Q-063 e Q-073 Nome da IA | DEC-041 (Dani) |
| Q-080 Emoji | DEC-050 |
| Q-072 Direção visual | DEC-040 |
| Q-074 Gênero da IA | DEC-042 |
| Q-075 Trocar o nome | DEC-043 |
| Q-076 Tema | DEC-044 |
| Q-077 Vermelho | DEC-045 |
| Q-078 Ícones | DEC-046 |
| Q-079 Marca | DEC-047 |
| Q-081 e Q-150 Gestação e lactação | DEC-054 |
| Q-082 Modo profissional | DEC-052 |
| Q-083 Baixa energia | DEC-055 |
| Q-084, Q-085 e Q-148 Suplementos, rim e teto | DEC-056 |
| Q-086, Q-095, Q-128 e Q-151 Conferir os números | DEC-057 |
| Q-087, Q-096 a Q-101 e Q-104 O começo novo | DEC-061 (a PAR-Q+ pede licença: tarefa do Jean) |
| Q-088 e Q-120 O que os profissionais assinam e a revisão médica | DEC-058 |
| Q-089, Q-091 a Q-094 Treino | DEC-059 |
| Q-090 Teste de campo | DEC-060 |
| Q-102, Q-103 e Q-105 a Q-107 Inferir e campos novos | DEC-062 |
| Q-108 a Q-117 Informações novas | DEC-063 |
| Q-118, Q-141 a Q-147 e Q-149 Micronutrientes | DEC-064 |
| Q-119 a Q-127 Exames | DEC-065 |
| Q-130 a Q-140 Medidas corporais | DEC-066 |
| Q-157 a Q-164 As respostas do encaixe | DEC-068 |
| Q-165 O consentimento da primeira foto | DEC-072 |
| Q-166 O botão das Ideias de refeição | DEC-073 |
| Q-167 As calorias do treino | DEC-081 |
| Q-168 Os dados do relógio | DEC-082 |
| Q-169 e Q-172 As entregas da Polar e da Zepp | DEC-084 |
| Q-171 O adolescente conecta o relógio | DEC-083 |
| Q-170 e Q-173 | Tarefas jurídicas (DEC-080) |
| Q-174 Digitar o nome conta como toque | DEC-089 |
| Q-175 Região e plano do Supabase | DEC-095 |
| Q-176 Banco do n8n e Adminer | DEC-096 |
| Q-177 Entrada | DEC-097 |
| Q-178 Por onde o app chega ao banco | DEC-098 |
| Q-179 Backup | DEC-099 |
| Q-181 Dono das tabelas | DEC-101 |
| Q-180 O Supabase como operador | Saiu com o Supabase (DEC-110) |
| Q-061 País da VPS | Respondida pelo Jean em 01/12/2026: a VPS é a mesma do RXSync, na Hostinger, em São Paulo (fato, sem DEC) |
| Q-182 Nome do app | DEC-102 (Toada) |
| Q-184 O e-mail dos códigos sem domínio próprio | DEC-111 (duartecavalheiro.com, pelo Resend) |
| Q-185 O artigo do nome | DEC-105 ("o Toada") |
| Q-009 Domínio | DEC-203 (sem domínio; juntada antes à Q-183, DEC-103) |
| Q-186 A ferramenta do redesenho | DEC-112 (substituída pela DEC-115: o design em HTML) |
| Q-187 As ações rápidas do Hoje | DEC-113 |
| Q-188 A tela acesa no treino | DEC-114 (não) |
| Q-189 Um e-mail novo do "Desfazer" | DEC-141 |
| Q-190 A conversa desligada pelo responsável | DEC-140 |
| Q-191 O responsável retirar os dados de saúde | DEC-140 |
| Q-192 O tempo de uso | DEC-140 |
| Q-193 Encerrar o vínculo | DEC-140 |
| Q-194 Excluir pelo responsável | DEC-140 |
| Q-195 O responsável dar uma permissão depois | DEC-140 |
| Q-196 O limite diário de tempo que passa | DEC-142 |
| Q-197 O e-mail novo do "Desfazer" pedido pelo responsável | DEC-142 |
| Q-198 Quanto tempo o tempo de uso fica guardado | DEC-145 |
| Q-199 O responsável novo e a saúde que o adolescente retirou | DEC-145 |
| Q-200 O aviso da saúde retirada e a data dos 90 dias no "Desfazer" | DEC-145 |
| Q-201 Onde fica o e-mail do administrador | DEC-146 |
| Q-202 A primeira senha do administrador | DEC-146 |
| Q-203 Quem liga de novo o que um responsável anterior retirou | DEC-145 |
| Q-204 O tempo de uso em mais de um aparelho | DEC-145 |
| Q-205 O primeiro acesso do administrador | DEC-148 |
| Q-206 O teto do dia na senha nova do administrador | DEC-149 |
| Q-207 Confirmar o e-mail do pedido de acesso | DEC-153 |
| Q-208 A recusa e o prazo do aceite | DEC-153 |
| Q-209 A idade no pedido de acesso | DEC-153 |
| Q-210 Domínio próprio antes do site | DEC-154 |
| Q-211 Os robôs de treino de IA | DEC-155 |
| Q-212 O prazo de resposta ao pedido | DEC-155 |
| Q-213 A medição de visitas | DEC-155 |
| Q-214 Quem assina os guias | DEC-155 |
| Q-215 O responsável e a pausa | DEC-160 |
| Q-216 A primeira semana de treino | DEC-161 |
| Q-156 A transferência internacional para o provedor de IA | DEC-167 (em parte: DEC-186) |
| Q-222 A regra do provedor de IA para menores | DEC-173 (em parte: DEC-186) |
| Q-223 Como o alerta de segurança sai | DEC-176 |
| Q-217 Os modelos da IA | DEC-165 (substituída pela DEC-186) |
| Q-218 A retenção zero no provedor de IA | DEC-166 (substituída pela DEC-172) |
| Q-219 O responsável e a IA de fora do Brasil | DEC-168 (em parte: DEC-186) |
| Q-220 O "Healthcare Addendum" | DEC-169 (substituída pela DEC-186) |
| Q-221 O limite diário de mensagens e fotos | DEC-170 |
| Q-230 A foto fora do PR 21a | DEC-190 |
| Q-268 As fotos do ensaio da foto no repositório | DEC-193 |
| Q-011 e Q-183 Marca, @ e domínio | DEC-203 |
