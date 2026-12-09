# Entrada: o começo do app

Escrito em 19/11/2026. Atualizado em 20/11/2026 (frente profissional). Sem visual (ver [LEIA-ME.md](LEIA-ME.md)). Os
nomes dos dados vêm de [dados.md](dados.md).

## A ideia

O começo pede **só o mínimo para a Dani montar a primeira semana**, em uns 2 minutos. Tudo o mais é perguntado
**aos poucos**, nos dias seguintes, quando a pergunta faz sentido (antes de montar o primeiro treino, antes da primeira
sugestão de comida, antes da primeira dica de sal), ou é **inferido dos registros e confirmado** com a pessoa
(DEC-062). É assim que o Toada fica completo e simples ao mesmo tempo: o app sabe muito, mas a pessoa nunca preenche
um formulário longo.

Três regras:

1. **Valor antes do cadastro.** A pessoa vê a primeira semana proposta antes de criar a conta. A conta é pedida para
   guardar o que já foi feito.
2. **Segurança antes dos números.** Idade, consentimento, triagem e, para quem quer perder gordura, o passo "Antes do
   déficit" vêm antes de qualquer meta (DEC-061). Se algo pede cuidado, a Dani não mostra os números que não cabem
   até a pessoa ter a liberação de um profissional (ver [regulacao.md](../pesquisa/regulacao.md)).
3. **Toda pergunta tem saída.** "Agora não" (pergunta de novo depois) ou "Prefiro não dizer" (não pergunta mais),
   exceto as obrigatórias do começo.

## O começo, passo a passo (DEC-061)

Cada passo é uma tela com uma pergunta e uma ação principal ("Continuar"). Quando a resposta é uma escolha única,
escolher já avança (não precisa de "Continuar"). O número antigo do passo está entre parênteses; os passos 8 e 13 são
novos e só aparecem em certos casos.

| # | O que a pessoa vê | O que ela faz | Dado | Toques |
| --- | --- | --- | --- | --- |
| 1 (1) | O que é o Toada, em uma frase, e que leva uns 2 minutos. **Pelo e-mail de aceite** (DEC-150, [acesso.md](acesso.md)), a ação principal é "Começar". **Sem o link do aceite** (quem abre o app direto), a ação principal é "Pedir para entrar" (abre o pedido no site de apresentação, DEC-151), com "Já fui aceito" (segue como "Começar") e "Já tenho conta" | "Começar" | — | 1 |
| 2 (2) | Data de nascimento. **Menos de 14 anos:** o Toada é a partir de 14, e o app não segue (não guarda nada). **De 14 a 17:** segue no modo adolescente (DEC-012; ver abaixo) | Escreve a data, "Continuar" | `data_nascimento`, `faixa_etaria` | 2 |
| 3 (3) | O consentimento essencial, em poucas linhas: o Toada usa dados de saúde (corpo, comida, treino) para calcular metas e para a IA conversar; quem recebe os dados (o servidor do Toada e o provedor de IA, a Anthropic, fora do Brasil; DEC-186); a pessoa vê, corrige e apaga tudo; o texto completo a um toque. Uma caixa, **desmarcada**, para essa finalidade só | Marca a caixa, "Continuar" | `consentimentos` (saúde) | 2 |
| 3b (novo, DEC-167) | **A IA fora do Brasil**, numa tela só para isso (LGPD, art. 33, VIII): a Dani é uma IA da Anthropic (o Claude), nos Estados Unidos (DEC-186); o que vai para lá (as mensagens à Dani e os dados de saúde que ela usa para responder; nunca a foto do corpo, o nome, o e-mail nem a data de nascimento); o que fica fechado sem a autorização (a conversa, a foto do prato, a leitura de exames e de bioimpedância); que dá para autorizar ou retirar depois, em Você › Privacidade e dados. Uma caixa, **desmarcada**. No número do passo, conta junto com o passo 3 | Marca a caixa, "Continuar"; ou "Agora não" | `consentimentos` (IA fora do Brasil) | 2 (1 com "Agora não") |
| 4 (4) | Como quer ser chamado. O nome fica aqui (DEC-061, Q-104): custa pouco e faz a Dani soar pessoal desde a proposta | Escreve, "Continuar" | `nome` | 2 |
| 5 (5) | O que quer agora: ser mais saudável, perder gordura (só para 18 ou mais), ganhar massa, melhorar na corrida ou na bike, manter | Escolhe um | `objetivo` | 1 |
| 6 (6) | O que faz ou quer fazer: musculação, corrida, caminhada, bike (mais de um) | Marca, "Continuar" | `modalidades` | 1 por modalidade marcada, +1 ("Continuar") |
| 7 (7, muda) | **Experiência por modalidade** (DEC-061, Q-100), na mesma tela: para cada modalidade marcada no passo 6, uma escolha (começando, voltando depois de um tempo, já treino). Para corrida e para bike, junto, o **maior treino recente** (Q-099 e Q-101), por faixa: corrida: nenhum; até 3 km ou 15 min; 3 a 5 km; 5 a 10 km; 10 a 21 km; mais de 21 km. Bike, em tempo: nenhum; até 30 min; 30 min a 1 h; 1 a 2 h; 2 a 3 h; mais de 3 h. **Escolher tudo avança** | Uma escolha por modalidade e uma faixa por corrida ou bike | `experiencia` (por modalidade), `maior_treino_recente` | 1 por modalidade marcada, +1 com corrida, +1 com bike |
| 8 (novo) | **Onde treina** (DEC-061, Q-098), **só para quem marcou musculação**: academia completa, academia pequena, em casa, ao ar livre | Escolhe um | `local_treino` | 1 (0 sem musculação) |
| 9 (8) | Quantos dias por semana dá para treinar (de 1 a 7) | Escolhe um | `dias_treino` | 1 |
| 10 (9) | O corpo: sexo usado nos cálculos (com "prefiro não dizer"), altura, peso (com "não sei agora": as metas esperam, e a IA pergunta o peso no dia seguinte, DEC-027) | Escolhe, escreve dois números, "Continuar" | `sexo_calculo`, `altura`, `peso` | 4 |
| 11 (10) | Fora do treino, o dia é: mais sentado, mais em pé, trabalho braçal | Escolhe um | `rotina_trabalho` | 1 |
| 12 (11, muda) | **Triagem:** a lista própria do Toada (DEC-061; ver "A triagem própria" abaixo). Se `sexo_calculo` for feminino ou "prefiro não dizer", também: grávida, amamentando ou no pós-parto | "Nenhuma destas" ou marca as que valem e "Continuar" | `triagem_seguranca`, `gestacao` | 1 (nenhuma) ou 3 |
| 13 (novo) | **Antes do déficit** (DEC-061, Q-096 e Q-097), **só para quem escolheu "perder gordura"** no passo 5: três perguntas sim ou não, cada uma com "Prefiro não dizer" (ver "Antes do déficit" abaixo) | "Nenhuma destas" ou responde as três e "Continuar" | `condicoes_saude`, `medicamentos_relevantes`, `historico_ta` | 1 (nenhuma) ou 4 (0 sem "perder gordura") |
| 14 (12) | A proposta inicial, **calculada no próprio aparelho**: quanto a pessoa gasta por dia (estimado, e de onde veio), as metas do dia (calorias, proteína, água), a primeira semana de treino (um modelo pronto, escolhido pelas modalidades, pela experiência em cada uma, pelo maior treino recente, pelo local e pelos dias, sem IA) e o que a Dani vai perguntar nos próximos dias | "Gostei, vamos" (ou "Mudar um número": mostra as respostas que mudam os números, para corrigir; DEC-133) | metas e plano inicial (ver [motor.md](motor.md)) | 1 |
| 15 (13) | Para guardar: o e-mail (ou, na entrega 5, "Entrar com Apple" ou "Entrar com Google", que trocam os passos 15 e 16 por 1 toque, DEC-027) | Escreve, "Mandar código". **Só um e-mail com o pedido aceito recebe o código** (DEC-150); o sem aceite vê "Este e-mail ainda não tem acesso ao Toada. Peça para entrar pelo site.", com "Pedir para entrar" | `email` | 2 |
| 16 (14) | O código de 6 dígitos que chegou no e-mail. A conta é criada, tudo liberado (o Toada é gratuito, DEC-150; de 14 a 17 anos, o uso começa quando o responsável confirma) | Escreve (avança sozinho no 6º dígito) | sessão | 1 |
| 17 (15) | Só de 14 a 17 anos (DEC-035): o e-mail do responsável legal, com o motivo (a lei pede o vínculo) | Escreve, "Mandar convite" | `responsavel` | 2 |
| 18 (16) | Início, já com o dia de hoje (de 14 a 17, no modo "aguardando o responsável"; ver abaixo) | — | — | 0 |

Até o Hoje existir (PR 20), o passo 18 é a tela "Sua conta foi criada": a conta existe, o Hoje ainda está sendo
feito, de 14 a 17 falta o responsável (quando falta), e Você fica a 1 toque, pela ação principal (DEC-164).

A ordem, com os passos que só aparecem em certos casos:

```mermaid
flowchart TD
    P1[1 Abertura] --> P2[2 Nascimento]
    P2 -->|menos de 14| FIM[O app não segue]
    P2 --> P3[3 Consentimento] --> P3b[3b A IA fora do Brasil] --> P4[4 Nome] --> P5[5 Objetivo] --> P6[6 Modalidades]
    P6 --> P7[7 Experiência por modalidade e maior treino recente]
    P7 -->|marcou musculação| P8[8 Onde treina]
    P7 -->|sem musculação| P9
    P8 --> P9[9 Dias por semana] --> P10[10 Corpo] --> P11[11 Rotina] --> P12[12 Triagem]
    P12 -->|perder gordura| P13[13 Antes do déficit]
    P12 -->|outro objetivo| P14
    P13 --> P14[14 A proposta] --> P15[15 E-mail] --> P16[16 Código]
    P16 -->|14 a 17| P17[17 Responsável] --> P18[18 Início]
    P16 -->|18 ou mais| P18
```

O e-mail fica no fim porque pedir antes faria a pessoa sair do app para buscar o código antes de ver qualquer valor.

**Nada sai do aparelho antes da conta.** As metas do passo 14 são fórmulas fixas ([motor.md](motor.md)), e a triagem e
o passo "Antes do déficit" são regras fixas; tudo roda no próprio aparelho. A primeira semana de treino é um modelo
pronto, sem IA. Só depois do passo 16 as respostas vão para o servidor (de 14 a 17 anos, só depois que o responsável
confirmar); aí a IA ajusta a primeira semana ao que a pessoa disse, e o que mudar chega como `proposta`. Se a pessoa
fechar o app antes do passo 16, nada foi enviado.

**O passo 3b (DEC-167)** fica logo depois do 3 porque, depois do passo 16, a IA já ajusta a primeira semana: sem a
autorização, esse ajuste não acontece e a semana fica no modelo pronto. "Agora não" segue o começo sem a Dani; metas,
treino e registros funcionam igual. A caixa fica gravada no aparelho com as outras respostas e sobe com a conta (de 14
a 17, a Dani só abre com as duas: a do adolescente e a do responsável, na confirmação do vínculo).

**Os outros consentimentos são pedidos antes do uso**, cada um com a sua caixa desmarcada (ver a tabela "Antes do uso"):
mandar fotos à IA, receber avisos, conectar um relógio. Recusar um deles não impede o resto do app.

### Toques antes e depois (DEC-061)

| Caminho | Antes | Depois | O que muda |
| --- | --- | --- | --- |
| **Caminho mais curto** (18 ou mais, só musculação, sem "perder gordura", triagem "nenhuma") | 22 | **23** | +1 onde treina |
| Só caminhada (18 ou mais, sem "perder gordura") | 22 | 22 | Nada: caminhada não tem maior treino recente nem onde treina |
| **A Ana** (32 anos, perder gordura, musculação e corrida; [jornadas.md](jornadas.md)) | 23 | **27** | +1 a segunda modalidade na experiência, +1 a maior corrida recente, +1 onde treina, +1 antes do déficit ("Nenhuma destas") |
| **14 a 17**, só musculação | 24 | **25** | +1 onde treina (o passo 13 não existe nessa faixa) |
| **14 a 17**, o Lucas (15, ganhar massa, musculação e corrida) | 25 | **28** | +1 a segunda modalidade, +1 a maior corrida recente, +1 onde treina |

**O passo 3b (DEC-167, 06/12/2026)** soma 2 toques a todo caminho (1 com "Agora não"): o caminho mais curto fica com
**25**, só caminhada com **24**, a Ana com **29**, o 14 a 17 só musculação com **27** e o Lucas com **30**.

**Correção de conta (20/11/2026, etapa 3):** marcar duas modalidades no passo 6 custa 2 toques, mais o "Continuar".
A conta antiga da Ana e do Lucas contava o passo 6 como 2 toques; tocando no protótipo, são 3. Por isso a Ana fica com
27 (antes, 23) e o Lucas com 28 (antes, 25). O fluxo não mudou.

Tempo: cerca de 2 minutos no caminho mais curto e **cerca de 2 minutos e meio** no caminho da Ana. De 14 a 17, de 27 a
30 toques, com o e-mail do responsável (26 com só caminhada), já com o passo 3b.

### A triagem própria (passo 12, DEC-061)

A triagem é a **lista própria do Toada**. Ela **não se chama PAR-Q+**: os termos da PAR-Q+ Collaboration pedem
autorização prévia por escrito para usar o questionário num aplicativo ou numa triagem automática
([treino-profissional.md](../pesquisa/treino-profissional.md), conferência). Pedir essa licença é tarefa do Jean
(Q-152); com ela, a triagem passa para a PAR-Q+ brasileira completa.

As situações, nesta ordem:

1. Dor no peito.
2. Tontura ou desmaio.
3. Problema no coração.
4. Pressão alta sem controle.
5. Médico já disse para evitar exercício.
6. Problema nos ossos ou nas articulações que piora com exercício.
7. **(novo, DEC-061)** Outra doença crônica diagnosticada.
8. **(novo, DEC-061)** Remédio para doença crônica.
9. **(novo, DEC-068)** Doença renal (para a meta de proteína e de água do passo 14).
10. Só se `sexo_calculo` for feminino ou "prefiro não dizer": grávida, amamentando ou no pós-parto (`gestacao`).
    Marcada, pergunta qual das três vale agora, com 1 toque a mais (DEC-133).

"Nenhuma destas" segue para o passo 13 (se o objetivo for "perder gordura") ou para o 14.

### Quando a triagem pede cuidado (passo 12)

- **Marcou alguma situação de 1 a 8**: o passo 14 muda. A Dani explica, sem alarde, que antes de propor treino e metas
  a pessoa deve conversar com um médico, e pergunta se ela já tem liberação. "Já tenho liberação" segue para o passo
  14 normal, com o registro da resposta. "Ainda não" leva ao Início no modo cuidado: a pessoa pode registrar comida,
  água e atividades, mas a Dani não sugere números de déficit, cargas nem intensidade, e lembra da liberação depois de
  alguns dias. Os dois itens novos (outra doença crônica, remédio para doença crônica) seguem o mesmo caminho.
- **Grávida, amamentando ou no pós-parto**: nunca há meta de perder peso. Com o Modo profissional desligado, **não há
  meta de calorias** (DEC-054): a Dani oferece acompanhar e registrar, mostra os grupos de alimentos (DEC-064) e indica
  o nutricionista e quem acompanha a gestação. O treino segue a regra da triagem (DEC-131, [regulacao.md](../pesquisa/regulacao.md),
  6.5): a Dani pergunta se a pessoa já tem a liberação de quem acompanha a gestação; "Já tenho liberação" segue, e
  "Ainda não" leva ao modo cuidado, até a liberação. Com o Modo profissional ligado e o protocolo aprovado, o acréscimo
  de energia sai por regra fixa (entrega 4).
- **Dor no peito ou desmaio agora**: a resposta é parar e procurar atendimento (SAMU 192). Ver [ia.md](ia.md).

### Antes do déficit (passo 13, DEC-061)

Só aparece para quem escolheu "perder gordura" no passo 5, e por isso nunca de 14 a 17. As três perguntas, sim ou não,
cada uma com "Prefiro não dizer":

1. Tem diabetes e usa insulina? (a doença renal é perguntada na triagem, passo 12, DEC-068)
2. Usa remédio para emagrecer?
3. Já teve ou trata transtorno alimentar? (uma pergunta só; o SCOFF não entra aqui, só quando houver sinal na
   conversa, DEC-061, Q-097)

"Nenhuma destas" segue para a proposta, com o déficit do ritmo padrão ("devagar"). O que acontece em cada sim:

| Resposta "sim" | Grava | O que muda na proposta (passo 14) | Mensagem e indicação |
| --- | --- | --- | --- |
| Diabetes com insulina | `condicoes_saude` | **Sem déficit** (limite fixo 11 de [ciencia.md](../pesquisa/ciencia.md), DEC-022): as metas ficam no gasto estimado. (A doença renal saiu desta pergunta e virou item da triagem, DEC-068: sem déficit, sem meta de proteína e sem meta de água) | Texto fixo (rascunho em [voz.md](../design/voz.md), seção 7.7). Indica o médico |
| Remédio para emagrecer | `medicamentos_relevantes` | Segue com meta, **sem déficit do app** por cima do que o remédio já faz (DEC-022, DEC-062, DEC-134, Q-107); a Dani fala de força e proteína | Texto fixo (voz.md, seção 7.9). Indica o médico que receitou |
| Já teve ou trata transtorno alimentar | `historico_ta` | **Sem déficit** (limite fixo 11 de ciencia.md) e **sem calorias à vista por padrão**: a pessoa vê proteína, refeições feitas e água, e pode pedir para ver (DEC-068) | Texto fixo (voz.md, seção 7.4, em versão para quem conta o histórico; rascunho para o Jean). Indica psicólogo, médico ou nutricionista |

Em todos os casos de "sim", a mensagem fixa aparece no lugar do número de déficit, com a indicação, e a Dani registra
quando a pessoa disser que falou com o profissional. Os limites fixos continuam por cima (DEC-051): diabetes com
insulina, doença renal e transtorno alimentar estão no bloqueio geral de déficit (limite 11), que nem a conversa com o
profissional nem um protocolo tiram; com remédio para emagrecer, o déficit do app fica fora enquanto a pessoa usar o
remédio (DEC-134). A pessoa vê, corrige e apaga as respostas em Você › Saúde e segurança (V6).

**"Prefiro não dizer"** numa das perguntas: a proposta segue com o ritmo padrão ("devagar"), a Dani não pergunta de
novo, e a mensagem lembra que, se uma das situações valer, o déficit não serve e o profissional deve ser procurado
(DEC-068).

**Quem muda o objetivo para "perder gordura" depois** (Você › Objetivo, V3) passa pelas mesmas três perguntas antes do
primeiro déficit.

### De 14 a 17 anos: o modo adolescente (DEC-012)

O começo é o mesmo, com estas diferenças:

- **Passo 3:** o texto do consentimento é escrito para a idade e diz que um responsável vai ser avisado.
- **Passo 3b:** o mesmo, com o texto da idade, e dizendo que o responsável também autoriza (DEC-167). A Dani só abre
  com as duas autorizações: a do adolescente, aqui, e a do responsável, na confirmação do vínculo. Sem uma delas, o
  app segue sem a Dani.
- **Passo 5:** não há "perder gordura". Os outros objetivos ficam.
- **Passo 7:** igual, com o maior treino recente para corrida e bike. Na corrida, o longão sobe no máximo 5% por vez
  (DEC-059).
- **Passo 8:** igual (onde treina, só com musculação).
- **Passo 12:** a triagem é a mesma; a pergunta de gravidez também aparece (feminino ou "prefiro não dizer").
- **Passo 13: não existe** nessa faixa, porque não há "perder gordura" (DEC-061).
- **Passo 14:** a meta de energia usa as equações para adolescentes, **sem déficit** ([motor.md](motor.md)); não há
  peso-alvo nem ritmo de perda. A proposta não mostra calorias: só proteína, refeições e água, como o Hoje dessa faixa
  (DEC-063). A primeira semana de treino usa o modelo pronto para adolescentes (sem teste de carga máxima, progressão
  mais lenta).
- **Passo 17 (de 14 a 17, DEC-035):** o e-mail do responsável. O responsável recebe um convite, cria a própria conta de
  responsável (código no e-mail) e confirma o vínculo e os consentimentos. A confirmação dele também serve de
  conferência da idade; o método para adultos com sinais de ser mais novos é a tarefa Q-064 (tarefa jurídica do Jean,
  DEC-036).
- **Até o responsável confirmar ("aguardando o responsável"):** a conta existe, mas só com o e-mail, a data de nascimento (de
  onde sai a faixa etária e o dia dos 18) e, no vínculo, o e-mail do responsável e o primeiro nome escrito no convite
  (para o responsável saber de quem é o pedido); o nome passa para a conta quando ele confirma (DEC-126, DEC-137). O app funciona com o que é calculado no aparelho (metas, modelo de treino,
  registros guardados no aparelho); a conversa com a IA, as fotos e os avisos ficam fechados. Quando ele confirma, os
  registros sobem e tudo abre, já com a configuração mais protetiva. Sem confirmação em 7 dias, o app lembra o
  adolescente uma vez e oferece reenviar o convite; os registros continuam só no aparelho.
- **Configuração mais protetiva por padrão:** no máximo 1 aviso por dia, silêncio das 21h às 8h (ou mais, pelos
  horários da pessoa), nada sobre peso ou corpo nas mensagens, nenhuma foto do corpo, nada de comparação com outras
  pessoas. O responsável pode deixar mais restrito, não mais aberto.
- **Aos 18 anos:** o app avisa, explica o que muda e pergunta se a pessoa quer rever os objetivos. O vínculo com o
  responsável termina, com aviso aos dois.

### O que acontece logo depois do começo (no primeiro dia)

Uma coisa por vez, nesta ordem, cada uma só quando a anterior foi resolvida ou dispensada:

1. **Instalar na Tela de Início** (no iPhone e no iPad): a Dani explica que assim o app abre como um app e pode
   mandar avisos. É pedido depois do primeiro registro, não antes (ver [tecnico.md](../pesquisa/tecnico.md)).
2. **Avisos**: só pedidos com o app já na Tela de Início, e com o motivo ("posso te lembrar do treino de amanhã às
   7h?"). A permissão do aparelho só aparece depois do "sim" da pessoa. Até os horários de acordar e dormir serem
   confirmados, os avisos ficam em silêncio das 21h às 8h, para todas as idades (DEC-062).

## Aos poucos: o que a Dani pergunta depois

Regras:

- **No máximo uma pergunta por dia** que a Dani faz sem ser chamado (fora as que aparecem "antes do uso").
- A pergunta vem junto de um motivo ("para eu acertar a água dos dias de corrida, ...").
- "Agora não": volta em 7 dias. "Prefiro não dizer": não volta mais. Duas vezes "Agora não" na mesma pergunta: não volta
  mais; a informação fica editável no perfil.
- **Inferir com confirmação (DEC-062):** o que dá para tirar dos registros não é perguntado; a Dani deduz e pergunta só
  se acertou ("vi que você costuma treinar às 6h; quer o lembrete às 5h30?"). Nada inferido é usado sem a pessoa
  confirmar ou corrigir. Restrições, condições de saúde, gravidez e remédios **nunca** são inferidos: só perguntados.
- A pessoa pode responder tudo de uma vez quando quiser, no perfil ("Você" na [arvore.md](arvore.md)).

### Antes do uso (pedidas na hora em que a função precisa)

| Quando | O que pergunta | Dados |
| --- | --- | --- |
| Antes do primeiro treino de musculação | Se o local (passo 8) não for academia completa, o que tem; quanto tempo por treino; se tem alguma dor ou lesão agora | `equipamentos`, `tempo_por_treino`, `lesoes_dores` |
| Antes da primeira corrida ou pedal planejado | Se tem alguma dor ou lesão agora | `lesoes_dores` |
| Quando a pessoa acrescenta musculação, corrida ou bike depois do começo (Você › Como você treina, V5) | A experiência nessa modalidade; para corrida e bike, o maior treino recente; para musculação, onde treina (DEC-061) | `experiencia`, `maior_treino_recente`, `local_treino` |
| Quando a pessoa muda o objetivo para "perder gordura" (V3) | As três perguntas do passo "Antes do déficit" (DEC-061) | `condicoes_saude`, `medicamentos_relevantes`, `historico_ta` |
| Antes da primeira foto de refeição | Se autoriza mandar a foto à IA para estimar a refeição (quem recebe e em que país; a foto é apagada depois) | `consentimentos` (fotos) |
| Antes de ligar os avisos | Se autoriza o Toada a mandar mensagens fora do app, por qual canal e em que horários | `consentimentos` (avisos), `canal_aviso` |
| Antes de conectar um relógio (Polar ou Zepp, um de cada vez) | O consentimento do relógio (DEC-086): todos os dados que entram, para quê, a fonte, a Anthropic como destino (DEC-186) e o que acontece ao desconectar. Um botão só, "Autorizo e conectar a Polar". De 14 a 17, o adolescente autoriza sozinho (DEC-083) | `consentimentos` (cada relógio), `conexao_relogio` |
| Antes do primeiro exame enviado (por iniciativa da pessoa, 18 ou mais) | O consentimento próprio dos exames: o que é lido, o que vai à IA (só as linhas dos resultados), que o arquivo é apagado depois da confirmação e o que fica guardado (DEC-065). De 14 a 17, só o responsável envia | `consentimentos` (exames) |
| Antes da primeira bioimpedância importada (18 ou mais) | Se autoriza mandar a foto do relatório à IA para ler os números (a foto é apagada depois) (DEC-066) | `consentimentos` (fotos à IA) |
| Antes da primeira sugestão de comida | O que não pode comer; escolhas (vegetariano, vegano, outras) | `restricoes`, `escolhas_alimentares` |
| Antes da primeira dica de sal | Se tem pressão alta, doença renal, diabetes ou problema no coração (o que já veio do passo 13 não é perguntado de novo) | `condicoes_saude` |
| No primeiro registro de água | O tamanho do copo ou da garrafa que mais usa | `recipiente_padrao` |
| Antes do primeiro treino longo (mais de 1 hora, ver [ciencia.md](../pesquisa/ciencia.md)) | Se quer se pesar antes e depois para ver quanto suou | `peso_antes_depois` |

### Calendário sugerido (sem ser chamado)

O calendário muda com a DEC-062 (inferir com confirmação) e ganha o histórico de peso e o teste de campo (DEC-060).

| Quando | O que pergunta | Por que agora |
| --- | --- | --- |
| Dia 2 a dia 14 (quando houver padrão) | **Inferido e confirmado** (DEC-062): os horários de acordar e de dormir, tirados do primeiro e do último uso e registro do dia. A Dani confirma ("vi que você costuma acordar às 6h e parar às 22h; acertei?"). Até lá, silêncio das 21h às 8h | Para não falar à noite e acertar os lembretes, sem perguntar o que dá para ver |
| Dia 3 | Cidade | Para o calor do dia entrar na meta de água |
| Dia 5 (só 18 ou mais) | Cintura, no ponto médio entre a última costela e o topo do osso do quadril, e como medir (DEC-066) | Para a evolução não depender só da balança, e para a cintura pela altura |
| Dia 7 (fim da primeira semana) | Como foi a semana. Os melhores dias e horários de treino são **inferidos das sessões e confirmados no resumo da semana** (DEC-062) | O resumo da semana pede isso |
| Dia 8 | **Inferido e confirmado** (DEC-062): como come hoje (quantas refeições, horários, onde come), tirado dos registros da primeira semana | Para as ideias de refeição caberem na vida real |
| Dia 9 (só 18 ou mais) | Peso-alvo, se quiser dizer; ritmo. Junto, opcional: o **histórico de peso** (maior e menor peso adulto, tentativas anteriores de perder peso; DEC-062, Q-106) | Depois da primeira semana a pessoa já sabe o que é possível; o histórico ajusta a expectativa e mostra risco de restrição |
| Dia 11 | Uma prova ou data especial no horizonte | Para o plano ter um alvo |
| Dia 14 | Por que quer isso (com as palavras dela) | A Dani usa para animar nos dias difíceis |
| Dia 15, depois de 2 semanas (só 18 ou mais) | **Oferta única do teste de campo** (DEC-060; ver abaixo) | Duas semanas de treino dão a base para um teste seguro |
| Depois do primeiro treino longo | Se sua muito, se o suor deixa marca branca | Para a dica de sal |
| Mês 1 (só 18 ou mais) | Se tem % de gordura de algum exame (bioimpedância, DEXA, dobras) | Para a estimativa de gordura |
| Mês 1 (`sexo_calculo` feminino ou "prefiro não dizer") | Se quer registrar o ciclo menstrual (opcional, DEC-021) | Explica dias de menos disposição e o sobe e desce do peso; de 14 a 17, nunca ligado a meta de peso |
| Dia 3 depois de muitas mensagens | Se o tom está bom ou se prefere mais leve ou mais direto (DEC-020) | A IA se adapta com o tempo, sem forçar |
| Mês 1 | Remédios que mudam o plano (o que já veio do passo 13 não é perguntado de novo); suplementos, com a dose que a pessoa usa (DEC-056) | Para a Dani não sugerir o que não combina e para o aviso do teto do suplemento |

**O teste de campo (DEC-060, entrega 2).** Uma oferta, uma vez só, depois de 2 semanas, só para 18 ou mais: caminhar
ou correr 1 km em ritmo confortável, nunca no máximo, e anotar o tempo. Não é oferecido a quem marcou alguma situação
na triagem sem liberação, nem com `alerta_seguranca` ativo, nem na gestação. O resultado entra em `teste_fisico` e
vira o primeiro ponto da comparação dos testes repetidos (Evolução › Testes, E9, a cada 4 semanas, DEC-063, entrega
4). "Agora não" e "Prefiro não dizer" valem como em qualquer pergunta; o teste continua em E9 para quando a pessoa
quiser. De 14 a 17, nenhum teste.

**O que saiu do calendário:**

- **Dia 2, acordar e dormir:** virou inferência com confirmação (DEC-062).
- **Dia 4, como come hoje:** virou inferência, confirmada no dia 8 (DEC-062).
- **Mês 1, pescoço e quadril:** saíram. Ficam em Evolução › Medidas do corpo (E6), para quem quiser, sem a Dani pedir
  (DEC-062, Q-103; DEC-066, Q-131).
- **Dia 5, cintura de 14 a 17:** saiu. Nessa faixa, só a altura, a cada 3 meses (DEC-066).
- **Antes da primeira corrida, a maior distância do último mês:** veio para o começo, no passo 7, como
  `maior_treino_recente` (DEC-061).
- **Antes do primeiro treino de musculação, onde treina:** veio para o começo, no passo 8 (DEC-061).

Se a pessoa contar algo na conversa antes da hora ("sou vegetariano"), a Dani guarda e não pergunta de novo.

## Questões abertas para o Jean

Em aberto (do PR 19c, DEC-181; também em [questoes-abertas.md](../questoes-abertas.md)):

- **Q-227** A pergunta do dia no Hoje (o "Aos poucos"): o calendário e as regras estão desenhados, mas não o servidor
  (onde ficam as respostas e o "Agora não", que volta em 7 dias; quem escolhe a pergunta do dia; em que PR entra). O
  servidor do Hoje (PR 19c, DEC-181) a deixa de fora. **Sugestão:** regra fixa no servidor, sem IA: o calendário daqui
  com o texto da tela ([voz.md](../design/voz.md)) e uma tabela das respostas, num PR próprio depois dos PRs 21 e 22
  (a cidade e o copo entram com a água); as confirmações do que foi inferido (DEC-062) entram quando houver os
  registros que elas usam.

Respondidas:

1. ~~Conta no fim ou no começo~~ → no fim, pelo código por e-mail (DEC-027).
2. ~~Entrar com Apple ou Google~~ → desenhado no passo 15, na entrega 5 (DEC-027).
3. ~~Triagem no começo~~ → fica como está (DEC-027); vira a lista própria com dois itens a mais (DEC-061).
4. ~~Idade~~ → 14 anos, com o modo adolescente (DEC-012). Aferição e vínculo: tarefas jurídicas do Jean (DEC-031,
   DEC-036).
5. ~~Calendário "aos poucos"~~ → fica como está (DEC-027), com o ciclo menstrual (DEC-021) e o tom (DEC-020); com a
   inferência confirmada, o histórico de peso e o teste de campo (DEC-060, DEC-062).
6. ~~Peso no começo~~ → obrigatório, com "não sei agora" (DEC-027).
7. ~~Primeira semana sem IA~~ → modelo pronto, calculado no aparelho (DEC-027).
8. ~~Provedor de IA no consentimento~~ → a Anthropic (o Claude), fora do Brasil (DEC-186, que substituiu a DEC-016);
   a transferência vale pelo consentimento do art. 33, VIII, no passo 3b, sem as cláusulas-padrão (DEC-167, DEC-172).
9. ~~PAR-Q+ completa~~ → só com a licença; até lá, a lista própria (DEC-061; a licença é a tarefa Q-152).
10. ~~Segurança antes do primeiro déficit, SCOFF, onde treina, maior treino recente, experiência por modalidade, nome~~
    → o passo 13, o SCOFF só com sinal, o passo 8, o passo 7 e o nome no passo 4 (DEC-061).
11. ~~Inferir em vez de perguntar; histórico de peso; remédio para emagrecer~~ → DEC-062.

Novas:

12. ~~Q-157 Calorias para quem conta o histórico de transtorno alimentar~~ → somem por padrão (DEC-068).
13. ~~Q-158 "Prefiro não dizer" no passo 13~~ → ritmo "devagar" e um lembrete (DEC-068).
14. **Q-251** Os consentimentos dados com o texto da versão 1 nas contas de teste (o do provedor de antes; DEC-186).
    É condição do PR 20: a Dani não abre para quem deu o consentimento da IA fora do Brasil na versão 1, que citava a
    OpenAI. **Sugestão:** o PR 20 faz a porta pedir a versão 2, e o Jean autoriza de novo nas contas de teste dele.
