# Integrações com relógios: Polar e Zepp

> **A Zepp saiu (DEC-203, 09/12/2026):** a parceria da Zepp só aceita empresa, com o CNPJ, e o Toada é só para os
> amigos do Jean, sem CNPJ. Fica só a Polar; quem usa Amazfit registra à mão (DEC-077). O que este levantamento diz da
> Zepp fica só como registro da pesquisa.

Consultado em 20/11/2026. Frente das integrações (DEC-075 a DEC-078), parte 1: o levantamento. O encaixe no fluxo
(`dados.md`, `motor.md`, `ia.md`, `arvore.md`, `jornadas.md`, `arquitetura.md`, `administrador.md`) vem depois da
leitura do Jean e do revisor, um PR por documento.

**As marcas:**
- **[confirmado]:** lido hoje na fonte oficial (a documentação da Polar, o acordo da Polar, o resumo do artigo no
  PubMed);
- **[secundário]:** lido hoje numa fonte que não é o fabricante (um parceiro, uma reportagem, um fórum);
- **[não confirmado]:** não deu para ler hoje, ou a fonte não diz.

## Resumo

- **Polar [confirmado]:** a AccessLink v3 é aberta a qualquer pessoa com conta Polar Flow e é **gratuita**. A conexão é
  por OAuth 2.0, com **um escopo só** (`accesslink.read_all`). Avisa por **webhook** assinado e entrega:
  - os treinos, com as amostras e os arquivos FIT, TCX e GPX;
  - a atividade do dia;
  - o sono, com as fases;
  - o Nightly Recharge, com a VFC;
  - a carga cardio (TRIMP) e a frequência cardíaca contínua;
  - os dados físicos: peso, FC máxima e de repouso, limiares e VO2 máx.
- **O que a Polar não entrega [confirmado]:**
  - passada, oscilação vertical e tempo de contato com o solo não existem na API;
  - a **passada dá para calcular** (velocidade ÷ cadência);
  - a oscilação vertical e o tempo de contato só existem com o sensor Stryd, e ficam na plataforma da Stryd, não na
    Polar.
- **Polar, o histórico [confirmado]:** só chegam os treinos enviados **depois** da conexão, e cada treino fica
  disponível por 30 dias. No primeiro dia, a Polar não traz o passado. A regra dos 30 dias continua começando pelo
  `maior_treino_recente` (DEC-068).
- **Zepp:**
  - **[secundário]:** existe uma API oficial com OAuth, usada por parceiros como o Intervals.icu. Ela entrega:
    - os treinos, por webhook, em FIT ou TCX, com a velocidade, a FC, a potência, o GPS e as voltas;
    - os passos, o sono, a FC de repouso e a VFC média da noite (desde 07/2025);
    - o peso e a composição corporal saíram da API em 07/2025.
  - **[não confirmado]:** a documentação, os termos, o prazo e o custo da parceria. O portal (dev.huami.com) só mostra
    isso depois do login de empresa.
- **Os modelos:**
  - **[secundário]:** o Amazfit T-Rex 3 passou a medir o tempo de contato e a oscilação vertical numa atualização de
    09/2025.
  - **[não confirmado]:** se a API da Zepp entrega esses dois números.
- **O que a ciência diz, em uma linha por dado:**
  - a frequência cardíaca do pulso é boa na corrida e pior em outros exercícios;
  - **as calorias do relógio erram muito**: nenhum aparelho ficou abaixo de 20% de erro;
  - o VO2 máx do relógio serve para tendência, não para um número individual;
  - as fases do sono não são confiáveis, mas o tempo total é;
  - a VFC vale pela média de 7 dias contra a linha de base da própria pessoa;
  - a cadência e a passada só se comparam no mesmo ritmo;
  - a potência de corrida pelo pulso da Polar teve baixa repetibilidade.
- **A proposta (opinião):**
  - entram os dados que têm uso. São os da tabela final;
  - não entram os que não têm uso no Toada ou são de território médico: o ECG, o SpO2, a temperatura da pele e do
    corpo, o SleepWise e a FC contínua de 24 horas (Q-168);
  - **as calorias do relógio não substituem o cálculo do motor** (Q-167).

## Como a pesquisa foi feita

- **Polar:** li a documentação da AccessLink v3 inteira, a especificação `swagger.yaml` (a fonte dos nomes dos
  campos), o acordo de licença e as páginas de suporte do Running Index, do Running Power, do Nightly Recharge e do
  Stryd. As páginas de suporte com a lista de modelos compatíveis não abriram por endereço direto (404).
- **Zepp:**
  - o portal `dev.huami.com` abriu, mas é um aplicativo que só mostra a documentação depois do login de empresa. No
    código público da página aparecem o cadastro de empresa (`enterpriseFastTrack`) e o console de parceiros
    (`console.zepp.com/?partner=business`);
  - `docs.zepp.com` e `developer.zepp.com` são do Zepp OS (apps que rodam dentro do relógio), não da API de dados da
    nuvem;
  - por isso, o que se sabe da API da Zepp vem de parceiros e reportagens, com a marca [secundário].
- **Ciência:** os resumos dos artigos foram lidos no PubMed, pelo serviço público do NCBI.

## 1. Polar AccessLink v3

### 1.1 Como conecta [confirmado]

1. O Toada cria um **cliente** em `admin.polaraccesslink.com` com uma conta Polar Flow. A documentação diz: "Any
   registered Polar Flow user can create API client". Recebe o `client_id` e o `client_secret`.
2. A pessoa autoriza pelo OAuth 2.0 (`flow.polar.com/oauth2/authorization`):
   - o código de autorização vale **10 minutos** e só pode ser usado uma vez;
   - o escopo é um só, `accesslink.read_all`, e dá acesso a tudo. Não há escopo por tipo de dado.
3. O token de acesso vale **cerca de 1 ano** (`expires_in: 31535999`, no exemplo da documentação). A documentação não
   descreve renovação por *refresh token*.
4. Depois do token, o Toada **registra a pessoa** (`POST /v3/users`). Sem esse registro, nada chega.
5. A pessoa também precisa ter aceitado os consentimentos obrigatórios da Polar, que ela muda em `account.polar.com`.
6. **Desconectar:** `DELETE /v3/users/{user-id}` tira o registro e revoga o token.

Fontes:
- [AccessLink, introdução e autenticação](https://www.polar.com/accesslink-api/)
- [swagger.yaml](https://www.polar.com/accesslink-api/swagger.yaml)

### 1.2 Como chega [confirmado]

- **Webhook:**
  - os eventos são `EXERCISE`, `SLEEP`, `CONTINUOUS_HEART_RATE`, `SLEEP_WISE_CIRCADIAN_BEDTIME`,
    `SLEEP_WISE_ALERTNESS`, `ACTIVITY_SUMMARY`, `PHYSICAL_INFORMATION` e `NIGHTLY_RECHARGE`;
  - cada aviso vem assinado com HMAC SHA-256, no cabeçalho `Polar-Webhook-Signature`, com a chave secreta dada na
    criação do webhook;
  - para criar o webhook, o endereço tem de responder 200 a um *ping*;
  - se as entregas falharem por **7 dias**, o webhook se desliga sozinho e precisa ser religado.
- **Busca (pull notifications):** `GET /v3/notifications` lista o que há de novo. Serve de conferência quando um aviso
  se perde.
- **Janelas de dados:**

  | Dado | Janela |
  | --- | --- |
  | Treinos (`/v3/exercises`) | Só os enviados ao Polar Flow nos **últimos 30 dias** e **depois** do registro da pessoa no Toada |
  | Atividade do dia | Os últimos 28 dias por padrão; dá para pedir datas até 365 dias atrás, em faixas de até 28 dias. Não diz se vem o que é anterior ao registro [não confirmado] |
  | Sono, Nightly Recharge, SleepWise e Elixir | Os últimos 28 dias |
  | Carga cardio | Os últimos 28 dias, ou um período em dias ou meses |

- **Limites de uso:** a cada 15 minutos, 500 + 20 × o número de pessoas conectadas; a cada 24 horas, 5.000 + 100 × o
  número de pessoas conectadas. Acima disso, a resposta é 429.
- **Formatos:** JSON ou XML nos dados; cada treino também em **FIT, TCX e GPX**.

### 1.3 Os dados, campo por campo [confirmado, `swagger.yaml`]

**Treino** (`exerciseHashId`; com `?samples=true`, `?zones=true` e `?route=true`):

| Campo | O que é |
| --- | --- |
| `sport`, `detailed_sport_info` | O esporte (corrida, bike, musculação e outros) |
| `start_time`, `start_time_utc_offset`, `duration` | Início e duração (ISO 8601) |
| `distance` | Distância em metros |
| `calories` | Calorias do treino (kcal) |
| `heart_rate.average`, `heart_rate.maximum` | FC média e máxima |
| `heart_rate_zones` | O tempo em cada zona, com os limites de FC de cada uma (`lower-limit`, `upper-limit`, `in-zone`) |
| `training_load` | O efeito do treino na pessoa (carga) |
| `training_load_pro` | `cardio-load`, `muscle-load`, `perceived-load`, as interpretações de cada uma e o `user-rpe` (o esforço que a pessoa deu) |
| `running-index` | O Running Index da corrida |
| `fat_percentage`, `carbohydrate_percentage`, `protein_percentage` | De onde vieram as calorias, só nos relógios com "Energy sources" |
| `has_route`, `route` | O GPS: latitude, longitude, tempo, satélites |
| `device`, `device_id` | O relógio usado |
| `samples` | As amostras, por tipo (abaixo) |

**As amostras de um treino** (`sample-type`):

| Código | Amostra | Unidade |
| --- | --- | --- |
| 0 | Frequência cardíaca | bpm |
| 1 | Velocidade | km/h |
| 2 | Cadência (bike) | rpm |
| 3 | Altitude | m |
| 4 | Potência | W |
| 5 | Índice de pedalada | % |
| 6 | Equilíbrio esquerda e direita | % |
| 7 | Pressão do ar | hPa |
| 8 | Cadência de corrida | passos/min |
| 9 | Temperatura | °C |
| 10 | Distância | m |
| 11 | Intervalo RR | ms |

As amostras RR só vêm com as cintas Polar H6, H7, H9 ou H10. As **voltas** não aparecem como campo na API em JSON. Ficam
no arquivo FIT ou TCX [não confirmado o conteúdo das voltas no FIT da Polar].

**Atividade do dia:**
- `steps` (passos);
- `calories` (com o metabolismo de repouso) e `active_calories` (sem ele);
- `active_duration` e `inactive_duration`;
- `daily_activity` (%) e `distance_from_steps`;
- `inactivity_alert_count`;
- amostras de passos e de zona de atividade: dormindo, sentado, leve, moderada, vigorosa e sem uso.

**Sono:**
- início e fim;
- `light_sleep`, `deep_sleep` e `rem_sleep` (segundos; a Polar diz que equivalem a N1+N2, N3 e REM);
- `unrecognized_sleep_stage`;
- `total_interruption_duration`, `short_interruption_duration` e `long_interruption_duration`;
- `continuity` (1 a 5) e `sleep_cycles`;
- `sleep_score` (1 a 100) e as três notas do sono: duração, solidez e regeneração;
- `sleep_charge` (contra os últimos 28 dias);
- `sleep_goal` e `sleep_rating` (a nota que a própria pessoa deu);
- `hypnogram` (a fase a cada 30 segundos);
- a FC a cada 5 minutos.

**Nightly Recharge:** tudo medido nas 4 horas que começam 30 minutos depois de adormecer.
- `heart_rate_avg` (FC média);
- `beat_to_beat_avg` (intervalo médio entre batimentos, em ms);
- `heart_rate_variability_avg` (VFC, em ms);
- `breathing_rate_avg` (respirações por minuto);
- `ans_charge` e `ans_charge_status` (1 a 5, contra o normal da pessoa);
- `nightly_recharge_status`;
- a VFC e a respiração a cada 5 minutos.

**Carga cardio:**
- `cardio_load` (TRIMP do dia);
- `strain` (a média diária dos últimos 7 dias);
- `tolerance` (a média dos últimos 28 dias);
- `cardio_load_ratio` (`strain` ÷ `tolerance`);
- `cardio_load_level` (o quanto a sessão pesou contra os últimos 90 dias).

**Físico:**
- `weight` e `weight-source` (medido ou digitado pela pessoa);
- `height`;
- `maximum-heart-rate` e `resting-heart-rate`;
- `aerobic-threshold` e `anaerobic-threshold`;
- `vo2-max`.

**Outros:**
- FC contínua (a cada 5 minutos, o dia todo);
- **SleepWise**: o estado de alerta previsto por hora e a janela de sono;
- **Elixir**: a temperatura do corpo e da pele no sono, o contato com a pele, o ECG de pulso e o SpO2 (teste
  pontual).

### 1.4 Quais relógios e sensores

- **Running Power da Polar** [confirmado]: é calculada no pulso "com base na velocidade e no gradiente de altitude",
  sem sensor no pé. Não é uma medida de força ([Polar, Running Power](https://www.polar.com/en/smart-coaching/running-power)).
- **Running Index** [confirmado]: sai em toda corrida com:
  - FC medida e GPS (ou o sensor de passada calibrado);
  - mais de 12 minutos e mais de 6 km/h;
  - FC acima de 30% da reserva.

  A própria Polar diz para olhar a média móvel de 4 semanas, e não a corrida isolada
  ([Polar, Running Index](https://support.polar.com/en/support/tips/Running_Index_feature)).
- **Stryd com relógio Polar** [confirmado]:
  - no relógio e no Flow aparecem só potência, ritmo, altitude, cadência e distância, e o TCX exportado só leva isso;
  - o tempo de contato com o solo, a oscilação vertical e a rigidez da perna ficam na plataforma da Stryd
    (PowerCenter), não na Polar
    ([Polar, Stryd](https://support.polar.com/ie-en/how-to-use-grit-x-vantage-with-stryd-running-power-meter)).
- **Passada, oscilação vertical e tempo de contato com o solo:** não existem na API da Polar [confirmado: não estão nas
  amostras]. A passada média dá para calcular no Toada: velocidade (m/min) ÷ cadência (passos/min).
- **Os modelos que têm FC contínua, SleepWise e Elixir:** a documentação aponta para páginas de suporte com a lista,
  que não abriram [não confirmado]. O site da Polar lista hoje Vantage V3, Vantage M3, Grit X2, Pacer, Pacer Pro, Ignite
  3 e outros [confirmado que existem; não confirmado o que cada um mede].

### 1.5 Os termos (acordo de licença) [confirmado]

Fonte: [Polar API Limited License Agreement](https://www.polar.com/en/legal/polar-api-agreement).

- **Custo:** gratuito "no momento"; a Polar pode passar a cobrar (seção 6).
- **Uso:** a licença é para desenvolver o app e não deixa vender os dados nem criar um serviço que concorra com o
  ecossistema da Polar. O "propósito principal" do app deve ser "estender e melhorar a experiência" da pessoa (seção
  2.2).
- **Os dados (seção 3):**
  - só com a **autorização explícita** da pessoa;
  - nenhum dado vai para "fontes externas" sem permissão explícita. Isso alcança a OpenAI, que lê o treino para a Dani (depois: a DEC-186 trocou pela Anthropic);
  - o app diz com clareza quais dados busca e se guarda;
  - tem política de privacidade;
  - **cita a Polar como fonte** sempre que mostra um dado, ou um dado derivado dele, como mandam as diretrizes de marca
    da Polar. As diretrizes não abriram hoje [não confirmado o texto].
- **Quando a pessoa sai ou pede (seção 3.3):** o Toada para de acessar, revoga o token e o apaga do banco. O acordo
  manda apagar o **token**. O que fazer com os treinos já importados fica com a lei e a política do Toada (LGPD).
- **IA:** o acordo não fala de IA nem de aprendizado de máquina [confirmado: não há essa palavra]. Vale a regra geral da
  autorização explícita e das fontes externas.
- **Papel:** quem usa a AccessLink também é **controlador** dos dados (seção 5.3).
- **A Polar pode cortar o acesso** de qualquer um, a qualquer momento, "por qualquer motivo ou nenhum" (seção 8.3).
  Encerrado o acordo, o Toada apaga os dados (seção 8.4).
- **Lei:** a da Finlândia, e o texto que vale é o em inglês (seção 13.7). A responsabilidade da Polar fica limitada a 500
  euros.
- **Marca:** o Toada pode dizer que funciona com a Polar, seguindo as diretrizes; não pode usar a marca da Polar em
  propaganda sem autorização escrita (seção 7).

## 2. Zepp (Amazfit)

> **Saiu (DEC-203):** o cadastro da parceria é de empresa (seção 2.6), e o Toada não tem CNPJ: a integração não será
> pedida. As seções 2.1 a 2.6 ficam só como registro.

### 2.1 O que existe

- **O portal** [confirmado]:
  - `dev.huami.com` é o "Zepp Open Platform" (华米开放平台);
  - a descrição oficial diz que oferece "dados, aplicativos inteligentes e acesso de dispositivos IoT" a parceiros;
  - o código da página leva ao cadastro de **empresa** (`#/user/register/auth/enterpriseFastTrack`) e ao console de
    parceiros (`console.zepp.com/?partner=business`);
  - a documentação da API, os termos e o processo só aparecem depois do login [não confirmado].
- **Parceiros que usam a API oficial** [secundário]:
  - o **Intervals.icu** anunciou em 25/06/2025 que trabalhou "junto com o time da Zepp" e lançou a conexão por OAuth
    ([fórum do Intervals.icu](https://forum.intervals.icu/t/amazfit-zepp-support-available/107652));
  - o **ZeppBridge 3.0** (software aberto, 16/10/2026) passou a funcionar "pela Zepp Open Platform como app parceiro"
    ([Gadgets & Wearables](https://gadgetsandwearables.com/2026/10/16/amazfit-zeppbridge-chatgpt-ai-coaching/));
  - o ZeppBridge é um projeto aberto, e isso põe em dúvida se a parceria é **só** para empresa [não confirmado].
- **Fontes que dizem que não há API pública** [secundário]: a vitalera escreve que a Huami "não publica uma API para
  desenvolvedores" e usa o caminho do aplicativo, com e-mail e senha da pessoa
  ([vitalera](https://docs-v2.vitalera.io/device-integrations/amazfit)). Esse caminho **não serve ao Toada**: pede a
  senha da pessoa, não é oficial e pode quebrar.
- **Opinião:** os dois relatos não se contradizem. A API existe, mas é **fechada a parceiros aprovados** e sem
  documentação pública.

### 2.2 Os dados [secundário, pelo Intervals.icu e pelo ZeppBridge]

- **Treinos** (corrida, bike, com potenciômetro):
  - chegam como arquivo **FIT** (antes, TCX) com a velocidade, a FC, a potência, o GPS e as voltas;
  - em 10/2025, o Intervals.icu relatou um defeito nas voltas do FIT da Zepp e fez um conserto do lado dele;
  - as calorias de alguns aparelhos não vinham até 08/2025.
- **Bem-estar:**
  - passos, sono e FC de repouso;
  - **VFC média durante o sono**, desde 18/07/2025;
  - a "prontidão" (*readiness*) foi anunciada para o futuro [não confirmado se já existe].
- **Corpo:** em 11/07/2025, a Zepp avisou ao Intervals.icu que os produtos de corpo (balanças) foram descontinuados e
  que **o peso e a gordura saíram da API**.
- **Outros, pelo ZeppBridge:** carga de treino, recuperação, estresse e SpO2, "conforme o aparelho" [secundário; não
  confirmado se vêm pela API oficial].
- **Agregadores:** o Terra e o Spike dizem integrar Amazfit e Zepp
  ([Terra](https://tryterra.co/integrations/zepp), [Spike](https://www.spikeapi.com/integrations/amazfit)). Não servem
  ao Toada: põem mais um terceiro com os dados de saúde, e a DEC-075 é pela parceria direta.

### 2.3 Como chega [secundário]

- **Treinos:** por **webhook**, "segundos depois do envio" do relógio ao app da Zepp.
- **Conferência:** o Intervals.icu busca os últimos 28 dias uma vez por dia, para pegar avisos perdidos. Ele também tem
  um botão para baixar treinos mais antigos, então a Zepp entrega **histórico** na conexão [secundário; o limite não é
  conhecido].
- **Bem-estar:** por busca, várias vezes ao dia.
- **Limites de uso:** [não confirmado].

### 2.4 Os modelos e os sensores

- **A página de tecnologia da Amazfit** [confirmado] fala de potência de corrida, tempo de contato com o solo (com o
  equilíbrio entre os pés) e oscilação vertical. Não fala de passada
  ([Amazfit, tecnologia de corrida](https://us.amazfit.com/pages/amazfit-technology-page-running-technology)).
- **Amazfit T-Rex 3** [secundário]:
  - uma atualização de 09/2025 passou a medir o tempo de contato com o solo e a oscilação vertical (com a razão
    vertical), a cada 10 segundos, pelo pulso;
  - não mede o equilíbrio entre os pés;
  - a reportagem não avaliou a precisão
    ([Notebookcheck](https://www.notebookcheck.net/Amazfit-T-Rex-3-A-closer-look-at-a-new-feature.1126598.0.html)).
- **Outros modelos** (Balance, Cheetah, Active, Bip, Helio Strap): [não confirmado] o que cada um mede.
- **Se a API entrega a oscilação vertical e o tempo de contato:** [não confirmado]. O arquivo FIT tem campo para os
  dois. Só saberemos com a documentação da parceria.

### 2.5 Os termos [não confirmado]

O acordo da parceria não é público. O que perguntar à Zepp está na seção 2.6.

### 2.6 O processo da parceria

- **O que se sabe:**
  - o cadastro é de empresa, pelo portal [confirmado no código do portal];
  - o Intervals.icu levou meses de conversa com o "time da Zepp" [secundário].
- **Prazo, custo e documentos exigidos:** [não confirmado].
- **O que deixar pronto antes de pedir (opinião, pelo que a Polar e a LGPD pedem):**
  - o CNPJ;
  - o site com a política de privacidade e os termos de uso;
  - a descrição do Toada e do uso de cada dado (a tabela da seção 4);
  - o endereço de retorno do OAuth e o do webhook (o servidor da Fase 3);
  - o texto do consentimento de conexão.
- **O que perguntar à Zepp:**
  1. Quais dados e campos a API entrega, e se há escopo por tipo.
  2. Se o FIT traz a dinâmica de corrida (tempo de contato, oscilação vertical, passada).
  3. Quanto histórico vem na conexão.
  4. Os limites de uso.
  5. Se é permitido mandar os dados a um serviço de IA (a OpenAI; depois, a DEC-186 trocou pela Anthropic) para responder à própria pessoa.
  6. O que fazer com os dados quando a pessoa desconecta.
  7. As exigências de marca.
  8. Prazo e custo.

## 3. O que a ciência diz

| Dado | O que vale | O que é ruído | Fonte |
| --- | --- | --- | --- |
| FC no treino (pulso) | Boa na corrida em esteira (concordância 0,88 a 0,93) | Pior em bike, elíptico e musculação; a cinta no peito é a referência (0,996) | [Gillinov 2017](https://pubmed.ncbi.nlm.nih.gov/28709155/) [confirmado no resumo] |
| FC no treino (fontes de erro) | — | Movimento e diferença entre aparelhos; o tom de pele não mudou a precisão nesse estudo | [Bent 2020](https://pubmed.ncbi.nlm.nih.gov/32047863/) [confirmado no resumo] |
| FC no mesmo ritmo | A FC submáxima (média de 30 a 60 s no mesmo esforço) é um dos melhores marcadores de forma. Ler contra o erro da medida e a menor mudança que importa, e com o contexto | Calor, sono, cansaço e cafeína mudam a FC | [Buchheit 2014](https://pubmed.ncbi.nlm.nih.gov/24578692/) [confirmado no resumo]; a lista dos fatores é opinião |
| VFC | Médias de vários dias e a "impressão digital" de cada pessoa. VFC subindo combina com mais forma; caindo, com cansaço, mas em atletas de elite já se viu o contrário | Um dia isolado | [Plews 2013](https://pubmed.ncbi.nlm.nih.gov/23852425/), [Buchheit 2014](https://pubmed.ncbi.nlm.nih.gov/24578692/) [confirmado no resumo] |
| Sono | O tempo total e a detecção de sono (sensibilidade de 0,93 ou mais) | A detecção de vigília (especificidade de 0,18 a 0,54), as fases ("inconsistentes") e as noites ruins | [Chinoy 2021](https://pubmed.ncbi.nlm.nih.gov/33378539/), [de Zambotti 2019](https://pubmed.ncbi.nlm.nih.gov/30789439/) [confirmado no resumo] |
| Calorias | — | Nenhum de 7 relógios ficou abaixo de **20%** de erro; nenhuma marca foi precisa | [Shcherbina 2017](https://pubmed.ncbi.nlm.nih.gov/28538708/), [Fuller 2020](https://pubmed.ncbi.nlm.nih.gov/32897239/) [confirmado no resumo] |
| Passos | Precisos no laboratório nas marcas mais estudadas | Varia por marca e modelo | [Fuller 2020](https://pubmed.ncbi.nlm.nih.gov/32897239/) [confirmado no resumo] |
| VO2 máx do relógio | Com algoritmo de exercício: viés de cerca de 0, mas o erro individual vai de −9,9 a +9,7 ml/kg/min | Com algoritmo de repouso, superestima (+2,2; de −13 a +17). Serve para tendência, não para um número individual | [Molina-Garcia 2022](https://pubmed.ncbi.nlm.nih.gov/35072942/) [confirmado no resumo] |
| Cadência | +5% a +10% da cadência preferida diminui a carga no joelho e no quadril, a passada e o sobe e desce do corpo | Ela muda com a velocidade, então só se compara no mesmo ritmo | [Heiderscheit 2011](https://pubmed.ncbi.nlm.nih.gov/20581720/), [Schubert 2014](https://pubmed.ncbi.nlm.nih.gov/24790690/) [confirmado no resumo] |
| Passada | Ficar perto da passada preferida (até 3% menor) faz bem à economia | "Passada maior" nem sempre é melhora; no mesmo ritmo, cadência maior dá passada menor | [Moore 2016](https://pubmed.ncbi.nlm.nih.gov/26816209/) [confirmado no resumo] |
| Oscilação vertical | Menor oscilação vertical se associa a melhor economia; a oscilação da pelve no contato entrou na equação que explicou 39% da economia | O valor medido no pulso não foi validado nesses estudos | [Moore 2016](https://pubmed.ncbi.nlm.nih.gov/26816209/), [Folland 2017](https://pubmed.ncbi.nlm.nih.gov/28263283/) [confirmado no resumo] |
| Tempo de contato com o solo | Medido pelo sensor no pé (Stryd), bate com a placa de força | Pelo pulso, sem validação encontrada [não confirmado] | [Imbach 2020](https://pubmed.ncbi.nlm.nih.gov/32698464/) [confirmado no resumo] |
| Potência de corrida | O sensor no pé (Stryd) foi o mais repetível (variação de 4,3% ou menos) | A potência de pulso da Polar teve **baixa repetibilidade** | [Cerezuela-Espejo 2021](https://pubmed.ncbi.nlm.nih.gov/32212955/) [confirmado no resumo] |
| Carga (razão aguda/crônica) | — | Não há evidência para usar a razão aguda/crônica na gestão de carga nem para prever lesão. A `cardio_load_ratio` da Polar é desse tipo | [Impellizzeri 2020](https://pubmed.ncbi.nlm.nih.gov/32502973/) [confirmado no resumo] |

**A regra que sai daí (opinião):** a Dani só fala em melhora quando a mudança passa do ruído e foi medida em condições
parecidas: mesmo ritmo (ou mesma faixa de ritmo), mesmo tipo de treino, de preferência mesmo percurso, e olhando a
tendência de várias sessões, nunca uma só. O número da menor mudança que importa para cada dado sai do protocolo de
análise, para o CREF assinar (parte 2).

## 4. Cada dado no Toada

As peças do motor (`motor.md`) e os protocolos (`conhecimento/`) citados são os de hoje. O que muda neles entra no
encaixe, com DEC.

### 4.1 Corrida e bike

- **Distância, duração, ritmo, velocidade e subida** (Polar e Zepp):
  - **Para que serve:**
    - preenche `atividade_corrida` e `atividade_bike` (T6), sem digitar;
    - dá o **maior treino dos últimos 30 dias** para o limite 9 (`corrida.md`, regra 3), agora medido;
    - entra na carga da semana (peça 13) e em E4.
  - **Ciência:** o GPS do relógio é a medida de referência que o Toada tem; a de antes era a da pessoa.
  - **Sem o dado:** a pessoa digita, como hoje.
  - **Na Polar:** o histórico começa no dia da conexão. Na primeira semana, segue o começo da faixa do
    `maior_treino_recente` (DEC-068).
- **FC média e máxima, e o tempo nas zonas** (Polar e Zepp):
  - **Para que serve:**
    - a **análise da sessão** pela Dani: a FC no mesmo ritmo, comparada com as corridas parecidas;
    - as zonas medidas ao lado das zonas da fala e do esforço (DEC-059). A FC passa a ser medida, não por fórmula.
  - **Ciência:** a FC do pulso é boa na corrida e pior na bike (Gillinov 2017). Os limites das zonas da Polar vêm da FC
    máxima que a pessoa pôs no Polar Flow.
  - **Sem o dado:** valem só a fala e o esforço, como hoje.
- **Amostras de FC e velocidade** (Polar: códigos 0 e 1; Zepp: FIT):
  - **Para que serve:**
    - comparar trechos no mesmo ritmo (a FC a 6:00/km hoje contra a de 4 semanas atrás);
    - ver se a FC sobe no mesmo ritmo ao longo do treino (o cansaço do longão);
    - achar a FC de recuperação depois de um tiro.
  - **Ciência:** a FC submáxima no mesmo esforço é um dos melhores marcadores (Buchheit 2014).
  - **Sem o dado:** a comparação fica pelo esforço da pessoa e pelo ritmo médio.
- **Cadência de corrida** (Polar: código 8; Zepp: FIT [secundário]):
  - **Para que serve:**
    - a análise: "a cadência subiu de 162 para 168 no mesmo ritmo";
    - o protocolo de análise pode sugerir subir 5% a 10% só a quem tem dor de joelho registrada e com o CREF.
  - **Ciência:** Heiderscheit 2011 e Schubert 2014.
  - **Sem o dado:** não aparece.
- **Passada** (calculada: velocidade ÷ cadência; a Zepp pode trazer pronta [não confirmado]):
  - **Para que serve:** a análise, sempre junto da cadência e do ritmo. A Dani **não** comemora passada maior sozinha:
    no mesmo ritmo, cadência maior dá passada menor, e isso pode ser bom (Moore 2016).
  - **Sem o dado:** não aparece.
- **Oscilação vertical e tempo de contato com o solo** (só alguns modelos Amazfit, se a API trouxer [não confirmado]; a
  Polar não tem):
  - **Para que serve:** a análise da técnica, como tendência de várias corridas no mesmo ritmo.
  - **Ciência:** a associação com a economia é real (Moore 2016, Folland 2017), mas a medida do pulso não foi validada.
    Opinião: mostrar como tendência, com o aviso "medido pelo relógio", e nunca basear uma sugestão só nisso.
  - **Sem o dado:** não aparece, e é o caso de quase todos (toda a Polar e a maioria das Amazfit).
- **Potência de corrida** (Polar pelo pulso; Amazfit; Stryd pelo relógio):
  - **Para que serve:** mostrar, sem basear a análise nela. A potência de pulso da Polar teve baixa repetibilidade
    (Cerezuela-Espejo 2021).
  - **Sem o dado:** não aparece.
- **Potência, cadência e equilíbrio na bike** (Polar: códigos 2, 4, 5 e 6, com potenciômetro):
  - **Para que serve:** a análise do pedal e a evolução na bike (a potência média no mesmo percurso; o FTP fica no Modo
    profissional, como em `bike.md`).
  - **Ciência:** o potenciômetro da bike mede força de verdade (opinião; não pesquisado nesta rodada).
  - **Sem o dado:** a bike fica pela FC, pela velocidade e pelo esforço.
- **Running Index** (Polar) e **VO2 máx** (Polar, `vo2-max`; Amazfit):
  - **Para que serve:** a **tendência** em Evolução (E4), pela média de 4 semanas, como manda a própria Polar.
  - **Ciência:** o erro individual é grande (Molina-Garcia 2022). Opinião: nunca usar como número da pessoa nem para
    montar o plano.
  - **Sem o dado:** o teste de campo (E9, DEC-060) segue como a medida do Toada.
- **Rota (GPS):**
  - **Para que serve:** saber se duas corridas foram no **mesmo percurso**, para comparar o que é comparável.
  - **Opinião:** guardar só o necessário, porque a rota mostra onde a pessoa mora e treina. O ZeppBridge, por exemplo,
    tira o GPS por padrão antes de mandar à IA.
  - **Sem o dado:** a comparação fica pela distância e pela subida.
- **Voltas e trechos** (FIT ou TCX):
  - **Para que serve:** analisar os tiros de um intervalado ("os 4 tiros saíram no mesmo ritmo, e a FC do último foi
    6 bpm maior").
  - **Sem o dado:** a análise fica no treino inteiro.
- **Carga** (Polar: `cardio-load`, `muscle-load`, `strain`, `tolerance`, `cardio_load_ratio`; Zepp: carga de treino
  [secundário]):
  - **Para que serve:** pouco. A carga do Toada continua **esforço × minutos** (DEC-063), igual para todos e para quem
    não tem relógio. O TRIMP da Polar pode aparecer ao lado, como "a carga pelo relógio".
  - **A razão `strain` ÷ `tolerance` não entra:** é a razão aguda/crônica, sem evidência (Impellizzeri 2020), e a
    DEC-063 já diz que a carga "nunca vira risco de lesão".
- **Calorias do treino** (Polar e Zepp):
  - **Hoje:** `motor.md` (peça 7), `necessidades.md` e `energia-disponivel.md` dizem que, com integração, usa o número
    medido.
  - **Ciência:** erro de 20% ou mais em todos os relógios (Shcherbina 2017, Fuller 2020).
  - **Opinião:** manter o cálculo pelo MET e pelos minutos, e mostrar o número do relógio só como referência (Q-167).
    Isso protege a energia disponível (limite 12), que um número inflado esconderia.
  - **Sem o dado:** o MET, como hoje.

### 4.2 Musculação e outros esportes

- **Duração, FC e esporte** (Polar e Zepp):
  - **Para que serve:** a duração confere os minutos da carga da sessão; a FC mostra a intensidade.
  - **Ciência:** a FC do pulso é pior nesses exercícios (Gillinov 2017).
  - **O que não vem:** as séries, as repetições e as cargas não vêm do relógio. A pessoa registra em T3, como hoje.
  - **Sem o dado:** sem mudança.
- **Esforço que a pessoa deu no relógio** (Polar: `user-rpe`):
  - **Para que serve:** já preencher o esforço da sessão; a pessoa só confirma.
  - **Sem o dado:** a pessoa dá o esforço no Toada (T4).

### 4.3 Atividade do dia

- **Passos e tempo ativo** (Polar e Zepp):
  - **Para que serve:** o "fora do treino, seu dia é…" (passo 11) vira **inferido e confirmado** (DEC-062). Se os
    passos mostram outro nível, a Dani pergunta se mudou. Também entra em `passos` e no resumo da semana.
  - **Ciência:** passos são bem medidos (Fuller 2020).
  - **Sem o dado:** segue o que a pessoa disse no passo 11.
- **Calorias do dia** (`calories`, `active_calories`): não entram, pelo mesmo motivo das calorias do treino (Q-167).
- **Zonas de atividade** (dormindo, sentado, leve…): sem uso no Toada. Proposta: não importar.

### 4.4 Sono

- **Duração** (Polar e Zepp):
  - **Para que serve:**
    - preenche `sono` sem perguntar;
    - entra nos sinais do deload (peça 14: "sono caindo");
    - a Dani usa para explicar um treino ruim ("você dormiu 5 h nas duas últimas noites");
    - fica a regra de `ciencia.md`: menos de 6 h sugere treino mais leve.
  - **Ciência:** o tempo total é o que o relógio mede bem (Chinoy 2021).
  - **Sem o dado:** a pergunta da manhã, opcional, como hoje.
- **Fases, `sleep_score`, `continuity` e o hipnograma:**
  - **Opinião:** não mostrar as fases como dado. São "inconsistentes" (Chinoy 2021) e viram ansiedade sem uso.
  - A nota do sono da Polar pode entrar só como contexto da Dani, com a fonte, se o Jean quiser (Q-168).
- **`sleep_rating`** (a nota que a pessoa deu no relógio): preenche `qualidade_sono` sem perguntar de novo.

### 4.5 Recuperação

- **VFC da noite** (Polar: `heart_rate_variability_avg`; Zepp: VFC média do sono, desde 07/2025 [secundário]):
  - **Para que serve:**
    - a média de 7 dias contra a linha de base da própria pessoa (as 4 semanas anteriores) entra nos sinais do deload;
    - a Dani explica uma semana ruim com ela;
    - nunca é um alerta sozinho.
  - **Ciência:** Plews 2013 e Buchheit 2014.
  - **Sem o dado:** os sinais de hoje (esforço, disposição, sono, dor).
- **FC de repouso** (Polar: FC média da noite e `resting-heart-rate`; Zepp: FC de repouso):
  - **Para que serve:**
    - `fc_repouso` (hoje "Integração ou Pessoa");
    - a tendência entra junto com a VFC;
    - a reserva de FC para as zonas, quando a pessoa usa FC.
  - **Sem o dado:** a pessoa pode medir e digitar, ou fica vazio.
- **Nightly Recharge** (`ans_charge`, `nightly_recharge_status`):
  - **Para que serve:** a Dani pode citar ("o seu relógio marcou recuperação abaixo do normal"), com a fonte. O Toada
    não refaz a conta da Polar.
  - **Sem o dado:** não aparece.
- **Respiração na noite** (`breathing_rate_avg`): sem uso no Toada. Proposta: não importar (Q-168).

### 4.6 Corpo

- **Peso:**
  - na Polar, `weight` com `weight-source`: se for "digitado", é o mesmo número que a pessoa já dá ao Toada;
  - na Zepp, saiu da API em 07/2025 [secundário].
  - **Opinião:** o peso continua pela pessoa. O da Polar só entra se for medido, e com a fonte.
- **Composição corporal:** não vem de nenhuma das duas hoje. A bioimpedância continua pelo relatório (DEC-066).
- **FC máxima, limiares e VO2 máx** (Polar, `physical-information`):
  - a FC máxima que a pessoa pôs no Polar Flow pode sugerir as zonas por FC, com o aviso;
  - os limiares só entram no Modo profissional, se o protocolo pedir.

### 4.7 Segurança

- **Os sinais de risco continuam pela fala da pessoa** (dor no peito, falta de ar, desmaio: DEC-071; rabdomiólise:
  DEC-070).
- **Opinião:** a FC do relógio **não dispara alerta sozinha**. O erro do pulso dá alarme falso, e um alerta errado de
  coração é pior que nenhum. O que dá para usar:
  - a FC acima da FC máxima conhecida da pessoa vira pergunta da Dani ("como você se sentiu?"), não alerta;
  - a FC de repouso muito acima da linha de base por vários dias, junto com sintomas ditos pela pessoa, entra na
    resposta da seção 7 de `ia.md`. Sem sintoma, a Dani só sugere um dia leve.
- **ECG de pulso e SpO2** (Polar Elixir): **não importar**. Interpretar ECG é território médico (`regulacao.md`), o
  teste é pontual e sem uso no fluxo. A pessoa vê no app da Polar (Q-168).
- **Temperatura do corpo e da pele:** não importar. Não tem uso, e a temperatura da pele no sono pode revelar ciclo e
  gestação, dado sensível sem pedido (Q-168).

### 4.8 De 14 a 17 (DEC-012)

- **Opinião:** o adolescente vê a análise da corrida e da bike como o adulto (ritmo, FC, cadência, evolução), porque é
  sobre desempenho e não sobre o corpo.
- **Nunca vê:**
  - calorias (DEC-063);
  - o VO2 máx comparado com normas de idade;
  - qualquer leitura que fale de peso.
- **O responsável:** o que ele vê segue as regras de hoje (DEC-064 e DEC-069). Se ele autoriza a conexão do relógio é a
  Q-171.

## 5. A tabela

Confiança: **alta** (medida boa e documentada), **média** (boa só em certas condições, ou só por fonte secundária),
**baixa** (erro grande ou sem validação).

| Dado | De onde vem | Para que serve no Toada | Onde aparece | Confiança |
| --- | --- | --- | --- | --- |
| Distância, duração, ritmo, subida | Polar, Zepp, pessoa | Preencher o treino; maior dos últimos 30 dias (limite 9); carga da semana | T6, T5, E4 | Alta |
| FC média, máxima e zonas | Polar, Zepp | Análise da sessão; zonas medidas ao lado das da fala (DEC-059) | Análise da sessão, E4 | Média (corrida alta; bike e musculação menor) |
| Amostras de FC e velocidade | Polar, Zepp (FIT) | FC no mesmo ritmo; subida da FC no longão; recuperação depois do tiro | Análise da sessão, E4 | Média |
| Cadência de corrida | Polar, Zepp (FIT) | Análise da técnica no mesmo ritmo | Análise da sessão, E4 | Média |
| Passada | Calculada; Zepp [não confirmado] | Análise, sempre com cadência e ritmo | Análise da sessão | Média |
| Oscilação vertical, tempo de contato | Alguns Amazfit [não confirmado na API] | Tendência da técnica, com aviso | Análise da sessão, E4 | Baixa |
| Potência de corrida | Polar (pulso), Amazfit, Stryd | Mostrar; não basear análise | Análise da sessão | Baixa (pulso) |
| Potência e cadência na bike | Polar, Zepp (com potenciômetro) | Análise do pedal; evolução na bike | Análise da sessão, E4 | Alta (potenciômetro) |
| Running Index, VO2 máx | Polar, Amazfit | Tendência de 4 semanas | E4 | Baixa no indivíduo |
| Rota | Polar, Zepp | Saber se foi o mesmo percurso | Análise (comparação) | Alta |
| Voltas e trechos | Polar, Zepp (FIT) | Análise do intervalado | Análise da sessão | Média (defeito relatado na Zepp) |
| Carga cardio (TRIMP) | Polar; Zepp [secundário] | Referência ao lado da carga do Toada | E4 | Média |
| Razão `strain`/`tolerance` | Polar | Não entra | — | Sem evidência |
| Calorias do treino e do dia | Polar, Zepp | Só referência; o motor segue pelo MET (Q-167) | Análise da sessão | Baixa |
| Esforço no relógio (`user-rpe`) | Polar | Preencher o esforço da sessão | T4 | Alta (é da pessoa) |
| Passos, tempo ativo | Polar, Zepp | Confirmar o nível fora do treino (DEC-062); resumo da semana | Hoje, E5 | Alta |
| Duração do sono | Polar, Zepp, pessoa | `sono`; sinais do deload; explicar treino ruim | Pergunta da manhã, E5 | Alta |
| Fases e nota do sono | Polar, Zepp | Só contexto, se o Jean quiser (Q-168) | Conversa | Baixa |
| VFC da noite | Polar; Zepp (desde 07/2025) | Média de 7 dias contra a linha de base; sinais do deload | E5, conversa | Média |
| FC de repouso | Polar, Zepp, pessoa | `fc_repouso`; tendência; reserva para as zonas | E5 | Média |
| Nightly Recharge | Polar | Citado pela Dani, com a fonte | Conversa | Média |
| Peso | Polar (medido ou digitado), pessoa | Só se medido, com a fonte | E2 | Média |
| FC máxima, limiares | Polar | Zonas por FC, com aviso; limiares no Modo profissional | T5 | Média |
| ECG, SpO2, temperatura, SleepWise, FC de 24 h, respiração | Polar | Não entram (Q-168) | — | — |

```mermaid
flowchart LR
    R["Relógio<br/>(Polar ou Zepp)"] --> W["Treino importado"]
    R --> D["Dia e noite<br/>(passos, sono, VFC, FC de repouso)"]
    W --> M["Motor: limite 9,<br/>carga da semana"]
    W --> A["Dani: análise da sessão<br/>contra as parecidas"]
    D --> S["Sinais do deload<br/>e da semana"]
    D --> A
    A --> E["Evolução (E4, E5)"]
    P["Pessoa (sem relógio)"] --> M
    P --> S
```

## 6. O que o encaixe precisa decidir (para a parte 2)

Lista curta, sem decidir aqui:

- `dados.md`:
  - os campos novos: as amostras, a cadência, a passada calculada, a VFC, o esforço do relógio, a fonte de cada
    registro;
  - a origem "Integração" passa a dizer Polar ou Zepp;
  - `consentimentos` ganha um item por relógio.
- `motor.md`:
  - a regra que junta o treino digitado com o importado (o mesmo dia, o mesmo esporte, horários que se cruzam) e
    escolhe a fonte;
  - as calorias pelo MET (Q-167);
  - a VFC e o sono nos sinais do deload;
  - o limite 9 com a distância medida.
- `ia.md`: a análise da sessão. Compara com as sessões parecidas (o mesmo tipo, a faixa de ritmo, o mesmo percurso)
  pelo protocolo novo, com o "por quê" e a fonte de cada número.
- **Treino e Evolução:** o treino importado em T6 (só confirmar); a análise da sessão; a evolução da corrida e da bike
  em E4.
- **Apps conectados (V9):** conectar, o consentimento de cada relógio, desconectar e a escolha entre manter ou apagar
  os treinos importados.
- **Arquitetura:** os workflows 43 em diante:
  - o OAuth;
  - o webhook da Polar, com a assinatura conferida;
  - a busca da Zepp;
  - os tokens guardados cifrados;
  - a conferência diária pelas *pull notifications* da Polar;
  - a exclusão ao desconectar.
- **Administrador:** o estado de cada integração (webhook ativo, tokens a vencer, falhas).

## Fontes

Todas consultadas em 20/11/2026.

- Polar:
  - [AccessLink API v3, documentação](https://www.polar.com/accesslink-api/)
  - [swagger.yaml](https://www.polar.com/accesslink-api/swagger.yaml)
  - [acordo de licença da API](https://www.polar.com/en/legal/polar-api-agreement)
  - [Running Index](https://support.polar.com/en/support/tips/Running_Index_feature)
  - [Running Power](https://www.polar.com/en/smart-coaching/running-power)
  - [Nightly Recharge](https://www.polar.com/en/smart-coaching/nightly-recharge)
  - [Stryd com a Polar](https://support.polar.com/ie-en/how-to-use-grit-x-vantage-with-stryd-running-power-meter)
  - [exemplo oficial em Python](https://github.com/polarofficial/accesslink-example-python)
- Zepp e Amazfit:
  - [Zepp Open Platform (portal)](https://dev.huami.com)
  - [Amazfit, tecnologia de corrida](https://us.amazfit.com/pages/amazfit-technology-page-running-technology)
  - [Intervals.icu, anúncio e conversa (06/2025 a 11/2025)](https://forum.intervals.icu/t/amazfit-zepp-support-available/107652)
  - [Gadgets & Wearables, ZeppBridge 3.0 (16/10/2026)](https://gadgetsandwearables.com/2026/10/16/amazfit-zeppbridge-chatgpt-ai-coaching/)
  - [Notebookcheck, T-Rex 3 (09/2025)](https://www.notebookcheck.net/Amazfit-T-Rex-3-A-closer-look-at-a-new-feature.1126598.0.html)
  - [vitalera](https://docs-v2.vitalera.io/device-integrations/amazfit)
  - [Terra](https://tryterra.co/integrations/zepp)
  - [Spike](https://www.spikeapi.com/integrations/amazfit)
- Ciência (resumos no PubMed):
  - Heiderscheit 2011 (20581720)
  - Schubert 2014 (24790690)
  - Moore 2016 (26816209)
  - Folland 2017 (28263283)
  - Imbach 2020 (32698464)
  - Cerezuela-Espejo 2021 (32212955)
  - Gillinov 2017 (28709155)
  - Bent 2020 (32047863)
  - Plews 2013 (23852425)
  - Buchheit 2014 (24578692)
  - Chinoy 2021 (33378539)
  - de Zambotti 2019 (30789439)
  - Molina-Garcia 2022 (35072942)
  - Shcherbina 2017 (28538708)
  - Fuller 2020 (32897239)
  - Impellizzeri 2020 (32502973)

## Questões abertas para o Jean

> **Fechamento da Fase 2 (21/11/2026):** todas as questões abaixo já foram respondidas (a decisão de cada uma está na
> tabela "Respondidas" de [questoes-abertas.md](../questoes-abertas.md)) ou viraram tarefas do Jean. Ficam aqui como
> registro da pesquisa.

- **Q-167** As calorias do treino vindas do relógio erram 20% ou mais. O motor mantém o cálculo pelo MET e mostra o
  número do relógio só como referência? Isso muda `motor.md` (peça 7), `necessidades.md` e `energia-disponivel.md`, que
  hoje mandam usar o número medido.
- **Q-168** Os dados sem uso no Toada não entram? São o ECG, o SpO2, a temperatura do corpo e da pele, o SleepWise, a
  FC de 24 horas, a respiração da noite, as zonas de atividade, e as fases e a nota do sono como dado. Pela DEC-078,
  proponho não importar; a nota do sono poderia entrar só como contexto da Dani.
- **Q-169** A parceria da Zepp: o ZeppBridge, um projeto aberto, virou parceiro. Mesmo assim, o pedido sai com o CNPJ,
  como na DEC-075? E quando pedir: proponho junto com o servidor da Fase 3, com o site e a política de privacidade
  prontos. (Depois: a Zepp saiu, DEC-203.)
- **Q-170** Tarefa jurídica do Jean: o acordo da Polar exige permissão explícita para mandar dados a "fontes externas".
  A OpenAI, que lê o treino para a Dani, é uma delas (depois: a DEC-186 trocou pela Anthropic). Basta pôr no consentimento de conexão do relógio que a Dani usa
  a OpenAI? O acordo também segue a lei da Finlândia e deixa a Polar cortar o acesso a qualquer momento.
- **Q-171** De 14 a 17: o responsável precisa autorizar a conexão do relógio, ou basta o consentimento do adolescente?
  Proponho que o responsável autorize, porque são dados de saúde (DEC-012).
- **Q-172** Em que entrega entram a Polar e a Zepp? Hoje as integrações estão na entrega 5. Proponho a Polar na entrega
  3 (corrida, caminhada e bike), porque é aberta e grátis; a Zepp quando a parceria sair.
- **Q-173** A licença do n8n: guardar os tokens OAuth das pessoas pode exigir a licença Embed (`tecnico.md`, seção 1,
  "não confirmado"). Tarefa do Jean: perguntar a `license@n8n.io` antes da Fase 3.
