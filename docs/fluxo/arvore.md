# Árvore: seções, telas e ações

Escrito em 19/11/2026. Atualizado em 20/11/2026 (frente profissional). Sem visual (ver [LEIA-ME.md](LEIA-ME.md)): aqui
está **o que** existe e **onde**, não **como** aparece. Os nomes dos dados vêm de [dados.md](dados.md). A direção de
design escolhida é o **Painel do dia, com o tom do Treinador silencioso** (DEC-006): o Início é o Hoje e a conversa fica
a 1 toque (DEC-007). O jeito de mostrar é da Fase 2.

**A árvore é completa (DEC-010):** tudo o que o Toada faz está aqui. O que não entra na primeira entrega está desenhado
do mesmo jeito e marcado na seção "Ordem de implementação", no fim.

**A frente profissional (20/11/2026):** entram as telas novas "Por que este número" (PQ), Ideias de refeição do dia
(C9), Nutrientes da semana (C10), O ciclo do treino (T10), Medidas do corpo (E6), Exames (E7), Retorno do mês (E8) e
Testes (E9), e mudam H, C7, C8, T5, E2, E4, V5, V6 e a Área do responsável (DEC-051 a DEC-066). O que muda com o
**Modo profissional** ligado está numa seção própria (DEC-052).

## As regras da árvore

1. **Cinco seções no primeiro nível:** Hoje, Comida, Treino, Evolução e Você. Trocar de seção é 1 toque, de qualquer
   tela.
2. **A Dani está a 1 toque de qualquer tela** ("Falar com a Dani"). A conversa não é uma seção: ela acompanha
   a pessoa. Quando a conversa é aberta de uma tela, a Dani sabe de onde ela veio ("você estava vendo o almoço").
3. **Uma ação principal por tela.** O resto é secundário.
4. **No máximo 2 níveis abaixo da seção** até qualquer tela (seção › lista ou índice › item). As telas de passo de
   uma mesma ação (o treino em andamento e o fim do treino; o resultado da foto; "Por que este número"; conferir o
   exame ou a bioimpedância) não contam como nível. Exemplo: Evolução › Exames (E7) › um marcador (E7b) é seção ›
   lista › item.
5. **O que é de todo dia fica a 1 ou 2 toques do Início.** O raro fica em Você, perto do que ele afeta. **Exceção:**
   a refeição por foto custa 3 toques (abrir, tirar a foto, conferir e salvar), porque o toque da foto e o de conferir
   o que a IA entendeu são inevitáveis enquanto a refeição só for salva depois de a pessoa ver. Se a Q-039 decidir salvar direto com "Desfazer",
   ela cai para 2 e a exceção sai.
6. **O perigoso fica no fim e separado** (excluir conta, apagar dados), nunca ao lado da ação principal.
7. **Sempre dá para voltar** à tela de cima sem depender do navegador.
8. **Todo número tem o porquê a 1 toque** (DEC-063): tocar numa meta, no gasto, numa tendência, numa carga sugerida
   ou numa zona abre "Por que este número" (PQ).

## A árvore

Os nomes que a pessoa lê (definitivos, DEC-049) estão em [voz.md](../design/voz.md), seção 6. Aqui ficam os nomes de
trabalho e o código de cada tela (H, C2, V10), que os outros documentos usam. Os passos do começo usam o código `passo-N` (o número da
tabela de [entrada.md](entrada.md)); o convite do responsável é R1; a área do administrador usa os códigos de
[administrador.md](administrador.md) (AE, AH, AP a AY). Cada tela do protótipo declara o seu código
(`<html data-tela="C7">`), e o `scripts/conferir_fase2.mjs` confere que os dois lados batem. As telas novas da frente profissional
ainda não têm nome definitivo em `voz.md`; até lá, valem os nomes de trabalho daqui.

```mermaid
flowchart TD
    H["Hoje (início)"]
    P(["Conversa com a Dani<br/>1 toque de qualquer tela"])
    PQ(["Por que este número<br/>passo, de qualquer número"])
    C["Comida"]
    T["Treino"]
    E["Evolução"]
    V["Você"]

    H --- C
    H --- T
    H --- E
    H --- V
    H -.-> P
    H -.-> PQ

    C --> C2["Registrar refeição<br/>(foto, código, buscar, repetir, escrever)"]
    C2 --> C3["O que foi entendido<br/>(resultado da foto)"]
    C2 --> C4["Produto do código"]
    C --> C6["Refeição"]
    C --> C7["Água e sal do dia"]
    C --> C8["Metas do dia<br/>(com o gasto estimado)"]
    C --> C9["Ideias de refeição do dia"]
    C --> C10["Nutrientes da semana"]

    T --> T2["Treino de hoje"]
    T2 --> T3["Treino em andamento"]
    T3 --> T4["Fim do treino"]
    T --> T5["Corrida, caminhada ou bike de hoje"]
    T --> T6["Registrar atividade"]
    T --> T7["Histórico"]
    T --> T8["Exercício"]
    T --> T9["Plano da semana"]
    T --> T10["O ciclo do treino"]
    T7 --> T11["Análise da sessão<br/>(treino do relógio)"]

    E --> E2["Peso e cintura"]
    E --> E3["Força"]
    E --> E4["Corrida, bike e carga"]
    E --> E5["Resumos da semana"]
    E --> E6["Medidas do corpo"]
    E6 --> E6a["Conferir a bioimpedância<br/>(passo)"]
    E --> E7["Exames"]
    E7 --> E7a["Conferir o exame<br/>(passo)"]
    E7 --> E7b["Um marcador"]
    E --> E8["Retorno do mês"]
    E --> E9["Testes<br/>(18 ou mais)"]

    V --> V2["Corpo"]
    V --> V3["Objetivos"]
    V --> V4["Comida: restrições e escolhas"]
    V --> V5["Treino: local, equipamentos, dias,<br/>experiência por modalidade"]
    V --> V6["Saúde e segurança"]
    V --> V7["O que a Dani sabe"]
    V --> V8["Avisos"]
    V --> V9["Apps conectados<br/>(a Polar)"]
    V9 --> V9a["Conectar um relógio<br/>(consentimento, passo)"]
    V9 --> V9b["Um relógio conectado"]
    V --> V10["Privacidade e dados"]
    V10 --> V11["Excluir conta"]
    V11 -.->|"o e-mail do pedido"| V11a["Desfazer a exclusão<br/>(pelo e-mail)"]
    V --> V12["Responsável<br/>(14 a 17 anos)"]
    V --> V14["Aparência"]

    SITE["Site e pedido de acesso<br/>(acesso.md, DEC-150 e DEC-151)"] -.->|"o e-mail de aceite"| COM
    COM["Começo<br/>(passo-1 a passo-17, entrada.md)"] --> H
    R1["O convite do responsável<br/>(e-mail, código e confirmar o vínculo)"] --> R
    R["Área do responsável<br/>(outra conta)"]
    R --> R2["Adolescente vinculado"]
    R2 --> R3["Permissões e limites"]
    R2 --> R4["Avisos e tempo de uso"]
    R2 --> R5["Encerrar o vínculo ou excluir a conta"]
    R2 --> R7["Exames do adolescente<br/>(o responsável envia)"]

    ADM["Área do administrador<br/>(só o Jean, administrador.md)"]
```

## As telas

Cada tela tem: para que serve, **a ação principal**, o que mostra (na ordem: o que precisa da pessoa, depois o
conteúdo, depois o resto), de onde vêm os dados, para onde vai cada ação e **a quantos toques fica do Início**.

### Hoje (H) — 0 toques

- **Para que serve:** saber o que fazer hoje e fazer o próximo passo.
- **Ação principal:** o próximo passo do dia, que muda com o momento: "Começar o treino" em dia de treino ainda não
  feito, perto do horário de treinar; nos outros momentos, "Registrar refeição".
- **Ações rápidas (duas, DEC-113):** "Registrar refeição" (quando não for a principal) e "+ água" (um toque registra o
  `recipiente_padrao`). "Falar com a Dani" fica só no acesso de toda tela (regra 2): o mesmo 1 toque, num lugar
  só.
- **O que mostra, nesta ordem:**
  1. o que espera a pessoa, uma coisa por vez, nesta prioridade: um `alerta_seguranca` (inclui, desde a frente
     profissional, a energia disponível baixa, DEC-055, e o valor crítico de exame, DEC-065, com "Já fui atendido");
     a conta pausada pelo administrador (DEC-090);
     uma `proposta` da Dani para confirmar; a pergunta do dia ([entrada.md](entrada.md)), que agora inclui as
     confirmações do que a Dani inferiu dos registros (horários, como come, melhores dias; DEC-062). **Com relógio
     (DEC-082, DEC-088):** um padrão de risco do relógio entra logo depois do `alerta_seguranca`, com o texto fixo e
     sem alarme; "Sua corrida chegou da Polar" entra no fim da fila, e abre T11 com 1 toque;
  2. a mensagem da Dani para hoje (uma ou duas frases: o que importa hoje e por quê);
  3. o treino de hoje (o que é, quanto tempo) ou "descanso"; na semana leve do ciclo, o aviso de que é leve (DEC-059);
  4. comida de hoje: calorias e proteína consumidas e a meta. **Muda (DEC-063 e DEC-054):** de 14 a 17, sem calorias:
     proteína, refeições feitas e água; na gestação e na lactação, com o Modo profissional desligado, sem meta de
     calorias: o que comeu e a proteína, com a indicação ao nutricionista;
  5. água de hoje e a meta (com o motivo, quando a meta subiu: "dia de corrida", "calor");
  6. de manhã, a pergunta opcional de sono e disposição. Com relógio, o sono já vem dele (com a fonte, DEC-085) e a
     pergunta fica só a da disposição.
- **Dados:** `plano_*`, `consumo_dia`, `meta_*`, `registro_agua`, `mensagem`, `proposta`, `alerta_seguranca`,
  `fase_treino`.
- **Vai para:** Treino de hoje (T2 ou T5), Registrar refeição (C2), conversa (P), Comida (C), Água (C7), "Por que este
  número" (PQ, ao tocar numa meta).

### Conversa com a Dani (P) — 1 toque de qualquer tela

- **Para que serve:** perguntar, contar, pedir mudança, receber as propostas.
- **Ação principal:** escrever (ou falar) uma mensagem.
- **O que mostra:** a conversa, da mais antiga para a mais nova; as `proposta` pendentes ficam na conversa com
  "Aplicar" e "Agora não", e o "por quê" junto; a Dani pode mostrar um resumo (o dia, a semana) dentro da conversa.
  Quando a Dani explica com um protocolo aprovado, ela cita qual ("pelo protocolo de hidratação, versão 1"; DEC-053).
- **Dados:** `mensagem`, `proposta`, `memoria` e o contexto de [ia.md](ia.md) (com a "Base": os trechos dos protocolos
  aprovados que tocam o assunto).
- **Vai para:** qualquer tela que a Dani citar ("abre o treino de hoje"), voltando para a conversa.
- **Registrar pela conversa:** a pessoa pode escrever "comi um pão com ovo" ou "corri 5 km em 30 min" e a Dani
  registra (com "Desfazer").
- **Quando a Dani não responde (DEC-188, DEC-192):** a ação principal continua sendo escrever, e o resto do app segue.
  - **Fora do ar** (sem crédito, a Anthropic fora, o limite dela, a chave recusada ou o tempo esgotado): a resposta da
    Dani na conversa é o texto fixo de que ela volta logo; a mensagem da pessoa fica na conversa; nada a tocar.
  - **A conversa de hoje no limite** (`limite_do_dia`, o teto de mensagens do dia): a conversa diz que ela volta
    amanhã; nada a tocar.
  - **De 14 a 17, a conversa desligada pelo responsável** (`conversa_desligada`, R3): a conversa diz que foi o
    responsável (DEC-144) e que um responsável liga de novo (DEC-145); nada a tocar (o adolescente não religa).
  - Nos dois últimos, o aviso aparece ao abrir a conversa (a porta vem com o histórico), antes de a pessoa escrever. O
    que ela escrever ainda passa pela segurança (o workflow 21): com sinal de risco, chega o texto fixo de segurança da
    faixa; sem sinal, nada vai à IA e a mensagem não fica guardada na conversa.
  - **A mensagem não saiu** (sem resposta do servidor, pela rede, ou um erro dele): a mensagem fica no aparelho, com
    "Tentar de novo".

### Por que este número (PQ) — tela de passo, +1 toque a partir do número (DEC-063)

- **Para que serve:** responder "de onde veio isso?" para qualquer número do Toada: uma meta, o gasto estimado, a
  tendência do peso, uma carga sugerida, uma zona de corrida, a carga da semana.
- **Ação principal:** "Entendi" (volta para a tela de onde veio).
- **O que mostra, nesta ordem:**
  1. o número e a conta em palavras ("seu gasto estimado, menos o que o ritmo escolhido pede");
  2. os dados usados, cada um com a data ("peso pela tendência de 12/11", "3 treinos por semana");
  3. de onde vem a regra: o protocolo, com o id e a versão, quando há um aprovado (DEC-051, DEC-053), ou "regra fixa
     do Toada" quando não há; se um limite fixo cortou o número, diz qual ("o piso de calorias");
  4. a última mudança (`historico_metas`): quando, de quanto e por quê.
- **Dados:** `meta_*`, `gasto_estimado`, `historico_metas`, `protocolo_usado`, `peso_tendencia`, `plano_*`.
- **Vai para:** de volta à tela de origem; "Falar com a Dani" leva a conversa já com o número.
- **Toques:** 1 a partir do Hoje (tocar na meta); 3 a partir de C8 (Comida, Metas, o número).
- **De 14 a 17 e com sinal de transtorno alimentar:** a conta nunca fala de déficit. De 14 a 17, o Hoje não mostra
  calorias (DEC-063), então ali o PQ abre só a proteína e a água.
- **Entrega:** 1.

### Comida (C) — 1 toque

- **Para que serve:** ver e mudar o que foi comido no dia.
- **Ação principal:** "Registrar refeição".
- **O que mostra:** o dia escolhido (hoje por padrão; ir para outro dia); as refeições do dia com as calorias de cada
  uma; o total do dia contra as metas (calorias, proteína, carboidrato, gordura); água e sal do dia; as ideias de
  refeição do dia (C9) e os grupos da semana (C10), uma linha cada.
- **Dados:** `refeicao`, `item_refeicao`, `consumo_dia`, `meta_*`, `registro_agua`, `sodio_dia`, `ideias_refeicao`,
  `grupos_semana`.
- **Vai para:** C2, C6, C7, C8, C9, C10.
- **No app:** C, C2/C3, C6, C7 e V4 saíram no PR 22 (DEC-183), no lugar da Comida provisória da DEC-177.

#### Registrar refeição (C2) — 1 toque do Início (ação rápida) ou 2 pela seção

- **Para que serve:** registrar uma refeição do jeito mais rápido.
- **Ação principal:** tirar a foto (a câmera já abre aqui).
- **Os outros jeitos, na mesma tela:** ler código de barras, buscar um alimento, repetir uma refeição recente
  (`alimentos_frequentes`), escrever ou falar.
- **Qual refeição:** sugerida pela hora (café, almoço, lanche, jantar), e dá para trocar.
- **Vai para:** C3 (foto), C4 (código), lista de busca (dentro de C2), Comida (repetir salva direto, com "Desfazer").
- **Antes da primeira foto:** o consentimento das fotos à IA, na própria C2: o texto de quem recebe (a Anthropic, fora
  do Brasil) e de que a foto é apagada, "Autorizo e tirar a foto" (o mesmo toque autoriza e abre a câmera) e "Agora
  não" ([entrada.md](entrada.md), DEC-190). De 14 a 17, a foto também espera a autorização do responsável (R3); sem
  ela, C2 abre na busca com a linha "As fotos esperam a autorização do responsável." (no PR das telas do responsável,
  DEC-198).
- **No app:** a foto saiu no PR da foto (DEC-190, o workflow 31). O navegador só abre a câmera com um toque, por isso
  C2 abre com "Tirar foto" como ação principal e a busca na mesma tela; enquanto o 31 está desligado (a credencial e o
  ensaio das 50 fotos), C2 abre na busca, como antes (DEC-182). Lendo a foto: "Olhando a foto…". "Não é comida",
  "não reconheci", a falha e o teto do dia ficam em C2, com "Buscar pelo nome".

#### O que foi entendido (C3) — 2 toques do Início

- **Para que serve:** conferir o que a IA viu na foto.
- **Ação principal:** "Salvar" (já marcado como pronto; a pessoa só confere).
- **O que mostra:** os itens que a IA viu, com a quantidade em medida caseira (colher, unidade, concha) e as calorias de
  cada; o total como número aproximado ("~650 kcal"), com a faixa ao tocar no número (DEC-019); a
  `confianca_estimativa`; só quando a IA suspeita de gordura escondida (fritura, molho), uma pergunta de um toque
  ("teve óleo ou manteiga?", DEC-027).
- **Ações:** mudar a quantidade de um item, trocar um item, tirar ou acrescentar.
- **Dados:** foto → IA de visão → base de alimentos (ver [motor.md](motor.md)).
- **No app:** a C3 da foto saiu com o 31 (DEC-190): os itens que a base conferiu, a confiança "baixa (pela foto)", a
  faixa de 40% ao tocar no total e o aviso do que não foi reconhecido ("acrescente pelo 'Acrescentar item'"). De 14 a
  17, sem calorias. A pergunta do óleo entra depois do ensaio das 50 fotos, com um campo novo na resposta (DEC-198).
- **Vai para:** Comida, ou de volta ao Início se veio de lá.

#### Produto do código (C4) — 3 toques do Início (4 se mudar a porção)

- **Para que serve:** registrar um produto embalado.
- **Ação principal:** "Salvar" com a porção.
- **O que mostra:** o nome do produto, a tabela por porção e a porção sugerida (a última que a pessoa usou ou a do
  rótulo). Se o código não for encontrado: tirar foto da tabela nutricional (a IA lê) ou buscar pelo nome.
- **Dados:** Open Food Facts e a base própria (ver [tecnico.md](../pesquisa/tecnico.md)).
- **No app:** saiu no PR 21b (DEC-184), com o workflow 32. Até o workflow 31, o código não encontrado leva a "Buscar pelo
  nome" e a "Ler outro código"; a foto da tabela entra num PR próprio, depois do ensaio das 50 fotos (DEC-198). O crédito do Open Food Facts (ODbL) fica na tela.

#### Refeição (C6) — 2 toques

- Ver e mudar uma refeição registrada. **Ação principal:** "Salvar". No fim e separado: "Apagar refeição" (com
  "Desfazer").

#### Água e sal do dia (C7) — 2 toques

- **Para que serve:** ver a água do dia, mudar um registro, entender a meta.
- **Ação principal:** "+ água" (`recipiente_padrao`); outra quantidade a um toque a mais.
- **O que mostra:** quanto bebeu e a meta; por que a meta é essa hoje (base + treino + calor); o sal do dia; a
  `sugestao_sal`, quando houver; os registros do dia, para corrigir.
- **Muda (DEC-064):** com o Modo profissional desligado, o sal aparece só pelos industrializados que têm a lupa de
  "alto em sódio" no rótulo, com o aviso de que o sal de casa não entra na conta; o número do sódio do dia (sempre
  como estimativa) fica no Modo profissional. De 14 a 17, só a lupa, explicada.

#### Metas do dia (C8) — 2 toques

- **Para que serve:** ver e mudar as metas de comida e de água.
- **Ação principal:** "Mudar meta".
- **O que mostra, nesta ordem (muda, DEC-063):**
  1. o **gasto estimado** do dia, com a linha das últimas semanas, quanto mudou e por quê ("você comeu ~2.100 kcal e a
     tendência caiu 0,3 kg"); os dias incompletos ficam fora da conta, e a tela diz quantos ficaram fora (DEC-062);
  2. cada meta, de onde veio ("estimado pela sua altura, peso, idade e treinos") e a última mudança
     (`historico_metas`); cada número abre PQ.
- **Mudar uma meta** pede confirmação, e a Dani explica o efeito; abaixo do limite seguro de
  [ciencia.md](../pesquisa/ciencia.md), não aceita e diz por quê. Antes de salvar, a tela já diz até onde cada meta
  pode ir; a meta escolhida vale até a pessoa voltar ao cálculo ("Voltar ao cálculo", no mesmo lugar, sem toque a
  mais). Os limites estão em [motor.md](motor.md), peça 3 (DEC-174).
- **Sem meta (DEC-054 e DEC-056):** na gestação e na lactação com o Modo profissional desligado, não há meta de
  calorias; com doença renal marcada, não há meta de proteína. No lugar do número, o motivo e o profissional indicado
  (nutricionista; nefrologista no caso do rim).
- **De 14 a 17 e com sinal de transtorno alimentar:** o gasto não aparece (pela tabela de
  [informacoes-uteis.md](../pesquisa/informacoes-uteis.md), aceita na DEC-063).
- **Dados:** `meta_*`, `gasto_estimado`, `historico_metas`, `protocolo_usado`.

#### Ideias de refeição do dia (C9) — 2 toques (DEC-063, DEC-052)

- **Para que serve:** responder "o que eu como hoje?".
- **Ação principal:** registrar a próxima refeição, com o nome dela ("Registrar o almoço", DEC-073); as outras
  refeições do dia têm "Registrar esta". Registrar repete a ideia como refeição, com as porções de costume da pessoa
  (as últimas que ela usou) e "Desfazer"; as porções se mudam depois em C6.
- **O que mostra, nesta ordem:**
  1. as refeições do dia por horário (pelo `como_come_hoje`), cada uma por **grupos** ("um cereal, uma leguminosa, uma
     proteína e verduras"), com um exemplo pronto;
  2. as trocas da mesma família em cada grupo (arroz, macarrão ou mandioca), a um toque;
  3. o que foi respeitado: `restricoes`, `escolhas_alimentares`, `nao_gosta`.
- **Dados:** `ideias_refeicao` (workflow 35), `alimentos_frequentes`, `restricoes`, `escolhas_alimentares`,
  `nao_gosta`.
- **Vai para:** Comida (depois de registrar), C6 (para mudar a porção), conversa (pedir outra ideia).
- **Nunca:** "plano alimentar", "cardápio" ou "dieta" com o Modo profissional desligado (DEC-052).
- **De 14 a 17 e com sinal de transtorno alimentar:** só as ideias, sem números.
- **No Modo profissional** (protocolo aprovado pelo CRN): a mesma tela vira o **plano de refeições com substituições**
  (`plano_refeicoes`), com as quantidades e a proteína de cada refeição como meta (`meta_proteina_refeicao`, DEC-063).
- **Toques:** 2 para ver; 3 para registrar uma ideia; +1 por troca.
- **Entrega:** 1 (por grupos); Modo profissional, 4.

#### Nutrientes da semana (C10) — 2 toques (DEC-064)

- **Para que serve:** responder "falta algum grupo de alimento na minha semana?".
- **Ação principal:** nenhuma (é leitura); cada linha abre PQ.
- **O que mostra, nesta ordem:**
  1. os grupos da semana (`grupos_semana`, pelos grupos do Guia Alimentar de 2014): "dias com fonte de ferro",
     "porções de frutas e verduras", e os outros grupos, cada um contra o que se espera na semana;
  2. com um exame confirmado (E7), o lado a lado: o marcador e os dias com o grupo ligado a ele (ex.: ferritina e os
     dias com fonte de ferro), sem sugestão de comida nem de suplemento por causa do exame (DEC-065);
  3. para vegetarianos e veganos, a mensagem fixa da B12, uma vez (DEC-064); na gestação, a mensagem fixa do pré-natal
     (DEC-064).
- **Dados:** `grupos_semana` (workflow 36), `resultado_exame`, `escolhas_alimentares`, `gestacao`.
- **No Modo profissional:** os miligramas com a faixa de erro e "base completa" ou "base incompleta" por nutriente
  (`nutrientes_semana`).
- **De 14 a 17:** só os grupos, sem número; o responsável não vê (DEC-064, DEC-200).
- **Entrega:** 1 (grupos); Modo profissional, 4.
- **No app:** saiu com o workflow 36 (DEC-185): os grupos e o sal da semana, com a explicação na própria linha até o
  PQ dos grupos, que abre quando `grupos-semana.md` for aprovado (DEC-198); o lado a lado com o exame e os miligramas ficam com a entrega 4.

### Treino (T) — 1 toque

- **Para que serve:** ver a semana de treino e começar o de hoje.
- **Ação principal:** "Começar o treino de hoje" (ou "Registrar atividade" em dia sem plano).
- **O que mostra:** os dias da semana, cada um com o que está planejado e o que foi feito; a constância da semana; a
  semana do ciclo ("semana 3 de 4; a próxima é leve", DEC-059).
- **Dados:** `plano_musculacao`, `plano_corrida`, `plano_bike`, `sessao_treino`, `atividade_*`, `fase_treino`.
- **Vai para:** T2, T5, T6, T7, T9, T10.

#### Treino de hoje, musculação (T2) — 1 toque do Início (ação principal) ou 2 pela seção

- **Para que serve:** saber o que vai fazer e começar.
- **Ação principal:** "Começar".
- **O que mostra:** os exercícios na ordem, com séries, repetições e carga sugerida (a carga abre PQ); o tempo estimado;
  antes de começar, a pergunta opcional "como você está?" (`disposicao`, `dor_muscular`, `dor_alerta`). Com disposição
  baixa ou dor, a Dani propõe uma versão mais leve.
- **Ações:** trocar um exercício (por um substituto do catálogo, do mesmo padrão de movimento e sem carregar a região
  com dor, DEC-059), mudar a ordem, encurtar o treino.

#### Treino em andamento (T3) — tela de uso

- **Para que serve:** fazer o treino sem pensar.
- **Ação principal:** "Feita" na série atual, já com a carga e as repetições sugeridas (um toque quando foi como o
  sugerido).
- **O que mostra:** o exercício atual, a série atual, o que fez da última vez neste exercício, o descanso contando
  depois de "Feita", o próximo exercício.
- **Ações:** mudar carga ou repetições antes de "Feita"; dizer quanto ainda dava (opcional); pular a série; trocar o
  exercício; "Senti dor" (onde e como; em "Outro lugar" na articulação, "Em qual parte?" antes da 7.3, DEC-238; leva a `dor_alerta`, ver [ia.md](ia.md)); terminar o treino.
- **Toques por série:** 1 (como sugerido) ou 2 a 3 (com ajuste).

#### Fim do treino (T4)

- **Ação principal:** "Salvar".
- **O que mostra:** duração, séries feitas, recordes do dia, a pergunta "como foi?" (1 a 5) e um espaço para observação.
  O esforço e os minutos viram a carga da sessão (`carga_sessao`, DEC-063).

#### Corrida, caminhada ou bike de hoje (T5) — 1 ou 2 toques

- **Para que serve:** saber o que fazer e se preparar.
- **Ação principal:** "Registrar como foi" (depois da atividade). O Toada não grava o percurso: a pessoa usa o
  relógio ou o celular, e registra aqui; com a Polar conectada, o treino chega importado (DEC-075, DEC-203; o encaixe
  está em [integracoes-relogios.md](../pesquisa/integracoes-relogios.md)).
- **O que mostra:** o que fazer (tipo, distância ou tempo, ritmo ou intensidade); o preparo do dia: água antes,
  `sugestao_sal` quando faz sentido, o que comer antes; o clima, quando for relevante. Sem `cidade`, uma linha "Clima:
  diga a sua cidade" abre um passo com o campo e "Salvar" (DEC-252, a confirmar na Q-287).
- **Qual sessão (DEC-250):** a próxima sessão da semana da modalidade que ainda não foi feita, do plano de corrida,
  caminhada e bike do workflow 42; o dia de cada sessão fica com o plano da semana (T9).
- **Muda (DEC-059):** a intensidade vem pelas **zonas da fala e do esforço** ("dá para conversar", "frases curtas",
  "só palavras soltas"; esforço de 1 a 10); a frequência cardíaca por fórmula é opcional, com o aviso do erro
  (`zonas_corrida`); a zona abre PQ. O plano vai sozinho até 21 km; maratona e ultra só no Modo profissional, com
  plano assinado. De 14 a 17, o longão sobe no máximo 5% por vez. O longão nunca passa muito do maior treino dos
  últimos 30 dias (`maior_treino_recente`).
- **O teste de campo (DEC-060):** depois de 2 semanas, só 18 ou mais e sem triagem positiva, a Dani oferece uma vez
  (pergunta do dia no Hoje) um teste confortável de 12 minutos; aceito, ele vira a atividade do dia aqui (com a
  corrida, entrega 3; até lá, a tela do teste fica em Treino, DEC-237).

#### Registrar atividade (T6) — 2 toques

- **Ação principal:** "Salvar".
- **O que pede:** tipo (corrida, caminhada, bike, outra), distância, tempo, esforço (1 a 10). O resto (subida,
  frequência cardíaca) é opcional. Uma atividade importada já vem preenchida e só pede confirmação.
- **Com relógio (DEC-087):** a pessoa não precisa registrar; o treino chega sozinho. Se ela registrar e o relógio
  mandar o mesmo treino, a regra de [motor.md](motor.md) (peça 15) junta os dois; na dúvida, a Dani pergunta "É o
  mesmo?". Os números do relógio aparecem com a fonte ("Polar"); um número que a pessoa corrigir passa a valer.

#### Histórico (T7), Exercício (T8) e Plano da semana (T9) — 2 toques

- **Histórico:** todas as sessões e atividades, da mais nova para a mais antiga, cada uma com a fonte (Toada ou
  Polar). Ação principal: abrir uma; um treino que veio do relógio abre a análise (T11).
- **Exercício:** como fazer, os músculos, o padrão de movimento e a região que carrega (DEC-059), o histórico de
  cargas e o recorde. Ação principal: "Ver como fazer".
- **Plano da semana:** a divisão, os dias, os horários. Ação principal: "Pedir mudança à Dani" (a mudança vira
  uma `proposta`). Mudar o dia de um treino é direto (sem proposta).

#### O ciclo do treino (T10) — 2 toques (DEC-059)

- **Para que serve:** responder "até quando faço este treino?" e "quando descanso?".
- **Ação principal:** "Ver a próxima semana".
- **O que mostra, nesta ordem:**
  1. a fase e a semana do ciclo ("semana 3 de 4");
  2. a próxima semana leve (deload) e por quê: pelo calendário ou por sinais (disposição baixa, dor, carga da semana
     alta);
  3. a data da troca do treino;
  4. as séries por músculo na semana contra a faixa do protocolo; cada número abre PQ.
- **A proposta da semana leve pelos sinais (DEC-235):** aparece no alto de T10, para a semana seguinte, com os sinais
  escritos; "Aplicar" (1 toque) deixa a semana seguinte leve, "Agora não" (1 toque) a tira daquela semana. Toques do
  início: Treino › "O ciclo do treino" › "Aplicar", 3.
- **Dados:** `fase_treino` (workflow 44), `plano_musculacao`, `serie`, `carga_semana`.
- **Vai para:** T9 (a próxima semana), conversa (pedir mudança).
- **De 14 a 17:** igual, com a progressão mais lenta do modelo para adolescentes.

#### Análise da sessão (T11) — 1 toque pelo Hoje, 3 pelo Histórico (DEC-088)

- **Para que serve:** responder "como foi esse treino, comparado com os outros?", como um profissional de educação
  física faria.
- **Ação principal:** "Dar o esforço" quando ele ainda falta (1 toque escolhe o número e salva; já vem marcado se a
  pessoa deu no relógio); com o esforço dado, "Falar com a Dani".
- **O que mostra, nesta ordem:**
  1. a sessão em uma frase, com a fonte ("Corrida leve de 8 km, a 6:05/km · Polar");
  2. **o que mudou** contra as sessões parecidas, no máximo 3 coisas (a FC no mesmo ritmo, a cadência, a passada, a
     potência, a oscilação vertical e o tempo de contato, quando existirem), com "Comparada com: 4 corridas leves das
     últimas 6 semanas". Sem parecidas: "Ainda não tenho corridas parecidas para comparar";
  3. **o que explica**, quando houver: o sono das noites antes, a VFC e a FC de repouso contra o normal, a carga da
     semana, o calor;
  4. os números da sessão: distância, tempo, ritmo ou velocidade, subida, FC média e máxima, tempo em cada zona (as da
     fala ao lado das do relógio, DEC-059), cadência e passada; as voltas, num intervalado; a carga da sessão do Toada
     e a do relógio;
  5. o gasto com os dois números, cada um com a fonte ("610 kcal · Toada", "680 kcal · Polar", DEC-081).
- Cada número abre PQ, com "Fonte: Polar" (DEC-085). O dado fraco leva "medido pelo relógio, com margem de erro".
- **Dados:** `treino_importado`, `amostras_treino`, `analise_sessao`, `gasto_atividade_*`, `carga_sessao`,
  `carga_relogio`, `noite_relogio`, `vfc_noite`, `fc_repouso`, `clima_dia`.
- **Vai para:** conversa ("Falar com a Dani", que já sabe de qual treino se trata), T7.
- **De 14 a 17 (DEC-083):** a mesma análise, sem calorias e sem comparar o VO2 máx com tabelas de idade.
- **Sem relógio:** um treino registrado à mão abre T6, e a Dani comenta na conversa só ritmo e esforço.
- **Entrega:** 3 (Polar, DEC-084); a Zepp saiu (DEC-203).

- **Entrega:** 2.

### Evolução (E) — 1 toque

- **Para que serve:** ver que está andando.
- **Ação principal:** "Registrar peso".
- **O que mostra, nesta ordem:** o retorno do mês, quando está pronto (E8); o resumo da semana da Dani
  (`resumo_semana`); constância (dias com treino na semana e no mês, sem contar dias seguidos, DEC-027); peso pela
  tendência (o peso do dia em segundo plano); força (recordes recentes); corrida e bike (volume da semana) e a carga da
  semana; `marcos`; por último, os atalhos para Medidas, Exames e Testes.
- **Vai para:** E2, E3, E4, E5, E6, E7, E8, E9.

#### Peso e cintura (E2), Força (E3), Corrida, bike e carga (E4), Resumos da semana (E5) — 2 toques

- **Peso e cintura (muda, DEC-063 e DEC-066):** a tendência do peso ao longo do tempo e as pesagens; a cintura (medida
  no ponto médio entre a última costela e o topo do osso do quadril) e a **cintura pela altura** (`cintura_altura`),
  com a faixa e o aviso de que ela é menos certa para pessoas baixas; a gordura estimada (sempre marcada como
  estimativa, pela fórmula da Marinha). A tendência abre PQ. Ação principal: "Registrar peso". As outras medidas ficam
  em E6.
- **Força:** por exercício, a carga ao longo do tempo e a carga máxima estimada. Ação principal: abrir um exercício (T8).
- **Corrida, bike e carga (muda, DEC-063):** volume por semana, ritmo ou velocidade, a maior distância; a **carga da
  semana** (esforço × minutos, somando musculação, corrida e bike) contra as 4 semanas anteriores; e o maior treino dos
  últimos 30 dias. Sem "risco de lesão" como número. A carga abre PQ. Ação principal: abrir uma atividade. **Com
  relógio (DEC-088):** a evolução da corrida e da bike pelas sessões parecidas: a FC no mesmo ritmo, a cadência e a
  passada, a potência na bike, o Running Index e o VO2 máx do relógio (só a tendência de 4 semanas); a oscilação
  vertical e o tempo de contato, quando existirem, como tendência com margem de erro. A carga do relógio aparece ao
  lado da do Toada, que é a que vale. Cada número com a fonte. **Sem relógio:** o que já existia (ritmo e esforço).
- **Resumos da semana:** todos os resumos, da semana mais nova para a mais antiga. Ação principal: abrir um resumo.

#### Medidas do corpo (E6) — 2 toques (DEC-066)

- **Para que serve:** acompanhar o corpo além da balança, com medidas que a pessoa escolhe.
- **Ação principal:** "Registrar medidas".
- **O que mostra, nesta ordem:**
  1. as medidas que a pessoa escolheu acompanhar, cada uma com a última, a tendência e "mudou" ou "ficou igual" (só
     "mudou" quando a tendência de 3 medidas passa de 2 cm; DEC-066). A cintura é sugerida a todos de 18 ou mais; as
     outras (abdômen, quadril, pescoço, tórax, braço relaxado e contraído, antebraço, coxa proximal e medial,
     panturrilha) ficam disponíveis, e a Dani não pede nenhuma;
  2. o guia de como medir cada uma (onde passar a fita, o lado: o direito por padrão, ou o que a pessoa escolheu);
  3. a bioimpedância: os registros importados e "Importar relatório" (leva a E6a); só compara o mesmo aparelho, e só
     diz "mudou" acima de 2 pontos;
  4. as dobras cutâneas: fora do Modo profissional, só o resultado (`gordura_informada`); no Modo profissional, uma a
     uma, com a equação e o avaliador (CRN ou CREF);
  5. a foto do corpo, só 18 ou mais e por iniciativa da pessoa: nunca vai à IA, sem lembrete, e só aparece com "Ver
     lado a lado" quando a pessoa pede.
- **Registrar medidas:** a pessoa escreve só as que quer, e "Salvar". A primeira vez de cada uma mostra o guia antes.
- **Dados:** `cintura`, `abdomen`, `quadril`, `pescoco`, `torax`, `braco_relaxado`, `braco_contraido`, `antebraco`,
  `coxa_proximal`, `coxa_medial`, `panturrilha`, `lado_medida`, `bioimpedancia`, `dobras_cutaneas`,
  `gordura_informada`, fotos do corpo (workflow 64).
- **Vai para:** E6a, E2 (a cintura), conversa.
- **De 14 a 17:** só a altura, a cada 3 meses; sem cintura, medidas de músculo, gordura, bioimpedância nem foto. O IMC
  por idade é calculado só para segurança e nunca aparece (DEC-066).
- **Entrega:** 4.

##### Conferir a bioimpedância (E6a) — tela de passo

- **Para que serve:** conferir o que a IA leu na foto do relatório da bioimpedância.
- **Ação principal:** "Salvar" (só depois de cada número conferido).
- **O que mostra, nesta ordem:** a data e o aparelho (marca e modelo; o último usado já vem sugerido); cada número
  lido (% de gordura, massa de gordura, massa muscular, água), um por vez, com "Confere" ou mudar; o lembrete do
  preparo (mesma hora, sem treinar antes, bexiga vazia). Não guarda "idade metabólica", "tipo físico" nem "escore".
- **Depois de salvar:** a foto do relatório é apagada (DEC-066).
- **Antes da primeira foto:** o consentimento das fotos à IA, se ainda não foi dado ([entrada.md](entrada.md)).
- **Toques:** a partir de E6: "Importar relatório" 1, foto 1, um por número (4), "Salvar" 1.

#### Exames (E7) — 2 toques (DEC-065)

- **Para que serve:** guardar os exames de sangue que a pessoa quer, ver cada marcador ao longo do tempo e saber qual
  profissional procurar. É só por iniciativa da pessoa: a Dani nunca pede exame.
- **Ação principal:** "Enviar exame".
- **O que mostra, nesta ordem:**
  1. um valor crítico confirmado, quando houver: a mensagem fixa (médico ou pronto-socorro hoje; SAMU 192 se houver
     sintoma) e "Já fui atendido";
  2. a lista dos exames, do mais novo para o mais antigo (data da coleta, laboratório, quantos marcadores);
  3. os marcadores, cada um com o último valor e a faixa do próprio laudo ("dentro" ou "fora" só pela faixa do laudo);
  4. no fim e separado, "Apagar exame".
- **Dados:** `exame_laboratorial`, `resultado_exame` (workflow 65).
- **Vai para:** E7a ("Enviar exame"), E7b (um marcador).
- **Antes do primeiro envio:** o consentimento próprio dos exames (o que vai à IA, quem recebe e em que país, que o
  arquivo é apagado), com o texto do Jean ([exames-laboratoriais.md](../pesquisa/exames-laboratoriais.md)).
- **De 14 a 17 (DEC-069):** o adolescente não envia; só o responsável, pela Área do responsável (R7). Depois de
  confirmado, o adolescente vê o exame aqui, com os mesmos textos fixos por marcador dos adultos, com a indicação ao
  pediatra ou hebiatra; sem os grupos ao lado, sem sugestão e sem hormônios.
- **Entrega:** 4.

##### Conferir o exame (E7a) — tela de passo

- **Para que serve:** conferir o que a IA leu no laudo, antes de qualquer número entrar.
- **Ação principal:** "Salvar" (só com cada valor conferido; o que não for conferido não entra).
- **Antes:** "Enviar exame" pergunta PDF ou foto. Do PDF, só as linhas de resultados são lidas; da foto, só a tabela
  (DEC-065).
- **O que mostra, nesta ordem:** a data da coleta e o laboratório; cada valor lido, um por vez, com o marcador, a
  unidade, a faixa do laudo e o trecho do laudo de onde saiu, com "Confere" ou mudar; o que a IA não leu com certeza
  vem marcado.
- **Valor na regra de crítico:** pede uma conferência a mais ("confira este número no papel"). Confirmado: a mensagem
  fixa na hora, o `alerta_seguranca` (motivo "exame crítico") e a pausa de metas, déficit, sal e progressão até a
  pessoa dizer que foi atendida (DEC-065).
- **Fora da faixa, mas não crítico:** não pausa; mostra e indica o profissional. Com TFG abaixo de 30, glicemia de 126
  ou mais ou HbA1c de 6,5% ou mais sem diabetes marcado, pergunta de novo `condicoes_saude` e tira o déficit até a
  pessoa dizer que falou com o médico.
- **Testosterona e estradiol:** registrados sem faixa, sem texto e sem linha do tempo.
- **Depois de salvar:** o arquivo é apagado.
- **Toques:** a partir de E7: "Enviar exame" 1, PDF ou foto 1, o arquivo 1, data e laboratório 1, um por valor,
  "Salvar" 1 (+1 por valor crítico).

##### Um marcador (E7b) — 3 toques

- **Para que serve:** ver um marcador ao longo do tempo e entender o que ele mede.
- **Ação principal:** nenhuma (é leitura); no fim e separado, "Corrigir" e "Apagar este valor".
- **O que mostra, nesta ordem:** o texto fixo do marcador (o que mede, o que mexe nele, a faixa do laudo, qual
  profissional procurar); a linha do tempo dos valores, cada um com a faixa do laudo daquela coleta; o lado a lado com
  o diário, quando há grupo ligado (C10). Nunca "você tem"; sem sugestão de comida nem de suplemento fora do Modo
  profissional.
- **Dados:** `resultado_exame`, `grupos_semana`.

#### Retorno do mês (E8) — 2 toques (DEC-063)

- **Para que serve:** responder "valeu o mês?" e "o que o próximo muda?", como o retorno do profissional.
- **Ação principal:** "Aplicar" a proposta do mês, quando houver; senão, "Baixar para o profissional".
- **Quando fica pronto:** a cada 4 semanas de uso, no domingo do resumo da semana (19h, DEC-028), com um aviso.
- **O que mostra, nesta ordem:**
  1. o começo e o fim do mês: medidas (as que a pessoa registrou), força, corrida, constância e os testes (E9), quando
     houver;
  2. o que foi difícil (pelos registros e pela conversa);
  3. o que muda: a `proposta` do mês, com o porquê;
  4. "Levar ao profissional": a pessoa escolhe o que entra (comida, treino, medidas, exames), vê o que vai e baixa;
     as estimativas vão marcadas como estimativa (`relatorio_profissional`).
- **Dados:** `retorno_mes` (workflow 66), `resumo_semana`, `marcos`, `peso_tendencia`, `recordes`, `constancia`,
  `teste_fisico`, `relatorio_profissional`.
- **Vai para:** conversa (falar da proposta), E6, E9.
- **De 14 a 17:** igual, sem peso nem corpo; no "Levar ao profissional", o adolescente escolhe; o responsável
  não vê, e o que o adolescente baixa é dele (DEC-200).
- **Entrega:** 4.

#### Testes (E9) — 2 toques, só 18 ou mais (DEC-063)

- **Para que serve:** responder "melhorei desde o começo?".
- **Ação principal:** "Fazer um teste".
- **O que mostra, nesta ordem:** quando é o próximo (a cada 4 semanas, opcional); cada teste (flexões, prancha,
  caminhada de 1 km e cintura) com o último resultado e a comparação com o anterior; como fazer cada um. O resultado
  do teste de campo (DEC-060) também fica aqui.
- **Fazer um teste:** escolher o teste, ver como fazer, escrever o resultado, "Salvar".
- **Dados:** `teste_fisico` (workflow 64).
- **De 14 a 17:** a tela não aparece.
- **Entrega:** 4.

### Você (V) — 1 toque

- **Para que serve:** ver e mudar tudo o que o Toada sabe e como ele se comporta.
- **Ação principal:** nenhuma ação única; é um índice. Cada linha mostra o estado ("3 restrições", "Avisos: até 2 por
  dia").
- **O que mostra, nesta ordem:** Corpo; Objetivos; Comida; Treino; Saúde e segurança; O que a Dani sabe; Avisos;
  Apps conectados; Aparência; Privacidade e dados; de 14 a 17 anos, Responsável; e, por último, sair da
  conta.

| Tela | Ação principal | O que tem | Toques |
| --- | --- | --- | --- |
| Corpo (V2) | "Salvar" | altura, peso, `sexo_calculo`, `gordura_informada`, `biotipo` (fotos do corpo só para 18 ou mais). As medidas do corpo ficam em E6 (DEC-066) | 2 |
| Objetivos (V3) | "Mudar objetivo" | `objetivo`, `modalidades`, `peso_alvo` e `ritmo_objetivo` (só 18 ou mais), `evento_alvo`, `motivo`. Mudar o objetivo refaz metas e planos e mostra o antes e o depois para confirmar | 2 |
| Comida (V4) | "Salvar" | `restricoes`, `escolhas_alimentares`, `nao_gosta`, `recipiente_padrao` (os `suplementos` passam para V6, DEC-056) | 2 |
| Treino (V5) | "Salvar" | `local_treino`, `equipamentos`, `dias_treino`, `dias_horarios_treino` (inferidos e confirmados, DEC-062), `tempo_por_treino`, `experiencia` **por modalidade** e o `maior_treino_recente` de corrida e bike (DEC-061) | 2 |
| Saúde e segurança (V6) | "Salvar" | `triagem_seguranca`, `gestacao`, `condicoes_saude`, `medicamentos_relevantes`, `lesoes_dores`, `historico_ta` (DEC-061), `historico_peso` (opcional, 18 ou mais, DEC-062), `suplementos` com a dose que a pessoa usa (para o teto, DEC-056), e o estado do `alerta_seguranca` (com "Já fui atendido" em cada alerta que vale, menos o de IMC por idade, que nunca aparece ao adolescente; DEC-175). Até a correção da saúde ganhar tela, a ação principal é "Registrar lesão ou dor" e o resto fica para leitura (DEC-177) | 2 |
| O que a Dani sabe (V7) | "Apagar" (em cada item) | a `memoria`, item por item, com a data; apagar um item ou tudo; no fim e separado, "Apagar a conversa" (as mensagens, o resumo e as propostas, sem as metas; DEC-198), com a confirmação de nível 2: o primeiro toque só diz o que sai e o que fica, e "Apagar a conversa" de novo apaga; o teto de mensagens do dia continua contando com as de hoje (DEC-217) | 2 (apagar a conversa: 4) |
| Avisos (V8) | "Salvar" | `canal_aviso`, `limite_avisos`, horários de silêncio (de `horario_dormir` a `horario_acordar`; das 21h às 8h até a pessoa confirmar os horários, DEC-062), quais tipos de aviso receber. Na entrega 1 (DEC-212): "Ligar os avisos" neste aparelho (a permissão e o consentimento `avisos` num toque) e "Desligar neste aparelho"; o "Como receber" (o e-mail) e os tipos além da água esperam, e o silêncio é o fixo, das 21h às 8h | 2 |
| Apps conectados (V9) | "Conectar a Polar" | A Polar, com o estado (conectada, a conexão venceu, desconectada) e a última vez que mandou dados; abrir a conectada vai a V9b (DEC-075, DEC-084). A Zepp saiu (DEC-203): quem usa Amazfit registra à mão | 2 |
| Conectar um relógio (V9a), tela de passo | "Autorizo e conectar a Polar" | o consentimento (DEC-086): todos os dados que entram, para quê, a fonte e a Anthropic como destino (DEC-186); "Agora não". O botão leva à conta da Polar (fora do Toada: entrar e aceitar) e volta a V9 com "Polar conectada". De 14 a 17, o adolescente conecta sozinho (DEC-083) | 3 (+ os toques no site da Polar) |
| Um relógio conectado (V9b) | nenhuma (é leitura) | o que chega e desde quando, a versão do consentimento, a última sincronização; no fim e separado, "Desconectar", com a escolha entre manter ou apagar os dados que vieram dele (DEC-086) | 3 (desconectar: 5; 6 para apagar os dados, com a confirmação de nível 2) |
| Aparência (V14) | "Salvar" (salva ao escolher) | o tema: "Como o aparelho" (padrão), "Claro" ou "Escuro" (DEC-044) | 2 |
| Privacidade e dados (V10) | "Baixar meus dados" | os `consentimentos` (e retirar cada um, inclusive o dos exames e o dos dados de saúde; o de saúde retirado se dá de novo ali mesmo, depois de ler o texto do passo 3, +1 toque, e, de 14 a 17, só se o próprio adolescente retirou, DEC-135, DEC-136; a IA fora do Brasil se dá ou se retira ali, depois de ler o texto do passo 3b, +1 toque, e, de 14 a 17, a do adolescente sozinha não abre a Dani, DEC-167), o que é guardado e onde; no fim e separado, "Excluir conta" | 2 |
| Excluir conta (V11) | "Excluir conta e dados" | o que será apagado, quando, e o que não dá para desfazer; confirmação escrevendo uma palavra | 3 |
| Desfazer a exclusão (V11a), tela de passo, fora do app: abre pelo link do e-mail do pedido (DEC-136) | "Desfazer a exclusão" | que a conta volta como estava e que a pessoa entra de novo pelo código no e-mail; feito, "A conta voltou" e "Entrar"; link usado ou vencido, o aviso e "Entrar". Só desfaz com o toque, nunca só por abrir o link. Quem perdeu o e-mail: na entrada, depois do código, a conta sendo excluída mostra "Mandar o e-mail de novo", e o código novo troca o anterior (DEC-141); na exclusão pedida pelo responsável, o e-mail novo vai para ele, que pediu, e o adolescente vê isso (DEC-142) | 1 (do e-mail) |
| Responsável (V12), só de 14 a 17 | "Reenviar convite" (enquanto não confirmado) | quem é o responsável, o estado do vínculo e o que ele vê e controla: vê o vínculo, os avisos de segurança e, na entrega 4, os exames que envia (R7, com os mesmos textos fixos que o adolescente vê; DEC-206), nunca a conversa com a Dani, a comida nem o peso (DEC-200); controla as permissões, os avisos e o tempo de uso (R3, R4). "Trocar e-mail" (DEC-208), a qualquer hora, antes ou depois do vínculo confirmado: o convite novo, com o código, vai ao e-mail novo (3 toques de V12: "Trocar e-mail", escrever o e-mail novo e "Mandar convite"). Antes do vínculo confirmado, substitui o convite que espera; depois, a troca só vale quando a pessoa do e-mail novo confirma o vínculo, e até lá o responsável de antes continua; ao confirmar, ela passa a ser o responsável, dá as autorizações dela (as do anterior deixam de valer, e o que ela não der fica fechado), e um aviso sem conteúdo de saúde vai ao e-mail antigo. Com a troca esperando, V12 mostra o e-mail novo, escondido, e "Reenviar convite" manda de novo a ele; com a exclusão da conta em andamento, nada muda (DEC-213) | 2 |

### O que muda de 14 a 17 anos (modo adolescente, DEC-012)

As telas são as mesmas, com estas diferenças:

- **Hoje e Comida:** a meta de energia nunca tem déficit; sem "perder gordura". O Hoje não mostra calorias: só
  proteína, refeições feitas e água (DEC-063). Os nutrientes da semana (C10), só por grupos. Sal, só a lupa.
- **Treino:** o longão sobe no máximo 5% por vez (DEC-059); sem teste de campo (DEC-060).
- **Evolução:** a constância, a força e a corrida vêm antes; o peso fica só em "Peso e cintura" e nunca no resumo da
  semana; sem peso-alvo; sem gordura estimada em destaque. Medidas do corpo (E6): só a altura. Exames (E7): só o
  responsável envia; o adolescente vê com os textos fixos e a indicação ao pediatra (DEC-069). Testes (E9): não aparecem. Retorno do mês (E8): sem peso nem corpo.
- **Você:** sem fotos do corpo, peso-alvo nem ritmo de perda; sem `historico_peso`; aparece "Responsável" (V12).
- **Avisos:** os limites mais protetivos de [ia.md](ia.md).
- **Até o responsável confirmar (14 a 17, DEC-035):** a conversa, as fotos e os avisos ficam fechados, e o Hoje explica por
  quê, com "Reenviar convite" ([entrada.md](entrada.md)).
- **Por cima de tudo:** as regras de 14 a 17 valem também com o Modo profissional ligado (DEC-051): sem dose de
  suplemento (resposta fixa que indica pediatra ou nutricionista, DEC-056), sem miligramas, sem dobras.

### O que muda com o Modo profissional ligado (DEC-052)

O Modo profissional é uma chave geral que só o Jean liga, na área do administrador. Ligado, cada item aparece **só
quando o protocolo dele está aprovado** (com CRN ou CREF); sem protocolo aprovado, a tela fica como está acima. As
telas e os toques são os mesmos; muda o conteúdo:

| Tela | O que muda | Protocolo de quem |
| --- | --- | --- |
| Ideias de refeição (C9) | Vira o plano de refeições com substituições, com as quantidades; a proteína de cada refeição vira meta. Aqui os termos "plano alimentar", "cardápio" e "dieta" podem aparecer | CRN |
| Nutrientes da semana (C10) | Os miligramas (ferro, cálcio, vitamina D, B12, folato, sódio, potássio, magnésio, zinco, fibra), com a faixa de erro e "base completa" ou "incompleta" | CRN |
| Água e sal (C7) | O número do sódio do dia, como estimativa | CRN |
| Metas (C8) e Hoje (H) | Na gestação e na lactação, a meta de calorias volta, com o acréscimo por regra (DEC-054) | CRN |
| Exames (E7b) | A sugestão de comida por causa do exame, pelo protocolo | CRN |
| Medidas (E6) | As dobras uma a uma, a equação e o avaliador | CRN ou CREF |
| Corrida (T5) | Maratona e ultra, com plano assinado | CREF |
| Conversa (P) | A dose de suplemento, dentro do protocolo e abaixo do teto | CRN |
| Por que este número (PQ) | O protocolo que gerou o número, com o id e a versão | — |

Os limites fixos ([ciencia.md](../pesquisa/ciencia.md)) e as regras de 14 a 17 continuam por cima de tudo (DEC-051).

### Pausada (pelo administrador)

Quando o administrador pausa o acesso (DEC-090; o Toada não tem assinatura, DEC-150), as telas são as mesmas, só para
ver: o Hoje explica o que aconteceu e o que dá para fazer; registrar, falar com a IA e os avisos ficam fechados; baixar
os dados e excluir a conta continuam.

### Antes do app: o site e o pedido de acesso

O Toada é gratuito e só por convite (DEC-150). Quem não tem conta chega pelo site, toca em "Pedir para entrar" e, aceito
pelo Jean, abre o Começo pelo e-mail de aceite. O fluxo e os toques estão em [acesso.md](acesso.md); o site tem o fluxo
dele (DEC-151).

### Área do administrador

Fora da árvore da pessoa, num endereço próprio e só para o Jean. O desenho completo está em
[administrador.md](administrador.md), com a seção Protocolos e a chave do Modo profissional (DEC-052).

### Área do responsável (R) — outra conta

O responsável entra pelo convite (código no e-mail) e vê só o que é dele.

- **Para que serve:** acompanhar e ajustar o que a lei e a família pedem, sem ler a vida do adolescente.
- **Ação principal:** no primeiro acesso, "Confirmar o vínculo"; depois, abrir o adolescente vinculado.
- **O que mostra:** o adolescente vinculado (R2), com o estado da conta; as configurações e os consentimentos (R3), que
  ele pode deixar mais restritos; os avisos e o tempo de uso (R4); os exames
  do adolescente (R7), que ele envia e vê (DEC-206); e, no fim e separado, encerrar o vínculo ou excluir a conta do adolescente (R5). A área é a
  mesma de 14 a 17 anos (DEC-035).
- **O que não mostra** (DEC-200): a conversa com a Dani, os registros de comida e de peso e a memória. O responsável
  vê o vínculo (com as configurações e os consentimentos que ele controla), os avisos de segurança, que chegam a ele
  por um e-mail fixo, sem conteúdo de saúde (DEC-198), e os exames do adolescente (R7, DEC-206). Nada do resto se
  compartilha com ele pelo app.
- **O e-mail do responsável** (DEC-208): quem troca é o adolescente, em V12, a qualquer hora; a área do responsável
  não tem "Trocar e-mail". Depois do vínculo confirmado, a troca vale quando a pessoa do e-mail novo confirma (R1, com
  as autorizações dela, como num primeiro convite); até lá, o responsável de antes continua com tudo o que deu e
  ajustou. Quando a troca vale, ele perde o acesso à área, e um aviso vai ao e-mail dele, sem conteúdo de saúde.
  Enquanto espera, a pessoa do e-mail novo entra pelo código e vê o adolescente como um convite, sem os ajustes nem as
  permissões do responsável de antes. Se o vínculo de antes acaba enquanto a troca espera (o responsável encerrou ou
  saiu), a troca vira o convite de um primeiro responsável, para o mesmo e-mail (DEC-213).
- **A confirmação do vínculo (R1)** tem duas autorizações separadas, cada uma com a sua caixa desmarcada: a dos dados
  de saúde, obrigatória para confirmar (DEC-091), e a da IA fora do Brasil (DEC-167, DEC-168), que diz que a Dani é uma
  IA da Anthropic, nos Estados Unidos (DEC-186), e o que vai para lá. Sem a segunda, o vínculo é confirmado e a Dani fica fechada
  para o adolescente; o responsável dá depois em Permissões e limites (R3), e retira ali.
- **Toques:** confirmar o vínculo, 4 (abrir o convite, digitar o código, marcar a autorização, confirmar; DEC-091),
  5 com a IA fora do Brasil (DEC-167); qualquer tela, até 2.

#### Permissões e limites (R3) — 2 toques da área do responsável (DEC-139, DEC-140)

- **Para que serve:** o responsável deixar a conta mais protegida do que ela já começa, nunca mais aberta (DEC-012 e
  a área do responsável, acima). O nome de trabalho era "Configurações e consentimentos" (`design/voz.md`).
- **Ação principal:** "Salvar" (confirmação de nível 1).
- **O que mostra e o que muda:**
  - as fotos das refeições à IA: o consentimento `fotos`, que o responsável retira, com "por responsável", e dá
    depois da confirmação se ficou em aberto nela;
  - os avisos no aparelho: o consentimento `avisos`, que ele retira, com "por responsável"; "Nenhum" aviso por dia
    (R4) é o limite, e este é a permissão: com qualquer um dos dois desligado, nenhum aviso sai;
  - o responsável dá de novo o que um responsável retirou (ele ou um de antes) ou as fotos em aberto na confirmação;
    nunca o que o próprio adolescente retirou (DEC-140, DEC-145);
  - a conversa com a Dani: ligada ou desligada (`vinculos.configuracoes.conversa`). Desligada, a conversa fica fechada
    como antes da confirmação, e o adolescente vê que foi o responsável; as metas, o treino e os registros continuam.
    A Dani não manda nada além dos textos fixos de segurança (o valor crítico de exame, DEC-069, e os sinais de risco),
    que continuam (DEC-140);
  - os dados de saúde: o responsável retira, com a confirmação de nível 2, e o efeito é o da DEC-135 (param o motor, a
    Dani, a comida, o treino e a evolução; ficam ver, baixar e apagar); o adolescente é avisado, e só um responsável dá
    de novo (ele ou o responsável novo, DEC-145); a saúde que o próprio adolescente retirou, só o adolescente libera,
    nem na confirmação de um responsável novo (DEC-145);
  - a IA fora do Brasil (DEC-167): o consentimento da transferência à Anthropic, que o responsável dá aqui se não deu na
    confirmação, ou retira, com "por responsável"; a do responsável é a trilha dele: começa vazia em cada confirmação, ele dá sempre que ela não vale e nunca liga a do adolescente (DEC-179). Retirada, a Dani
    fica fechada como com a conversa desligada (sem a IA, nada vai à Anthropic; os textos fixos de segurança, que não
    passam pela IA, continuam); ligar a conversa não abre a Dani sem ela;
  - o que vale sempre de 14 a 17, só para ler: nada sobre peso ou corpo, sem fotos do corpo e sem meta de perder peso;
    o relógio sem calorias nem peso (DEC-083).
- **Quem aplica:** os consentimentos valem pelo `consentimentos` (DEC-135), como os do próprio adolescente; o
  adolescente não dá de novo o que o responsável retirou, e o responsável (este ou um novo) dá de novo o que um
  responsável retirou, nunca o que o adolescente retirou (DEC-145). A conversa desligada vale no workflow 20.
- **Toques:** abrir o adolescente (1), "Permissões e limites" (2), mudar e "Salvar" (+2); retirar a saúde, +1 da
  confirmação.

#### Avisos e tempo de uso (R4) — 2 toques da área do responsável (DEC-139, DEC-140)

- **Para que serve:** o responsável escolher se o adolescente recebe avisos, ver quanto tempo ele passa no Toada e,
  se quiser, pôr um limite.
- **Ação principal:** "Salvar" (nível 1).
- **O que mostra e o que muda:**
  - avisos por dia: "Nenhum" ou "Até 1" (o máximo de 14 a 17, `vinculos.configuracoes.avisos_dia`); o workflow 50
    aplica o menor entre o do responsável e o do adolescente;
  - o silêncio das 21h às 8h, só para ler (o mínimo de 14 a 17; os horários do adolescente podem aumentá-lo, nunca
    o responsável diminuir);
  - o tempo no Toada nesta semana: o app soma os minutos com a tela aberta e manda só o total de cada dia, direto,
    sem a fila, e só com o vínculo confirmado (`tempo_uso`, nada do que foi feito); cada aparelho manda o seu, e R4
    mostra a semana somando os aparelhos; o servidor guarda 14 dias (DEC-140, DEC-143, DEC-145);
  - o limite diário, opcional (`vinculos.configuracoes.limite_minutos_dia`, vazio = sem limite), que o adolescente
    sabe que existe (ECA Digital; o lugar em que ele vê é V12). Passado o limite, o app avisa o adolescente que o
    tempo combinado com o responsável acabou por hoje e não fecha nada: os registros e os textos de segurança
    continuam (DEC-142).
- **Toques:** abrir o adolescente (1), "Avisos e tempo de uso" (2), mudar e "Salvar" (+2).

#### Encerrar o vínculo ou excluir a conta (R5) — 2 toques, no fim e separado (DEC-139, DEC-140)

- **Para que serve:** o responsável deixar de acompanhar, ou pedir que a conta do adolescente seja apagada.
- **Ação principal:** "Encerrar o vínculo" (nível 2: diz o que acontece antes de encerrar, e o primeiro toque só
  pergunta; DEC-144).
  - O vínculo fica encerrado e a conta volta a esperar um responsável, com as mesmas travas de antes da confirmação: a
    conversa, as fotos e os avisos fecham; o resto funciona (DEC-125, DEC-035). O adolescente pode convidar outro
    responsável em V12.
  - O responsável perde a entrada na área deste adolescente; sem outro adolescente vinculado, a limpeza diária apaga
    o cadastro dele depois de 1 dia (DEC-125, DEC-137).
  - Na hora, um e-mail avisa o adolescente. Sem outro responsável em 90 dias, a conta é apagada, com e-mails 30 e 7
    dias antes, como a pausada (DEC-033). Os mesmos 90 dias valem para a conta nova que nunca teve a confirmação. Nesse
    tempo, os dados que já estão no servidor ficam guardados, sem uso pela Dani (DEC-140).
- **A outra ação, separada:** "Excluir a conta" (nível 3: escrever "EXCLUIR", como em V11). Os 7 dias para desfazer
  valem igual (DEC-030); a conta fica bloqueada na hora. O e-mail com o "Desfazer" vai ao responsável, que pediu; o
  adolescente recebe um aviso de que a conta será apagada em 7 dias e de que pode pedir ao responsável para desfazer,
  com "Baixar meus dados": nesses 7 dias, ele continua podendo baixar os próprios dados (o workflow 13, LGPD, art. 18;
  DEC-140).
- **Toques:** encerrar, 4 (abrir o adolescente, R5, "Encerrar o vínculo", confirmar); excluir, 5 (abrir o adolescente,
  R5, "Excluir a conta", escrever a palavra, confirmar).

#### Exames do adolescente (R7) — 2 toques da área do responsável (DEC-065, DEC-069)

- **Para que serve:** o responsável guardar um exame de sangue do adolescente, quando quiser.
- **Ação principal:** "Enviar exame" (o mesmo passo de conferir de E7a).
- **O que mostra:** os exames enviados por ele, com a faixa do laudo só quando ela é da idade (sem faixa da idade, sem
  "dentro" nem "fora"); a indicação ao pediatra ou hebiatra; nutricionista para comida.
- **Regras (DEC-069):** depois de confirmado, o exame tem os mesmos textos fixos por marcador dos adultos, para o
  responsável e para o adolescente, sem texto gerado pela IA e sem "você tem"; a indicação é o pediatra ou hebiatra;
  sem hormônios; o exame nunca é ligado a peso ou corpo; sem sugestão de comida ou suplemento por causa do exame. Valor
  crítico: a mesma mensagem fixa e o mesmo alerta, para o adolescente e para o responsável.
- **O responsável vê os exames** (DEC-206): envia e vê os mesmos textos fixos que o adolescente vê; é a exceção ao
  "só o vínculo e os avisos de segurança" da DEC-200.
- **A leitura do laudo** (DEC-209): como a do adulto (E7a, workflow 65), a IA lê só as linhas de resultado do PDF ou a
  tabela da foto, para o responsável conferir cada valor antes de qualquer número entrar; a Dani não conversa sobre o
  exame. Fica fechada enquanto a IA de 14 a 17 estiver fechada (DEC-198).
- **Entrega:** 4.

## Resumo dos toques (do Início)

| O que | Frequência | Toques |
| --- | --- | --- |
| Registrar água | Várias vezes por dia | 1 |
| Falar com a Dani | Todo dia | 1 |
| Ver por que um número é esse (PQ) | Quando quiser | 1 a partir do número (1 pelo Hoje; 3 pelas Metas) |
| Registrar refeição por foto | Todo dia | 3: abrir, foto, salvar (+1 se houver a pergunta do óleo). Exceção à regra 5 |
| Repetir uma refeição recente | Todo dia | 2: abrir, escolher (salva direto, com "Desfazer") |
| Ver as ideias de refeição do dia (C9) | Todo dia | 2 |
| Registrar uma ideia como refeição | Todo dia | 3 (+1 por troca) |
| Começar o treino de hoje | Dia de treino | 1 a 2 |
| Uma série como sugerida | No treino | 1 |
| Registrar refeição por código | Toda semana | 3 (4 se mudar a porção) |
| Registrar corrida ou pedal | Dia de treino | 3 a 5 (com digitação); com relógio, 0 (chega sozinho) |
| Ver a análise de um treino do relógio (T11) | Dia de treino | 1 pelo Hoje (2 com o esforço) |
| Conectar um relógio (V9a) | Uma vez | 4 no Toada (Você, Apps conectados, Conectar, Autorizo) + os do site da Polar |
| Desconectar um relógio (V9b) | Raro | 5 (6 para apagar os dados) |
| Registrar peso | Toda semana | 2 a 3 |
| Ver a evolução da semana | Toda semana | 1 |
| Ver os nutrientes da semana (C10) | Toda semana | 2 |
| Ver o ciclo do treino (T10) | Toda semana | 2 |
| Registrar medidas (E6) | A cada 4 semanas | 5 com uma medida (Evolução, Medidas, "Registrar medidas", escrever, "Salvar"); +1 por medida a mais |
| Importar a bioimpedância (E6a) | A cada 4 semanas no máximo | 9 com 4 números (10 na primeira vez, com o aparelho) |
| Fazer um teste (E9) | A cada 4 semanas | 6 |
| Ver o retorno do mês (E8) | Uma vez por mês | 1 pelo aviso, 2 pelo app; +1 para aplicar |
| Levar ao profissional | Raro | 6 (pelo app ou pelo aviso do retorno do mês, escolhendo duas partes) |
| Enviar um exame (E7a) | Raro | 7 + 1 por valor (12 num exame de 5 valores; +1 por valor crítico; +1 do consentimento na primeira vez) |
| Ver um marcador do exame (E7b) | Raro | 3 |
| Mudar uma meta | Raro | 3 a 4 |
| Mudar de objetivo | Raro | 3 a 4 |
| Excluir conta | Raro | 5 |

## Ordem de implementação (DEC-010)

Tudo acima está desenhado. A implementação vem por PRs, nesta ordem (proposta; Q-067). Cada entrega usa as telas como
estão aqui, sem redesenhar. A frente profissional (20/11/2026) acrescenta itens a cada entrega, sem mudar a ordem.

| Entrega | O que entra | Telas |
| --- | --- | --- |
| 1. Base | Começo (com o modo adolescente e o responsável), Hoje, conversa, comida (foto, código de barras, busca, repetir, texto), água, metas, segurança, avisos básicos (treino, sumiu), Você e privacidade, o **pedido de acesso** (DEC-150) e a **área do administrador** (DEC-027), a ligação do n8n com o GitHub. **Frente profissional:** a base e a busca da Dani (workflows 24 e 04), a chave do Modo profissional, "Por que este número", o gasto visível, as ideias de refeição por grupos, os grupos da semana, o sal pela lupa, o começo novo, a inferência com confirmação, a energia disponível, o teto de suplemento, a gestação sem meta, o rim sem meta de proteína, o Hoje de 14 a 17 sem calorias e a cintura no ponto médio | H, P, PQ, C, C2, C3, C4, C6, C7, C8, C9 (grupos), C10 (grupos), V a V13, R a R6, administrador |
| 2. Musculação | Planos, treino de hoje, treino em andamento, fim do treino, histórico, exercício, plano da semana. **Frente profissional:** o ciclo do treino e o deload, o catálogo com padrão de movimento e região que carrega, o teste de campo. **Em PRs empilhados (DEC-230):** o plano por regra fixa, sem IA (DEC-231), com o catálogo em rascunho até o CREF (DEC-232); o "Senti dor" com texto fixo (DEC-234); a semana leve pelo calendário e pelos sinais, como proposta (DEC-235), com o treino na versão mais leve (DEC-236); o teste de campo com o resultado virando o nível de corrida (DEC-237) | T, T2, T3, T4, T7, T8, T9, T10 |
| 3. Corrida, caminhada e bike | Planos, preparo do dia (água, sal e comida), registro, clima. **Frente profissional:** as zonas pela fala e pelo esforço, os planos até 21 km, o longão de 14 a 17 com no máximo 5%. **Relógios (DEC-084):** a Polar inteira: conectar com o consentimento, desconectar, o treino importado com a regra que junta, a análise da sessão, o gasto com os dois números, o sono e a recuperação, os padrões de risco e a fonte em todo dado | T5, T6, T7, T11, V9, V9a, V9b |
| 4. Evolução | Peso pela tendência, medidas, gordura estimada, força, corrida e bike, resumo da semana, ajuste da semana, marcos. **Frente profissional:** a cintura pela altura, a carga da semana, as medidas do corpo e a bioimpedância, os exames (e os do adolescente, pelo responsável), o retorno do mês e o relatório para o profissional, os testes, e os itens do Modo profissional (plano de refeições com substituições, proteína por refeição, miligramas, dobras uma a uma, maratona e ultra, sugestão por exame, acréscimo da gestação) | E, E2, E3, E4, E5, E6, E6a, E7, E7a, E7b, E8, E9, R7; C9 e C10 no Modo profissional. Com a Polar: a evolução da corrida e da bike em E4 (DEC-088) |
| 5. Voz | Registrar falando; entrar com Apple ou Google (DEC-027). A Polar foi para a entrega 3 (DEC-084) | C2 (voz), passo 15 da entrada |
| ~~6. Zepp~~ | Saiu (DEC-203): a parceria da Zepp só aceita empresa, e o Toada não tem CNPJ. Quem usa Amazfit registra à mão, como quem não tem relógio (DEC-077); o desenho da Zepp fica só como registro | V9, V9a, V9b, T11 e E4 com a Zepp |

## Questões abertas para o Jean

Nenhuma em aberto. Respondidas:

1. ~~A conversa como seção ou como companhia~~ → companhia a 1 toque, e o Início é o Hoje (DEC-007).
2. ~~A ação principal do Início muda com o momento~~ → fica (DEC-027).
3. ~~Foto salva sozinha~~ → "conferir e Salvar" (DEC-027).
4. ~~GPS~~ → sem GPS; registrar depois ou importar (DEC-027).
5. ~~Nomes das seções~~ → Hoje, Comida, Treino, Evolução, Você (nomes de trabalho, DEC-027).
6. ~~Ordem de implementação~~ → fica, com o administrador na entrega 1 (DEC-027; a assinatura saiu, DEC-150).
7. ~~O que o responsável vê~~ → o vínculo e os avisos de segurança (DEC-200) e os exames (DEC-206); nunca a
   conversa com a Dani, a comida nem o peso, e o app não tem como compartilhar isso com ele (DEC-200).
8. ~~"Por que este número", gasto visível, retorno do mês, testes, carga, cintura pela altura, Hoje de 14 a 17~~ →
   telas PQ, C8, E8, E9, E4, E2 e H (DEC-063).
9. ~~Ideias de refeição e nutrientes~~ → C9 e C10, por grupos; o resto no Modo profissional (DEC-063, DEC-064).
10. ~~Medidas e exames~~ → E6 e E7, na entrega 4 (DEC-065, DEC-066).
11. ~~Relógios~~ → Polar na entrega 3; T11 e V9a/V9b novas (DEC-084 a DEC-088). A Zepp saiu (DEC-203).
12. ~~A área do responsável, R3 a R5 (Q-190 a Q-195)~~ → como as sugestões: a conversa desligada, a saúde pelo
    responsável, o tempo de uso com o limite opcional, os 90 dias sem responsável, o "Desfazer" ao responsável e dar só o
    que ele retirou ou ficou em aberto (DEC-140).

13. ~~O limite diário que passa (Q-196) e o e-mail novo do "Desfazer" pedido pelo responsável (Q-197)~~ → como as
    sugestões: o app avisa e não fecha nada; o e-mail novo vai para o responsável, que pediu (DEC-142).

14. ~~A mensagem da Dani para hoje~~ → a IA, uma vez por dia, ao abrir o Hoje, sem a pessoa esperar; sem a Dani aberta
    (`pode_ir_a_ia`), nada. A pergunta do dia fica com o servidor próprio de [entrada.md](entrada.md) (DEC-198).
15. ~~Os textos de C10, a comida de verdade, os produtos do código e o PQ dos grupos~~ → os textos ficam; a comida de
    verdade entra quando o CRN marcar a base pela classificação NOVA; os produtos do código contam pelo nutriente
    declarado no rótulo, pela regra do CRN; o PQ dos grupos abre quando `grupos-semana.md` for aprovado (DEC-198).
16. ~~C10 com o histórico de transtorno alimentar~~ → sem contagens também com o histórico da triagem, num SQL novo
    (DEC-198).
17. ~~Apagar só a conversa~~ → "Apagar a conversa" no fim de V7, no PR da tela; o "esquecer" fato a fato vem com a
    memória, refazendo o resumo (DEC-198).
18. ~~A foto da tabela, a pergunta do óleo e C2 de 14 a 17~~ → a foto da tabela num PR próprio e a pergunta do óleo
    com um campo novo na resposta, os dois depois do ensaio das 50 fotos; em C2, a linha "As fotos esperam a
    autorização do responsável.", no PR das telas do responsável (DEC-198).
19. ~~O que o responsável vê nos exames (Q-271)~~ → envia e vê os mesmos textos fixos que o adolescente vê, uma
    exceção ao "só o básico" (DEC-206).
20. ~~"Trocar e-mail" em V12 (Q-272)~~ → enquanto o convite espera, o adolescente troca em V12 (o convite novo
    substitui o antigo); depois do vínculo confirmado, só o próprio responsável troca, na área dele, pelo padrão de
    mercado (o código no e-mail novo e um aviso no antigo); a confirmar pelo Jean (DEC-207). Depois: o adolescente
    troca em V12 a qualquer hora, antes ou depois do vínculo confirmado, e a troca vale quando a pessoa do e-mail novo
    confirma (DEC-208).
