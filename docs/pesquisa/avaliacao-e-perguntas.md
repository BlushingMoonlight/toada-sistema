# Avaliação e perguntas: o que o Toada pergunta, quando, e o que dá para inferir

Consultado em 19/11/2026.

**Método.** Li antes `docs/fluxo/entrada.md`, `dados.md`, `motor.md`, `docs/pesquisa/ciencia.md`, `design.md` (seção 1)
e `concorrentes.md`. Depois fiz buscas na web (diretrizes, validações, artigos e páginas de ajuda dos apps). Três sites
de ajuda não abriram nesta sessão (macrofactor.com, support.runna.com e help.fitbod.me: bloqueados pela rede do
ambiente). O que vem deles saiu do resumo da busca e está marcado [secundário]. Os cálculos de "quanto muda" foram
feitos por mim com a fórmula de Mifflin-St Jeor, que já está em `ciencia.md`.

Marcas: **[confirmado]** li na fonte primária ou no resumo oficial; **[secundário]** veio de outra fonte que cita a
primária, ou do resumo de busca; **[não confirmado]** não consegui conferir. Cada seção separa **Fato** de
**Opinião**. Este documento **não decide**: as decisões são do Jean, numa etapa seguinte.

## Conferência de 20/11/2026

Conferi na fonte primária (texto completo, tabela ou resumo oficial) os números que viram regra no app: triagem,
questionários, esforço e gasto adaptativo. **13 itens passaram a [confirmado]**: PAR-Q+ (validação de 2011 e versão
brasileira de 2021), SCOFF (meta-análise) e SCOFF-BR, IPAQ curto brasileiro (Matsudo), triagem do ACSM e análise do
NHANES, intensidade da meta-análise de Rhea, RIR (meta-análise), MacroFactor (duas páginas oficiais) e Runna (duas
linhas, página de ajuda oficial).

Correções:

- **RIR:** "funciona melhor em quem já treina" → a precisão **não depende do nível de treino**; em média, a pessoa diz
  0,95 repetição a menos do que ainda faria, e acerta mais perto da falha (Halperin et al., 2022,
  https://pubmed.ncbi.nlm.nih.gov/34542869/). **Muda a leitura da proposta:** o RIR não precisa esperar a pessoa
  "virar treinada" para ser usado, mas o motor deve contar com cerca de 1 repetição de erro em qualquer nível.
- **MacroFactor:** gasto inicial pela fórmula de Cunningham → por **equações próprias** de repouso e fatores próprios de
  atividade (https://macrofactor.com/macrofactors-algorithms-and-core-philosophy/). Não muda proposta do Toada.
- **NHANES (2017):** "54,2% dos adultos" → "54,2% dos adultos **com 40 anos ou mais**"
  (https://pubmed.ncbi.nlm.nih.gov/28557860/). Não muda proposta.
- **Rhea (2003):** a intensidade de 60% e 80% de 1RM não vem de comentário; está no resumo do próprio artigo. O número
  não mudou.

O corte do SCOFF-BR (2 ou mais "sim") foi confirmado: é o melhor ponto pela curva ROC no estudo brasileiro. O valor
preditivo positivo foi 23,1%, o que reforça que o SCOFF é porta, não diagnóstico.

Continua sem confirmar: o que o Fitbod pergunta no começo (help.fitbod.me e fitbod.me recusaram, proteção contra
robôs); o texto completo do SCOFF original (BMJ, só em PDF que não abriu; fica o resumo); a definição de "já se
exercita" do ACSM e a importação de 30 dias do MacroFactor (não estão nas páginas que abriram); NSCA, materiais de
nutrição, autodeclaração de peso e altura, retenção e formulários (fora da prioridade desta rodada).

## Resumo

1. Nutricionista e profissional de educação física (EF) começam do mesmo jeito: saúde e segurança primeiro, depois o
   objetivo, depois a rotina e o histórico. A diferença é o foco: o nutricionista olha comida, peso e exames; o EF olha
   lesões, histórico de treino e disponibilidade.
2. O que **mais muda as calorias** não é peso nem altura (erros pequenos mudam pouco), e sim o **nível de atividade
   fora do treino**. Trocar o fator de 1,2 para 1,4 muda 300 kcal por dia numa pessoa de 1.500 kcal de repouso.
3. O sexo usado no cálculo muda cerca de 166 kcal no repouso. Erros comuns de autodeclaração (2 kg no peso, 2 cm na
   altura) mudam menos de 30 kcal cada.
4. O % de gordura muda pouco a meta de calorias na maioria das pessoas. Ele pesa mais em quem tem muita gordura (e na
   proteína por kg). Medido mal, o erro de 3 a 4 pontos come o ganho.
5. O que **mais muda o treino** é o histórico de treino, os dias por semana, o tempo por treino, o local e as lesões.
6. O **gasto real** pode ser inferido depois de 2 a 4 semanas de peso e comida. Ele corrige o erro do fator de
   atividade e, de quebra, absorve quem registra comida a menos de forma constante.
7. O **nível real de treino** aparece nas cargas das primeiras 1 a 3 sessões. Horários, refeições típicas e
   alimentos preferidos aparecem nos registros em 1 a 2 semanas.
8. Questionários curtos de atividade (IPAQ curto) têm validade fraca e superestimam a atividade. Isso reforça usar a
   pergunta curta só como ponto de partida.
9. Triagens curtas funcionam como **porta**, não como diagnóstico: o PAR-Q+ para exercício e o SCOFF (5 perguntas)
   para transtorno alimentar.
10. Os apps fortes perguntam pouco no começo e aprendem com o uso (MacroFactor, Fitbod, Strava, Runna). Os de funil
    longo (Noom, Juggernaut AI) usam o formulário para criar compromisso, com risco de abandono. Não achei estudo
    revisado por pares que diga quantas perguntas é o ideal.
11. Opinião: o começo atual do Toada está perto do certo. As lacunas mais sérias são de **segurança antes do déficit**
    (condições de saúde, remédio para emagrecer e sinais de transtorno alimentar ainda não são perguntados antes da
    primeira meta de perda) e de **encaixe da primeira semana** (local de treino e tempo por treino).
12. Opinião: vários itens do calendário "aos poucos" podem virar inferência com confirmação ("vi que você almoça por
    volta das 13h, está certo?").

## 1. A anamnese do nutricionista esportivo

### Fato

- O posicionamento conjunto da Academy of Nutrition and Dietetics, Dietitians of Canada e ACSM (2016) trata de tipo,
  quantidade e momento da comida, líquidos e suplementos no treino, e indica que o atleta seja encaminhado a um
  nutricionista para um plano individual [confirmado no resumo]. Não conferi no texto a parte de avaliação nem a de
  disponibilidade de energia [não confirmado].
- Material de aula da USP descreve a anamnese como a etapa para conhecer a pessoa e achar o maior número possível de
  fatores ligados à alimentação [secundário].
- As ferramentas de consumo mais usadas são o recordatório de 24 horas, o registro alimentar, a história dietética e o
  questionário de frequência alimentar. O recordatório mostra só um dia; para o habitual, é preciso cobrir vários dias
  da semana [secundário].
- Estudos com atletas brasileiros costumam juntar anamnese, recordatório ou frequência alimentar e antropometria
  [secundário].
- O consumo relatado costuma ficar abaixo do gasto medido por água duplamente marcada. Numa revisão, cerca de 30% das
  pessoas são "sub-relatoras", com tamanho parecido entre os métodos. Em crianças, o registro alimentar subestimou de
  19% a 41% [secundário].

### A ordem típica (roteiro de consultório)

Opinião, montada a partir dos materiais acima e da prática comum; **não achei um roteiro oficial único**
[não confirmado]:

1. Identificação, idade, sexo, profissão e rotina de trabalho.
2. Objetivo e prazo (prova, evento), motivo.
3. História clínica: doenças, cirurgias, remédios, exames recentes, história da família.
4. Sinais de risco: histórico de transtorno alimentar, dietas muito restritivas, gravidez, amamentação.
5. Histórico de peso: maior, menor, dietas anteriores, como o peso reagiu.
6. Hábitos: sono, intestino, álcool, cigarro, estresse, água.
7. História alimentar: refeições, horários, onde come, quem cozinha, recordatório de 24 horas, preferências,
   aversões, alergias, intolerâncias, escolhas (vegetariano, religião), orçamento.
8. Suplementos.
9. Treino: modalidades, dias, duração, horário, intensidade.
10. Antropometria: peso, altura, circunferências, dobras ou bioimpedância.

### Opinião

- Os itens 3, 4 e 7 são os que o nutricionista **não pula**. No Toada, 3 e 4 viram triagem e "antes do uso"; 7 pode
  ser, em boa parte, aprendido dos registros.
- O recordatório de 24 horas no começo seria caro para a pessoa e pouco útil: o registro diário do Toada faz o mesmo
  papel com mais dias.

## 2. A anamnese do profissional de educação física

### Fato

- A NSCA descreve a consulta inicial em três passos: formulário de saúde, questionário de histórico de atividade e uma
  conversa para confirmar a análise com a pessoa. O formulário de saúde cobre cirurgias, lesões, doenças, remédios,
  alergias e história da família [confirmado no resumo do artigo da NSCA].
- O manual da certificação NSCA-CPT (2025) lista: criar vínculo, ver a prontidão, aplicar histórico médico e de estilo
  de vida (com exercício e lesões) e fazer avaliação de força, resistência, velocidade e capacidade cardiovascular
  [secundário].
- NASM e NFPT descrevem a mesma sequência: entrevista, estilo de vida, liberação médica quando precisa, testes físicos
  e postura [secundário].
- A triagem do ACSM (2015) passou a olhar três coisas: se a pessoa já se exercita, se há sinais, sintomas ou doença
  cardiovascular, metabólica ou renal conhecida, e a intensidade desejada. Tirou a contagem de fatores de risco como
  porta [confirmado no resumo: https://pubmed.ncbi.nlm.nih.gov/26473759/]. "Já se exercita" = atividade planejada,
  moderada, 30 minutos, 3 dias por semana, nos últimos 3 meses [secundário]. Uma análise do NHANES (2017) estimou que,
  pelo algoritmo, 54,2% dos adultos **com 40 anos ou mais** seriam encaminhados antes de começar qualquer exercício, e
  2,6% só antes de exercício vigoroso [confirmado no resumo: https://pubmed.ncbi.nlm.nih.gov/28557860/].
- O PAR-Q+ é a triagem padrão. Na validação de 2011, a confiabilidade em 3 meses foi r = 0,99, e para hipertensão a
  sensibilidade foi 0,90 (IC 95% 0,77 a 0,96) e a especificidade 1,00 (IC 95% 0,99 a 1) [confirmado: Warburton et al.,
  "Validation of the PAR-Q+ and ePARmed-X+", HFJC 4(2), 2011, resumo e p. 1,
  https://hfjc.library.ubc.ca/index.php/HFJC/article/download/151/110]. O PAR-Q antigo era conservador e gerava muitos
  encaminhamentos sem necessidade [secundário]. Há versão brasileira (citada em `regulacao.md`): 493 pessoas de 5 a
  93 anos responderam duas vezes, com 1 a 2 semanas de intervalo; consistência interna 0,993 e reprodutibilidade total
  (CCI) 0,901 (IC 95% 0,887 a 0,914). O estudo mede tradução e reprodutibilidade, não sensibilidade
  [confirmado: Schwartz et al., Front Cardiovasc Med 2021, https://pmc.ncbi.nlm.nih.gov/articles/PMC8350392/].
- Dose de treino e histórico: na meta-análise de Rhea (2003; 140 estudos), os não treinados ganharam mais força
  treinando cada músculo 3 vezes por semana, e os treinados, 2 vezes. Quatro séries por músculo deram o maior ganho nos
  dois grupos [confirmado no resumo]. A intensidade ideal (média de 60% de 1RM para não treinados e 80% para
  treinados) também está no resumo [confirmado no resumo: https://pubmed.ncbi.nlm.nih.gov/12618576/].

### A ordem típica

1. Prontidão e segurança (PAR-Q+ ou parecido).
2. Saúde: lesões, cirurgias, dores, remédios, doenças.
3. Objetivo e motivo.
4. Histórico de treino: há quanto tempo, o quê, com que constância, cargas que usa, pausas.
5. Disponibilidade: dias, horário, tempo por sessão.
6. Local e equipamentos.
7. Preferências: o que gosta e o que não gosta de fazer.
8. Estilo de vida: trabalho, sono, estresse.
9. Avaliação física: composição, postura, movimento, testes de força e de fôlego.

### Opinião

- O EF muda o plano principalmente com 4, 5, 6 e 2. O teste físico do item 9 vira, no app, as primeiras sessões
  registradas: elas mostram a carga real sem teste de carga máxima (que de 14 a 17 anos nem existe).
- A pergunta "já se exercita" do ACSM é quase a `experiencia` do Toada. Ela muda a triagem: quem já treina e não tem
  sintoma pode seguir; quem não treina e tem doença conhecida deve ter liberação.

## 3. O que mais muda o resultado

### Fato: quanto cada dado mexe nas calorias (conta pela Mifflin-St Jeor)

A fórmula (de `ciencia.md`): repouso = 10 × peso + 6,25 × altura − 5 × idade + 5 (homem) ou − 161 (mulher).
Daí, direto da fórmula [confirmado, é aritmética]:

| Dado | Variação | Muda o repouso em | Muda o gasto do dia (fator 1,3) em |
| --- | --- | --- | --- |
| Peso | 2 kg | 20 kcal | 26 kcal |
| Altura | 2 cm | 12,5 kcal | 16 kcal |
| Idade | 5 anos | 25 kcal | 33 kcal |
| Sexo | masculino × feminino | 166 kcal | 216 kcal |
| "Prefiro não dizer" (média) | erro contra o sexo real | 83 kcal | 108 kcal |
| Fator da rotina | 1,2 × 1,4 (repouso de 1.500) | — | 300 kcal |
| Calorias do treino | 50% × 100% de uma corrida de 400 kcal | — | 200 kcal no dia do treino |

- Mesmo com todos os dados certos, a Mifflin acerta dentro de ±10% em só 55% a 60% das pessoas [secundário, já em
  `ciencia.md`]. Em 1.700 kcal, ±10% = ±170 kcal.
- O gasto fora do treino (NEAT) varia até cerca de 2.000 kcal por dia entre pessoas do mesmo tamanho, pela profissão e
  pelo lazer (Levine) [secundário].
- O IPAQ curto, o questionário de atividade mais usado, teve correlação de 0,09 a 0,39 com medida objetiva e
  superestimou a atividade em 84%, em média (revisão de Lee, 2011) [confirmado no resumo]. Na validação brasileira
  (Matsudo), a forma curta teve correlação de 0,75 com sensor (CSA), numa amostra de 28 pessoas (de 257 no estudo); a
  forma longa, 0,46 [confirmado: resumo e tabela de validade,
  https://rbafs.org.br/RBAFS/article/download/931/1222/0].

### Fato: % de gordura

- Exemplo meu (homem, 30 anos, 178 cm, 80 kg): Mifflin dá 1.767 kcal. Katch-McArdle com 20% de gordura dá 1.752
  (diferença de 15). Com 35% de gordura dá 1.493 (diferença de 274). Cada ponto de erro na gordura, nesse peso, muda
  cerca de 17 kcal; o erro de 3 a 4 pontos da fórmula da Marinha muda de 50 a 70 kcal [confirmado, é aritmética].
- O Carbon pede o % de gordura no começo para estimar a massa magra e a proteína; quem não sabe escolhe por imagens
  [secundário].

### Fato: treino

- O histórico de treino muda a frequência e a intensidade iniciais (Rhea 2003, acima).
- Na corrida, o que se associou a lesão foi **um treino mais de 10% mais longo que o maior dos últimos 30 dias**
  (Frandsen 2025) [secundário, já em `ciencia.md`]. Por isso o maior treino recente é um dado de segurança.

### Opinião

- **Alto impacto nas calorias:** nível de atividade fora do treino, sexo usado no cálculo, objetivo e ritmo, gasto dos
  treinos. **Baixo:** pequenos erros de peso, altura e idade.
- **Peso continua alto por outro motivo:** ele é a base da proteína (g/kg), da água, do IMC (alerta de IMC < 18,5) e de
  todo o ajuste semanal. Não pela precisão do primeiro número.
- **% de gordura:** baixo para a maioria; médio só em quem tem muita gordura (proteína por peso total fica alta demais).
  Não vale pedir no começo.
- **Treino:** alto para histórico, dias, tempo, local e lesões. Médio para preferências (mudam a adesão, não a
  segurança).
- **Segurança:** alto para triagem, gravidez, condições de saúde, remédios para emagrecer e sinais de transtorno
  alimentar. Esses não mudam "o número"; mudam **se** há número.

## 4. O que dá para inferir dos registros

### Fato

- MacroFactor: o gasto inicial vem de **equações próprias** de repouso e fatores próprios de atividade (não de uma
  fórmula pronta); a estimativa inicial "fica" alguns dias, começa a mexer depois de uma semana, e a mudança dia a dia
  desacelera com cerca de 14 a 30 dias, conforme a constância dos registros
  [confirmado: https://macrofactor.com/macrofactors-algorithms-and-core-philosophy/, atualizado em 10/10/2024]. O gasto
  é calculado só da comida registrada e da tendência de peso; recomenda pesar pelo menos 3 vezes por semana, em dias
  espalhados [confirmado: https://help.macrofactorapp.com/FAQ/interpet_energy_expenditure]. Pode importar 30 dias de
  peso e comida de outro app para acelerar [secundário].
- Fitbod: monta a força estimada de cada exercício a partir das séries registradas (Epley e parecidas), refina com o
  uso e reduz a estimativa de um exercício que a pessoa não faz há tempo [secundário].
- Juggernaut AI: ajusta no fim de cada semana pelo desempenho e pelo check-in; pergunta antes do treino sobre peso,
  sono, comida e dor [secundário].
- Runna: nos planos para começar ou voltar a correr, estima a forma atual pelo tempo desde a última corrida, pela
  frequência e pelo tipo de exercício que faz [confirmado:
  https://support.runna.com/en/articles/15231838-how-does-runna-build-your-training-plan-around-your-current-fitness].
- Oura avisa que precisa de até 2 semanas para aprender a linha de base [secundário, já em `design.md`].
- Escala de esforço: a escala de Borg teve validade média de 0,62 contra frequência cardíaca (meta-análise, 2002)
  [confirmado no resumo]. Escala de "repetições na reserva" (RIR): numa meta-análise (12 estudos, 414 pessoas), as
  pessoas disseram, em média, 0,95 repetição a menos do que ainda conseguiam fazer, com muita variação entre estudos.
  A precisão **não dependeu do nível de treino**; melhorou perto da falha, com séries de até 12 repetições e nas
  séries finais [confirmado no resumo: Halperin et al., 2022, https://pubmed.ncbi.nlm.nih.gov/34542869/]. Mesmo
  treinados erraram perto da falha: quem achava estar a 1 repetição estava, em média, a cerca de 2 (Zourdos 2019,
  citado em https://pmc.ncbi.nlm.nih.gov/articles/PMC7785525/) [secundário].

### O que se infere, de quê e em quanto tempo

| Inferência | De quê | Tempo | Força da inferência |
| --- | --- | --- | --- |
| Gasto real do dia | Comida registrada × peso pela tendência | 2 a 4 semanas (o Toada usa 3, DEC-029) | Alta, se houver pesagem 3+ vezes por semana e registro constante |
| Nível de atividade fora do treino | O gasto real menos repouso e treinos | 3 semanas | Média; é um resíduo, carrega o erro dos outros |
| Nível real de musculação | Cargas e repetições das primeiras sessões (força estimada por kg do corpo) | 1 a 3 sessões por exercício | Média a alta |
| Nível de corrida ou bike | Ritmo, distância e frequência das atividades (ou do relógio: Polar ou Zepp, DEC-075) | 1 a 2 semanas; na hora, com integração | Alta |
| Dias e horários de treino | Hora das sessões registradas | 2 semanas | Alta |
| Horário de acordar e dormir | Primeiro e último registro e uso do app | 1 a 2 semanas | Média (aproximada) |
| Refeições típicas e horários | Hora e tipo das refeições | 1 a 2 semanas | Alta para quem registra |
| Alimentos preferidos | `alimentos_frequentes` | 1 a 2 semanas | Alta |
| O que não gosta | Nunca aparece nos registros; recusa de sugestão | Semanas | Baixa: ausência não é aversão |
| Aderência e constância | Plano × feito | 1 semana | Alta (é conta) |
| Recuperação | Disposição, sono, queda de desempenho | 2 a 4 semanas | Média |
| Escolhas alimentares (vegetariano) | Ausência de carne | Semanas | Baixa; perguntar |
| Restrições e alergias | — | — | Não se infere; perigoso errar |
| Condições de saúde, gravidez, remédios | — | — | Não se infere; perguntar |

### Opinião

- O gasto adaptativo tem uma vantagem pouco falada: se a pessoa registra sempre uns 20% a menos, o gasto calculado
  também fica 20% abaixo, e a meta continua funcionando "na moeda dela". Ele não corrige quem registra de forma
  irregular (dias sem registro contados como zero). Isso pede regra para dias incompletos.
- Inferir nunca substitui perguntar em segurança. Restrições, condições de saúde, gravidez e remédios **só** se
  perguntam.
- Toda inferência deve virar pergunta de confirmação curta, e não um dado guardado em silêncio: "vi que você treina às
  6h, quer o lembrete às 5h30?". Isso também respeita a LGPD (a pessoa vê e corrige).

## 5. O que os melhores apps perguntam (no começo e depois)

### Fato

| App | No começo | Depois, com o uso | Fonte |
| --- | --- | --- | --- |
| MacroFactor | Dados do corpo, objetivo, nível de atividade; aceita gasto informado | Gasto pela tendência de peso e comida; ajuste semanal | [secundário] |
| Fitbod | Experiência, objetivo, equipamento; pode pular e definir depois | Força estimada pelas séries; recuperação por músculo | [secundário] |
| Noom | Funil web de até 113 telas, 10 a 15 minutos; 50 a 70+ perguntas, conforme a fonte | Lições diárias | [secundário] |
| Strava | Nome, esporte principal; corpo e privacidade opcionais; conectar relógio | Tudo vem das atividades gravadas | [secundário] |
| Runna | Objetivo, nível (iniciante, intermediário), tempo recente (ex.: 5 km), volume semanal, maior corrida | Ritmos ajustados pelas corridas feitas | [confirmado, página de ajuda do Runna] |
| Carbon | Dados do corpo, objetivo, % de gordura (com imagens se não souber) | Check-in semanal: bateu as metas? peso e gordura (opcional); ciclo menstrual afetou? | [secundário] |
| MyFitnessPal | Objetivo, nível de atividade (sentado, em pé, ativo, muito ativo), ritmo semanal | Exercício registrado à parte; metas mudadas à mão | [secundário] |
| Future | Questionário para escolher o treinador (experiência, objetivo); depois chamada de início com o treinador | Treinador ajusta toda semana | [secundário] |
| Juggernaut AI | Longo: 16 a 22 passos, mais de 4 minutos; recordes, pontos fracos, recuperação | Check-in antes do treino; ajuste semanal | [secundário] |

- Numa amostra de 809 apps, só 13,3% mostram questionário de personalização no começo [secundário, já em
  `design.md`].
- Retenção de apps de saúde e fitness: cerca de 27% no dia 1 e de 3% a 8% no dia 30, conforme o fornecedor e a
  definição [secundário; números de blogs de fornecedores].
- Formulários: dados de fornecedores divergem. Um (Zuko) diz que o número de campos quase não muda a conclusão; outros
  mostram queda acima de 7 campos. Formulários de cadastro no celular completam menos que no computador (35% contra
  51%, Zuko) [secundário]. **Não achei estudo revisado por pares** sobre o número ideal de perguntas em app de treino
  [não confirmado].
- Uso de contador de calorias e sintomas de transtorno alimentar: num grupo de 105 pacientes, 73,1% dos que usavam o
  MyFitnessPal disseram que o app contribuiu para os sintomas (Levinson, 2017); em 493 universitários, quem usava apps
  de dieta tinha mais sintomas (Simpson e Mazzeo, 2017). São estudos de associação; um experimento não achou efeito
  causal [secundário].

### Opinião

- Há dois modelos. **Aprender com o uso** (MacroFactor, Fitbod, Strava, Runna): poucas perguntas e valor rápido.
  **Formulário que vende** (Noom, Juggernaut AI): muitas perguntas para criar compromisso antes de pagar. O Toada já
  escolheu o primeiro, e a pesquisa não dá motivo para mudar.
- O que os bons apps **não abrem mão** no começo é o mínimo para o primeiro plano não ser errado: o Fitbod pergunta o
  equipamento; o Runna pergunta o ponto de partida da corrida. Isso pesa na comparação da seção 8.
- O dado sobre contadores e transtorno alimentar reforça a triagem antes do déficit, não no começo para todos.

## 6. Validade das perguntas curtas e riscos da autodeclaração

### Fato

- **PAR-Q+:** ver a seção 2. Porta de entrada com boa confiabilidade; o antigo tinha muito falso positivo.
- **SCOFF:** 5 perguntas; 2 ou mais "sim" = rastreio positivo. No estudo original (Morgan, 1999), sensibilidade de
  100% e especificidade de 87,5% para anorexia e bulimia [confirmado no resumo]. Em outros estudos, a sensibilidade
  caiu para 78% a 85%, e o valor preditivo positivo ficou baixo (10% a 24%) [secundário]. Numa meta-análise de 25
  estudos, sensibilidade 0,86 e especificidade 0,83 [confirmado no resumo: https://pmc.ncbi.nlm.nih.gov/articles/PMC7080881/].
  Versão brasileira (SCOFF-BR), 361 universitários, corte de 2 ou mais "sim" (o melhor pela curva ROC): sensibilidade
  80%, especificidade 71,5%, valor preditivo positivo 23,1% e negativo 97,1%
  [confirmado: Teixeira et al., Braz J Psychiatry 2021, https://www.scielo.br/j/rbp/a/jMYd5Gq5v8qLRJD8fd8QLDn/?lang=en].
- **IPAQ curto:** validade fraca, superestima a atividade (seção 3).
- **Esforço percebido:** Borg com validade moderada (0,62 contra frequência cardíaca); RIR erra cerca de 1 repetição
  em média, em treinados e iniciantes, e melhora perto da falha (seção 4).
- **Peso e altura autodeclarados (adultos):** revisão de 62 publicações: a altura tende a ser dita a mais e o peso a
  menos, com viés maior em quem tem sobrepeso ou obesidade [secundário]. Outra revisão (2024): boa concordância geral;
  mulheres dizem peso a menos, homens dizem altura a mais [secundário].
- **Adolescentes:** também dizem altura a mais e peso a menos; o IMC fica subestimado de 0,23 a 0,7 kg/m² num estudo
  americano; a precisão piora abaixo de 14 anos [secundário].
- **Idade:** não achei estudo sobre quanto se mente a idade em apps de saúde [não confirmado]. O risco conhecido é
  quem tem menos de 14 ou de 18 dizer mais (o Jean decidiu ficar com a confirmação do responsável pelo código, sem outra
  conferência, DEC-202).

### Opinião

- Peso e altura autodeclarados bastam para as calorias (o erro muda menos de 30 kcal). O risco real está nas **bordas**:
  IMC perto de 18,5 (onde o alerta liga) e o adolescente que diz ter 18.
- Uma saída simples: o peso registrado na primeira semana substitui o do começo. Se o IMC cair abaixo de 18,5 pela
  pesagem, o alerta liga mesmo que o começo não tenha ligado.
- O SCOFF não serve para "aprovar" ninguém (valor preditivo positivo baixo). Serve como porta: com 2 ou mais "sim", o
  Toada não mostra déficit e indica um profissional.
- O nível de atividade autodeclarado é a pergunta curta **menos confiável** e a que **mais muda** o número. Por isso o
  fator baixo (1,2 a 1,4) e a correção em 3 semanas, que o Toada já tem, são a resposta certa.

## 7. Tabela "Cada informação"

Legenda de momento: **Começo** (os 2 minutos); **Antes do uso** (na hora em que a função precisa); **Aos poucos**
(calendário da Dani); **Inferir** (dos registros, com confirmação). A coluna "Sugestão" é opinião.

| Informação | Quem pergunta | Quanto muda o resultado e por quê | Dá para inferir? De quê, em quanto tempo | Sugestão de momento no Toada | Campo em dados.md |
| --- | --- | --- | --- | --- | --- |
| Data de nascimento (idade) | Os dois | Alto para segurança (faixa de 14 a 17); baixo para calorias (5 anos = 33 kcal) | Não | Começo | `data_nascimento`, `faixa_etaria` |
| Sexo usado no cálculo | Os dois | Médio a alto: 166 kcal no repouso; muda o piso de calorias | Não | Começo | `sexo_calculo` |
| Altura | Os dois | Baixo para calorias (2 cm = 16 kcal); entra no IMC | Não (muda pouco) | Começo | `altura` |
| Peso | Os dois | Alto: base da proteína, da água, do IMC e do ajuste | Sim, a primeira pesagem substitui | Começo, com "não sei agora" | `peso` |
| Objetivo | Os dois | Alto: decide déficit, superávit ou manutenção, e o tipo de treino | Não | Começo | `objetivo` |
| Ritmo e peso-alvo | Nutri | Alto no déficit (limitado pela faixa segura) | Não | Aos poucos (padrão devagar) | `ritmo_objetivo`, `peso_alvo` |
| Modalidades | EF | Alto: decide o modelo de treino | Em parte, pelas atividades | Começo | `modalidades` |
| Experiência de treino | EF | Alto: volume e carga inicial, frequência por músculo | Sim, das cargas em 1 a 3 sessões e do ritmo de corrida em 1 a 2 semanas | Começo (pergunta curta), corrigida por inferência | `experiencia` |
| Dias por semana | EF | Alto: decide a divisão | Sim, das sessões em 2 semanas | Começo | `dias_treino` |
| Dias e horários de treino | EF | Médio: avisos e encaixe | Sim, em 2 semanas | Inferir, com confirmação | `dias_horarios_treino` |
| Tempo por treino | EF | Alto: número de exercícios e séries | Sim, da duração das sessões em 2 semanas | Antes do uso; ver seção 8 | `tempo_por_treino` |
| Local e equipamentos | EF | Alto: quais exercícios cabem | Em parte, dos exercícios feitos | Antes do uso; ver seção 8 | `local_treino`, `equipamentos` |
| Maior corrida ou pedal recente | EF | Alto para segurança (regra dos 30 dias) | Sim, com a Polar ou a Zepp (DEC-075), na hora | Antes do uso (ou da integração) | novo (hoje "histórico inicial") |
| Nível de atividade fora do treino | Os dois | Alto: 300 kcal entre 1,2 e 1,4 | Sim, pelo gasto real em 3 semanas; passos com integração | Começo (3 opções), corrigido por inferência | `rotina_trabalho` |
| Triagem do tipo PAR-Q+ | EF (e médico) | Alto: decide se há números | Não | Começo | `triagem_seguranca` |
| Gravidez, amamentação, pós-parto | Os dois | Alto: sem déficit, sem sal | Não | Começo | `gestacao` |
| Condições de saúde (diabetes com insulina, rim, pressão, coração) | Os dois | Alto: bloqueiam déficit, sal e proteína alta | Não | Antes do primeiro déficit (hoje: antes do "déficit maior") | `condicoes_saude` |
| Remédios que mudam o plano (para emagrecer, insulina, pressão) | Nutri (e EF para pressão) | Alto: o remédio para emagrecer é sinal de pausa em `regulacao.md` | Não | Antes do primeiro déficit (hoje: mês 1) | `medicamentos_relevantes` |
| Histórico de transtorno alimentar ou SCOFF | Nutri | Alto: bloqueia déficit (`ciencia.md`, limite 11) | Em parte, sinais na conversa e no registro | Antes do primeiro déficit | novo |
| Lesões e dores | EF | Alto: tira exercícios, muda a carga | Em parte, da conversa e de exercícios pulados | Antes do uso | `lesoes_dores` |
| Restrições (alergia, intolerância) | Nutri | Alto para segurança da sugestão | Não (perigoso errar) | Antes do uso | `restricoes` |
| Escolhas alimentares | Nutri | Médio: adesão e proteína | Fraco | Antes do uso | `escolhas_alimentares` |
| O que não gosta | Nutri | Baixo a médio: adesão | Fraco | Aos poucos, na conversa | `nao_gosta` |
| Como come hoje | Nutri | Médio: encaixe das sugestões | Sim, em 1 a 2 semanas de registro | Inferir, com confirmação | `como_come_hoje` |
| Alimentos frequentes | Nutri | Médio: rapidez e adesão | Sim, já é calculado | Inferir | `alimentos_frequentes` |
| Suplementos | Nutri | Baixo a médio | Em parte, se registrados | Aos poucos | `suplementos` |
| Horário de acordar e dormir | Os dois | Médio: silêncio dos avisos (de 14 a 17, protetivo) | Sim, aproximado, em 1 a 2 semanas | Aos poucos, com padrão seguro até lá | `horario_acordar` / `horario_dormir` |
| Sono e disposição | EF | Médio: recuperação | É registro do dia | A cada vez (opcional) | `sono`, `disposicao` |
| Cidade | Nutri | Baixo a médio: água no calor | Poderia vir da localização do aparelho, com permissão | Aos poucos | `cidade` |
| Cintura | Os dois | Baixo para metas; médio para evolução e risco (cintura/altura) | Não | Aos poucos | `cintura` |
| Pescoço e quadril | Os dois | Baixo (estimativa da Marinha, erro de 3 a 4 pontos) | Não | Aos poucos, opcional | `pescoco` / `quadril` |
| % de gordura de exame | Nutri | Baixo na maioria; médio em quem tem muita gordura | Não | Aos poucos, opcional | `gordura_informada` |
| Suor e sal | Nutri | Médio só em treino longo e calor | Em parte, pelo peso antes e depois | Depois do primeiro treino longo | `suor`, `peso_antes_depois` |
| Prova ou data | Os dois | Alto quando existe: periodização | Não | Aos poucos | `evento_alvo` |
| Motivo | Os dois | Baixo no número; médio na adesão | Em parte, da conversa | Aos poucos | `motivo` |
| Histórico de peso e dietas anteriores | Nutri | Médio: expectativa e risco de restrição | Não | Aos poucos, opcional | novo |
| Álcool | Nutri | Baixo a médio | Sim, se registrado | Inferir (do registro) | não existe (vai em `refeicao`) |
| Ciclo menstrual | Os dois | Baixo no número; médio para explicar peso e disposição | Não | Aos poucos, opcional | `ciclo_menstrual` |
| Gasto real | Nutri | Alto: corrige o erro do fator | É inferência | Inferir em 3 semanas | `gasto_estimado` |
| Tom preferido | — | Baixo no número; médio na adesão | Sim, pela conversa | Aos poucos | `tom_preferido` |

## 8. Comparação com o começo atual do Toada (opinião)

Tudo nesta seção é **opinião**, para o Jean decidir depois.

### O que está bem

- **Segurança antes dos números:** idade, consentimento e triagem vêm antes da proposta, como pedem o ACSM e o
  PAR-Q+.
- **Tamanho:** 15 passos, 22 toques, cerca de 2 minutos. Está no grupo "aprender com o uso", com valor antes da
  conta. O que a pesquisa mostra sobre abandono no celular reforça manter assim.
- **As perguntas que mais mudam o número estão lá:** objetivo, sexo, peso, rotina, dias, experiência.
- **Fator baixo (1,2 a 1,4) e correção em 3 semanas, no máximo 150 kcal por semana:** é o que a literatura sustenta
  para lidar com o erro do nível de atividade.
- **Rotina com 3 opções concretas** (sentado, em pé, braçal) é melhor que "sedentário, ativo, muito ativo": as
  palavras do MyFitnessPal confundem treino com rotina.
- **"Não sei agora" no peso** e a regra de que a primeira pesagem manda.

### O que falta (lacunas)

1. **Segurança antes do primeiro déficit.** Hoje, quem escolhe "perder gordura" vê um déficit no passo 12. Mas
   `condicoes_saude` só é perguntado "antes da dica de sal ou de déficit maior", e `medicamentos_relevantes` no mês 1.
   A triagem do passo 11 cobre coração e pressão sem controle, mas não diabetes com insulina nem doença renal, que
   bloqueiam déficit em `motor.md` e `ciencia.md`. Também não há pergunta sobre histórico de transtorno alimentar, que
   está no limite 11 de `ciencia.md`. Sugestão para discutir: quando o objetivo for "perder gordura", um passo
   condicional antes da proposta, com 3 perguntas sim ou não (diabetes com insulina ou doença renal; remédio para
   emagrecer; já teve ou trata transtorno alimentar), cada uma com "Prefiro não dizer". Custo: 1 toque no caminho
   "nenhuma". Alternativa: mostrar o primeiro déficit só depois dessa pergunta, no dia 1.
2. **A primeira semana de musculação sem local nem tempo.** O modelo pronto sai de modalidades, dias e experiência. Sem
   `local_treino`, o modelo pode mandar supino na barra para quem treina em casa. O Fitbod pergunta o equipamento no
   começo. Opções: (a) um passo de escolha única só para quem marcou musculação (academia completa, pequena, casa;
   1 toque); (b) manter fora e o modelo da primeira semana ser escrito sem equipamento específico até a pergunta
   "antes do uso".
3. **A primeira semana de corrida sem ponto de partida.** A maior distância recente é perguntada antes da primeira
   corrida, o que está certo para a segurança. Mas a proposta do passo 12 já mostra a semana. Sugestão: a proposta de
   corrida pode dizer "o volume vai depender da sua maior corrida recente", sem números de distância, até a resposta.
4. **Experiência por modalidade.** `dados.md` diz "por modalidade", mas o passo 7 pergunta uma vez só. Quem é
   maratonista e nunca fez musculação recebe "já treina" nas duas. Sugestão: inferir a diferença das primeiras sessões
   e perguntar de novo só quando houver mais de uma modalidade (ou aceitar o erro e corrigir pela inferência).
5. **Maior treino recente não tem campo.** Hoje é "histórico inicial". Sugestão: um campo novo no dicionário, porque a
   regra dos 30 dias depende dele.
6. **Regra para dias sem registro no gasto real.** Para o gasto adaptativo não ficar baixo demais, os dias
   incompletos precisam ficar de fora da conta. É do `motor.md`, mas nasce da pergunta "o que inferir".

### O que pode sair do começo

- **Nome** (passo 4): muda nada no resultado. Mas é barato (2 toques) e faz a Dani soar pessoal desde o passo 12.
  Opção: perguntar o nome depois da proposta, ou deixar.
- Fora o nome, não vejo passo que possa sair sem perder segurança ou o primeiro plano.

### O que pode virar inferência (com confirmação)

| Hoje no calendário | Proposta | De quê |
| --- | --- | --- |
| Dia 2: acordar e dormir | Inferir em 1 a 2 semanas e confirmar; até lá, silêncio padrão (das 21h às 8h, como o modo adolescente) | Primeiro e último uso e registro |
| Dia 4: como come hoje | Inferir dos registros da primeira semana e confirmar no dia 8 ou 9 | Hora e tipo das refeições |
| Dia 7: melhores dias e horários de treino | Inferir das sessões e confirmar no resumo da semana | Hora das sessões |
| `experiencia` (passo 7) | Manter a pergunta, mas corrigir pelas cargas e ritmos | Primeiras sessões |
| `rotina_trabalho` (passo 10) | Manter a pergunta, mas corrigir pelo gasto real (já é assim) | Peso e comida em 3 semanas |
| Mês 1: pescoço e quadril | Deixar só como opção no perfil; a Dani não pergunta sem ser chamada | — (ganho pequeno) |
| `nao_gosta` | Guardar da conversa ("odeio brócolis") em vez de perguntar | `memoria` |

## Fontes

Todas consultadas em 19/11/2026. Três sites de ajuda não abriram (bloqueio de rede do ambiente): macrofactor.com,
support.runna.com, help.fitbod.me; o que vem deles está marcado [secundário].

Diretrizes e triagem:

- ACSM, triagem antes do exercício (Riebe et al., 2015): https://digitalcommons.uri.edu/kinesiology_facpubs/180
- PAR-Q+ e ePARmed-X+, base de evidência (Warburton et al., 2011): https://hfjc.library.ubc.ca/index.php/HFJC/article/view/103
- PAR-Q+, validação (Warburton et al., 2011): https://hfjc.library.ubc.ca/index.php/HFJC/article/download/151/110
- PAR-Q+, versão brasileira (Schwartz et al., 2021): https://pmc.ncbi.nlm.nih.gov/articles/PMC8350392/
- ACSM, NHANES (Whitfield et al., 2017): https://pubmed.ncbi.nlm.nih.gov/28557860/
- NSCA, consulta inicial em 3 passos: https://nsca.com/education/articles/ptq/back-to-basics-3-steps-of-the-initial-consultation
- NSCA, avaliação de necessidades: https://www.nsca.com/education/articles/ptq/the-sales-presentationan-in-depth-look-and-building-a-customized-system-for-success/
- NSCA-CPT, manual de certificação 2025: https://dxpprod.nsca.com/globalassets/certification/certification-pdfs/certification-handbook-2025-nsca-cpt-dco.pdf
- NFPT, triagem e avaliação: https://nfpt.com/blog/client-screening-assessment-necessary
- NASM, avaliação de movimento: https://blog.nasm.org/a-guide-to-movement-assessments
- AND, DC e ACSM, Nutrition and Athletic Performance (2016): https://pubmed.ncbi.nlm.nih.gov/26917108/

Nutrição e anamnese:

- Material da USP sobre anamnese e inquéritos alimentares: https://edisciplinas.usp.br/mod/resource/view.php?id=4634858
- Validade do consumo relatado contra água duplamente marcada (2001): https://pubmed.ncbi.nlm.nih.gov/11348556/
- Revisão em adultos (Frontiers in Endocrinology, 2019): https://www.frontiersin.org/articles/10.3389/fendo.2019.00850/full
- Revisão em crianças (2010): https://pubmed.ncbi.nlm.nih.gov/20869489/
- NEAT (Levine et al., 2006): https://pubmed.ncbi.nlm.nih.gov/16439708/

Atividade, esforço e treino:

- IPAQ curto, revisão sistemática (Lee et al., 2011): https://pubmed.ncbi.nlm.nih.gov/22018588/
- IPAQ, validação brasileira (Matsudo et al.): https://rbafs.org.br/RBAFS/article/download/931/1222/0
- Borg RPE, meta-análise (Chen, Fan e Moe, 2002): https://pubmed.ncbi.nlm.nih.gov/12430990
- Escala RIR (Zourdos et al., 2016): https://openrepository.aut.ac.nz/items/efef3b25-6701-4fb5-bb82-55fcd2a26027
- Aplicação da escala RIR (Helms et al., 2016): https://core.ac.uk/download/85256189.pdf
- Revisão citando a precisão do RIR: https://pmc.ncbi.nlm.nih.gov/articles/7785525
- Precisão do RIR, meta-análise (Halperin et al., 2022): https://pubmed.ncbi.nlm.nih.gov/34542869/
- Dose de treino de força (Rhea et al., 2003): https://pubmed.ncbi.nlm.nih.gov/12618576/

Autodeclaração e transtorno alimentar:

- Peso e altura autodeclarados, revisão (Nutrients, 2024): https://pmc.ncbi.nlm.nih.gov/articles/PMC11175070
- Revisão de 62 publicações (Maukonen et al., 2018): https://api.crossref.org/v1/works/10.1177/1403494818761971
- Adolescentes, viés no IMC: https://www.ncbi.nlm.nih.gov/pmc/articles/PMC4659321/
- Adolescentes e categorias de IMC: https://www.ncbi.nlm.nih.gov/pmc/articles/PMC2790101/
- SCOFF original (Morgan et al., 1999): https://pubmed.ncbi.nlm.nih.gov/10582927/
- SCOFF em atenção primária e meta-análise (resumos): https://pmc.ncbi.nlm.nih.gov/articles/PMC7080881/
- SCOFF-BR (Teixeira et al., 2021): https://www.scielo.br/j/rbp/a/jMYd5Gq5v8qLRJD8fd8QLDn/?lang=en
- MyFitnessPal e transtorno alimentar (Levinson et al., 2017): https://pubmed.ncbi.nlm.nih.gov/28843591/
- Apps de contagem e sintomas (Simpson e Mazzeo, 2017): https://pubmed.ncbi.nlm.nih.gov/28214452/

Apps e onboarding:

- MacroFactor, algoritmos (aberto em 20/11/2026): https://macrofactor.com/macrofactors-algorithms-and-core-philosophy/
- MacroFactor, ajuda sobre gasto (aberto em 20/11/2026): https://help.macrofactorapp.com/FAQ/interpet_energy_expenditure
- Stronger By Science, apresentação do MacroFactor: https://www.strongerbyscience.com/welcome-to-macrofactor/
- Fitbod, guia de início (resumo da busca; não abriu): https://help.fitbod.me/hc/en-us/articles/30721771750039-Getting-Started-with-Fitbod-A-New-User-s-Guide
- Fitbod, força estimada: https://fitbod.me/blog/estimated-strength/
- Runna, como monta o plano (aberto em 20/11/2026): https://support.runna.com/en/articles/15231838-how-does-runna-build-your-training-plan-around-your-current-fitness
- Runna, ajustar a habilidade: https://intercom.help/runna/en/articles/6205993-adjusting-your-running-ability
- Carbon, como o coach funciona: https://help.joincarbon.com/en/articles/5296570-what-is-carbon-and-how-does-the-coaching-system-work
- Carbon, check-in semanal: https://help.joincarbon.com/en/articles/6004812-how-to-check-in
- Carbon, gordura corporal: https://help.joincarbon.com/en/articles/6004816-how-to-log-body-fat
- Juggernaut AI, individualização: https://help.jtsstrength.com/en/articles/3-how-juggernautai-is-individualized-to-you
- Juggernaut AI, análise de telas: https://screensdesign.com/showcase/juggernautai
- Noom, funil de 113 telas (RevenueCat): https://www.revenuecat.com/blog/growth/web-to-app-onboarding-funnel
- Noom, número de perguntas: https://Www.wikipedia.org/wiki/Noom
- MyFitnessPal, calculadora de macros: https://support.myfitnesspal.com/hc/en-us/articles/24763932864397-Macro-Calculator
- Future, o que esperar do treinador: https://faq.future.co/en/articles/12073321-what-should-i-expect-from-my-future-coach
- Future, análise: https://www.active.com/fitness/articles/future-app-review
- Strava, fluxo de entrada: https://lazyweb.com/canvas/flows/strava/onboarding
- Strava, guia para iniciantes: https://www.thryve.health/blog/strava-for-beginners-guide
- Formulários, dados da Zuko: https://zuko.io/blog/8-surprising-insights-from-zukos-benchmarking-data
- Retenção de apps de saúde e fitness: https://businessofapps.com/data/health-fitness-app-benchmarks

## Questões abertas para o Jean

> **Fechamento da Fase 2 (21/11/2026):** todas as questões abaixo já foram respondidas (a decisão de cada uma está na
> tabela "Respondidas" de [questoes-abertas.md](../questoes-abertas.md)) ou viraram tarefas do Jean. Ficam aqui como
> registro da pesquisa.

1. **Q-096 Segurança antes do primeiro déficit.** Para quem escolhe "perder gordura", vale um passo condicional no começo
   (diabetes com insulina ou doença renal; remédio para emagrecer; transtorno alimentar), ou o primeiro déficit espera
   essa pergunta no dia 1?
2. **Q-097 SCOFF.** Usar as 5 perguntas do SCOFF antes do déficit, ou uma pergunta só ("já teve ou trata transtorno
   alimentar?") e o SCOFF só quando houver sinal na conversa?
3. **Q-098 Local de treino no começo.** Um toque a mais para quem marca musculação, ou o modelo da primeira semana fica sem
   equipamento específico até a pergunta "antes do uso"?
4. **Q-099 Corrida na proposta.** A semana de corrida do passo 12 mostra distâncias, ou espera a maior corrida recente?
5. **Q-100 Experiência por modalidade.** Uma pergunta por modalidade, ou uma só e a correção pelas primeiras sessões?
6. **Q-101 Campo novo para o maior treino recente** (corrida e bike), usado pela regra dos 30 dias?
7. **Q-102 Inferir em vez de perguntar.** Os horários de acordar e dormir, "como come hoje" e os melhores dias de treino
   viram inferência com confirmação? Se sim, qual é o silêncio padrão até lá para adultos?
8. **Q-103 Pescoço e quadril.** Tirar do calendário da Dani e deixar só no perfil?
9. **Q-104 Nome.** Fica no passo 4 ou vai para depois da proposta?
10. **Q-105 Dias sem registro.** No gasto real, os dias incompletos ficam fora da conta? Quem decide o que é "incompleto"?
11. **Q-106 Histórico de peso e dietas anteriores.** Entra como campo novo e opcional, no dia do peso-alvo?
12. **Q-107 Remédio para emagrecer.** Se a pessoa disser que usa, o Toada segue com meta (sem déficit extra) ou pausa os
    números até falar com o médico, como sugere `regulacao.md`?
