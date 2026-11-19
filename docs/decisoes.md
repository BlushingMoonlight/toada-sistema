# Decisões

Toda decisão do projeto, da mais nova para a mais antiga. O próximo número entra **no topo**. Decisão que muda outra
marca a antiga como "substituída por DEC-NNN". PRs e Issues citam o número.

Próximo número livre: **DEC-051**.

## DEC-050 — Sem emoji, nunca

19/11/2026. Responde a Q-080 (resposta do Jean, registrada pelo revisor no PR #28). O Boora não usa emoji: nem nos
textos fixos, nem na fala da Dani, nem nos avisos, **mesmo quando a pessoa usar emoji**. O `verificar_design.mjs`
bloqueia emoji nos textos das telas (`docs/design/voz.md`, seção 2). Decisão do Jean.

## DEC-049 — A voz e os textos do Boora (Fase 2, etapa 3)

19/11/2026. Pedido da etapa 3 do prompt da Fase 2. Vale com o Merge do Jean. `docs/design/voz.md` passa a ser a fonte
dos textos que a pessoa lê:

1. **Duas vozes:** o Boora (a interface, neutra e curta) e a Dani (primeira pessoa, no feminino, DEC-042).
2. **Sem gênero para a pessoa** ("Que bom ter você aqui", nunca "bem-vindo(a)"): o Boora não sabe o gênero de ninguém.
3. **Os nomes definitivos** das seções, das telas e dos botões (voz.md, seção 6). As cinco seções ficam como estavam
   (Hoje, Comida, Treino, Evolução, Você). Mudam: C3 "Confira a refeição", T4 "Treino feito", T5 "Corrida de hoje",
   V3 "Objetivo", V4 "Preferências de comida", V5 "Como você treina", V9 "Apps conectados", R3 "Permissões e limites",
   e o passo 4 do começo, "Qual nome a Dani usa com você?". Nos documentos de fluxo, as telas seguem pelo código.
4. **As mensagens fixas de segurança** ficam como **rascunho para o Jean revisar** (voz.md, seção 7; tarefa Q-016).

## DEC-048 — Duas regras do sistema de design vindas da revisão do #25

19/11/2026. Notas do revisor, levadas à etapa 2 (`docs/design/sistema.md`):

1. **Uma ação principal por tela também no visual.** Só a ação principal da tela (a da `arvore.md`) usa o botão cheio
   na cor de destaque. "Aplicar" de uma proposta usa o botão suave, e "Agora não" o botão de texto. O
   `verificar_design.mjs` bloqueia mais de um botão principal visível por tela.
2. **O dia da semana é gerado a partir da data**, nunca escrito à mão (19/11/2026 é uma quinta-feira; as direções
   tinham "Terça").

## DEC-047 — A marca Boora é criada agora, com o sistema de design

19/11/2026. Responde a Q-079. Não existia marca. O logo, as cores e a fonte da marca são criados na Fase 2, junto com o
sistema de design, na direção A (`docs/design/marca.md`). Decisão do Jean.

## DEC-046 — Ícones Phosphor

19/11/2026. Responde a Q-078. Os ícones do Boora são os do **Phosphor** (licença MIT). Decisão do Jean.

## DEC-045 — Vermelho só para erro e sinal de risco

19/11/2026. Responde a Q-077. O vermelho aparece **só** em erro e em sinal de risco (alerta de segurança), nunca em
comida, peso ou treino. Meta não cumprida não é erro. Decisão do Jean.

## DEC-044 — O tema segue o aparelho; a pessoa pode fixar um

19/11/2026. Responde a Q-076. O Boora abre no tema do aparelho (claro ou escuro). A pessoa pode fixar "Claro" ou
"Escuro" em Você › Aparência, uma tela nova (V14 em `docs/fluxo/arvore.md`, o dado `tema` em `dados.md` e o item 10.09
de `funcionalidades.md`). Decisão do Jean.

## DEC-043 — A pessoa não troca o nome da IA

19/11/2026. Responde a Q-075. O nome é sempre Dani. Decisão do Jean.

## DEC-042 — A Dani é feminina

19/11/2026. Responde a Q-074. Nos textos, "a Dani" (`docs/design/voz.md`, na etapa 3). Decisão do Jean.

## DEC-041 — A IA se chama Dani

19/11/2026. Responde a Q-073 e completa a DEC-008. Nos documentos de fluxo, "o personal" virou "a Dani"; "Personal"
fica só em nomes internos (a área dos workflows 20 a 29 e a coluna "Usa" de `dados.md`). Antes de usar o nome em
público, a busca de "Dani" no INPI (classes 9, 41 e 44) é **tarefa jurídica do Jean**. Decisão do Jean.

## DEC-040 — Direção visual A, "Painel calmo"

19/11/2026. Responde a Q-072. O visual do Boora segue a direção **A · Painel calmo** (`docs/design/direcoes.md`):
neutro e claro, destaque azul, Plus Jakarta Sans nos títulos e Inter no texto e nos números. As direções B e C ficam
só como registro. Decisão do Jean.

## DEC-039 — As regras da Fase 2 e os links de Merge no fim de toda entrega

19/11/2026. Pedido do Jean, ao abrir a Fase 2. As regras ficam no `CLAUDE.md` (seção "Fase 2: design"):

- **o fluxo manda:** as telas, as ações principais, a ordem das informações e os toques são os de `docs/fluxo/`; o
  design decide como mostrar, nunca o quê. Se o design precisar mudar o fluxo, a mudança entra primeiro em
  `docs/fluxo/`, com DEC nova, no mesmo par de PRs;
- **sem servidor na Fase 2:** as telas são HTML estático com dados de exemplo inventados; o Dokploy entra na Fase 3;
- **os tokens são a única fonte** de cor, tamanho, espaço, raio, sombra e tempo de animação;
- **capturas** em 390 e 820 px, em claro e escuro, em `docs/design/capturas/`, linkadas no PR;
- **toda entrega termina com os links de Merge em ordem**, dizendo qual repositório entra primeiro quando houver par.

## DEC-038 — Domínio

19/11/2026. Decisão do Jean. O domínio é o `boora.com.br`, se estiver livre; senão, o `boora.app` ou parecido. A
escolha e o registro são do Jean (tarefa Q-009), e o desenho não depende dela.

## DEC-037 — O custo da IA é medido na prática

19/11/2026. Decisão do Jean. A faixa de custo de IA de `docs/pesquisa/tecnico.md` (seção 8) fica como está. O custo real
vai ser medido na prática, pela área do administrador (`docs/fluxo/administrador.md`, "Custo de IA"), com os tokens
que a OpenAI devolve em cada chamada. Sai das tarefas "conferir o preço no painel da OpenAI".

## DEC-036 — O Jean cuida da parte jurídica

19/11/2026. O Jean é formado em Direito e cuida da parte jurídica. Onde os documentos diziam "advogado" ou "levar ao
advogado", agora é **"tarefa jurídica do Jean"**. As decisões antigas que citam o advogado (DEC-012, DEC-016, DEC-031,
DEC-034) passam a ler assim, sem reescrever o histórico. Decisão do Jean.

## DEC-035 — Aos 17, o responsável tem a mesma área de 14 a 16: o vínculo vale de 14 a 17

19/11/2026. Responde a Q-071, **diferente da proposta** (que era o responsável só como quem paga). O vínculo com o
responsável vale **de 14 a 17 anos**: aos 17, o responsável tem a mesma área de 14 a 16 (vê e muda as configurações,
os consentimentos, os avisos e o tempo de uso, e pode excluir a conta) e paga a assinatura (DEC-024). Até o
responsável confirmar, aos 17 valem as mesmas travas de 14 a 16: a conversa com a IA, as fotos e os avisos ficam
fechados, e os dados não sobem ao servidor. Muda a DEC-012 na parte do vínculo ("contas de até 16 anos"), que passa a
ser de 14 a 17. Decisão do Jean.

## DEC-034 — Devolução só nos 7 dias de arrependimento

19/11/2026. Responde a Q-070. O valor pago é devolvido por inteiro se a pessoa desistir **dentro dos 7 dias** da
primeira cobrança (CDC, art. 49). Depois disso, o plano anual vale até o fim do ano pago, **sem devolução
proporcional**. Confirmar o texto com o advogado (tarefa Q-006). Decisão do Jean.

## DEC-033 — Conta pausada guarda os dados por 90 dias

19/11/2026. Responde a Q-069. Quem não paga depois do teste, ou cancela, fica com a conta **pausada**: vê tudo, baixa
e apaga os dados, mas não registra nada nem conversa com a IA. Os dados ficam **90 dias** e depois são apagados, com
um e-mail **30 dias** e outro **7 dias** antes. Decisão do Jean.

## DEC-032 — Teste sem cartão

19/11/2026. Responde a Q-068. O teste de 7 dias começa **sem cartão**; a pessoa escolhe o plano e paga no fim do
teste. Decisão do Jean.

## DEC-031 — O que não é decisão de produto vira tarefa, fora do esqueleto

19/11/2026. Proposta do revisor, aceita pelo Jean. As questões que não mudam o fluxo saem da lista de questões e
viram tarefas em `docs/questoes-abertas.md` ("Tarefas fora do esqueleto"):

- **do Jean:** Q-061 (país da VPS, no painel da Hostinger), Q-009 (ver no registro.br se o `boora.com.br` está livre) e
  Q-060 (testar em iPhone e iPad);
- **para o advogado:** Q-006, Q-064, Q-065, Q-013 (encarregado de dados), Q-016 (quem revisa as mensagens de
  segurança), Q-018 e Q-011 (INPI);
- **de pesquisa:** Q-063 (nome da IA), Q-032 (conferir os números, incluindo o NASEM 2023) e a pesquisa visual da Fase 2.

A Q-010 (subtítulo de loja) sai da lista: o Boora é um site.

## DEC-030 — Técnica: Strava, bases de alimentos, exclusão e faixas dos workflows

19/11/2026. Propostas do revisor, aceitas pelo Jean.

- **Q-056:** Strava na entrega 5, mostrando os dados só ao próprio atleta e sem treinar IA com eles.
- **Q-057:** Tabela TACO e Open Food Facts, com uma base própria dos produtos lidos pela foto da tabela nutricional. Sem
  enviar ao Open Food Facts por enquanto.
- **Q-058:** a exclusão da conta espera **7 dias**, para dar tempo de desfazer, e depois apaga.
- **Q-059:** as faixas dos workflows de `docs/fluxo/arquitetura.md` passam a valer, com mais uma, **70–79, para a
  assinatura e o administrador**. Os avisos de falha ficam só na área do administrador (DEC-018).

## DEC-029 — Dados e motor

19/11/2026. Propostas do revisor, aceitas pelo Jean.

- **Q-015 e Q-066:** a sugestão de sal só existe nas condições de `docs/fluxo/motor.md`. De 14 a 17 anos, nunca: só água.
- **Q-019:** a foto do prato é apagada depois da estimativa.
- **Q-020:** foto do corpo só para 18 anos ou mais, por iniciativa da pessoa.
- **Q-021:** o biotipo serve só para o tom da IA, fora das contas.
- **Q-023:** "sexo usado nos cálculos", com "prefiro não dizer".
- **Q-024:** a % de gordura é opcional, de exame ou pela fórmula da Marinha. Estimativa de gordura por foto, não.
- **Q-027:** volta para a meta do dia **50%** das calorias estimadas do treino.
- **Q-028:** fatores de rotina de **1,2 a 1,4**, corrigidos pelo ajuste da semana.
- **Q-029:** o ajuste pelo peso começa depois de **3 semanas**, com no máximo **150 kcal por semana**.
- **Q-030:** o piso de calorias é o **maior** entre 1.200 kcal (feminino) ou 1.500 kcal (masculino) e o gasto em
  repouso estimado.
- **Q-031:** a IA só reconhece os itens da foto; a base de alimentos calcula os números.
- **Q-032:** sim, segunda rodada de pesquisa para conferir os números, incluindo o NASEM 2023 (vira tarefa, DEC-031).

## DEC-028 — A IA e os avisos

19/11/2026. Propostas do revisor, aceitas pelo Jean.

- **Q-046:** a IA faz sozinha só os ajustes pequenos do dia; o resto vira proposta com "Aplicar".
- **Q-047:** a IA registra o que a pessoa conta na conversa, com "Desfazer".
- **Q-048:** até **2 avisos por dia para adultos e 1 de 14 a 17**, com silêncio à noite. O "bom dia" vem desligado.
- **Q-049:** quem some recebe mensagem em 2 e em 5 dias, e silêncio depois de 7.
- **Q-050:** e-mail para quem some, se a pessoa permitiu. Sem WhatsApp.
- **Q-052:** o resumo da semana sai no domingo às 19h.

## DEC-027 — Começo e telas

19/11/2026. Propostas do revisor, aceitas pelo Jean.

- **Q-017:** a triagem no começo fica como está.
- **Q-035:** a conta no fim do começo, pelo código por e-mail. Entrar com Apple ou Google fica desenhado e vai para a
  entrega 5.
- **Q-036:** peso obrigatório, com "não sei agora". Sem peso, a IA pergunta no dia seguinte e as metas esperam.
- **Q-037 e Q-038:** o calendário "aos poucos" e a ação principal que muda com o momento ficam como estão.
- **Q-039:** a foto passa por "conferir e Salvar". A pergunta do óleo só aparece quando a IA suspeita de fritura ou
  molho.
- **Q-041:** o padrão é a tendência do peso; o peso do dia aparece em segundo plano.
- **Q-042:** só constância semanal, sem contar dias seguidos.
- **Q-044:** sem GPS. A corrida é registrada depois ou importada.
- **Q-045:** as seções ficam Hoje, Comida, Treino, Evolução e Você (nomes de trabalho).
- **Q-062:** a primeira semana é um modelo pronto, calculado no aparelho. Nada sai do aparelho antes da conta.
- **Q-067:** a ordem das entregas fica como está, com a **assinatura e a área do administrador na entrega 1**.

## DEC-026 — `docs/fluxo/funcionalidades.md`, a lista única

19/11/2026. Pedido do Jean (registrado pelo revisor). `docs/fluxo/funcionalidades.md` é a lista única de tudo o que o
Boora faz, com a entrega de cada item, no jeito do catálogo da RXSync. Todo PR que acrescenta, tira ou muda uma
funcionalidade atualiza a lista no mesmo PR.

## DEC-025 — Área do administrador

19/11/2026. Pedido do Jean (registrado pelo revisor). Uma área só do Jean, no jeito da Central da RXSync: pessoas e
assinaturas, custo de IA por pessoa e no total, falhas dos workflows (o único lugar dos avisos de falha, DEC-018),
alertas de segurança em número (sem conteúdo de saúde) e os textos fixos de segurança com versão. Desenho em
`docs/fluxo/administrador.md`. Entra na entrega 1 (DEC-027).

## DEC-024 — Assinatura no esqueleto; de 14 a 17, quem paga é o responsável

19/11/2026. Pedido do Jean (registrado pelo revisor). O esqueleto ganha a assinatura: o teste de 7 dias, os planos
mensal e anual pelo Asaas, o que acontece no fim do teste, no atraso e no cancelamento, e onde a pessoa vê e muda a
assinatura (em Você). **De 14 a 17 anos, quem paga é o responsável** (contrato com menor), pela área do responsável
da DEC-012. Desenho em `docs/fluxo/assinatura.md`. Entra na entrega 1 (DEC-027).

## DEC-023 — Sem página de venda

19/11/2026. Decisão do Jean. O site abre direto no começo do app (`docs/fluxo/entrada.md`). Não há página de venda.

## DEC-022 — Gravidez, doença renal e insulina: aceita, com funções limitadas

19/11/2026. Responde a Q-014. O Boora aceita essas pessoas, com funções limitadas: sem déficit, sem sal, sem proteína
alta e sempre indicando o médico (`docs/fluxo/motor.md` e `docs/fluxo/ia.md`, seção 7). Decisão do Jean.

## DEC-021 — Ciclo menstrual: opcional, para todas

19/11/2026. Responde a Q-022. O registro do ciclo menstrual existe, é opcional e vale para todas, inclusive de 14 a 17
anos. De 14 a 17, serve só para explicar disposição e oscilação, e nunca é ligado a meta de peso (nota do revisor).
Decisão do Jean.

## DEC-020 — Tom: parceiro, ajustável, e a IA se adapta com o tempo

19/11/2026. Responde a Q-051. O tom padrão é **parceiro**. A pessoa pode ajustar, e a IA se adapta a ela com o tempo,
sem forçar. Junto com a DEC-009 (ajuste pela experiência). Decisão do Jean.

## DEC-019 — Calorias da foto: número com "aprox.", e a faixa ao tocar

19/11/2026. Responde a Q-040. As calorias estimadas pela foto aparecem como número aproximado ("~650 kcal"). A faixa
("entre 550 e 750") aparece ao tocar no número. Decisão do Jean.

## DEC-018 — Avisos de falha só na área do administrador

19/11/2026. Responde a parte de avisos da Q-059. As falhas dos workflows aparecem **só** na área do administrador
(DEC-025): sem Telegram e sem e-mail. Decisão do Jean.

## DEC-017 — Sem recurso social

19/11/2026. Responde a Q-007. O Boora não tem recurso social (treinar junto, encontros, ranking). Isso também afasta o
Boora do app "Boora: amizades pra rolês" (`docs/pesquisa/marca.md`). Decisão do Jean.

## DEC-016 — IA pela OpenAI, como na RXSync

19/11/2026. Responde a Q-055. A IA do Boora (conversa, foto do prato, resumo da semana e avisos) usa a **OpenAI**,
como a RXSync. A escolha de modelo, a conta de custo e o teste com 50 fotos de comida brasileira entre dois modelos dela
estão em `docs/pesquisa/tecnico.md` (seções 6 e 8). A OpenAI fica fora do Brasil: é transferência internacional, e
falta conferir com ela as cláusulas-padrão da ANPD (tarefa do advogado, DEC-031). Substitui a recomendação anterior da
pesquisa (Claude). Decisão do Jean.

## DEC-015 — O app fica no GitHub Pages

19/11/2026. Responde a Q-053 e confirma a DEC-003. O app continua servido pelo **GitHub Pages**. O risco da regra de
uso comercial do Pages fica registrado em `docs/pesquisa/tecnico.md` (seção 1), com o caminho de saída (o Dokploy) se um
dia for preciso. Decisão do Jean.

## DEC-014 — Cobrança pelo Asaas

19/11/2026. Responde a Q-004. A cobrança é pelo **Asaas**, como na RXSync: Pix e cartão recorrente. O desenho está em
`docs/fluxo/assinatura.md`. Decisão do Jean.

## DEC-013 — Assinatura com teste de 7 dias: R$ 19,90 por mês ou R$ 149,90 por ano

19/11/2026. Responde a Q-003. O Boora é por assinatura, com **teste grátis de 7 dias** e tudo liberado no teste.
Planos: **R$ 19,90 por mês** ou **R$ 149,90 por ano**. Decisão do Jean.

## DEC-012 — Idade mínima: 14 anos, com regras próprias de 14 a 17

19/11/2026. Responde a Q-012. O Boora aceita pessoas a partir de **14 anos**. Abaixo de 14, o app não segue e não
guarda nada. De **14 a 17 anos**, a conta fica no **modo adolescente**:

- sem meta de perda de peso e sem déficit calórico; sem peso-alvo; sem fotos do corpo; sem ranking nem comparação;
- as metas de energia usam equações próprias para adolescentes, não as de adultos (ver `docs/fluxo/motor.md`);
- tom e avisos adequados à idade: menos avisos, silêncio à noite mais longo, nada sobre corpo ou peso nas mensagens;
- **ECA Digital** (Lei 15.211/2025 e Decreto 12.880/2026): a configuração padrão é a mais protetiva; há ferramentas
  de supervisão para o responsável; nada de perfilamento para publicidade; contas de até 16 anos ficam vinculadas a
  um responsável legal (**mudado pela DEC-035: o vínculo vale de 14 a 17**);
- a idade não fica só na autodeclaração: o método de aferição está em aberto (Q-064).

O detalhe está em `docs/pesquisa/regulacao.md` (seção 5) e nos documentos de `docs/fluxo/`. O revisor recomenda
fortemente levar este ponto ao advogado (Q-006). Decisão do Jean.

## DEC-011 — Profissionais responsáveis: sim, mas o desenho não depende deles

19/11/2026. Responde a Q-005. O Boora vai ter profissionais (nutricionista e profissional de educação física), mas o
desenho não depende deles: a IA faz tudo. Os **limites de segurança e as mensagens de segurança continuam como regra e
texto fixos, conferidos pelo servidor** (`docs/fluxo/motor.md` e `docs/fluxo/ia.md`, seção 7); a IA opera dentro deles
e não os substitui. Decisão do Jean, com a nota do revisor.

## DEC-010 — Escopo: tudo no esqueleto, com a ordem de implementação

19/11/2026. Responde a Q-002. **Tudo** entra no esqueleto completo agora: musculação, corrida e caminhada, bike,
comida por foto, código de barras, texto e voz, água e sal, evolução, avisos e integrações. O fluxo inteiro fica fechado
antes da implementação, sem adaptação depois: nos documentos de fluxo não existe "fica para depois". A implementação vem
por PRs, na ordem marcada em `docs/fluxo/arvore.md` ("Ordem de implementação"); o que não for na primeira entrega fica
desenhado do mesmo jeito. Responde também a Q-025, a Q-026 e a Q-043 (o que entra "no lançamento"): tudo está desenhado,
e a ordem proposta está na árvore. Decisão do Jean.

## DEC-009 — Público: todos, desde o lançamento

19/11/2026. Responde a Q-001. O Boora é para iniciantes, para quem está voltando e para quem já treina, desde o
lançamento. O tom e o nível de detalhe se ajustam pela `experiencia` (ver `docs/fluxo/ia.md`). Decisão do Jean.

## DEC-008 — A IA tem um nome próprio

19/11/2026. Responde a Q-008. A IA do Boora tem um **nome próprio**, ainda a escolher (Q-063; pode virar uma pesquisa
curta de nomes). No que a pessoa lê, ela nunca é apresentada como "personal trainer" nem "treinador"
(`docs/pesquisa/regulacao.md`, seção 8). Nos documentos, "personal" continua como nome de trabalho. Decisão do Jean.

## DEC-007 — O app abre no Hoje; a conversa fica a 1 toque

19/11/2026. Responde a Q-034. A primeira tela é o **Hoje**. A conversa com a IA fica a 1 toque de qualquer tela e não é
uma seção (`docs/fluxo/arvore.md`). Decisão do Jean.

## DEC-006 — Direção de design: Painel do dia, com o tom do Treinador silencioso

19/11/2026. Responde a Q-033. A direção da Fase 2 é o **Painel do dia** (`docs/pesquisa/design.md`, seção 8) com o tom
do **Treinador silencioso**: o Início é o Hoje, a IA aparece em propostas confirmáveis, a conversa fica a 1 toque,
poucos avisos e nenhuma culpa. Decisão do Jean.

## DEC-005 — Ligação do n8n com o GitHub, igual à da RXSync

19/11/2026. Os workflows do n8n e o banco ficam guardados e são publicados por este repositório, do mesmo jeito
que no `rxsync-sistema` (referência: `.github/workflows/backup.yml`, `publicar.yml` e `scripts/backup_n8n.mjs` de
lá). São três peças:

1. **Action "Cópia diária do n8n"**: todo dia, e quando o Claude pede uma cópia nova antes de editar um workflow,
   lê todos os workflows pela API do n8n e grava um arquivo por workflow em `n8n/` (`id`, `name`, `active`, `nodes`,
   `connections`, `settings`), num commit `[backup]` na `main`. Se o n8n devolver a lista vazia, para sem apagar nada.
   Antes de copiar, confere se a última publicação ficou verde, para não gravar uma versão velha por cima de um PR.
2. **Action "Publicar no banco e no n8n"**: no Merge que muda `n8n/` ou `sql/`, confere os arquivos, publica
   primeiro o workflow que aplica os SQL (se mudou), aplica os `sql/` novos em ordem e publica os outros workflows
   alterados. Só lê o repositório.
3. **Workflow "00 - Sistema - Aplicar SQL (GitHub)"** no n8n: recebe cada SQL da Action, confere o token de
   publicação e a prova do GitHub (OIDC) de que o pedido vem da Action rodando na `main`, aplica o arquivo numa
   transação e anota no banco o que já rodou (um arquivo aplicado não roda de novo).

Segredos no GitHub: `N8N_URL`, `N8N_API_KEY` e `DEPLOY_TOKEN`. É implantada junto com o n8n, antes do primeiro
workflow de verdade. O workflow 00 fica com o número 00, e o porteiro passa para o 03 (ver `docs/fluxo/arquitetura.md`).
Pedido do Jean.

## DEC-004 — Fluxo e design são trabalhos separados

19/11/2026. O esqueleto (informações, telas, ações, fluxos e de onde cada dado vem e para onde vai) é escrito sem
nenhum visual. A pesquisa anda em paralelo. Juntar os dois (layout, UI, UX e UX writing) é a Fase 2, que só começa
quando o Jean aprovar a Fase 1. Na Fase 1 não se escreve código do app. Pedido do Jean.

## DEC-003 — Arquitetura inicial

19/11/2026. O app é um site (HTML, JS e CSS) usado no celular e no iPad e instalado na Tela de Início; o repositório
dele é o `boora`. O servidor é o n8n (webhooks) e o banco é Postgres.

**Infraestrutura:** a VPS do Jean na Hostinger, com o **Dokploy**. Lá fica um projeto novo do Boora com o n8n, o
Postgres e o Adminer. O proxy com HTTPS é o Traefik do próprio Dokploy. O Adminer fica desligado quando não está em
uso. Falta conferir em que país está a VPS, por causa da LGPD (Q-061).

**Onde o app é servido:** no GitHub Pages (confirmado pela DEC-015). A pesquisa recomendava servir pelo Dokploy,
na mesma VPS, a partir do próprio repositório `boora` (ver `docs/pesquisa/tecnico.md`).

O detalhe e os riscos estão em `docs/pesquisa/tecnico.md` e o rascunho em `docs/fluxo/arquitetura.md`. Pedido do Jean.

## DEC-002 — Dois repositórios

19/11/2026. `BlushingMoonlight/boora-sistema` (privado): documentos, n8n, SQL e scripts; é o único com Issues.
`BlushingMoonlight/boora` (público, GitHub Pages): o site e o app; nada interno, nenhuma senha, token ou dado de
usuário. Pedido do Jean.

## DEC-001 — O nome é Boora

19/11/2026. O nome do app é Boora. A conferência de domínios, marcas e nomes parecidos está em
`docs/pesquisa/marca.md`. Decisão do Jean.
