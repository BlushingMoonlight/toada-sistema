# Dicionário de dados

Todas as informações que o Toada guarda ou calcula. Escrito em 19/11/2026. Atualizado em 20/11/2026 (frente
profissional; e os relógios, seção 15, DEC-080 a DEC-088). É a fonte dos nomes: as telas, a Dani, os cálculos e o banco usam os nomes daqui. Nome novo entra aqui
no mesmo PR que o usa.

Este documento não tem visual. Ele diz **o que** existe, **quando** é pedido, **de onde** vem e **quem** usa.

## Como ler as tabelas

Para caber no iPad, cada coluna usa letras curtas.

| Coluna | Valores |
| --- | --- |
| **Obr.** (obrigatória) | **S** sim · **N** não · **C** só em certos casos (está escrito qual) |
| **Quando** é pedida | **Começo**: na entrada, nos primeiros 2 minutos · **Aos poucos**: a Dani pergunta nos dias seguintes · **Inferido e confirmado**: a Dani deduz dos registros e pergunta só se acertou; nada inferido é usado sem a pessoa confirmar ou corrigir (DEC-062) · **Antes do uso**: pedida na hora em que a função que precisa dela é usada pela primeira vez · **A cada vez**: faz parte de um registro · **Nunca**: não é pedida (calculada, automática, de integração, ou a pessoa registra por iniciativa própria) |
| **Origem** | **Pessoa** (ela digita ou escolhe) · **Foto** (IA de visão; a pessoa confirma o que foi lido) · **Laudo** (texto do PDF do exame, lido sem IA de visão, DEC-065) · **Protocolo** (a base técnica aprovada em `conhecimento/`, DEC-051) · **Código** (código de barras) · **Cálculo** (fórmula fixa, ver [motor.md](motor.md)) · **IA** (a Dani decide ou estima) · **Integração** (a Polar, o relógio, DEC-075; a Zepp saiu, DEC-203; previsão do tempo) · **Aparelho** (o próprio celular) |
| **Usa** (quem usa) | **Motor** (os cálculos) · **Personal** (o contexto da IA) · **Telas** (aparece para a pessoa) · **Avisos** · **Sistema** (rotinas do servidor) · **Administrador** (a área do Jean, [administrador.md](administrador.md)) |
| **Muda** com o tempo | **S** sim (guardamos o histórico) · **N** não ou raramente |
| **Sens.** (sensível) | **S**: dado de saúde ou ligado a ele (LGPD, art. 11) · **N**: pessoal comum · **—**: não é dado pessoal |

Toda informação que a pessoa dá pode ser vista, corrigida e apagada por ela. Toda informação calculada mostra de onde
veio e pode ser substituída por um valor que a pessoa informe (o valor dela passa a valer). Todo número e todo plano
que sai do motor guarda o protocolo que o gerou (`protocolo_usado`, seção 14), para "Por que este número" mostrar a
conta (DEC-053, DEC-063).

**Modo profissional (DEC-052).** Alguns dados só existem com a chave `modo_profissional` ligada (seção 14) e o
protocolo do item aprovado. Eles estão marcados "Modo profissional" na coluna "O que é". Os limites fixos e as regras de
14 a 17 ficam por cima de tudo (DEC-051).

## 1. Perfil

| Nome | O que é | Unidade | Obr. | Quando | Origem | Usa | Muda | Sens. |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `nome` | Como a pessoa quer ser chamada | texto | S | Começo | Pessoa | Personal, Telas | N | N |
| `email` | E-mail da conta (entrar e avisos) | texto | S | Começo | Pessoa | Avisos | N | N |
| `data_nascimento` | Para a idade e para confirmar maioridade | data | S | Começo | Pessoa | Motor | N | N |
| `idade` | Calculada da data de nascimento | anos | — | Nunca | Cálculo | Motor, Personal | S | N |
| `sexo_calculo` | O sexo usado nas fórmulas de gasto (masculino, feminino ou "prefiro não dizer", que usa a média das duas) | opção | S | Começo | Pessoa | Motor | N | S |
| `fuso_horario` | Para horários de aviso e o "dia" do registro | fuso | S | Nunca | Aparelho | Avisos, Motor | N | N |
| `cidade` | Para o clima do dia (calor muda água e sal) | texto | N | Aos poucos | Pessoa | Motor, Personal | N | N |
| `rotina_trabalho` | Quanto se mexe fora do treino: sentado, em pé, braçal | opção | S | Começo | Pessoa | Motor | S | N |
| `horario_acordar` / `horario_dormir` | Para não falar à noite e para o horário dos avisos. Deduzidos do primeiro e do último uso e registro do dia, em 1 a 2 semanas, e confirmados com a pessoa; até lá, silêncio das 21h às 8h (DEC-062) | hora | N | Inferido e confirmado | Cálculo e Pessoa (confirma) | Avisos, Personal | S | N |
| `experiencia` | Começando, voltando, já treina, **uma por modalidade**, perguntada no começo só nas modalidades marcadas (passo 7 de [entrada.md](entrada.md), DEC-061); corrigida pelas cargas e ritmos das primeiras sessões | opção por modalidade | S | Começo (e Antes do uso, quando a pessoa acrescenta uma modalidade) | Pessoa | Motor, Personal | S | N |
| `tema` | Claro, escuro ou como o aparelho (padrão, DEC-044) | opção | N | Nunca (padrão) | Pessoa (pode mudar em Aparência) | Telas | S | N |
| `canal_aviso` | Por onde a Dani fala quando a pessoa não está no app: aviso no aparelho, e-mail, outro (ver [tecnico.md](../pesquisa/tecnico.md)) | opção | N | Aos poucos | Pessoa | Avisos | S | N |
| `tom_preferido` | Parceiro (padrão), mais leve ou mais direto; a IA também se adapta com o tempo, sem forçar (DEC-020) | opção | N | Aos poucos | Pessoa e IA | Personal | S | N |
| `limite_avisos` | Quantas mensagens por dia a Dani pode mandar sem ser chamado (de 14 a 17, o padrão é menor e o responsável pode baixar) | número | N | Nunca (padrão) | Pessoa (pode mudar) | Avisos | S | N |
| `consentimentos` | O que a pessoa autorizou: tratar dados de saúde, avisos, guardar fotos, integração, mandar a foto do relatório de bioimpedância à IA (DEC-066), enviar exames (consentimento próprio, DEC-065), **cada relógio** (a Polar; a Zepp saiu, DEC-203; um consentimento para cada, com a lista dos dados que entram, a fonte e a Anthropic como destino, DEC-086, DEC-186) e a **IA fora do Brasil** (a transferência à Anthropic, LGPD, art. 33, VIII, DEC-186; sem ela, nada vai à IA; DEC-167; de 14 a 17, duas autorizações separadas: a do adolescente e a do responsável do vínculo confirmado, dada desde a confirmação, e uma nunca muda a outra; DEC-179). Com data e versão do texto, e quem deu (a pessoa ou o responsável) | lista | S | Começo (saúde e, no passo 3b, a IA fora do Brasil) e Antes do uso (o resto) | Pessoa | Todos | S | N |
| `faixa_etaria` | A faixa que muda as regras do app: **14 a 17** (modo adolescente, com vínculo ao responsável, DEC-035) ou **18 ou mais**. Abaixo de 14, o app não segue (DEC-012) | opção | S | Começo | Cálculo (da data) | Motor, Personal, Avisos, Telas | S | S |
| `afericao_idade` | Como a idade foi conferida além da data digitada (método e resultado). De 14 a 17, o método é a autodeclaração e a confirmação do responsável pelo código no e-mail, sem outra conferência: quem confirma é tratado como adulto (DEC-202) | registro | C (14 a 17 e casos suspeitos) | Começo | Cálculo ou integração | Sistema | N | N |
| `responsavel` | O vínculo com o responsável legal: e-mail, o primeiro nome do adolescente escrito no convite (até a confirmação, DEC-137), estado (convidado, confirmado, recusado, encerrado; a troca do e-mail depois do vínculo confirmado espera ao lado, como `trocando`, até a pessoa nova confirmar, DEC-213), data, os consentimentos dados por ele, a autorização dos dados de saúde que ele aceitou na confirmação (a versão e a data, DEC-145), a da IA fora do Brasil, se deu (a versão e a data, DEC-167) e as configurações que ele controla (`conversa`, ligada ou desligada; `avisos_dia`, 0 ou 1; `limite_minutos_dia`, vazio ou o limite diário; DEC-139, DEC-140) | registro | C (14 a 17, DEC-035) | Começo | Pessoa e responsável | Sistema, Avisos | S | N |
| `tempo_uso` | Só de 14 a 17: os minutos com o app aberto em cada dia e em cada aparelho (um código aleatório do aparelho), só o total (nada do que foi feito), para o responsável ver a semana e o limite diário, somando os aparelhos (DEC-140, DEC-145). Fica 14 dias (DEC-145). **Dado novo: a Política precisa citá-lo antes do primeiro usuário.** | minutos por dia | — | Nunca | Aparelho | Telas, Sistema | S | N |

O Modo profissional (`modo_profissional`) não é um dado da pessoa: é uma chave do sistema, que só o Jean liga
(seção 14, DEC-052).

## 2. Corpo e medidas

| Nome | O que é | Unidade | Obr. | Quando | Origem | Usa | Muda | Sens. |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `altura` | Altura. De 14 a 17, é a única medida do corpo, pedida de novo a cada 3 meses (crescimento, DEC-066) | cm | S | Começo (de 14 a 17, também Aos poucos, a cada 3 meses) | Pessoa | Motor | N | S |
| `peso` | Cada pesagem, com data e hora. No começo, aceita "não sei agora": as metas esperam e a IA pergunta no dia seguinte (DEC-027). Da Polar, só o peso **medido** (`weight-source`), com a fonte | kg | S | Começo, depois A cada vez | Pessoa ou Integração | Motor, Telas | S | S |
| `peso_tendencia` | Média que suaviza o sobe e desce do dia a dia | kg | — | Nunca | Cálculo | Motor, Telas, Personal | S | S |
| `cintura` | Circunferência no **ponto médio entre a última costela e o topo do osso do quadril**, no fim da expiração (DEC-066, Q-130). Quem já mediu no umbigo começa uma série nova (o umbigo vira `abdomen`). Sugerida a todos de 18 ou mais; de 14 a 17, não existe | cm | C (só 18 ou mais) | Aos poucos (dia 5) | Pessoa | Motor, Telas | S | S |
| `cintura_altura` | Cintura dividida pela altura, com a faixa do NICE e o aviso (DEC-063, Q-115). Só 18 ou mais | razão | — | Nunca | Cálculo | Telas, Personal | S | S |
| `abdomen` | Circunferência na altura do umbigo, no fim da expiração (DEC-066). Opcional; entra na fórmula da Marinha para `sexo_calculo` masculino | cm | C (só 18 ou mais) | Nunca (a pessoa registra em Medidas do corpo) | Pessoa | Motor, Telas | S | S |
| `pescoco` / `quadril` | Para estimar gordura corporal sem aparelho (quadril só em `sexo_calculo` feminino ou "prefiro não dizer", que usa a média das duas fórmulas). Ficam nas medidas, **sem a Dani pedir** (DEC-062, Q-103; DEC-066, Q-131) | cm | C (só 18 ou mais) | Nunca (a pessoa registra em Medidas do corpo) | Pessoa | Motor, Telas | S | S |
| `torax` / `braco_relaxado` / `braco_contraido` / `antebraco` / `coxa_proximal` / `coxa_medial` / `panturrilha` | As outras medidas de fita, cada uma com o jeito de medir da [medidas-corporais.md](../pesquisa/medidas-corporais.md). Disponíveis para quem quiser; a Dani não pede nenhuma (DEC-066, Q-131). Cada registro guarda data e hora, as leituras e a média. A Dani só diz "mudou" quando a tendência de 3 medidas passa de 2 cm; abaixo disso, "ficou igual" (Q-133) | cm | C (só 18 ou mais) | Nunca (a pessoa registra em Medidas do corpo) | Pessoa | Telas, Personal | S | S |
| `lado_medida` | O lado em que a pessoa mede braço, antebraço, coxa e panturrilha. Direito é o padrão; a escolha fica guardada e mantida (DEC-066, Q-132) | opção | N | Nunca (padrão: direito) | Pessoa (pode mudar) | Telas | N | N |
| `gordura_informada` | % de gordura de um exame, com a data e o tipo: bioimpedância importada (ver `bioimpedancia`), DEXA ou dobras (fora do Modo profissional, as dobras entram só como este resultado, DEC-066, Q-136). De 14 a 17, não existe | % | C (só 18 ou mais) | Aos poucos (mês 1) | Pessoa ou Foto (bioimpedância) | Motor | S | S |
| `bioimpedancia` | O relatório da bioimpedância, importado pela foto (a IA lê, a pessoa confirma cada número, a **foto é apagada** depois): data, aparelho (marca e modelo), % de gordura, massa de gordura, massa muscular e água. Não guarda "idade metabólica", "tipo físico" nem "escore". Só compara o mesmo aparelho; "mudou" só acima de 2 pontos (DEC-066, Q-133 a Q-135). Entrega 4 | registro | C (só 18 ou mais) | Nunca (a pessoa importa em Medidas do corpo) | Foto e Pessoa (confirma) | Motor, Telas | S | S |
| `dobras_cutaneas` | Modo profissional: cada dobra medida, a equação usada e o avaliador, com o registro (CRN ou CREF). Fora do Modo profissional, só o resultado, em `gordura_informada` (DEC-066, Q-136). Entrega 4 | mm e registro | C (só 18 ou mais) | Nunca (a pessoa digita o que o avaliador mediu) | Pessoa | Motor, Telas | S | S |
| `gordura_estimada` | % de gordura estimada pelas medidas, pela fórmula da Marinha (ver [ciencia.md](../pesquisa/ciencia.md)); nunca por foto (DEC-029). Sempre marcada como estimativa | % | — | Nunca | Cálculo | Motor, Telas | S | S |
| `massa_magra` | Peso menos a gordura (informada ou estimada) | kg | — | Nunca | Cálculo | Motor | S | S |
| `biotipo` | Como a pessoa descreve o próprio corpo (pedido do Jean). Não entra nos cálculos: as fórmulas usam peso, altura, idade e gordura | opção | N | Aos poucos | Pessoa | Personal | S | S |
| `foto_corpo` | Foto de progresso, só se a pessoa quiser. **Nunca de 14 a 17 anos**. Nunca vai à IA; fica cifrada, sem metadados, sem lembrete, e só aparece lado a lado quando a pessoa pede (DEC-066, Q-137) | imagem | C (só 18 ou mais) | Nunca (a pessoa toma a iniciativa) | Pessoa | Telas | S | S |
| `imc_idade` | IMC por idade (curvas da OMS), em desvios. **Só de 14 a 17, só interno, nunca mostrado** ao adolescente. Abaixo de −2 desvios: `alerta_seguranca`, pausa e indica o pediatra (DEC-066, Q-139 e Q-140) | desvios | — | Nunca | Cálculo | Motor | S | S |
| `fc_repouso` | Frequência cardíaca em repouso. Com relógio, a da noite (Polar: a média do Nightly Recharge e `resting-heart-rate`), com a **linha de base** das 4 semanas anteriores, que a regra de risco usa (DEC-082) | bpm | N | Nunca (integração) ou Aos poucos | Integração ou Pessoa | Motor, Personal | S | S |
| `triagem_seguranca` | Respostas da triagem antes de treinar, na **lista própria do Toada** (passo 12 de [entrada.md](entrada.md)): dor no peito, tontura ou desmaio, problema no coração, pressão alta sem controle, orientação médica para evitar exercício, osso ou articulação que piora com exercício, **outra doença crônica diagnosticada** e **remédio para doença crônica** (DEC-061). Não se chama PAR-Q+: a PAR-Q+ só entra com a licença da PAR-Q+ Collaboration (tarefa do Jean, Q-152) | sim/não por pergunta | S | Começo | Pessoa | Motor, Personal | S | S |
| `gestacao` | Grávida, amamentando ou no pós-parto, com a data prevista ou do parto | opção e data | C (`sexo_calculo` feminino ou "prefiro não dizer") | Começo | Pessoa | Motor, Personal | S | S |
| `condicoes_saude` | Diabetes (com ou sem insulina), pressão alta, doença renal, problema cardíaco, outra. Com doença renal, sem meta de proteína (DEC-056). Um exame com TFG abaixo de 30, glicemia de 126 ou mais ou HbA1c de 6,5% ou mais sem diabetes marcado faz a pergunta de novo (DEC-065, Q-126) | lista | N | Começo (doença renal na triagem, passo 12, DEC-068; diabetes com insulina no passo 13, só "perder gordura", DEC-061) e Antes do uso (antes da primeira sugestão de sal) | Pessoa | Motor, Personal | S | S |
| `medicamentos_relevantes` | Remédios que mudam o plano (para emagrecer, insulina, para pressão). Com remédio para emagrecer, segue com meta, sem déficit do app, e indica o médico (DEC-062, DEC-134, Q-107) | lista | N | Começo (só "perder gordura": remédio para emagrecer, passo 13, DEC-061) e Aos poucos (mês 1) | Pessoa | Motor, Personal | S | S |
| `historico_ta` | Se a pessoa já teve ou trata transtorno alimentar: sim, não, prefiro não dizer. "Sim" bloqueia o déficit (limite fixo 11 de [ciencia.md](../pesquisa/ciencia.md)) e leva à indicação de um profissional (DEC-061, Q-096) | opção | C (só "perder gordura", 18 ou mais) | Começo (passo 13) | Pessoa | Motor, Personal | S | S |
| `scoff` | As 5 respostas do SCOFF, com a data. **Só quando há sinal** de transtorno alimentar na conversa ou nos registros, nunca como rotina; 2 ou mais "sim" levam a `alerta_seguranca` (DEC-061, Q-097) | sim/não por pergunta | N | Nunca (só quando há sinal) | Pessoa | Motor, Personal | S | S |
| `historico_peso` | Opcional: maior e menor peso adulto, tentativas anteriores de perder peso (nenhuma, uma ou duas, três ou mais, prefiro não dizer; sem texto livre, DEC-175) (DEC-062, Q-106). Ajusta a expectativa e mostra risco de restrição. De 14 a 17, não existe | kg e opção | C (só 18 ou mais) | Aos poucos (dia 9, junto do peso-alvo) | Pessoa | Personal | N | S |
| `teste_fisico` | Cada teste de campo: tipo (flexões, prancha, caminhada de 1 km, cintura), resultado e data. O primeiro é a oferta única depois de 2 semanas (DEC-060, entrega 2); os repetidos, a cada 4 semanas, em Testes (DEC-063, entrega 4). Nunca teste máximo. De 14 a 17, não existe | registro | C (só 18 ou mais) | Aos poucos (dia 15, uma vez) e Nunca (a pessoa faz em Testes) | Pessoa | Telas, Personal | S | S |
| `lesoes_dores` | Lesão ou dor atual: onde (a região do catálogo, `regiao_carga`: joelho, quadril, lombar, punho, ombro, cotovelo, tornozelo, ou outra), o lado, desde quando, se piora com algum movimento (sim, não, não sei); "melhorou" tira do plano e fica no histórico. Sem texto livre (DEC-175) | lista | N | Antes do uso (antes do primeiro treino) e A cada vez | Pessoa | Motor, Personal | S | S |
| `alerta_seguranca` | Marca que pausa metas e números (ver [ia.md](ia.md), "O que ela nunca faz" e seção 7). Tem o motivo (dor no peito, rabdomiólise, transtorno alimentar, sofrimento, energia baixa, exame crítico, IMC por idade), a data e, na energia baixa e no IMC por idade, o prazo; um aberto por motivo; sai pelo "Já fui atendido" em V6, pela regra ou pelo prazo (DEC-175, DEC-176) | estado | — | Nunca | Cálculo ou IA | Motor, Personal, Avisos | S | S |

## 3. Objetivos

| Nome | O que é | Unidade | Obr. | Quando | Origem | Usa | Muda | Sens. |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `objetivo` | O principal: ser mais saudável, perder gordura (só 18 ou mais), ganhar massa, melhorar na corrida ou na bike, manter | opção | S | Começo | Pessoa | Motor, Personal | S | S |
| `modalidades` | O que a pessoa faz ou quer fazer: musculação, corrida, caminhada, bike | lista | S | Começo | Pessoa | Motor, Personal | S | N |
| `dias_treino` | Quantos dias por semana dá para treinar | número | S | Começo | Pessoa | Motor | S | N |
| `dias_horarios_treino` | Quais dias e em que horário. Deduzidos das sessões e confirmados no resumo da semana (DEC-062) | dias e hora | N | Inferido e confirmado | Cálculo e Pessoa (confirma) | Motor, Avisos | S | N |
| `tempo_por_treino` | Quanto tempo cabe em cada treino | min | N | Antes do uso (montar o plano) | Pessoa | Motor | S | N |
| `peso_alvo` | Peso que a pessoa quer, se quiser dizer. Não existe de 14 a 17 anos | kg | C (só 18 ou mais) | Aos poucos | Pessoa | Motor | S | S |
| `ritmo_objetivo` | Devagar ou moderado (dentro das faixas seguras de [ciencia.md](../pesquisa/ciencia.md)). Não existe de 14 a 17 anos | opção | C (só 18 ou mais) | Aos poucos (padrão: devagar) | Pessoa | Motor | S | N |
| `evento_alvo` | Uma prova ou data (10 km em março, casamento): nome, data, distância | texto, data, km | N | Aos poucos | Pessoa | Motor, Personal | S | N |
| `motivo` | Por que a pessoa quer isso, com as palavras dela | texto | N | Aos poucos | Pessoa | Personal | S | S |

## 4. Alimentação

| Nome | O que é | Unidade | Obr. | Quando | Origem | Usa | Muda | Sens. |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `restricoes` | O que não pode comer: alergia, intolerância (lactose, glúten), outra. Em V4, as opções são lactose, glúten, amendoim, frutos do mar, ovo e castanhas (ovo e castanhas pela DEC-198); a restrição por religião fica para a conversa com a Dani | lista | N | Antes do uso (antes da primeira sugestão de comida) | Pessoa | Motor, Personal | S | S |
| `escolhas_alimentares` | Vegetariano, vegano, sem carne vermelha, religião | lista | N | Antes do uso | Pessoa | Personal | S | S |
| `nao_gosta` | O que a pessoa não come por gosto (até 30 itens, na `preferencias_comida`, mudados em V4, DEC-182) | lista | N | Aos poucos | Pessoa | Personal | S | N |
| `como_come_hoje` | Quantas refeições, em que horários, o que é típico, onde come (casa, marmita, restaurante). Deduzido dos registros da primeira semana e confirmado no dia 8 (DEC-062) | texto e horários | N | Inferido e confirmado | IA e Pessoa (confirma) | Personal | S | S |
| `suplementos` | Creatina, proteína em pó, outros, **com a dose que a pessoa usa**. Dose acima do teto de ingestão (UL; ferro, vitamina D, zinco) gera aviso e indicação do profissional (limite fixo novo, DEC-056). A Dani só sugere dose no Modo profissional; de 14 a 17, resposta fixa | lista com dose | N | Aos poucos (mês 1) | Pessoa | Motor, Personal | S | S |
| `refeicao` | Um registro de comida: data e hora, qual refeição (café, almoço, lanche, jantar, outra; sugerida pela hora de Brasília), os itens. A hora vai de 30 dias para trás a 10 minutos para a frente (sem fuso, a de Brasília), até 50 por dia; o `id_local` do aparelho impede gravar duas vezes o que estava na fila sem internet (DEC-182, DEC-198). Sem o consentimento de saúde, ou com a conta à espera do responsável, nada se grava (DEC-198) | registro | — | A cada vez | Pessoa, Foto, Código ou IA | Motor, Telas, Personal | S | S |
| `item_refeicao` | Um alimento da refeição: nome, quantidade, medida (g, unidade, colher, prato), calorias, proteína, carboidrato, gordura, fibra, sódio. Os números são copiados do alimento na hora do registro (mudar a base não muda o que já foi comido); o que a base não sabe fica vazio, e o total do dia sai marcado como incompleto (DEC-182) | registro | — | A cada vez | Foto, Código, base de alimentos ou Pessoa | Motor, Telas | S | S |
| `origem_registro` | Como o item entrou: foto, código, busca, repetir, texto, voz (busca e repetir no PR 21a, o código no 21b, a foto com o 31; DEC-182, DEC-184, DEC-190) | opção | — | Nunca | Aparelho | Motor (confiança) | N | N |
| `confianca_estimativa` | Quanto o número é confiável: alta (código de barras), média (base de alimentos), baixa (foto, sempre, mesmo quando o Claude diz que tem certeza; DEC-190). A faixa do total sai daqui: 10%, 20% e 40% para cada lado (DEC-019, DEC-182, DEC-198; até o teste das 50 fotos e o CRN) | opção | — | Nunca | Cálculo ou IA | Telas, Personal | N | N |
| `foto_prato` | A foto usada na estimativa. **Nunca entra no banco:** o app reduz (até 1024 px, JPEG, até 1,5 MB), o 31 manda ao Claude e a descarta; nenhuma execução é guardada (DEC-029, DEC-190); ficam só os itens que a pessoa conferiu e salvou | imagem | — | A cada vez | Aparelho | IA | N | S |
| `alimento` | Item da base: nome, valores por 100 g (por 100 ml nos líquidos), fonte (Tabela TACO, Open Food Facts, rótulo, IA, pessoa), a família das trocas, as marcas dos grupos da semana e a lupa de sódio. O `sql/027` traz os 597 da TACO; os produtos do Open Food Facts entram pelo código de barras (workflow 32, com a porção do rótulo; 90 dias até a próxima pergunta). O valor que a fonte não tem fica vazio, nunca zero (DEC-182, DEC-184; a origem dos dados em `dados/alimentos/LEIA-ME.md`) | registro | — | Nunca | Integração ou Pessoa | Motor | N | — |
| `alimentos_frequentes` | O que a pessoa mais come, para repetir rápido (os 90 dias; a busca vazia mostra estes, e a busca com texto os põe primeiro, DEC-182) | lista | — | Nunca | Cálculo | Telas | S | S |
| `medida_caseira` | A medida de um alimento (colher de sopa, concha, unidade, fatia) com os gramas, da Tabela de Medidas Referidas do IBGE (POF 2008-2009), citada em cada linha. O alimento sem medida fica só em gramas (DEC-182, DEC-198) | g ou mL | — | Nunca | Integração | Telas | N | — |
| `meta_calorias` | Meta de calorias do dia, com o `protocolo_usado`. **Sem meta** na gestação e na lactação com o Modo profissional desligado (DEC-054). De 14 a 17, **não é calculada nem guardada** (DEC-174; antes, só para o motor, DEC-063, Q-116) | kcal | — | Nunca | Cálculo (ajuste semanal por fórmula; a IA propõe e a pessoa aplica; ver [motor.md](motor.md)) | Motor, Telas, Personal | S | S |
| `meta_proteina` / `meta_carboidrato` / `meta_gordura` | Metas de macronutrientes do dia, com o `protocolo_usado`. Com doença renal marcada, **sem meta de proteína** (DEC-056) e, por isso, sem a de carboidrato. A gordura é 25% das calorias, nunca abaixo de 0,5 g/kg (DEC-198, até o CRN confirmar), e o carboidrato é o resto; as duas só se veem em C8, sem "Mudar meta", e com o "Por que este número". Sem meta de calorias (14 a 17, gestação, transtorno alimentar), nenhuma das duas (DEC-182) | g | — | Nunca | Cálculo | Motor, Telas | S | S |
| `meta_escolhida` | A meta de calorias, proteína ou água que a pessoa escolheu em C8 ("Mudar meta"), no lugar da calculada, até voltar ao cálculo; todo dia passa de novo pelos limites fixos (DEC-174) | kcal, g ou L | — | Quando quiser (C8) | Pessoa | Motor, Telas, Personal | S | S |
| `meta_proteina_refeicao` | Modo profissional: a proteína de cada refeição, pelo protocolo do CRN. Fora do Modo profissional, a distribuição é só comentário da Dani (DEC-063, Q-110). Entrega 4 | g | — | Nunca | Cálculo (Protocolo) | Motor, Telas | S | S |
| `consumo_dia` | Soma do dia: calorias, macros, fibra, sódio. Sem calorias à vista, só a proteína; o sódio em mg nunca sai fora do Modo profissional (DEC-064, DEC-182) | kcal e g | — | Nunca | Cálculo | Telas, Personal | S | S |
| `ideias_refeicao` | As ideias de refeição do dia, por horário (de `como_come_hoje`) e **por grupos de alimentos**, com trocas da mesma família, respeitando `restricoes`, `escolhas_alimentares` e `nao_gosta` (DEC-063, Q-111). Entrega 1 | lista | — | Nunca | Cálculo (Protocolo) e IA | Telas, Personal | S | S |
| `plano_refeicoes` | Modo profissional: o plano de refeições com os equivalentes e as substituições, pelo protocolo do CRN, com o `protocolo_usado` (DEC-052, DEC-063). Entrega 4 | plano | — | Nunca | Cálculo (Protocolo) e IA | Telas, Personal | S | S |
| `grupos_semana` | Os grupos de alimentos da semana, a partir de `item_refeicao`: dias com fonte de ferro, de cálcio, com feijão, porções de frutas e verduras (os grupos do Guia Alimentar de 2014). Para todos, sem número de miligramas (DEC-064, Q-118 e Q-141). De 14 a 17, o responsável não vê (DEC-064, DEC-200). Entrega 1 | lista de contagens | — | Nunca | Cálculo | Telas, Personal | S | S |
| `nutrientes_semana` | Modo profissional: ferro, cálcio, vitamina D, B12, folato, sódio, potássio, magnésio, zinco e fibra em mg (ou µg), cada um com a faixa de erro e "base completa" ou "base incompleta", contra as DRIs (DEC-064, Q-144 e Q-145). B12, vitamina D e folato ficam sem estimativa até a autorização da TBCA (Q-143). Nunca de 14 a 17. Entrega 4 | mg | — | Nunca | Cálculo (Protocolo) | Telas, Personal | S | S |

## 5. Água e sal

| Nome | O que é | Unidade | Obr. | Quando | Origem | Usa | Muda | Sens. |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `registro_agua` | Cada vez que a pessoa bebe: quantidade e hora, até 100 por dia; dá para mudar e apagar (DEC-182) | mL | — | A cada vez | Pessoa | Motor, Telas | S | S |
| `recipiente_padrao` | O copo ou a garrafa que a pessoa usa (um toque registra essa quantidade); até a pessoa escolher, 250 mL (DEC-182) | mL | N | Antes do uso (primeiro registro de água) | Pessoa | Telas | S | N |
| `meta_agua` | Meta do dia: base + treino + calor (no PR 17, só a base; o treino e o calor entram com a água, DEC-174) | L, de 0,1 em 0,1 | — | Nunca | Cálculo | Motor, Telas, Personal | S | S |
| `clima_dia` | Temperatura máxima e umidade do dia na `cidade` | °C e % | — | Nunca | Integração | Motor | S | — |
| `suor` | Se a pessoa sua muito e se o suor deixa marca branca (salgado) | opção | N | Aos poucos (depois do primeiro treino longo) | Pessoa | Motor, Personal | N | S |
| `sodio_dia` | Sódio estimado do dia, somando as refeições. Sempre estimativa. Fora do Modo profissional, o 30 devolve só os alimentos com a lupa e o aviso de que o sal de casa não entra (DEC-064, DEC-182) | mg | — | Nunca | Cálculo | Motor, Personal | S | S |
| `sugestao_sal` | Sugestão de sal antes ou durante o treino, quando faz sentido e quando nada em `condicoes_saude` e `gestacao` impede | texto e mg | — | Nunca | Cálculo e IA | Personal, Telas | S | S |
| `peso_antes_depois` | Peso antes e depois de um treino longo, para estimar o suor perdido | kg | N | Antes do uso (treino longo, se a pessoa quiser) | Pessoa | Motor | S | S |

## 6. Musculação

| Nome | O que é | Unidade | Obr. | Quando | Origem | Usa | Muda | Sens. |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `local_treino` | Academia completa, academia pequena, em casa, ao ar livre | opção | S (para musculação) | Começo (passo 8, só quem marca musculação, DEC-061) | Pessoa | Motor | S | N |
| `equipamentos` | O que tem disponível, quando não é academia completa | lista | N | Antes do uso | Pessoa | Motor | S | N |
| `exercicio` | Item do catálogo: nome, músculos, equipamento, como fazer, substitutos, **`padrao_movimento`** (agachar, empurrar, puxar e os outros) e **`regiao_carga`** (a região que carrega, para trocar o exercício quando há dor ou lesão) (DEC-059, Q-093). Publicado de `conhecimento/` (catálogo assinado pelo CREF, DEC-058) | registro | — | Nunca | Base do app (Protocolo) | Motor, Telas | N | — |
| `plano_musculacao` | A divisão da semana e, em cada treino, os exercícios com séries, repetições, carga sugerida, descanso e esforço-alvo, com o `protocolo_usado` | plano | — | Nunca | IA (montado com regras fixas, ver [motor.md](motor.md)) | Telas, Personal | S | N |
| `fase_treino` | O ciclo do treino, para musculação, corrida e bike: a fase, a semana do ciclo, a próxima semana leve (deload pelo calendário e pelos sinais, DEC-059, Q-089) e a data da troca. Entrega 2 | registro | — | Nunca | Cálculo (Protocolo) | Motor, Telas, Personal | S | N |
| `sessao_treino` | Um treino feito: início, fim, duração, como foi (1 a 5), observação | registro | — | A cada vez | Pessoa | Motor, Telas, Personal | S | S |
| `serie` | Uma série: exercício, carga, repetições, esforço (quantas faltavam para a falha, opcional), feita ou pulada | registro | — | A cada vez | Pessoa | Motor, Telas | S | N |
| `carga_maxima_estimada` | Quanto a pessoa levantaria uma vez, estimado pelas séries (estimativa) | kg | — | Nunca | Cálculo | Motor, Telas | S | N |
| `volume_semana_musculo` | Séries feitas por músculo na semana | séries | — | Nunca | Cálculo | Motor, Personal | S | N |
| `recordes` | Maior carga, mais repetições, por exercício | kg e reps | — | Nunca | Cálculo | Telas, Personal | S | N |

## 7. Corrida e caminhada

| Nome | O que é | Unidade | Obr. | Quando | Origem | Usa | Muda | Sens. |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `atividade_corrida` | Uma corrida ou caminhada: data, tipo (leve, intervalado, longo, prova, caminhada), distância, duração, `ritmo_corrida`, subida, frequência cardíaca média (se houver), esforço (1 a 10) | registro | — | A cada vez | Pessoa ou Integração | Motor, Telas, Personal | S | S |
| `ritmo_corrida` | Minutos por quilômetro, calculado | min/km | — | Nunca | Cálculo | Telas | S | N |
| `gasto_atividade` | Calorias da atividade: o número **combinado** de `gasto_atividade_toada` e `gasto_atividade_relogio`, pela regra fixa do protocolo de análise (DEC-081); sem relógio, só o do Toada. É este que entra nas metas e na energia disponível | kcal | — | Nunca | Cálculo | Motor | S | S |
| `gasto_atividade_toada` | O gasto calculado pelo Toada: pelo MET e pelos minutos, e, com relógio, pelos dados reais (FC, ritmo, potência), pelo protocolo de análise (DEC-081) | kcal | — | Nunca | Cálculo | Motor, Telas | S | S |
| `gasto_atividade_relogio` | As calorias que o relógio mandou para o treino, com a fonte ("Polar", DEC-085). Aparece ao lado do número do Toada | kcal | — | Nunca | Integração | Motor, Telas | S | S |
| `plano_corrida` | Sessões da semana: tipo, distância ou tempo, ritmo-alvo ou zona, com o `protocolo_usado`. O Toada vai sozinho até 21 km; maratona e ultra só no Modo profissional, com plano assinado (DEC-059, Q-094). De 14 a 17, o longão sobe no máximo 5% por vez (Q-092) | plano | — | Nunca | IA (com regras fixas) | Telas, Personal | S | N |
| `zonas_corrida` | As zonas de esforço, pela fala e pelo esforço percebido. A frequência cardíaca por fórmula é opcional, com aviso; com relógio, a FC **medida** e as zonas do relógio aparecem ao lado das da fala (DEC-059, DEC-088). Entrega 3 | faixas | — | Nunca | Cálculo (Protocolo) | Motor, Telas | S | S |
| `maior_treino_recente` | O maior treino do último mês, por faixa. Corrida: nenhum; até 3 km ou 15 min; 3 a 5 km; 5 a 10 km; 10 a 21 km; mais de 21 km. Bike, em tempo: nenhum; até 30 min; 30 min a 1 h; 1 a 2 h; 2 a 3 h; mais de 3 h. A regra dos 30 dias e a primeira semana dependem dele (DEC-061, Q-099 e Q-101). Depois, atualizado pelos registros (os últimos 30 dias) | opção por modalidade | C (corrida ou bike marcadas; aqui, a da corrida) | Começo (passo 7) e Antes do uso (quando a pessoa acrescenta corrida ou bike) | Pessoa, depois Cálculo ou Integração | Motor, Telas, Personal | S | N |
| `volume_semana_corrida` | Quilômetros e tempo na semana | km e min | — | Nunca | Cálculo | Motor, Personal | S | N |
| `passos` | Passos do dia (Polar `steps`). Servem para confirmar o nível fora do treino (DEC-062) | passos | N | Nunca | Integração | Motor, Personal, Telas | S | S |

## 8. Bike

| Nome | O que é | Unidade | Obr. | Quando | Origem | Usa | Muda | Sens. |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `atividade_bike` | Um pedal: data, tipo (rua, estrada, trilha, ergométrica, aula de bike), distância, duração, velocidade média, subida, potência e frequência cardíaca (se houver), esforço (1 a 10) | registro | — | A cada vez | Pessoa ou Integração | Motor, Telas, Personal | S | S |
| `gasto_atividade`, `gasto_atividade_toada`, `gasto_atividade_relogio` | Os mesmos da corrida; na bike com potenciômetro, o do Toada sai do trabalho (kJ) | kcal | — | Nunca | Cálculo e Integração | Motor, Telas | S | S |
| `plano_bike` | Sessões da semana: tipo, tempo, intensidade, com o `protocolo_usado` | plano | — | Nunca | IA (com regras fixas) | Telas, Personal | S | N |
| `maior_treino_recente` | O mesmo da corrida, em tempo | opção | C (bike marcada) | Começo (passo 7) | Pessoa, depois Cálculo ou Integração | Motor, Telas, Personal | S | N |
| `volume_semana_bike` | Quilômetros e tempo na semana | km e min | — | Nunca | Cálculo | Motor, Personal | S | N |

## 9. Sono e recuperação

| Nome | O que é | Unidade | Obr. | Quando | Origem | Usa | Muda | Sens. |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sono` | Horas dormidas na noite. Com relógio, vem do relógio e a pergunta da manhã não aparece (a pessoa corrige se quiser) | h | N | A cada vez (pergunta da manhã, opcional) ou Nunca (relógio) | Pessoa ou Integração | Motor, Personal | S | S |
| `qualidade_sono` | Como dormiu (1 a 5). Com a Polar, vem da nota que a pessoa deu no relógio (`sleep_rating`) | escala | N | A cada vez | Pessoa (no Toada ou no relógio) | Personal | S | S |
| `disposicao` | Como a pessoa está hoje (1 a 5) | escala | N | A cada vez (na pergunta da manhã ou antes do treino) | Pessoa | Motor, Personal | S | S |
| `dor_muscular` | Dor muscular de treino (1 a 5) e onde | escala e local | N | A cada vez (antes do treino) | Pessoa | Motor, Personal | S | S |
| `ciclo_menstrual` | Início de cada ciclo e, se a pessoa quiser, os dias de sintomas. Opcional, para todas, inclusive de 14 a 17 (DEC-021). Serve para explicar disposição e o sobe e desce do peso; de 14 a 17, nunca ligado a meta de peso | registro | N | Aos poucos (oferta única no mês 1) e A cada vez | Pessoa | Personal, Motor (só a explicação do peso do dia) | S | S |
| `dor_alerta` | Dor que não é de treino: articular, aguda, no peito. Leva a `alerta_seguranca` | texto | — | A cada vez | Pessoa (na conversa ou no treino) | Personal, Motor | S | S |

## 10. Evolução

Quase tudo aqui é calculado a partir dos grupos de cima.

| Nome | O que é | Unidade | Obr. | Quando | Origem | Usa | Muda | Sens. |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `gasto_estimado` | Gasto total do dia estimado (repouso + rotina + treino), e o ajuste pelo peso real com o tempo. Visível para a pessoa, com o porquê de cada mudança (DEC-063, Q-109). Os dias incompletos ficam fora do gasto real; a regra do que é incompleto fica no protocolo (DEC-062, Q-105) | kcal | — | Nunca | Cálculo e ajuste semanal (ver [motor.md](motor.md)) | Motor, Telas, Personal | S | S |
| `energia_disponivel` | O que a pessoa come menos o gasto do exercício, por quilo de massa magra. Abaixo do corte do protocolo, vira `alerta_seguranca` (limite fixo novo, DEC-055) | kcal/kg | — | Nunca | Cálculo | Motor, Personal | S | S |
| `carga_sessao` / `carga_semana` | A carga de cada sessão (esforço de 1 a 10 × minutos), de todas as modalidades, e a soma da semana, comparada com as 4 semanas anteriores; sem "risco de lesão" como número (DEC-063, Q-114). Entrega 2 (cálculo, para o ciclo) e 4 (na tela) | unidades | — | Nunca | Cálculo | Motor, Telas, Personal | S | S |
| `constancia` | Dias com treino feito e dias com registro, na semana e no mês | dias | — | Nunca | Cálculo | Telas, Personal | S | N |
| `aderencia` | Quanto do plano foi feito: treinos, calorias dentro da faixa, água | % | — | Nunca | Cálculo | Personal | S | S |
| `resumo_semana` | Texto curto da Dani sobre a semana: o que andou, o que travou, o que muda | texto | — | Nunca | IA | Telas, Avisos | S | S |
| `marcos` | Conquistas: primeiro 5 km, recorde, 4 semanas seguidas | lista | — | Nunca | Cálculo | Telas, Personal | S | N |
| `historico_metas` | Cada mudança de meta: o antes, o depois, o porquê, quem mudou (a pessoa ou a Dani com confirmação) e o `protocolo_usado` | registro | — | Nunca | Cálculo, IA ou Pessoa | Telas, Personal | S | S |
| `retorno_mes` | O retorno do mês: o começo e o fim do mês (medidas, força, corrida, constância), o que foi difícil, o que muda e a proposta do mês, se houver (DEC-063, Q-112). Entrega 4 | registro | — | Nunca | Cálculo e IA | Telas, Personal | S | S |
| `relatorio_profissional` | O relatório para levar ao profissional: a pessoa escolhe o que entra e baixa; nada é enviado pelo Toada (DEC-063, Q-117). Entrega 4 | arquivo | — | Nunca | Cálculo (a pessoa escolhe) | Telas | S | S |

## 11. Exames

Seção nova (DEC-065), **entrega 4**. A Dani **nunca pede** exame: a pessoa envia por iniciativa própria. O laudo é lido
(do PDF, só as linhas de resultados, sem IA de visão; da foto, só a tabela), o servidor confere, a pessoa confirma cada
valor, e o arquivo é apagado. De 14 a 17, a área fica desenhada e fora da primeira entrega dessa faixa: só o
responsável envia, sem hormônios, e a Dani não conversa sobre o exame (Q-123, DEC-064); o laudo vai à IA só para ser
lido, como o de adulto (DEC-209); o responsável e o adolescente veem
os mesmos textos fixos de cada marcador (DEC-069, DEC-206).

| Nome | O que é | Unidade | Obr. | Quando | Origem | Usa | Muda | Sens. |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `exame_laboratorial` | Um exame enviado: data da coleta, laboratório, quem enviou (a pessoa ou, de 14 a 17, o responsável) e o arquivo (PDF ou foto), **temporário, apagado logo depois da confirmação** (Q-121). Não guarda médico, CPF, pedido nem convênio | registro | — | Nunca (a pessoa envia por iniciativa própria) | Pessoa (ou responsável) | Telas, Sistema | S | S |
| `resultado_exame` | Cada valor do exame: marcador, valor, unidade, faixa do laudo, "confirmado pela pessoa" (com a data) e crítico sim ou não (pela lista de valores críticos, revisada por médico, DEC-058). Valor crítico confirmado: mensagem fixa e `alerta_seguranca` até a pessoa dizer que foi atendida (Q-120). Fora da faixa, não crítico: mostra e indica o profissional (Q-126). Testosterona e estradiol: guardados sem faixa, sem texto e sem linha do tempo; de 14 a 17, não aceitos (Q-127) | valor e unidade | — | Nunca | Laudo ou Foto, e Pessoa (confirma) | Motor, Telas, Personal | S | S |

## 12. Conversa e conta

Grupo a mais, que não estava no pedido, mas a Dani e a exclusão de dados precisam dele.

| Nome | O que é | Unidade | Obr. | Quando | Origem | Usa | Muda | Sens. |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `mensagem` | Cada mensagem da conversa: quem falou, texto, hora, se foi a Dani que começou e, na resposta, de onde veio (a IA, um texto fixo ou a segurança). Na mensagem da pessoa, o `id_local` do aparelho faz o "Tentar de novo" aproveitar a mensagem já gravada, sem gravar outra nem contar de novo no teto do dia (`sql/041`, DEC-210). Fica até a exclusão da conta, vai em "Baixar meus dados" e sai com "Apagar tudo" (DEC-187, J11; `sql/031`, DEC-188) | registro | — | A cada vez | Pessoa ou IA | Personal, Telas | S | S |
| `memoria` | Fatos curtos que a Dani guardou ("odeia esteira", "treina às 6h") com a data e a mensagem de origem; a pessoa vê e apaga. Ainda não existe: entra com V7, num PR próprio, depois da calibração (DEC-198) | lista | — | Nunca | IA | Personal, Telas | S | S |
| `resumo_conversa` | O resumo curto da conversa que saiu da janela das últimas 12 mensagens: o que a pessoa pediu, o que ficou combinado e o que ficou aberto; nunca fato de saúde, que vai para o campo certo ou para a `memoria` (ia.md, seção 1, DEC-178). Refeito na hora quando a pessoa apaga algo em V7 ou pede para esquecer; sai na exclusão da conta e vai em "Baixar meus dados" | texto | — | Nunca | IA | Personal | S | S |
| `proposta` | Uma mudança que a Dani sugeriu e espera confirmação (meta, treino): o que muda, em um passo fixo (±100 kcal, ±0,2 g/kg de proteína, ±0,3 L de água; DEC-187, J3), por quê, estado (esperando, aceita, recusada ou cancelada, quando a meta mudou, as metas pausaram ou passaram 7 dias), uma esperando por vez, e o `protocolo_usado`. Por enquanto só as metas; as de treino entram com a entrega 2 (`sql/031`, DEC-188) | registro | — | Nunca | IA | Telas, Motor | S | S |
| `aviso_enviado` | Cada aviso mandado fora do app: quando, por qual canal, o gatilho, se foi aberto | registro | — | Nunca | Avisos | Avisos, Personal | S | N |
| `ultimo_uso` | Última vez que a pessoa abriu o app ou registrou algo | data e hora | — | Nunca | Aparelho | Avisos, Personal | S | N |
| `texto_mostrado` | Os textos fixos de uma vez só que a pessoa já recebeu (a 9.4 da gestação): a chave e quando; entra nos meus dados e sai com "Apagar a saúde" (DEC-180) | registro | — | Nunca | Sistema | Personal | N | S |
| `pedido_exclusao` | Pedido de exclusão da conta: data, prazo (7 dias para desfazer, DEC-030), estado | registro | — | Nunca | Pessoa | Sistema | N | N |

## 13. Pedido de acesso

O Toada é gratuito e só por convite (DEC-150): a assinatura saiu, e com ela o plano, o pagamento e o motivo do
cancelamento. O fluxo do pedido está em [acesso.md](acesso.md).

| Nome | O que é | Unidade | Obr. | Quando | Origem | Usa | Muda | Sens. |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `pedido_acesso` | O pedido de quem quer entrar: o e-mail, o estado (não confirmado, esperando, aceito, recusado), as datas (pedido, confirmado, aceito ou recusado), o resumo (SHA-256) do código do link (o limite da rede da DEC-129 fica na conta das tentativas, não no pedido); o e-mail é achado pelo resumo com chave secreta (HMAC, DEC-156), e o recusado guarda só o resumo. Sem nome, idade nem objetivo | registro | S | Antes do uso (no site) | Pessoa | Administrador, Conta | S | N |
| `aceito_em` | Na conta, a data em que o pedido foi aceito (o pedido sai quando a conta é criada) | data | — | Nunca | Cálculo | Administrador | N | N |

## 14. Sistema e administrador

O desenho está em [administrador.md](administrador.md). Nada de conteúdo de saúde de pessoas entra aqui. Os protocolos
são a base técnica de `conhecimento/` (DEC-051), publicada pelo workflow 04.

| Nome | O que é | Unidade | Obr. | Quando | Origem | Usa | Muda | Sens. |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `uso_ia` | Cada chamada à IA: a pessoa, a função (conversa, foto, resumo, aviso), o modelo, os tokens (entrada sem cache, leitura do cache, escrita no cache e saída, que já conta o raciocínio; DEC-178, DEC-186) e o custo (calculado pelo 77 com o preço do dia). Nunca o texto. Fica 13 meses (DEC-157) | registro | — | Nunca | Sistema | Administrador | S | N |
| `preco_ia` | O preço por milhão de tokens de cada modelo (entrada, leitura do cache, escrita no cache e saída), mudado pelo Jean quando a Anthropic muda (DEC-186) | registro | — | Nunca | Administrador | Sistema | S | — |
| `falha` | Cada falha de workflow: o número do workflow, o tipo do erro, quando, quantas vezes, se foi resolvida (DEC-018). Nunca o conteúdo | registro | — | Nunca | Sistema | Administrador | S | — |
| `texto_fixo` | As mensagens de segurança e a lista de palavras de risco, com cada versão (rascunho, publicada, data) e a faixa (todas ou 14 a 17; DEC-180) | registro | — | Nunca | Administrador | Personal, Motor | S | — |
| `evento_seguranca` | Cada sinal de segurança que acendeu: o tipo, a origem (lista, Dani ou regra) e a hora, **sem a pessoa**; só para a contagem da tela AS (DEC-180) | registro | — | Nunca | Sistema | Administrador | N | N |
| `registro_admin` | Cada entrada e ação do administrador, com o antes e o depois (12 meses). Nunca senha, código nem e-mail | registro | — | Nunca | Sistema | Administrador | N | N |
| `acesso_admin` | O e-mail do administrador (do segredo `ADMIN_EMAIL` do GitHub, DEC-146) e a senha só como resumo bcrypt; sem senha, a entrada é o primeiro acesso | registro | — | Nunca | Sistema (a Action) e Administrador | Sistema | S | N |
| `codigo_admin` | Cada código de 6 números da entrada ou da senha nova, só como resumo, preso ao resumo do desafio (DEC-147): para quê, quando vence (10 minutos), as tentativas e se já foi usado. Sai em 1 dia | registro | — | Nunca | Sistema | Sistema | N | — |
| `sessao_admin` | Cada sessão do administrador (8 horas no máximo, 30 minutos sem uso), só com o resumo do token, o nome do aparelho e quando foi usada | registro | — | Nunca | Sistema | Administrador | N | N |
| `aparelho_lembrado_admin` | Cada aparelho lembrado (30 dias sem uso, 90 no máximo), só com o resumo do token e o nome do aparelho | registro | — | Nunca | Sistema | Administrador | N | N |
| `tentativa_admin` | Cada senha ou código errado na entrada do administrador, só com o resumo do lugar (com segredo) e a hora, para o bloqueio (DEC-147). Sai em 24 horas | registro | — | Nunca | Sistema | Sistema | N | — |
| `modo_profissional` | A chave geral do Modo profissional: ligada ou desligada (começa desligada), quem ligou e quando. **Só o Jean liga** (nível 3, com registro). Cada item só aparece com o protocolo dele aprovado (DEC-052) | registro | — | Nunca | Administrador | Motor, Personal, Telas, Sistema | S | — |
| `protocolo` | Um protocolo da base técnica: id, versão, área (nutrição, treino, catálogo), para quem vale, as regras com os números, as fontes, estado (rascunho, em revisão, aprovado), `aprovado_por` (nome e CRN ou CREF) e `aprovado_em`. Só `estado: aprovado` vale para o motor (DEC-051, DEC-058) | registro | — | Nunca | Protocolo (publicado pelo workflow 04) | Motor, Personal, Administrador | S | — |
| `trecho_protocolo` | Pedaços do texto dos protocolos aprovados, para a busca da Dani (workflow 24, DEC-053) | registro | — | Nunca | Cálculo (do `protocolo`) | Personal | S | — |
| `protocolo_usado` | O id e a versão do protocolo que gerou um número ou um plano, ou "regra fixa". Fica em `meta_*`, `plano_*`, `proposta` e `historico_metas` (DEC-053, DEC-063) | id e versão | — | Nunca | Motor | Telas, Personal | N | — |
| `amostra_plano` | Os planos gerados para os cenários de [cenarios.md](cenarios.md), para o profissional auditar em Protocolos. **Nunca de pessoas reais** (DEC-067) | registro | — | Nunca | Cálculo (cenários) | Administrador | S | — |

## 15. Relógios (a Polar)

O levantamento campo por campo está em [integracoes-relogios.md](../pesquisa/integracoes-relogios.md). **Entra tudo o
que o relógio dá** (DEC-082). Cada dado guarda a `fonte`, e todo dado da Polar aparece com "Polar" (DEC-085). A Polar é
da entrega 3 (DEC-084). **A Zepp saiu (DEC-203):** a parceria dela só aceita empresa, e o Toada não tem CNPJ; quem
usa Amazfit registra à mão. O que a tabela abaixo ainda diz da Zepp ou do Amazfit fica só como registro. De 14 a 17, o adolescente conecta sozinho e vê os dados pelas
regras do modo adolescente (DEC-083). Desconectar apaga os tokens e deixa a pessoa escolher entre manter ou apagar os
dados importados (DEC-086). "Origem: Integração" quer dizer a Polar.

| Nome | O que é | Unidade | Obr. | Quando | Origem | Usa | Muda | Sens. |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `fonte` | De onde veio cada registro e cada número: pessoa, Toada (cálculo) ou Polar. Vai junto com o número em toda tela, no PQ e na fala da Dani (DEC-085) | opção | — | Nunca | Sistema | Telas, Personal | N | N |
| `conexao_relogio` | Uma por relógio: o fabricante (a Polar), o estado (conectado, desconectado, com falha, autorização a vencer), a data da conexão, a versão do consentimento, a última sincronização e o id da pessoa no fabricante | registro | — | Antes do uso (ao conectar) | Pessoa e Sistema | Sistema, Telas, Administrador (só o estado, sem a pessoa) | S | S |
| `token_relogio` | O token da autorização (OAuth 2.0), **cifrado**, só no servidor; nunca vai à tela, à IA, ao log nem ao repositório. A Polar dá cerca de 1 ano. Apagado na hora ao desconectar (DEC-086) | segredo | — | Nunca | Integração | Sistema | S | S |
| `treino_importado` | O treino como o relógio mandou: o relógio, o esporte, início, duração, distância, calorias, FC média e máxima, tempo em cada zona (com os limites), carga do relógio, Running Index, `esforco_relogio`, se tem rota, as voltas, os arquivos (FIT, TCX ou GPX) lidos. Depois da regra que junta (DEC-087), vira ou completa uma `atividade_corrida`, `atividade_bike` ou `sessao` | registro | — | Nunca | Integração | Motor, Personal, Telas | N | S |
| `amostras_treino` | As séries do treino, ponto a ponto: FC, velocidade, cadência (bike e corrida), altitude, potência, índice de pedalada, equilíbrio esquerda e direita, pressão do ar, temperatura, distância e os intervalos RR (só com cinta Polar) | séries | — | Nunca | Integração | Motor (análise) | N | S |
| `rota_treino` | O percurso (GPS). Serve para saber se duas sessões foram no mesmo lugar; não vai à IA (a IA recebe só "mesmo percurso: sim ou não") | pontos | — | Nunca | Integração | Motor | N | S |
| `cadencia_corrida` | Passos por minuto, a média e por trecho | passos/min | — | Nunca | Integração | Motor, Telas, Personal | S | S |
| `passada` | O comprimento médio do passo, **calculado**: velocidade ÷ cadência (a Polar não manda; a Zepp pode mandar) | m | — | Nunca | Cálculo ou Integração | Telas, Personal | S | S |
| `oscilacao_vertical`, `tempo_contato_solo` | O sobe e desce do corpo e o tempo do pé no chão, por passo. Só alguns modelos Amazfit, se a API da Zepp mandar (não confirmado); a Polar não tem. Confiança baixa (medida do pulso, sem validação) | cm, ms | — | Nunca | Integração | Telas, Personal | S | S |
| `potencia_corrida`, `potencia_bike` | A potência média e por trecho. Na corrida pelo pulso, só para mostrar (baixa repetibilidade); na bike, pelo potenciômetro | W | — | Nunca | Integração | Telas, Personal, Motor (bike) | S | S |
| `esforco_relogio` | O esforço que a pessoa deu no relógio (Polar `user-rpe`). Preenche o esforço da sessão; a pessoa só confirma | escala | — | Nunca | Integração (a pessoa no relógio) | Motor | S | S |
| `carga_relogio` | A carga do relógio: Polar `cardio-load`, `muscle-load`, `perceived-load`, `strain`, `tolerance` e a razão entre eles; Zepp, a carga de treino. Aparece ao lado da carga do Toada (esforço × minutos, DEC-063), que continua a que vale. **A razão nunca vira risco de lesão** | registro | — | Nunca | Integração | Telas, Personal | S | S |
| `vo2max_relogio` | O VO2 máx do relógio (Polar `vo2-max`; Amazfit) e o Running Index da Polar por corrida. Só tendência; nunca a base do plano | ml/kg/min, índice | — | Nunca | Integração | Telas, Personal | S | S |
| `fc_maxima_relogio`, `limiares_relogio` | A FC máxima e os limiares aeróbio e anaeróbio que a pessoa pôs no relógio. A FC máxima pode sugerir as zonas por FC, com aviso; os limiares só no Modo profissional | bpm | — | Nunca | Integração | Motor, Telas | S | S |
| `atividade_dia` | O dia pelo relógio: passos, tempo ativo e parado, calorias do dia (com e sem o gasto em repouso), distância pelos passos, os alertas de inatividade e o tempo em cada zona de atividade | registro | — | Nunca | Integração | Personal, Telas | S | S |
| `noite_relogio` | A noite pelo relógio: início e fim, o tempo em sono leve, profundo e REM, o tempo não reconhecido, as interrupções (curtas e longas), a continuidade, os ciclos, a nota do sono e as três notas dela, a nota contra o normal da pessoa, a meta de sono, o hipnograma e a FC a cada 5 minutos | registro | — | Nunca | Integração | Personal, Telas | S | S |
| `vfc_noite` | A variabilidade da FC na noite (Polar: nas 4 h depois de adormecer; Zepp: a média do sono), com a média de 7 dias e a linha de base das 4 semanas anteriores | ms | — | Nunca | Integração | Motor (sinais do deload), Personal | S | S |
| `recuperacao_relogio` | A recuperação calculada pelo relógio: Polar Nightly Recharge (a recarga do sistema nervoso e o estado, contra o normal da pessoa); Zepp, a "bateria do corpo" e a recuperação (nome dos campos não confirmado). O Toada cita, não refaz a conta | registro | — | Nunca | Integração | Personal, Telas | S | S |
| `respiracao_noite` | Respirações por minuto na noite, a média e a cada 5 minutos | rpm | — | Nunca | Integração | Personal | S | S |
| `fc_24h` | A FC ao longo do dia, a cada 5 minutos | bpm | — | Nunca | Integração | Personal | S | S |
| `sono_previsto` | O SleepWise da Polar: o estado de alerta previsto por hora e a janela de sono sugerida | registro | — | Nunca | Integração | Personal | S | S |
| `estresse_relogio` | O estresse do dia pela Zepp (não confirmado na API). Saiu com a Zepp (DEC-203); fica como registro | escala | — | Nunca | Integração | Personal | S | S |
| `temperatura_relogio` | A temperatura da pele no sono e o desvio da linha de base; a temperatura do corpo, quando o relógio mede. **Nunca** usada para falar de ciclo menstrual ou gestação, salvo se a pessoa registrou isso no Toada | °C | — | Nunca | Integração | Personal | S | S |
| `spo2_relogio` | Cada teste de oxigênio no sangue do relógio: o valor, a classe que o **próprio relógio** deu (normal, baixa, muito baixa), se o teste valeu, o desvio do normal e a altitude | % | — | Nunca | Integração | Motor (padrão de risco), Personal | S | S |
| `ecg_relogio` | Cada teste de ECG de pulso: a FC média, a VFC do teste e o nível contra o normal, os tempos medidos pelo relógio e o traçado. **O Toada não lê o traçado nem classifica o ritmo** (DEC-082); guarda para a pessoa mostrar ao médico | registro | — | Nunca | Integração | Personal (só a FC e a VFC), Telas | S | S |
| `padrao_risco_relogio` | Quando a regra fixa acha um padrão de risco (SpO2 baixa repetida, FC de repouso muito acima da linha de base por vários dias, ritmo irregular indicado pelo relógio): qual, quando, a mensagem fixa mostrada e a resposta da pessoa. Nunca é diagnóstico (DEC-082) | registro | — | Nunca | Motor | Personal, Telas | S | S |
| `analise_sessao` | A análise da sessão pela Dani: com quais sessões comparou, o que mudou acima da menor mudança que importa, o que o sono e a recuperação explicam, e o `protocolo_usado` (DEC-088) | registro | — | Nunca | IA (com regras fixas) | Telas, Personal | S | S |

## O que nunca é pedido

- Documento de identidade, endereço completo, telefone, CPF e cartão (o Toada é gratuito, DEC-150).
- Exames médicos: **nunca pedidos pela Dani**; a pessoa pode enviar por iniciativa própria, na área de exames (seção 11,
  DEC-065). Se a pessoa quiser informar a gordura de um exame, só o número, a data e o tipo.

## Questões abertas para o Jean

Todas respondidas:

1. ~~Foto do prato~~ → apagada depois da estimativa (DEC-029).
2. ~~Foto do corpo~~ → só para 18 ou mais, por iniciativa da pessoa (DEC-029).
3. ~~Biotipo~~ → só para o tom, fora das contas (DEC-029).
4. ~~Ciclo menstrual~~ → opcional, para todas; de 14 a 17, nunca ligado a meta de peso (DEC-021).
5. ~~Sexo nas fórmulas~~ → "sexo usado nos cálculos", com "prefiro não dizer" (DEC-029).
6. ~~Passos, frequência cardíaca e voz~~ → tudo desenhado, com a ordem das entregas (DEC-010).
7. ~~O que o responsável vê~~ → o vínculo (o `responsavel`, com o que ele controla), os avisos de segurança e os
   exames do adolescente (`exame_laboratorial` e os textos fixos de cada marcador, DEC-206); nunca a
   conversa com a Dani, a comida nem o peso (DEC-200).
