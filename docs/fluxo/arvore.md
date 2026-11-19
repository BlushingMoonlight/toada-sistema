# Árvore: seções, telas e ações

Escrito em 19/11/2026. Sem visual (ver [LEIA-ME.md](LEIA-ME.md)): aqui está **o que** existe e **onde**, não **como**
aparece. Os nomes dos dados vêm de [dados.md](dados.md). A direção de design escolhida é o **Painel do
dia, com o tom do Treinador silencioso** (DEC-006): o Início é o Hoje e a conversa fica a 1 toque (DEC-007). O jeito de
mostrar é da Fase 2.

**A árvore é completa (DEC-010):** tudo o que o Boora faz está aqui. O que não entra na primeira entrega está desenhado
do mesmo jeito e marcado na seção "Ordem de implementação", no fim.

## As regras da árvore

1. **Cinco seções no primeiro nível:** Hoje, Comida, Treino, Evolução e Você. Trocar de seção é 1 toque, de qualquer
   tela.
2. **A Dani está a 1 toque de qualquer tela** ("Falar com a Dani"). A conversa não é uma seção: ela acompanha
   a pessoa. Quando a conversa é aberta de uma tela, a Dani sabe de onde ela veio ("você estava vendo o almoço").
3. **Uma ação principal por tela.** O resto é secundário.
4. **No máximo 2 níveis abaixo da seção** até qualquer tela (seção › lista ou índice › item). As telas de passo de
   uma mesma ação (o treino em andamento e o fim do treino; o resultado da foto) não contam como nível.
5. **O que é de todo dia fica a 1 ou 2 toques do Início.** O raro fica em Você, perto do que ele afeta. **Exceção:**
   a refeição por foto custa 3 toques (abrir, tirar a foto, conferir e salvar), porque o toque da foto e o de conferir
   o que a IA entendeu são inevitáveis enquanto a refeição só for salva depois de a pessoa ver. Se a Q-039 decidir salvar direto com "Desfazer",
   ela cai para 2 e a exceção sai.
6. **O perigoso fica no fim e separado** (excluir conta, apagar dados), nunca ao lado da ação principal.
7. **Sempre dá para voltar** à tela de cima sem depender do navegador.

## A árvore

Os nomes que a pessoa lê (definitivos, DEC-049) estão em [voz.md](../design/voz.md), seção 6. Aqui ficam os nomes de
trabalho e o código de cada tela (H, C2, V13), que os outros documentos usam.

```mermaid
flowchart TD
    H["Hoje (início)"]
    P(["Conversa com a Dani<br/>1 toque de qualquer tela"])
    C["Comida"]
    T["Treino"]
    E["Evolução"]
    V["Você"]

    H --- C
    H --- T
    H --- E
    H --- V
    H -.-> P

    C --> C2["Registrar refeição<br/>(foto, código, buscar, repetir, escrever)"]
    C2 --> C3["O que foi entendido<br/>(resultado da foto)"]
    C2 --> C4["Produto do código"]
    C --> C6["Refeição"]
    C --> C7["Água e sal do dia"]
    C --> C8["Metas do dia"]

    T --> T2["Treino de hoje"]
    T2 --> T3["Treino em andamento"]
    T3 --> T4["Fim do treino"]
    T --> T5["Corrida, caminhada ou bike de hoje"]
    T --> T6["Registrar atividade"]
    T --> T7["Histórico"]
    T --> T8["Exercício"]
    T --> T9["Plano da semana"]

    E --> E2["Peso e medidas"]
    E --> E3["Força"]
    E --> E4["Corrida e bike"]
    E --> E5["Resumos da semana"]

    V --> V2["Corpo"]
    V --> V3["Objetivos"]
    V --> V4["Comida: restrições e escolhas"]
    V --> V5["Treino: local, equipamentos, dias"]
    V --> V6["Saúde e segurança"]
    V --> V7["O que a Dani sabe"]
    V --> V8["Avisos"]
    V --> V9["Integrações"]
    V --> V10["Privacidade e dados"]
    V10 --> V11["Excluir conta"]
    V --> V12["Responsável<br/>(14 a 17 anos)"]
    V --> V13["Assinatura"]
    V --> V14["Aparência"]

    R["Área do responsável<br/>(outra conta)"]
    R --> R2["Adolescente vinculado"]
    R2 --> R3["Configurações e consentimentos"]
    R2 --> R4["Avisos e tempo de uso"]
    R2 --> R5["Encerrar o vínculo ou excluir a conta"]
    R2 --> R6["Assinatura (o responsável paga)"]

    ADM["Área do administrador<br/>(só o Jean, administrador.md)"]
```

## As telas

Cada tela tem: para que serve, **a ação principal**, o que mostra (na ordem: o que precisa da pessoa, depois o
conteúdo, depois o resto), de onde vêm os dados, para onde vai cada ação e **a quantos toques fica do Início**.

### Hoje (H) — 0 toques

- **Para que serve:** saber o que fazer hoje e fazer o próximo passo.
- **Ação principal:** o próximo passo do dia, que muda com o momento: "Começar o treino" em dia de treino ainda não
  feito, perto do horário de treinar; nos outros momentos, "Registrar refeição".
- **Ações rápidas (até 3):** "Registrar refeição" (quando não for a principal), "+ água" (um toque registra o
  `recipiente_padrao`), "Falar com a Dani".
- **O que mostra, nesta ordem:**
  1. o que espera a pessoa, uma coisa por vez, nesta prioridade: um `alerta_seguranca`; um pagamento atrasado ou a
     conta pausada ([assinatura.md](assinatura.md)); o fim do teste (a partir do dia 5); uma `proposta` da Dani
     para confirmar; a pergunta do dia ([entrada.md](entrada.md));
  2. a mensagem da Dani para hoje (uma ou duas frases: o que importa hoje e por quê);
  3. o treino de hoje (o que é, quanto tempo) ou "descanso";
  4. comida de hoje: calorias e proteína consumidas e a meta;
  5. água de hoje e a meta (com o motivo, quando a meta subiu: "dia de corrida", "calor");
  6. de manhã, a pergunta opcional de sono e disposição.
- **Dados:** `plano_*`, `consumo_dia`, `meta_*`, `registro_agua`, `mensagem`, `proposta`, `alerta_seguranca`.
- **Vai para:** Treino de hoje (T2 ou T5), Registrar refeição (C2), conversa (P), Comida (C), Água (C7).

### Conversa com a Dani (P) — 1 toque de qualquer tela

- **Para que serve:** perguntar, contar, pedir mudança, receber as propostas.
- **Ação principal:** escrever (ou falar) uma mensagem.
- **O que mostra:** a conversa, da mais antiga para a mais nova; as `proposta` pendentes ficam na conversa com
  "Aplicar" e "Agora não", e o "por quê" junto; a Dani pode mostrar um resumo (o dia, a semana) dentro da conversa.
- **Dados:** `mensagem`, `proposta`, `memoria` e o contexto de [ia.md](ia.md).
- **Vai para:** qualquer tela que a Dani citar ("abre o treino de hoje"), voltando para a conversa.
- **Registrar pela conversa:** a pessoa pode escrever "comi um pão com ovo" ou "corri 5 km em 30 min" e a Dani
  registra (com "Desfazer").

### Comida (C) — 1 toque

- **Para que serve:** ver e mudar o que foi comido no dia.
- **Ação principal:** "Registrar refeição".
- **O que mostra:** o dia escolhido (hoje por padrão; ir para outro dia); as refeições do dia com as calorias de cada
  uma; o total do dia contra as metas (calorias, proteína, carboidrato, gordura); água e sal do dia.
- **Dados:** `refeicao`, `item_refeicao`, `consumo_dia`, `meta_*`, `registro_agua`, `sodio_dia`.
- **Vai para:** C2, C6, C7, C8.

#### Registrar refeição (C2) — 1 toque do Início (ação rápida) ou 2 pela seção

- **Para que serve:** registrar uma refeição do jeito mais rápido.
- **Ação principal:** tirar a foto (a câmera já abre aqui).
- **Os outros jeitos, na mesma tela:** ler código de barras, buscar um alimento, repetir uma refeição recente
  (`alimentos_frequentes`), escrever ou falar.
- **Qual refeição:** sugerida pela hora (café, almoço, lanche, jantar), e dá para trocar.
- **Vai para:** C3 (foto), C4 (código), lista de busca (dentro de C2), Comida (repetir salva direto, com "Desfazer").

#### O que foi entendido (C3) — 2 toques do Início

- **Para que serve:** conferir o que a IA viu na foto.
- **Ação principal:** "Salvar" (já marcado como pronto; a pessoa só confere).
- **O que mostra:** os itens que a IA viu, com a quantidade em medida caseira (colher, unidade, concha) e as calorias de
  cada; o total como número aproximado ("~650 kcal"), com a faixa ao tocar no número (DEC-019); a
  `confianca_estimativa`; só quando a IA suspeita de gordura escondida (fritura, molho), uma pergunta de um toque
  ("teve óleo ou manteiga?", DEC-027).
- **Ações:** mudar a quantidade de um item, trocar um item, tirar ou acrescentar.
- **Dados:** foto → IA de visão → base de alimentos (ver [motor.md](motor.md)).
- **Vai para:** Comida, ou de volta ao Início se veio de lá.

#### Produto do código (C4) — 3 toques do Início (4 se mudar a porção)

- **Para que serve:** registrar um produto embalado.
- **Ação principal:** "Salvar" com a porção.
- **O que mostra:** o nome do produto, a tabela por porção e a porção sugerida (a última que a pessoa usou ou a do
  rótulo). Se o código não for encontrado: tirar foto da tabela nutricional (a IA lê) ou buscar pelo nome.
- **Dados:** Open Food Facts e a base própria (ver [tecnico.md](../pesquisa/tecnico.md)).

#### Refeição (C6) — 2 toques

- Ver e mudar uma refeição registrada. **Ação principal:** "Salvar". No fim e separado: "Apagar refeição" (com
  "Desfazer").

#### Água e sal do dia (C7) — 2 toques

- **Para que serve:** ver a água do dia, mudar um registro, entender a meta.
- **Ação principal:** "+ água" (`recipiente_padrao`); outra quantidade a um toque a mais.
- **O que mostra:** quanto bebeu e a meta; por que a meta é essa hoje (base + treino + calor); o sódio estimado do
  dia (sempre como estimativa); a `sugestao_sal`, quando houver; os registros do dia, para corrigir.

#### Metas do dia (C8) — 2 toques

- **Para que serve:** ver e mudar as metas de comida e de água.
- **Ação principal:** "Mudar meta".
- **O que mostra:** cada meta, de onde veio ("estimado pela sua altura, peso, idade e treinos") e a última mudança
  (`historico_metas`). Mudar uma meta pede confirmação, e a Dani explica o efeito; abaixo do limite seguro de
  [ciencia.md](../pesquisa/ciencia.md), não aceita e diz por quê.

### Treino (T) — 1 toque

- **Para que serve:** ver a semana de treino e começar o de hoje.
- **Ação principal:** "Começar o treino de hoje" (ou "Registrar atividade" em dia sem plano).
- **O que mostra:** os dias da semana, cada um com o que está planejado e o que foi feito; a constância da semana.
- **Dados:** `plano_musculacao`, `plano_corrida`, `plano_bike`, `sessao_treino`, `atividade_*`.
- **Vai para:** T2, T5, T6, T7, T9.

#### Treino de hoje, musculação (T2) — 1 toque do Início (ação principal) ou 2 pela seção

- **Para que serve:** saber o que vai fazer e começar.
- **Ação principal:** "Começar".
- **O que mostra:** os exercícios na ordem, com séries, repetições e carga sugerida; o tempo estimado; antes de
  começar, a pergunta opcional "como você está?" (`disposicao`, `dor_muscular`, `dor_alerta`). Com disposição baixa ou
  dor, a Dani propõe uma versão mais leve.
- **Ações:** trocar um exercício (por um substituto do catálogo), mudar a ordem, encurtar o treino.

#### Treino em andamento (T3) — tela de uso

- **Para que serve:** fazer o treino sem pensar.
- **Ação principal:** "Feita" na série atual, já com a carga e as repetições sugeridas (um toque quando foi como o
  sugerido).
- **O que mostra:** o exercício atual, a série atual, o que fez da última vez neste exercício, o descanso contando
  depois de "Feita", o próximo exercício.
- **Ações:** mudar carga ou repetições antes de "Feita"; dizer quanto ainda dava (opcional); pular a série; trocar o
  exercício; "Senti dor" (leva a `dor_alerta`, ver [ia.md](ia.md)); terminar o treino.
- **Toques por série:** 1 (como sugerido) ou 2 a 3 (com ajuste).

#### Fim do treino (T4)

- **Ação principal:** "Salvar".
- **O que mostra:** duração, séries feitas, recordes do dia, a pergunta "como foi?" (1 a 5) e um espaço para observação.

#### Corrida, caminhada ou bike de hoje (T5) — 1 ou 2 toques

- **Para que serve:** saber o que fazer e se preparar.
- **Ação principal:** "Registrar como foi" (depois da atividade). O Boora não grava o percurso: a pessoa usa o
  relógio, o Strava ou o celular, e registra aqui ou importa (ver [tecnico.md](../pesquisa/tecnico.md)).
- **O que mostra:** o que fazer (tipo, distância ou tempo, ritmo ou intensidade); o preparo do dia: água antes,
  `sugestao_sal` quando faz sentido, o que comer antes; o clima, quando for relevante.

#### Registrar atividade (T6) — 2 toques

- **Ação principal:** "Salvar".
- **O que pede:** tipo (corrida, caminhada, bike, outra), distância, tempo, esforço (1 a 10). O resto (subida,
  frequência cardíaca) é opcional. Uma atividade importada já vem preenchida e só pede confirmação.

#### Histórico (T7), Exercício (T8) e Plano da semana (T9) — 2 toques

- **Histórico:** todas as sessões e atividades, da mais nova para a mais antiga. Ação principal: abrir uma.
- **Exercício:** como fazer, os músculos, o histórico de cargas e o recorde. Ação principal: "Ver como fazer".
- **Plano da semana:** a divisão, os dias, os horários. Ação principal: "Pedir mudança à Dani" (a mudança vira
  uma `proposta`). Mudar o dia de um treino é direto (sem proposta).

### Evolução (E) — 1 toque

- **Para que serve:** ver que está andando.
- **Ação principal:** "Registrar peso".
- **O que mostra, nesta ordem:** o resumo da semana da Dani (`resumo_semana`); constância (dias com treino na
  semana e no mês, sem contar dias seguidos, DEC-027); peso pela tendência (o peso do dia em segundo plano); força (recordes recentes); corrida e bike
  (volume da semana); `marcos`.
- **Vai para:** E2, E3, E4, E5.

#### Peso e medidas (E2), Força (E3), Corrida e bike (E4), Resumos da semana (E5) — 2 toques

- **Peso e medidas:** a tendência ao longo do tempo, as pesagens e as medidas (cintura e as outras), a gordura estimada
  (sempre marcada como estimativa). Ação principal: "Registrar peso" ou "Registrar medida".
- **Força:** por exercício, a carga ao longo do tempo e a carga máxima estimada. Ação principal: abrir um exercício (T8).
- **Corrida e bike:** volume por semana, ritmo ou velocidade, a maior distância. Ação principal: abrir uma atividade.
- **Resumos da semana:** todos os resumos, da semana mais nova para a mais antiga. Ação principal: abrir um resumo.

### Você (V) — 1 toque

- **Para que serve:** ver e mudar tudo o que o Boora sabe e como ele se comporta.
- **Ação principal:** nenhuma ação única; é um índice. Cada linha mostra o estado ("3 restrições", "Avisos: até 2 por
  dia").
- **O que mostra, nesta ordem:** Corpo; Objetivos; Comida; Treino; Saúde e segurança; O que a Dani sabe; Avisos;
  Integrações; Aparência; Assinatura; Privacidade e dados; de 14 a 17 anos, Responsável; e, por último, sair da conta.

| Tela | Ação principal | O que tem | Toques |
| --- | --- | --- | --- |
| Corpo (V2) | "Salvar" | altura, peso, medidas, `sexo_calculo`, `gordura_informada`, `biotipo` (fotos do corpo só para 18 ou mais) | 2 |
| Objetivos (V3) | "Mudar objetivo" | `objetivo`, `modalidades`, `peso_alvo` e `ritmo_objetivo` (só 18 ou mais), `evento_alvo`, `motivo`. Mudar o objetivo refaz metas e planos e mostra o antes e o depois para confirmar | 2 |
| Comida (V4) | "Salvar" | `restricoes`, `escolhas_alimentares`, `nao_gosta`, `suplementos`, `recipiente_padrao` | 2 |
| Treino (V5) | "Salvar" | `local_treino`, `equipamentos`, `dias_treino`, `dias_horarios_treino`, `tempo_por_treino`, `experiencia` | 2 |
| Saúde e segurança (V6) | "Salvar" | `triagem_seguranca`, `gestacao`, `condicoes_saude`, `medicamentos_relevantes`, `lesoes_dores`, e o estado do `alerta_seguranca` | 2 |
| O que a Dani sabe (V7) | "Apagar" (em cada item) | a `memoria`, item por item, com a data; apagar um item ou tudo | 2 |
| Avisos (V8) | "Salvar" | `canal_aviso`, `limite_avisos`, horários de silêncio (de `horario_dormir` a `horario_acordar`), quais tipos de aviso receber | 2 |
| Integrações (V9) | "Conectar" | Strava, Atalhos do iPhone; o que cada uma traz; desconectar | 2 |
| Aparência (V14) | "Salvar" (salva ao escolher) | o tema: "Como o aparelho" (padrão), "Claro" ou "Escuro" (DEC-044) | 2 |
| Privacidade e dados (V10) | "Baixar meus dados" | os `consentimentos` (e retirar cada um), o que é guardado e onde; no fim e separado, "Excluir conta" | 2 |
| Excluir conta (V11) | "Excluir conta e dados" | o que será apagado, quando, e o que não dá para desfazer; confirmação escrevendo uma palavra | 3 |
| Assinatura (V13) | "Assinar" (no teste ou pausada); "Trocar de plano" (ativa) | o estado, o plano, quem paga, o próximo pagamento, a forma, os pagamentos com recibo, "Trocar a forma de pagamento" e, no fim e separado, "Cancelar assinatura". De 14 a 17, só o estado e quem paga, com "Avisar o responsável" quando o teste estiver acabando ou um pagamento atrasar ([assinatura.md](assinatura.md)) | 2 |
| Responsável (V12), só de 14 a 17 | "Reenviar convite" (enquanto não confirmado) | quem é o responsável, o estado do vínculo, o que ele vê e controla, e "Compartilhar com o responsável" para o que o adolescente quiser mostrar (a proposta de [dados.md](dados.md), `responsavel`; Q-065) | 2 |

### O que muda de 14 a 17 anos (modo adolescente, DEC-012)

As telas são as mesmas, com estas diferenças:

- **Hoje e Comida:** a meta de energia nunca tem déficit; sem "perder gordura".
- **Evolução:** a constância, a força e a corrida vêm antes; o peso fica só em "Peso e medidas" e nunca no resumo da
  semana; sem peso-alvo; sem gordura estimada em destaque.
- **Você:** sem fotos do corpo, peso-alvo nem ritmo de perda; aparece "Responsável" (V12).
- **Avisos:** os limites mais protetivos de [ia.md](ia.md).
- **Até o responsável confirmar (14 a 17, DEC-035):** a conversa, as fotos e os avisos ficam fechados, e o Hoje explica por
  quê, com "Reenviar convite" ([entrada.md](entrada.md)).

### Pausada (assinatura)

Quando a assinatura está pausada ([assinatura.md](assinatura.md)), as telas são as mesmas, só para ver: o Hoje explica
o que dá para fazer, com "Assinar" como ação principal; registrar, falar com a IA e os avisos ficam fechados; baixar
os dados e excluir a conta continuam.

### Área do administrador

Fora da árvore da pessoa, num endereço próprio e só para o Jean. O desenho completo está em
[administrador.md](administrador.md).

### Área do responsável (R) — outra conta

O responsável entra pelo convite (código no e-mail) e vê só o que é dele.

- **Para que serve:** acompanhar e ajustar o que a lei e a família pedem, sem ler a vida do adolescente.
- **Ação principal:** no primeiro acesso, "Confirmar o vínculo"; depois, abrir o adolescente vinculado.
- **O que mostra:** o adolescente vinculado (R2), com o estado da conta; as configurações e os consentimentos (R3), que
  ele pode deixar mais restritos; os avisos e o tempo de uso (R4); a assinatura, que ele paga (R6, DEC-024); e, no fim e
  separado, encerrar o vínculo ou excluir a conta do adolescente (R5). A área é a mesma de 14 a 17 anos (DEC-035).
- **O que não mostra** (proposta; o alcance é tarefa do advogado, DEC-031): a conversa, os registros de comida e de peso e a memória, a não ser o que o
  adolescente compartilhar.
- **Toques:** confirmar o vínculo, 3 (abrir o convite, digitar o código, confirmar); qualquer tela, até 2.

## Resumo dos toques (do Início)

| O que | Frequência | Toques |
| --- | --- | --- |
| Registrar água | Várias vezes por dia | 1 |
| Falar com a Dani | Todo dia | 1 |
| Registrar refeição por foto | Todo dia | 3: abrir, foto, salvar (+1 se houver a pergunta do óleo). Exceção à regra 5 |
| Repetir uma refeição recente | Todo dia | 2: abrir, escolher (salva direto, com "Desfazer") |
| Começar o treino de hoje | Dia de treino | 1 a 2 |
| Uma série como sugerida | No treino | 1 |
| Registrar refeição por código | Toda semana | 3 (4 se mudar a porção) |
| Registrar corrida ou pedal | Dia de treino | 3 a 5 (com digitação) |
| Registrar peso | Toda semana | 2 a 3 |
| Ver a evolução da semana | Toda semana | 1 |
| Mudar uma meta | Raro | 3 a 4 |
| Mudar de objetivo | Raro | 3 a 4 |
| Assinar (no fim do teste) | Uma vez | 5, mais o pagamento no Asaas |
| Cancelar a assinatura | Raro | 4 a 5 |
| Excluir conta | Raro | 5 |

## Ordem de implementação (DEC-010)

Tudo acima está desenhado. A implementação vem por PRs, nesta ordem (proposta; Q-067). Cada entrega usa as telas como
estão aqui, sem redesenhar.

| Entrega | O que entra | Telas |
| --- | --- | --- |
| 1. Base | Começo (com o modo adolescente e o responsável), Hoje, conversa, comida (foto, código de barras, busca, repetir, texto), água, metas, segurança, avisos básicos (treino, sumiu), Você e privacidade, **assinatura** e **área do administrador** (DEC-027), a ligação do n8n com o GitHub | H, P, C, C2, C3, C4, C6, C7, C8, V a V13, R a R6, administrador |
| 2. Musculação | Planos, treino de hoje, treino em andamento, fim do treino, histórico, exercício, plano da semana | T, T2, T3, T4, T7, T8, T9 |
| 3. Corrida, caminhada e bike | Planos, preparo do dia (água, sal e comida), registro, clima | T5, T6 |
| 4. Evolução | Peso pela tendência, medidas, gordura estimada, força, corrida e bike, resumo da semana, ajuste da semana, marcos | E, E2, E3, E4, E5 |
| 5. Voz e integrações | Registrar falando; Strava e Atalhos do iPhone (atividades, passos, peso); entrar com Apple ou Google (DEC-027) | C2 (voz), T6 (importação), V9, passo 13 da entrada |

## Questões abertas para o Jean

Todas respondidas:

1. ~~A conversa como seção ou como companhia~~ → companhia a 1 toque, e o Início é o Hoje (DEC-007).
2. ~~A ação principal do Início muda com o momento~~ → fica (DEC-027).
3. ~~Foto salva sozinha~~ → "conferir e Salvar" (DEC-027).
4. ~~GPS~~ → sem GPS; registrar depois ou importar (DEC-027).
5. ~~Nomes das seções~~ → Hoje, Comida, Treino, Evolução, Você (nomes de trabalho, DEC-027).
6. ~~Ordem de implementação~~ → fica, com a assinatura e o administrador na entrega 1 (DEC-027).
7. ~~O que o responsável vê~~ → a proposta fica; o alcance é tarefa do advogado (DEC-031).
