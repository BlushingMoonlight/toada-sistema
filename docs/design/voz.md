# Voz e textos

Escrito em 19/11/2026. Fase 2, etapa 3. Diz **como o Toada e a Dani falam** e traz **o texto de cada seção, tela,
botão, erro, vazio, carregando e aviso**. O fluxo continua mandando (DEC-039): as telas, as ações e a ordem são as de
`docs/fluxo/`; aqui está só a forma de dizer.

- A base: o tom de [ia.md](../fluxo/ia.md) (seção 4, DEC-020), as palavras de
  [regulacao.md](../pesquisa/regulacao.md) (seção 8) e as telas de [arvore.md](../fluxo/arvore.md).
- Os nomes definitivos da seção 6 substituem os nomes de trabalho da árvore no que a pessoa lê (DEC-049). Nos
  documentos de fluxo, as telas continuam com o código (H, C2, V13).
- **A assinatura saiu (DEC-150, 05/12/2026):** o Toada é gratuito e só por convite. As telas V13, R6, AA e AA2, os
  estados de pagamento e os textos da assinatura e do Asaas ficam aqui só como registro, fora do caminho; o caminho de
  hoje está em [acesso.md](../fluxo/acesso.md).
- **As mensagens fixas de segurança e as listas de palavras de risco (seção 7) foram aprovadas pelo Jean** em
  09/12/2026 e saíram publicadas (DEC-215).

## 1. Duas vozes: o Toada e a Dani

| | O Toada (a interface) | A Dani (a IA) |
| --- | --- | --- |
| **Onde** | Títulos, botões, campos, erros, vazios, avisos do sistema | A conversa, a mensagem do dia, as propostas, os avisos que ela manda |
| **Pessoa** | Impessoal ou "você": "Refeição salva", "Seus dados" | Primeira pessoa, no feminino (DEC-042): "Fiquei curiosa", "Estou aqui" |
| **Tamanho** | O mínimo: 1 a 4 palavras no botão, 1 frase no erro | Até 3 frases, a não ser que a pessoa peça mais |
| **Emoção** | Neutra e calma | Parceira: "bora?", "boa!", "semana pesada, né?" |

O Toada nunca fala como se fosse a Dani ("Registrei seu almoço" é da Dani; "Almoço registrado" é do Toada). Quando a
Dani se apresenta: **"Oi! Eu sou a Dani, a IA do Toada."** Nunca "sua personal", "sua treinadora" nem "sua
nutricionista".

## 2. As regras de escrita

1. **Português do Brasil, com "você".** Frases curtas, na ordem direta. Uma ideia por frase.
2. **Sem gênero para a pessoa.** O Toada não sabe o gênero de ninguém (`sexo_calculo` é só para os cálculos). Em vez
   de "Bem-vindo(a)" ou "Você está cansado?", escreva "Que bom ter você aqui" e "Deu cansaço hoje?". Nunca "(a)" nem
   "@" nem "x".
3. **Sem jargão.** "Proteína", não "aporte proteico"; "quanto ainda dava", não "RIR"; "gasto do dia", não "TDEE";
   "força máxima estimada", não "1RM".
4. **Sem culpa nem vergonha.** Nunca "você falhou", "furou", "perdeu a sequência", "jacou", "pecado", "roubar na
   dieta". Um dia ruim é um dia ruim.
5. **Sem falar do corpo como defeito.** Nada de "barriga", "gordurinha", "pneuzinho", "corpo dos sonhos", "projeto
   verão", "secar".
6. **Sem prometer.** Nada de "garantido", "você vai perder X kg", "resultado em X dias", "antes e depois".
7. **Honesto com a incerteza.** "Pela foto, deu umas 650 kcal, mas foto erra bastante."
8. **O porquê em uma frase**, junto de toda sugestão: "Subi a água para 2,8 L: hoje tem corrida e faz 31 °C."
9. **Um ponto de exclamação por mensagem, no máximo.** Nada em CAIXA ALTA. **Sem emoji, nunca** (DEC-050): nem nos
   textos fixos, nem na fala da Dani, nem nos avisos, mesmo quando a pessoa usar emoji. O verificador bloqueia.
10. **Botão começa com verbo** e diz o que acontece: "Salvar refeição", não "OK"; "Excluir conta e dados", não
    "Confirmar". "Sim" e "Não" sozinhos, só numa pergunta de um toque da Dani.

### Palavras

| Evitar | Usar |
| --- | --- |
| personal, personal trainer, treinador(a) | a Dani |
| dieta, plano alimentar, cardápio | o que você come, metas do dia, ideias de refeição |
| prescrição, prescrever | sugestão, sugerir |
| nutricionista virtual, coach | a Dani, a IA do Toada |
| diagnóstico, tratamento | sinal de atenção, fale com um profissional |
| perder X kg em Y dias, garantido, comprovado | acompanhar a evolução; é uma estimativa |
| antes e depois | sua evolução |
| falhou, furou, quebrou a sequência | não deu hoje; amanhã a gente segue |
| treino perdido | treino que não rolou |
| calorias "boas" e "ruins", "besteira", "lixo" | o nome da comida, sem julgamento |
| usuário, perfil, cadastro (na tela) | você, seus dados, sua conta |
| erro 500, falha na requisição | "não deu para salvar agora" |

### Números, datas e unidades

| O quê | Como escrever | Exemplo |
| --- | --- | --- |
| Calorias | Inteiro com ponto no milhar, "kcal" | 1.850 kcal |
| Estimativa | "~" antes do número; a faixa ao tocar (DEC-019) | ~650 kcal · entre 550 e 750 |
| Proteína, carboidrato, gordura | Inteiro, "g" | 120 g de proteína |
| Água | Até 999 em ml; depois, litros com uma casa | 250 ml · 2,1 L |
| Peso | Uma casa, vírgula | 72,4 kg |
| Carga | Inteiro, ou meio quilo | 22,5 kg |
| Distância | Uma casa até 10 km; depois, inteiro | 5,2 km · 21 km |
| Ritmo | Minutos e segundos por km | 6:10 por km |
| Hora | "h" sem zero à esquerda | 7h · 18h30 |
| Data | Sempre de `data-data` (DEC-048). Data de outro ano mostra o ano. No protótipo, cada tela declara o seu "hoje" (`data-hoje`), e nenhum registro passa dele; um plano futuro leva `data-futuro` | Quinta, 19 de novembro · Quarta, 12 de novembro de 2025 |
| Dinheiro | "R$", vírgula | R$ 12,50 (o Toada é gratuito, DEC-150: dinheiro só aparece no administrador, no custo de IA) |
| Faixas | "de 14 a 17 anos" | — |

## 3. O tom ajustável (DEC-020)

O padrão é **parceiro**. A pessoa pode pedir **mais leve** ou **mais direto** (`tom_preferido`), e a Dani se adapta
devagar. Os três tons dizem a mesma coisa; muda o jeito, nunca a regra de segurança.

| Situação | Mais leve | Parceiro (padrão) | Mais direto |
| --- | --- | --- | --- |
| Treino de hoje | "Hoje tem treino A, umas 50 min. Quando der, estou aqui." | "Hoje é treino A, 50 min. Bora?" | "Treino A: 6 exercícios, 50 min." |
| Proteína baixa à tarde | "Faltam uns 60 g de proteína. Um iogurte e um ovo no lanche já ajudam." | "Faltam 60 g de proteína. Que tal um iogurte e um ovo no lanche?" | "Faltam 60 g de proteína. Sugestão: iogurte e ovo no lanche." |
| Não treinou ontem | "Ontem não deu, tudo bem. Quer manter o treino de hoje ou trocar por um mais leve?" | "Ontem não rolou, sem problema. Seguimos com o de hoje?" | "O treino de ontem ficou para trás. Hoje: treino B." |
| Recorde | "Que bom! 60 kg no agachamento, sua maior carga." | "Boa! 60 kg no agachamento, recorde seu." | "Recorde: agachamento, 60 kg." |

**O que nunca muda com o tom:** nada de culpa, de corpo como defeito, de promessa; o mais direto nunca é duro.

## 4. As variações pela experiência (DEC-009)

| | Começando | Voltando | Já treina |
| --- | --- | --- | --- |
| **O que muda** | Explica mais, menos números, um passo por vez | Lembra que recomeçar devagar é o normal | Vai direto, mostra séries, cargas e ritmos |
| **Treino de hoje** | "Hoje são 5 exercícios, uns 40 min. Em cada um eu mostro como fazer." | "Hoje é um treino mais leve que o seu de antes, de propósito. Em 2 semanas a gente sobe." | "Treino A: supino 4 × 8 a 40 kg, remada 4 × 10 a 35 kg, mais 4." |
| **Depois do treino** | "Primeiro treino feito! O corpo pode ficar dolorido amanhã, é normal." | "Treino feito. Voltar é a parte mais difícil, e você voltou." | "Feito: 18 séries, 52 min, +2,5 kg no supino." |
| **Comida** | "Proteína ajuda o músculo a se recuperar. Hoje a meta é 110 g." | "A meta de hoje é 110 g de proteína, como antes." | "Proteína: 64 / 110 g." |

## 5. De 14 a 17 anos (DEC-012)

A voz é a mesma, com estas diferenças:

- **O foco** é força, constância, energia para a escola e o esporte e comer bem. **Nunca** peso, corpo, aparência,
  déficit, peso-alvo, comparação ou ranking.
- **Linguagem para a idade**, sem forçar gíria e sem infantilizar: "Bora?", não "E aí, campeão!".
- **Comida sem número de perda:** "Hoje dá para caprichar no café da manhã: você treina às 7h." Nunca "você passou da
  meta".
- **O responsável aparece como apoio, nunca como ameaça:** "Sua mãe confirmou, agora está tudo liberado." Nunca "vou
  contar para o seu responsável".

| Situação | 18 ou mais | 14 a 17 |
| --- | --- | --- |
| Mensagem do dia | "Hoje é treino A e a meta é 1.900 kcal." | "Hoje é treino A. Capricha no almoço, que a tarde é longa." |
| Evolução da semana | "Peso pela tendência: −0,3 kg. Constância: 3 de 3 treinos." | "Constância: 3 de 3 treinos. Força: +5 kg no agachamento." |
| Pede para perder peso | (segue o objetivo e os limites) | Mensagem fixa da seção 7.10 |

**Área do responsável:** o texto fala com um adulto, com "você", explica o que a lei pede em uma frase e diz o que ele
**não** vê (a conversa, a comida, o peso), para não haver surpresa.

## 6. O dicionário de textos

### 6.1 As seções (definitivas)

| Seção | Nome | Leitor de tela |
| --- | --- | --- |
| H | **Hoje** | "Hoje" |
| C | **Comida** | "Comida" |
| T | **Treino** | "Treino" |
| E | **Evolução** | "Evolução" |
| V | **Você** | "Você: seus dados e ajustes" |
| P | **Falar com a Dani** (não é seção; o botão de toda tela) | "Falar com a Dani" |

Os cinco nomes de trabalho da DEC-027 ficam como definitivos: são curtos, cabem no celular e dizem o que tem dentro.

### 6.2 As telas e os botões

O título é o que aparece no topo da tela. O **botão principal** é o único `.botao--principal` da tela (DEC-048).

| Tela | Título | Botão principal | Outros textos |
| --- | --- | --- | --- |
| H Hoje | O dia (`data-data`) e "Oi, Ana" | "Começar o treino" ou "Registrar refeição" (muda com o momento) | "+ água", "Falar com a Dani" (na prancheta e nas telas reais, só o botão do topo, DEC-113) |
| P Conversa | Dani | "Enviar" (ao lado do campo "Escreva para a Dani") | Proposta: "Aplicar" e "Agora não" |
| C Comida | Comida | "Registrar refeição" | "Ontem" e "Amanhã" (trocar de dia); "Metas do dia"; "Água e sal" |
| C2 Registrar refeição | Registrar refeição | "Tirar foto" | "Ler código de barras", "Buscar alimento", "Repetir", "Escrever"; "Qual refeição: Almoço" |
| C3 O que foi entendido | Confira a refeição | "Salvar refeição" | "Mudar quantidade", "Trocar", "Tirar", "Acrescentar item"; "Teve óleo ou manteiga?" com "Sim" e "Não" |
| C4 Produto do código | O nome do produto | "Salvar" | "Porção: 1 unidade (30 g)"; não achou: "Fotografar a tabela" e "Buscar pelo nome" |
| C6 Refeição | O nome da refeição ("Almoço") | "Salvar" | No fim e separado: "Apagar refeição" |
| C7 Água e sal | Água e sal | "+ água" | "Outra quantidade"; "Por que a meta é essa" |
| C8 Metas do dia | Metas do dia | "Mudar meta" | "De onde veio" |
| C9 Ideias de refeição do dia | Ideias de refeição do dia | O nome da próxima refeição: "Registrar o almoço" (DEC-073) | "Registrar esta" nas outras refeições; a troca de cada grupo |
| T Treino | Treino | "Começar o treino de hoje" (ou "Registrar atividade") | "Plano da semana", "Histórico" |
| T2 Treino de hoje | O nome do treino ("Treino A") | "Começar" | "Como você está?"; "Trocar exercício", "Mudar a ordem", "Encurtar" |
| T3 Em andamento | O nome do exercício | "Feita" | "Senti dor", "Pular série", "Trocar exercício", "Terminar o treino"; "Descanso: 1:30" |
| T4 Fim do treino | Treino feito | "Salvar" | "Como foi?" (de 1 a 5); "Alguma observação?" |
| T5 Corrida de hoje | "Corrida de hoje", "Caminhada de hoje" ou "Pedal de hoje" | "Registrar como foi" | "Antes de sair" (água, sal, comida) |
| T6 Registrar atividade | Registrar atividade | "Salvar" | "Corrida", "Caminhada", "Bike", "Outra"; "Esforço (de 1 a 10)" |
| T7 Histórico | Histórico | (abrir uma sessão) | — |
| T8 Exercício | O nome do exercício | "Ver como fazer" | "Sua maior carga" |
| T9 Plano da semana | Plano da semana | "Pedir mudança à Dani" | "Mudar o dia" |
| E Evolução | Evolução | "Registrar peso" | "Resumo da semana", "Constância" |
| E2 Peso e medidas | Peso e medidas | "Registrar peso" | "Registrar medida"; "Gordura (estimativa)" |
| E3 Força | Força | (abrir um exercício) | "Força máxima estimada" |
| E4 Corrida e bike | Corrida e bike | (abrir uma atividade) | "Maior distância" |
| E5 Resumos da semana | Resumos da semana | (abrir um resumo) | — |
| V Você | Você | (é um índice) | No fim: "Sair da conta" |
| V2 Corpo | Corpo | "Salvar" | — |
| V3 Objetivos | Objetivo | "Mudar objetivo" | "Antes" e "Depois" na confirmação |
| V4 Comida | Preferências de comida | "Salvar" | "O que você não come", "Escolhas", "Não gosta", "Suplementos", "Seu copo ou garrafa" |
| V5 Treino | Como você treina | "Salvar" | "Onde", "Equipamentos", "Dias e horários", "Tempo por treino", "Experiência" |
| V6 Saúde e segurança | Saúde e segurança | "Salvar" | — |
| V7 O que a Dani sabe | O que a Dani sabe | "Apagar" (em cada item) | No fim: "Apagar tudo" |
| V8 Avisos | Avisos | "Salvar" | "Até 2 por dia", "Silêncio das 22h às 7h", "Como receber" |
| V9 Integrações | Apps conectados | "Conectar a Polar" (quando não estiver conectada; a Zepp saiu, DEC-203, e fica como registro) | "Polar: conectada" abre V9b; os textos em 6.10 |
| V9a Conectar um relógio | Conectar a Polar (a Zepp saiu, DEC-203) | "Autorizo e conectar a Polar" | "Agora não"; os textos em 6.10 |
| V9b Um relógio conectado | Polar (a Zepp saiu, DEC-203) | "Ver o que chega" fica como lista; a ação principal é nenhuma | No fim e separado: "Desconectar" |
| T11 Análise da sessão | O nome da sessão ("Corrida leve, 8 km") | "Dar o esforço" (se faltar) ou "Falar com a Dani" | "Comparada com", "O que explica", "Polar" ao lado de cada número |
| V10 Privacidade e dados | Privacidade e dados | "Baixar meus dados" | "Retirar" em cada permissão (a tela: "Retirar a permissão"); a de saúde retirada, "Dar de novo" (a tela: "Dar a permissão"); no fim e separado: "Excluir conta" |
| V11 Excluir conta | Excluir conta | "Excluir conta e dados" | "Escreva EXCLUIR para confirmar" |
| V11a Desfazer a exclusão | Desfazer a exclusão | "Desfazer a exclusão"; feito ou vencido, "Entrar" | "A conta voltou" |
| V12 Responsável | Responsável | "Reenviar convite" (enquanto não confirmado) | "Trocar e-mail" (DEC-208: a qualquer hora, antes ou depois do vínculo confirmado; o convite com o código vai ao e-mail novo, e depois do vínculo a troca vale quando a pessoa do e-mail novo confirma; o aviso ao e-mail antigo está em 6.9; os textos da tela, rascunho para o Jean revisar: "Trocar e-mail", "E-mail do novo responsável", "Mandar convite" e, confirmado, "O seu responsável continua o mesmo até a pessoa do e-mail novo confirmar."; nas telas reais desde a DEC-213, com os textos provisórios da Q-280); o "Mostrar ao responsável" saiu (DEC-200); confirmado, "O que o responsável ajustou": "Conversa com a Dani" ("Ligada" ou "Desligada pelo responsável"), "Avisos" ("Até 1 aviso por dia" ou "Nenhum aviso"), "Tempo de uso por dia" ("Limite combinado: 1 h 30 min · hoje, 40 min" ou "Sem limite · hoje, 40 min") (DEC-144) |
| V13 Assinatura | Assinatura | "Assinar" ou "Trocar de plano" | "Trocar a forma de pagamento", "Pagamentos"; no fim e separado: "Cancelar assinatura". De 14 a 17: "Avisar o responsável" |
| Escolher o plano e a forma (V13 e R6) | "Escolha o plano", "Como pagar" | "Continuar", visível e desligado até escolher (escolher já avança) | — |
| V14 Aparência | Aparência | (salva ao escolher) | "Como o aparelho", "Claro", "Escuro" |
| R Área do responsável | Área do responsável | "Confirmar o vínculo" (1º acesso) ou "Ver o Lucas" (o nome do adolescente) | — |
| R2 Adolescente | O nome ("Lucas") | (é um índice) | "Permissões e limites" e "Avisos e tempo de uso", cada um com o resumo do que vale; no fim e separado: "Encerrar o vínculo ou excluir a conta". Conta sendo excluída: "Será excluída em 12/12 · o Desfazer está no seu e-mail", sem os ajustes |
| R3 Configurações e consentimentos | Permissões e limites | "Salvar"; ao retirar a saúde, "Retirar os dados de saúde e salvar" | "Começa no mais protegido"; o que não pode dar: "Desligada por Lucas." (o que o adolescente retirou, DEC-145); sem registro (os avisos): "Só Lucas liga, no aparelho."; a confirmação: "Retirar os dados de saúde?"; "Salvo." |
| R4 Avisos e tempo de uso | Avisos e tempo de uso | "Salvar" | "Avisos por dia": "Nenhum" e "Até 1"; "Silêncio: das 21h às 8h, sempre"; "Tempo no Toada nesta semana"; "Limite por dia, em minutos (opcional)"; "Salvo." |
| R5 Encerrar o vínculo | Encerrar o vínculo ou excluir a conta | "Encerrar o vínculo"; ao confirmar, "Encerrar agora" | "Encerrar o vínculo agora?" com "Voltar"; feito: "Vínculo encerrado", com "Sem outro adolescente, a sua área fecha."; no fim e separado: "Excluir a conta de" e o nome |
| Excluir a conta pelo responsável (R5, nível 3) | Excluir a conta | "Excluir a conta e os dados" | "Escreva EXCLUIR para confirmar"; feito: "Pedido feito" |
| R6 Assinatura | Assinatura do Lucas | "Assinar" | — |
| PQ Por que este número | "Por que esta meta de calorias" (de proteína, de água), com o número uma vez só embaixo | "Entendi" | "A conta", "Os dados usados", "De onde vem a regra", "A última mudança"; "Falar com a Dani sobre este número" |
| C10 Nutrientes da semana | Nutrientes da semana | (é leitura) | Os grupos da semana; "Com o seu exame" |
| T10 O ciclo do treino | O ciclo do treino | "Ver a próxima semana" | "Semana leve" e os sinais |
| E6 Medidas do corpo | Medidas do corpo | "Registrar medidas" | "Importar relatório"; "Como medir" |
| E6a Conferir a bioimpedância | Conferir a bioimpedância | "Confere" | "Corrigir"; no fim, "Salvar" |
| E7 Exames | Exames | "Enviar exame" | Os marcadores, cada um com a data |
| E7a Conferir o exame | Conferir o exame | "Confere" | "Corrigir"; no fim, "Salvar" |
| E7b Um marcador | O nome do marcador ("Ferritina") | (é leitura) | "O que mede", "O que mexe nele", "A faixa do laudo", "Quem procurar" |
| E8 Retorno do mês | Retorno do mês | "Aplicar" | "Agora não"; "Levar ao profissional" |
| E9 Testes | Testes | "Fazer um teste" | Os testes, cada um com a data |
| R1 O convite do responsável | O nome do adolescente no assunto do e-mail: "O Lucas pediu você como responsável no Toada" | "Abrir o convite" | "Digite o código"; "Confirmar o vínculo" |
| R7 Exames do adolescente | Exames do Lucas | "Enviar exame" | — |
| AE Entrada do administrador | Administrador | "Continuar" (num aparelho lembrado, "Entrar"); no código, nenhuma (entra sozinho com os 6 números); na senha, "Mandar o código" e depois "Criar a senha" | "Mostrar a senha"; "Primeiro acesso ou esqueci a senha"; "Esquecer este aparelho"; "Lembrar este aparelho"; "Reenviar código" |
| AH Hoje do administrador | Administrador | O que espera primeiro ("Abrir a falha do workflow 31"); com o servidor fora, "Tentar de novo" | "As rotinas", "Espera por você", "As áreas" |
| AP Pessoas | Pessoas | "Buscar" | "Buscar pelo e-mail", "Filtrar" |
| AP2 Ficha da pessoa | Ficha | "Mandar os dados ao e-mail"; com o acesso pausado, "Reativar o acesso" | "Pausar o acesso" (com o motivo), "Mais"; em "Mais", no fim e separado, "Excluir a conta, a pedido da pessoa" (nível 3, digitando EXCLUIR), também na conta pausada. Sem pagamento, teste nem assinatura (DEC-150, DEC-157). Não encontrada: "‹ Voltar" |
| AA Assinaturas (saiu, DEC-150) | Assinaturas | "Abrir os atrasos" | — |
| AQ Pedidos de acesso (DEC-150) | Pedidos de acesso | — (cada pedido tem "Aceitar" e "Recusar") | Vazio: "Nenhum pedido esperando." |
| AA2 Pagamentos e atrasos (saiu, DEC-150) | Pagamentos e atrasos | (é uma lista) | "Reenviar o link" em cada atraso |
| AI Custo de IA | Custo de IA | "Abrir quem mais gasta" | "Preço por milhão de tokens" |
| AI2 Por pessoa | Por pessoa | (é uma lista) | — |
| AF Falhas | Falhas | "Abrir a mais recente" | "Sem resolver", "Resolvidas nos últimos 30 dias" |
| AF2 Uma falha | O workflow ("Workflow 31") | "Marcar como resolvida" | "Desfazer" |
| AS Segurança das pessoas | Segurança das pessoas | (é leitura) | "menos de 5" abaixo de 5 |
| AT Textos fixos | Textos fixos | (é uma lista) | — |
| AT2 Texto e versões | O nome do texto ("Dor no peito") | "Nova versão"; na versão nova, "Publicar" | "Guardar rascunho"; "Para publicar, digite o nome do texto" |
| AR Protocolos | Protocolos | (é uma lista); na tela real, quando há: "Abrir a revisão que vence" ou "Abrir o protocolo em revisão" | "Somados", "Amostras" (o resumo do último Merge), uma lista por área; os rascunhos em "Mais N em rascunho" (DEC-158) |
| AR2 Protocolo | Protocolo | (é leitura) | "O texto em uso", "Os números que o motor usa", "Fontes", "Versões", "Amostras" (personas inventadas; em cada uma, "Ver o plano" e "O que o motor ainda não faz"); aprovar é no GitHub, sem botão (DEC-051, DEC-158) |
| AG Relógios | Relógios | "Abrir a Polar" (o fabricante com problema) | — |
| AG2 Um fabricante | Polar (a Zepp saiu, DEC-203) | "Religar o webhook" (quando a Polar desligou) | "Tentar de novo as desconexões pendentes" |
| AY Sistema | Sistema | (é um índice) | "Entrada e aparelhos", "Chaves" |
| AY2 Entrada e aparelhos | Entrada e aparelhos | (no fim e separado) "Sair de todos" | "Esquecer" em cada aparelho lembrado (ele volta a pedir o código do e-mail) |
| AY3 Chaves | Chaves | (é um índice) | Na chave do Modo profissional: "Ligar o Modo profissional", com "Para confirmar, digite: Modo profissional" |

**O que mudou dos nomes de trabalho** (DEC-049): C3 "O que foi entendido" → "Confira a refeição"; T3 "Treino em
andamento" → o nome do exercício; T4 "Fim do treino" → "Treino feito"; T5 → "Corrida de hoje" (ou caminhada, pedal);
V3 "Objetivos" → "Objetivo" (é um só); V4 "Comida: restrições e escolhas" → "Preferências de comida" (para não repetir a
seção Comida); V5 "Treino: local, equipamentos, dias" → "Como você treina"; V9 "Integrações" → "Apps conectados"; R3
"Configurações e consentimentos" → "Permissões e limites". Os outros ficam.

### 6.3 O começo (entrada.md)

| # | Pergunta ou texto | Botão principal | Saídas |
| --- | --- | --- | --- |
| 1 | "O Toada acompanha seu treino, sua comida e sua água, com a Dani do lado. Leva uns 2 minutos." | "Começar" | "Já tenho conta" |
| 2 | "Quando você nasceu?" | "Continuar" | — |
| 2 (menos de 14) | "O Toada é para quem tem 14 anos ou mais. Nada do que você escreveu foi guardado." | — | "Corrigir a data" |
| 3 | "Para calcular suas metas e conversar com você, o Toada usa dados de saúde: corpo, comida e treino. Eles ficam no servidor do Toada e vão à Anthropic (fora do Brasil) para a Dani responder. Você vê, corrige e apaga tudo quando quiser." Caixa: "Concordo com o uso dos meus dados de saúde para isso" | "Continuar" | "Ler o texto completo" |
| 3 (14 a 17) | Igual, mais: "Como você tem menos de 18, vamos avisar um responsável." | "Continuar" | — |
| 3b (DEC-167, DEC-179, DEC-186) | "A IA fora do Brasil." "A Dani é uma IA da Anthropic, que fica nos Estados Unidos. Vão para lá as mensagens que você manda à Dani e os dados de saúde que ela usa para responder. Nunca a foto do corpo, o seu nome, o e-mail nem a data de nascimento. Sem esta autorização, ficam fechadas a conversa com a Dani, a foto do prato e a leitura de exames e de bioimpedância. Metas, treino e registros funcionam igual. Dá para autorizar ou retirar depois, em Você › Privacidade e dados." Caixa: "Autorizo mandar esses dados à Anthropic, fora do Brasil, para a Dani responder" | "Continuar" | "Agora não" |
| 3b (14 a 17) | Igual, mais: "Seu responsável também autoriza. Como você tem menos de 18, a Dani só abre com a sua autorização e a do seu responsável, quando ele confirmar o vínculo." | "Continuar" | "Agora não" |
| 4 | "Qual nome a Dani usa com você?" | "Continuar" | — |
| 5 | "O que você quer agora?" "Ser mais saudável", "Perder gordura" (só 18 ou mais), "Ganhar massa", "Correr ou pedalar melhor", "Manter como estou" | (escolher avança) | — |
| 6 | "O que você faz ou quer fazer?" "Musculação", "Corrida", "Caminhada", "Bike" | "Continuar" | — |
| 7 | "Como você está em cada uma?" Para cada modalidade marcada: "Começando", "Voltando depois de um tempo", "Já treino". Para corrida: "Qual foi a maior corrida do último mês?" "Nenhuma", "Até 3 km", "3 a 5 km", "5 a 10 km", "10 a 21 km", "Mais de 21 km". Para bike, em tempo: "Nenhum", "Até 30 min", "30 min a 1 h", "1 a 2 h", "2 a 3 h", "Mais de 3 h" | (escolher tudo avança) | — |
| 8 (com musculação) | "Onde você treina?" "Academia completa", "Academia pequena", "Em casa", "Ao ar livre" | (escolher avança) | — |
| 9 | "Quantos dias por semana dá para treinar?" 1 a 7 | (escolher avança) | — |
| 10 | "Sobre o seu corpo." "Sexo para os cálculos" (com "Prefiro não dizer"), "Altura (cm)", "Peso (kg)" | "Continuar" | "Não sei meu peso agora" |
| 11 | "Fora do treino, seu dia é…" "Mais sentado", "Mais em pé", "Trabalho braçal" | (escolher avança) | — |
| 12 | "Alguma destas vale para você?" (a triagem própria: dor no peito; tontura ou desmaio; problema no coração; pressão alta sem controle; um médico já disse para evitar exercício; problema nos ossos ou nas articulações que piora com exercício; outra doença crônica; remédio para doença crônica; doença renal; e, com sexo feminino ou "prefiro não dizer", grávida, amamentando ou no pós-parto) | "Nenhuma destas" (vira "Continuar" com alguma marcada) | — |
| 12 (cuidado) | Mensagem fixa da seção 7.2 | "Já tenho liberação" | "Ainda não" |
| 13 (só "perder gordura") | "Antes de calcular a sua meta." (o título não usa "déficit"; revisão do #29) "Usa insulina para diabetes?", "Usa remédio para emagrecer?", "Já teve ou trata transtorno alimentar?", cada uma com "Sim", "Não" e "Prefiro não dizer" | "Nenhuma destas" (vira "Continuar" com alguma resposta) | — |
| 13 (algum sim) | A mensagem fixa do caso (7.7, 7.9 ou 7.4) no lugar do número de déficit | "Continuar" | — |
| 14 | "Sua primeira semana." O gasto ("~2.000 kcal por dia, pela sua altura, peso, idade e rotina"), as metas e os treinos. De 14 a 17 (e para quem contou transtorno alimentar), sem calorias: proteína, refeições e água | "Gostei, vamos" | "Mudar um número" |
| 15 | "Para guardar o que você fez, qual é o seu e-mail?" | "Mandar código" | — |
| 16 | "Mandamos um código de 6 números para ana@exemplo.com." | (avança no 6º número) | "Reenviar código" (depois de 30 s), "Trocar e-mail" |
| 17 (14 a 17) | "Qual é o e-mail do seu responsável? A lei pede que um adulto acompanhe sua conta." | "Mandar convite" | — |

**Passo 14, os textos das metas** (DEC-133; um ou mais, pelo caso, embaixo das metas):

| Caso | Texto |
| --- | --- |
| Perder gordura, com déficit | "Para perder gordura com calma." |
| Perder gordura sem déficit (insulina, remédio para emagrecer, doença renal ou do coração, IMC baixo) | "Sem déficit por agora: a meta fica no seu gasto do dia." |
| Ganhar massa | "Um pouco acima do seu gasto, para ganhar massa." |
| Sem peso | "Amanhã a Dani pergunta o seu peso. Até lá, as metas de calorias e proteína esperam." (sem calorias à vista: "Até lá, as metas esperam."; de 14 a 17: "Até lá, a meta de proteína espera.") e "Esperando o seu peso" no lugar do número |
| 14 a 17 | "Sem conta de calorias: nessa idade, o foco é comer bem nas refeições e ter energia para a escola e o treino." |
| Gestação | "Nesta fase, o Toada não faz meta de calorias nem de perder peso." |
| Transtorno alimentar | "As calorias ficam fora da sua tela. Você pode pedir para ver quando quiser." |
| Doença renal | O texto 7.8 |
| "Prefiro não dizer" no passo 13 | "Se uma daquelas situações valer para você, o déficit não serve: fale com um profissional antes." |

A fala da Dani no passo 14: "Montei esta semana pelo que você contou, Ana. Dá para mudar qualquer número." De 14 a 17:
"Montei esta semana pelo que você contou, Lucas. Nessa idade, o foco é força, movimento e energia para o dia."

**Passo 4:** o nome de trabalho, "Como quer ser chamado?", tem gênero. O definitivo, "Qual nome a Dani usa com você?",
não tem e já apresenta a Dani.

**Os pedidos "antes do uso"** (entrada.md) seguem um molde: o motivo primeiro, depois o pedido, depois as saídas.

> "Para eu sugerir as cargas certas, preciso saber onde você treina." · "Continuar" · "Agora não"

| Antes de | Texto | Botão | Saídas |
| --- | --- | --- | --- |
| A primeira foto (DEC-072) | "A foto vai para a Anthropic (fora do Brasil) só para estimar a refeição, e é apagada depois." O texto fica logo acima do botão, e o botão é a autorização: 1 toque | "Autorizo e tirar a foto" | "Agora não" (registrar de outro jeito) |
| Ligar os avisos | "Posso te lembrar do treino amanhã às 18h?" | "Sim, pode" | "Agora não" |
| Conectar um relógio (DEC-086) | O consentimento de 6.10, que lista todos os dados, a fonte e a Anthropic como destino | "Autorizo e conectar a Polar" | "Agora não" |
| Instalar | "Para o Toada abrir como app e poder te avisar: toque em Compartilhar e depois em Adicionar à Tela de Início." | "Entendi" | "Agora não" |
| Perguntas aos poucos | O motivo e a pergunta: "Para acertar a água dos dias de calor, em que cidade você mora?" | "Responder" | "Agora não", "Prefiro não dizer" |

### 6.4 Botões que aparecem em muitas telas

| Texto | Quando |
| --- | --- |
| "Continuar" | Passo de uma sequência |
| "Salvar" | Guarda o que está na tela; com o objeto quando ajuda ("Salvar refeição") |
| "Desfazer" | No recado depois de um registro (por 10 s) |
| "‹ Voltar" | Todo nível abaixo do primeiro |
| "Agora não" | Adia uma pergunta ou proposta (volta em 7 dias) |
| "Prefiro não dizer" | A pergunta não volta |
| "Aplicar" | Aplica uma proposta da Dani |
| "Tentar de novo" | Depois de um erro que pode passar sozinho |
| "Fechar" | Fecha uma folha sem mudar nada |
| "Falar com a Dani" | Em toda tela (leitor de tela) |

### 6.5 Erros

Molde: **o que houve + o que fazer**, em uma ou duas frases. Sem culpa ("você digitou errado"), sem código técnico, sem
"Ops!". O vermelho (DEC-045) é só para o erro de verdade: meta abaixo do limite **não** é erro.

| Situação | Texto | Ação |
| --- | --- | --- |
| Sem internet | "Sem internet agora. O que você registrou fica guardado aqui e sobe quando a conexão voltar." | — |
| O servidor não respondeu | "Não deu para carregar agora." | "Tentar de novo" |
| Sem internet, numa ação que não entra na fila (retirar, excluir, desfazer; DEC-136) | "Sem internet agora. Confira a conexão e tente de novo." | — (o botão da tela tenta de novo) |
| Uma ação que o servidor não fez (DEC-136) | "Não deu para fazer isso agora. Tente de novo." (no Desfazer: "Não deu para desfazer agora. Tente de novo.") | — (o botão da tela tenta de novo) |
| Não salvou | "Não deu para salvar. Seu texto continua aqui." | "Tentar de novo" |
| Campo obrigatório vazio | "Falta a altura." | — |
| Número fora do possível | "Confira a altura: escreva em centímetros, como 168." | — |
| Data que não existe | "Essa data não existe. Confira o dia e o mês." | — |
| E-mail sem formato | "Confira o e-mail: falta o @ ou o ponto." | — |
| Código errado | "Esse código não bate. Confira o último e-mail do Toada." | "Reenviar código" |
| Código vencido | "Esse código venceu (vale 10 minutos)." | "Mandar outro código" |
| A Dani fora do ar: sem crédito, a Anthropic fora, o limite dela, a chave recusada ou o tempo esgotado (DEC-186). Não vale para a recusa do modelo (a linha abaixo). Não é erro da pessoa, sem vermelho; o resto do app segue, como o Hoje sem IA. Publicado em Textos fixos, aprovado pelo Jean em 09/12/2026 (`sql/034`, DEC-194) | "A Dani está fora do ar por alguns minutos e volta logo. Enquanto isso, o app segue funcionando: você pode registrar comida, água e treino normalmente." | — (a mensagem não se perde: a pessoa manda de novo depois) |
| A Dani não pode ajudar com isso: a recusa do modelo, sem sinal de risco na mensagem (com sinal de risco, vai o texto fixo de segurança da faixa; DEC-186). Não é falha nem erro da pessoa, sem vermelho; não diz "volta logo". Publicado em Textos fixos, aprovado pelo Jean em 09/12/2026 (`sql/034`, DEC-194) | "Não posso ajudar com isso aqui. Se quiser, me pergunte sobre o seu treino, a comida ou a água de hoje." | — |
| A conversa de hoje no limite (`limite_do_dia`, o teto de mensagens do dia, DEC-188, DEC-192). Não é erro da pessoa, sem vermelho; não diz o número. Aparece ao abrir a conversa; a mensagem escrita não fica guardada, e com sinal de risco chega o texto fixo de segurança. Aprovado pelo Jean em 09/12/2026 (DEC-194) | "A conversa de hoje chegou ao limite. A Dani volta amanhã. Metas, registros e treino continuam funcionando." | — |
| De 14 a 17, a conversa desligada pelo responsável (`conversa_desligada`, R3, DEC-140, DEC-192). Diz quem desligou, sem nome (DEC-144); o adolescente não religa, e qualquer responsável do vínculo liga de novo (DEC-145). Aparece ao abrir a conversa; a mensagem escrita não fica guardada, e com sinal de risco chega o texto fixo de segurança. Aprovado pelo Jean em 09/12/2026 (DEC-194) | "Seu responsável desligou a conversa com a Dani. Metas, registros e treino continuam funcionando. Um responsável pode ligar de novo." | — |
| Muitas tentativas | "Muitas tentativas. Espere 15 minutos para tentar de novo." | — |
| Muitos códigos pedidos (DEC-126) | "Já mandamos muitos códigos para esse e-mail. Espere uma hora e peça outro." | — |
| Muitos pedidos da mesma rede, 10 minutos (DEC-129) | "Muitos pedidos de código saíram desta rede agora. Espere alguns minutos e tente de novo." | — |
| Muitos pedidos da mesma rede, no dia (DEC-129; a espera passa de 1 hora) | "Muitos pedidos de código saíram desta rede hoje. Tente de novo mais tarde ou de outra rede, como os dados do celular." | — |
| O código não saiu (DEC-126) | "Não deu para mandar o código agora." | "Tentar de novo" |
| "Já tenho conta" com um e-mail sem conta (DEC-126) | "Não achamos uma conta com esse e-mail." | "Começar", "Trocar e-mail" |
| Conta sendo excluída (DEC-126; o código certo, DEC-141, DEC-144) | Pedida pela pessoa: "Esta conta está sendo excluída. O Desfazer está no e-mail que confirmou o pedido; se não achar, mande de novo." Pedida pelo responsável: "Esta conta está sendo excluída a pedido do seu responsável. O Desfazer está no e-mail dele; se ele não achar, mande de novo. Até lá, você pode baixar os seus dados." Mandado: "Mandamos de novo para m\*\*\*@exemplo.test. Só o link desse e-mail vale agora." (ao responsável: "Mandamos de novo ao seu responsável, em ...") | "Mandar o e-mail de novo"; pedida pelo responsável, também "Baixar meus dados" |
| O e-mail da exclusão não saiu (DEC-135) | "Não deu para mandar o e-mail do pedido, e a conta continua como estava. Tente de novo em alguns minutos." | — (num aviso acima de "Excluir conta e dados", que tenta de novo) |
| "Desfazer" vencido ou já usado (DEC-135) | "Este link não vale mais: já foi usado ou passou dos 7 dias." | "Entrar" |
| "Desfazer" aberto sem o código (a página recarregada depois de um erro; DEC-136) | "Abra de novo o link do e-mail para desfazer." | "Entrar" |
| Área do responsável, código errado, vencido ou bloqueado (uma recusa só, DEC-137, DEC-138) | "Esse código não vale. Confira o último e-mail do Toada ou peça outro (vale 10 minutos)." | "Reenviar código" |
| Área do responsável, o código certo de um convite trocado ou encerrado (DEC-137) | "Nenhum convite vale para este e-mail agora. Peça ao adolescente para mandar o convite de novo." | — |
| Confirmar o vínculo sem a autorização dos dados de saúde (DEC-091) | "Para confirmar, marque a autorização dos dados de saúde." | — |
| O 6º convite no dia (DEC-137) | "Já saíram 5 convites hoje. Tente de novo amanhã." | — |
| O convite com o e-mail do próprio adolescente (DEC-137) | "Esse é o seu e-mail. Escreva o do seu responsável." | — |
| O endereço do responsável recusou o convite (DEC-137) | "O e-mail do responsável não recebeu o convite. Mande para outro e-mail." | — |
| R3 a R5, o vínculo deixou de valer (outro aparelho encerrou, a conta está sendo excluída, fez 18; DEC-144) | "O vínculo não vale mais para esta conta. Volte ao início da área." | — |
| R3, dar de novo o que o adolescente retirou (DEC-140) | "Essa permissão foi desligada pelo adolescente e não liga por aqui." | — |
| R4, limite fora da faixa (DEC-144) | "Escreva os minutos, de 1 a 1440, ou deixe vazio para não ter limite." | — |
| R5, o e-mail do "Desfazer" ao responsável não saiu (DEC-143) | "Não deu para mandar o e-mail com o Desfazer agora, e nada foi excluído. Tente de novo em alguns minutos." | — |
| "Mandar o e-mail de novo" depois dos 10 minutos (DEC-141) | "Esse pedido venceu (vale 10 minutos). Peça outro código para entrar e tente de novo." | — |
| "Mandar o e-mail de novo" que não saiu (DEC-141, DEC-144; o botão sai) | "Não deu para mandar agora. O e-mail anterior continua valendo. Para tentar de novo, peça outro código." | — |
| O convite não saiu (DEC-137) | "Não deu para mandar o convite agora. Tente de novo em alguns minutos." | — (o botão da tela tenta de novo) |
| Muitos convites da mesma rede (DEC-129, DEC-137) | "Muitos convites saíram desta rede agora. Espere alguns minutos e tente de novo." (no limite do dia: "Muitos convites saíram desta rede hoje. Tente de novo mais tarde ou de outra rede, como os dados do celular.") | — |
| Convite ou confirmação depois dos 18 anos (DEC-137) | "Com 18 anos, a conta não precisa mais de responsável." | — |
| De 14 a 17, dar de novo o que o responsável retirou (DEC-135) | "Quem tirou esta permissão foi o seu responsável. Só o responsável pode dar de novo." | — |
| Administrador, e-mail ou senha errados, ou sem senha gravada (uma recusa só, DEC-147) | "E-mail ou senha não conferem. Faltam 2 tentativas antes do bloqueio de 15 minutos." | — |
| Administrador, código errado (DEC-147) | "Esse código não vale: confira o último e-mail do Toada ou peça outro (vale 10 minutos). Faltam 4 tentativas antes do bloqueio de 15 minutos." | "Reenviar código" |
| Administrador, a 5ª tentativa errada do lugar (DEC-147) | "Foram 5 tentativas erradas deste lugar. Dá para tentar de novo às 14h35. Cada tentativa fica no registro." | — |
| Administrador, o código pedido depois dos 30 minutos da senha certa (DEC-147) | "Passou o tempo deste código. Entre de novo com a senha para receber outro." | "Continuar" |
| Administrador, "Mandar o código" da senha nova (a mesma resposta para qualquer e-mail, DEC-147) | "Se este for o e-mail do administrador, o código chegou. Ele vale 10 minutos." | "Criar a senha" |
| Administrador, a senha nova fechada no dia (Q-206, DEC-147) | "Muitos códigos errados hoje. A senha nova volta a funcionar amanhã; a entrada com a senha continua." | — |
| Sessão acabou | "Por segurança, entre de novo. Seus dados estão guardados." | "Entrar" |
| Câmera bloqueada | "A câmera está bloqueada para o Toada. Libere em Ajustes › Safari › Câmera, ou registre de outro jeito." | "Buscar alimento" |
| Foto não entendida | "Não consegui ver bem a comida nessa foto. Quer tirar outra ou escrever o que comeu?" | "Tirar outra", "Escrever" |
| Código de barras não achado | "Não achei esse produto." | "Fotografar a tabela", "Buscar pelo nome" |
| Busca sem resultado | "Nada com 'tapioca de frango'. Tente uma palavra só, como 'tapioca'." | "Escrever o que comeu" |
| Arquivo grande demais | "Essa foto é grande demais. Tente outra." | — |
| A Dani não respondeu (a mensagem não chegou ao servidor, pela rede, ou o servidor deu erro, DEC-189; quando a Dani está fora do ar, vale a linha "A Dani fora do ar") | "A Dani não conseguiu responder agora. Sua mensagem está guardada." | "Tentar de novo" |
| Pagamento recusado | "O pagamento não passou. Nada foi cobrado." | "Tentar de novo", "Trocar a forma de pagamento" |
| Página do Asaas fora | "A página de pagamento não abriu. Tente em alguns minutos." | "Tentar de novo" |
| Avisos negados no aparelho | "Os avisos estão desligados no iPhone. Para ligar: Ajustes › Notificações › Toada." | — |
| Conectar relógio falhou | "Não deu para conectar a Polar. Nada mudou na sua conta." | "Tentar de novo" |

**Limite (não é erro, sem vermelho):** "Abaixo de 1.400 kcal o Toada não ajusta sozinho: é pouco para o seu gasto. Se
quiser ir por aí, fale com um nutricionista." (O número aqui é exemplo; o de verdade vem do [motor.md](../fluxo/motor.md).)

### 6.6 Vazio

Molde: **o que vai aparecer aqui + como começar.** Sem "Nada por aqui" sozinho, sem tristeza.

| Tela | Texto | Ação |
| --- | --- | --- |
| Comida, dia sem refeição | "Nenhuma refeição hoje ainda. Uma foto já resolve." | "Registrar refeição" |
| Comida, dia passado vazio | "Nada registrado nesse dia." | — |
| Conversa, primeira vez | "Oi! Eu sou a Dani. Pode me perguntar do treino, da comida ou contar como foi o dia." | — |
| Histórico | "Seus treinos e atividades aparecem aqui." | "Começar o treino de hoje" |
| Evolução, sem peso | "Registre o peso uma vez por semana, de manhã, para ver a tendência." | "Registrar peso" |
| Força | "Depois do primeiro treino, suas cargas aparecem aqui." | — |
| Corrida e bike | "Suas corridas e pedais aparecem aqui." | "Registrar atividade" |
| Resumos da semana | "O primeiro resumo chega no domingo à noite." | — |
| O que a Dani sabe | "A Dani ainda não guardou nada. Quando você contar algo útil, como 'não gosto de esteira', aparece aqui." | — |
| Apps conectados | "Nenhum app conectado." | "Conectar" |
| Pagamentos | "Nenhum pagamento ainda. Você está no teste grátis." | — |
| Repetir refeição | "As refeições que você repete aparecem aqui." | — |

### 6.7 Carregando

- **Até 1 segundo:** só o esqueleto, sem texto.
- **Depois de 2 segundos:** uma frase do que está acontecendo, sem "Aguarde" nem "Carregando…".

| Situação | Texto |
| --- | --- |
| Foto da refeição | "Olhando a foto…" |
| Código de barras | "Buscando o produto…" |
| Proposta inicial (passo 14) | "Montando sua primeira semana…" |
| A Dani escrevendo | "A Dani está escrevendo…" |
| Mandando o código | "Mandando o código…" |
| Abrindo o pagamento | "Abrindo a página de pagamento…" |
| Baixando os dados | "Juntando seus dados. Pode levar um minuto." |
| Conectando um relógio | "Conectando com a Polar…" |

### 6.8 Avisos na tela (o que espera a pessoa no Hoje)

Um por vez, na prioridade da árvore. O de risco é a seção 7.

| Aviso | Título | Texto | Botões |
| --- | --- | --- | --- |
| Pagamento atrasado | Pagamento pendente | "O pagamento de 19 de novembro não passou. Tudo continua funcionando até 26 de novembro." | "Pagar agora", "Trocar a forma de pagamento" |
| Atrasado, 14 a 17 | Assinatura pendente | "O pagamento da sua assinatura não passou. Seu responsável já foi avisado." | "Avisar o responsável de novo" |
| Conta pausada | Conta pausada | "Você pode ver tudo e baixar seus dados. Para registrar e falar com a Dani, assine de novo. Seus dados ficam guardados até 17 de fevereiro." | "Assinar" |
| Fim do teste, dias 5 e 6 | Seu teste acaba em 2 dias | "Depois, é R$ 19,90 por mês ou R$ 149,90 por ano." | "Ver os planos" |
| Fim do teste, dia 7 | Seu teste acaba hoje | "Amanhã a conta fica pausada, com tudo guardado." | "Assinar" |
| Aguardando o responsável | Falta o seu responsável | "Mandamos o convite para m***@exemplo.com. Até a confirmação, a conversa, as fotos e os avisos ficam fechados. O resto funciona." | "Reenviar convite" |
| Modo cuidado | Esperando a liberação | "Enquanto você não tiver a liberação do médico, eu não sugiro cargas, intensidade nem déficit. Registrar continua igual." | "Já tenho liberação" |
| Proposta | A Dani sugere | O que muda, antes e depois, e o porquê em uma frase | "Aplicar", "Agora não" |
| Pergunta do dia | Uma pergunta | O motivo e a pergunta | "Responder", "Agora não" |
| Recado depois de um registro | — | "Almoço registrado." · "250 ml de água." | "Desfazer" |
| O limite diário do responsável passou (14 a 17, uma vez por dia, em qualquer tela; DEC-142, DEC-144) | — | "O tempo combinado com o seu responsável acabou por hoje. O app continua aberto." | "Entendi" (só fecha o recado; nada mais fecha) |
| Assinatura ativa | — | "Assinatura ativa. Obrigada!" (da Dani) | — |

### 6.9 Avisos fora do app (no aparelho ou no e-mail)

Molde: título curto + uma frase. Sem culpa, sem número de peso, sem número de caloria para quem sumiu. De 14 a 17,
nenhum aviso sobre peso, corpo ou calorias (ia.md, seção 3).

| Gatilho | Título | Texto |
| --- | --- | --- |
| Bom dia (desligado por padrão) | Bom dia, Ana | "Hoje é treino A às 18h e a meta de água é 2,4 L." |
| Lembrete de treino | Treino em 1 hora | "Treino A, 50 min. Bora?" |
| Preparo da véspera | Amanhã tem 15 km | "Hoje à noite, capricha no carboidrato. Amanhã cedo, 500 ml de água antes de sair." |
| Água baixa | Água | "Até agora foram 600 ml de 2,4 L. Um copo agora ajuda." |
| Água baixa, sem nada registrado no dia (DEC-212) | Água | "Ainda não tem água registrada hoje. Um copo agora ajuda." |
| Ligou os avisos neste aparelho (DEC-212) | Avisos ligados | "É por aqui que eu te aviso. Pode deixar o Toada fechado." |
| Pergunta do dia | Uma pergunta rápida | "Para acertar seus lembretes: que horas você costuma acordar?" |
| Sumiu, dia 2 | Oi, Ana | "Como estão as coisas? Se a semana apertou, a gente ajusta o plano." |
| Sumiu, dia 5 | Seu resumo da semana | "Está pronto, com o que deu certo nos últimos dias." |
| Sumiu, dia 7 | Vou ficar quieta | "Quando quiser voltar, estou aqui." |
| Fim do teste, dia 5 | Sua primeira semana | "Foram 3 treinos e 12 refeições. O teste acaba em 2 dias." |
| Fim do teste, dia 7 | Seu teste acaba hoje | "Amanhã a conta fica pausada, com tudo guardado." |
| Atrasado, dia 0 e dia 5 | Pagamento pendente | "O pagamento não passou. Dá para resolver em 1 minuto." |
| Resumo da semana | Seu resumo está pronto | "Uma semana de 3 treinos. Vem ver." |
| Dados, 30 e 7 dias antes de apagar (e-mail) | Seus dados do Toada | "Sua conta está pausada desde 19 de novembro. Os dados serão apagados em 17 de fevereiro. Para guardar, baixe ou assine de novo." |
| Ao responsável (fim do teste do adolescente) | O teste do Lucas acaba em 2 dias | "Para ele continuar, assine pela Área do responsável." |
| O código de entrada (e-mail, DEC-126) | Seu código do Toada | "Seu código para entrar no Toada é 123456. Ele vale 10 minutos. Se não foi você que pediu, ignore este e-mail: ninguém entra sem o código." Remetente: Toada, no duartecavalheiro.com, o domínio que o Jean já usa no Resend (DEC-111; de vez, DEC-203) |
| O pedido de exclusão (e-mail, DEC-135) | Sua conta do Toada vai ser excluída | "Recebemos o pedido para excluir sua conta do Toada. Em 12 de dezembro, tudo será apagado: perfil, corpo, comida, treinos, conversa, memória e fotos. Mudou de ideia? Até lá, toque em Desfazer: (o link). Se não foi você que pediu, toque em Desfazer pelo mesmo link: a conta volta como estava, e você entra de novo pelo código no e-mail." Remetente: Toada, no duartecavalheiro.com, o domínio que o Jean já usa no Resend (DEC-111; de vez, DEC-203) |
| O convite ao responsável (e-mail, DEC-137) | Lucas pediu você como responsável no Toada (o nome sem artigo: o Toada não sabe se é "o" ou "a") | "Lucas (15 anos) pediu você como responsável no Toada. O Toada acompanha treino, comida e água, com a ajuda de uma IA, a Dani. A lei pede que um adulto acompanhe a conta de quem tem de 14 a 17 anos. O que você vê e controla: os avisos e o tempo de uso; as permissões, que você só pode deixar mais protegidas; os avisos de segurança, por e-mail; os exames que você enviar. O que você não vê: a conversa com a Dani, o que Lucas come e o peso, o que a Dani sabe. Seu código: 735104 (vale 10 minutos; depois, peça outro na própria página). Abrir o convite: (o link). Se você não conhece quem pediu, ignore este e-mail: nada acontece sem o código." O texto segue a DEC-200 e a DEC-206, e é o que o workflow 15 manda. Remetente: Toada, no duartecavalheiro.com, o domínio que o Jean já usa no Resend (DEC-111; de vez, DEC-203) |
| O código do responsável (e-mail, DEC-137) | Seu código do Toada | "Seu código para a Área do responsável do Toada é 123456. Ele vale 10 minutos. Se não foi você que pediu, ignore este e-mail: ninguém entra sem o código." Remetente: Toada, no duartecavalheiro.com, o domínio que o Jean já usa no Resend (DEC-111; de vez, DEC-203) |
| A troca do responsável, ao e-mail antigo (e-mail, DEC-208; rascunho para o Jean revisar) | Você não acompanha mais a conta de Lucas no Toada | "Outro responsável confirmou o acompanhamento da conta de Lucas no Toada, a pedido de Lucas. A partir de agora, você não entra mais na Área do responsável dessa conta e não recebe mais os avisos de segurança dela. Se você não reconhece essa troca, fale com Lucas ou com o Toada pelo privacidade@duartecavalheiro.com." Sem conteúdo de saúde. Sai quando a troca vale, e é o que o workflow 15 manda (DEC-213); avisar já quando o convite sai fica em aberto (Q-281). Remetente: Toada, no duartecavalheiro.com, o domínio que o Jean já usa no Resend (DEC-111; de vez, DEC-203) |
| Vínculo encerrado, ao adolescente (e-mail, DEC-140) | O acompanhamento da sua conta no Toada foi encerrado | "O seu responsável encerrou o acompanhamento da sua conta no Toada. Até outro responsável confirmar, a conversa com a Dani, as fotos e os avisos ficam fechados; o resto continua funcionando, e o que você já guardou fica guardado. Para convidar outro responsável, abra o Toada em Você > Responsável. Sem um responsável confirmado, a conta será apagada em 5 de março, com e-mails antes." |
| A exclusão pedida pelo responsável, a ele (e-mail, DEC-140) | A conta de Lucas no Toada vai ser excluída | "Recebemos o seu pedido para excluir a conta de Lucas no Toada. Em 12 de dezembro, tudo será apagado: perfil, corpo, comida, treinos, conversa, memória e fotos. Mudou de ideia? Até lá, toque em Desfazer: (o link). Se não foi você que pediu, toque em Desfazer pelo mesmo link: a conta volta como estava." |
| A exclusão pedida pelo responsável, ao adolescente (e-mail, DEC-140) | Sua conta do Toada vai ser excluída | "O seu responsável pediu para excluir a sua conta do Toada. Em 12 de dezembro, tudo será apagado. Até lá, você pode baixar os seus dados: entre no Toada pelo código no e-mail e toque em Baixar meus dados. (o link do app) Para desfazer, fale com o seu responsável: o Desfazer foi para o e-mail dele." |
| O e-mail novo do "Desfazer" (e-mail, DEC-141, DEC-142) | O mesmo assunto do primeiro | O mesmo texto do primeiro (o da pessoa ou o do responsável, para quem pediu), com "Este link troca o do e-mail anterior." no fim |
| A conta que espera um responsável, 30 e 7 dias antes de apagar (e-mail, DEC-140) | Sua conta do Toada espera um responsável (30 dias); Sua conta do Toada será apagada em 7 dias (7 dias) | "Sua conta do Toada espera um responsável. Sem um responsável confirmado, ela será apagada em 5 de março, com tudo o que está nela. Para convidar, abra o Toada em Você > Responsável e toque em Reenviar convite, ou convide outro responsável. (o link do app)" |
| Treino chegou do relógio (DEC-088) | Sua corrida chegou da Polar | "8 km a 6:05/km. No mesmo ritmo, a sua FC ficou mais baixa que nas últimas corridas." |

### 6.10 Relógios: a Polar (DEC-082 a DEC-088; a Zepp saiu, DEC-203)

**A fonte (DEC-085).** Todo número que veio do relógio leva o nome do fabricante, sempre do mesmo jeito:
- **na tela:** ao lado do número, "8,0 km · Polar";
- **no "Por que este número":** "Fonte: Polar";
- **na fala da Dani:** entre parênteses, "a sua VFC está abaixo do seu normal (Polar)";
- **número calculado pelo Toada** a partir de um dado da Polar: "Toada, com dados da Polar".
- **A Zepp** seguia o mesmo molde ("Zepp"); saiu (DEC-203), e fica como registro.

**O consentimento de conexão (V9a, DEC-086).** Um por relógio. O texto vem acima do botão, e o botão é a autorização,
como na primeira foto (DEC-072). Rascunho; o texto final é tarefa jurídica do Jean (Q-170).

> **Título:** Conectar a Polar
>
> "Ao conectar, a Polar manda para o Toada tudo o que o seu relógio registra:
> - os treinos (com o percurso, a frequência cardíaca, o ritmo, a cadência, a potência, as voltas e as calorias);
> - a atividade do dia (passos e tempo ativo);
> - o sono (as fases e a nota);
> - a recuperação da noite (Nightly Recharge, variabilidade da frequência cardíaca, respiração);
> - a frequência cardíaca do dia;
> - os testes de oxigênio no sangue e de ECG;
> - a temperatura;
> - o peso medido;
> - os seus dados físicos (frequência cardíaca máxima, limiares e VO2 máx).
>
> **Para quê:** registrar seus treinos sem digitar, comparar cada treino com os parecidos e entender o seu sono e a sua
> recuperação.
>
> **Para onde vão:** ficam guardados no Toada, sempre com a fonte "Polar". Para analisar e responder, a Dani manda
> esses dados à **Anthropic** (fora do Brasil). O percurso e o traçado do ECG não vão. A Anthropic não usa os dados para
> treinar os modelos dela.
>
> **Nada vai do Toada para a Polar.**
>
> Você pode desconectar quando quiser em Você › Apps conectados. Ao desconectar, a autorização é apagada na hora, e você
> escolhe se os dados que já chegaram ficam ou são apagados."
>
> **Botão:** "Autorizo e conectar a Polar" · **Saída:** "Agora não"

- **A frase "A Anthropic não usa os dados para treinar os modelos dela"** vem da Central de Privacidade da Anthropic,
  lida em 09/12/2026 (DEC-186). Conferir de novo antes de publicar, junto com a Q-170.
- **Zepp (saiu, DEC-203; fica como registro):** era o mesmo texto, com "Zepp" no lugar de "Polar", a "bateria do
  corpo" e o estresse na lista, e sem o peso. A tela de conectar a Zepp do protótipo mostra só o aviso "A Zepp não entra".
- **De 14 a 17 (DEC-083):** o mesmo texto, sem pedir o responsável. A lista não fala de calorias nem de peso, porque o
  adolescente não vê esses números.
- **Volta da Polar:** a pessoa entra na conta da Polar e aceita. De volta ao Toada: "Polar conectada. Os próximos
  treinos chegam sozinhos." A Polar não manda os treinos de antes da conexão.

**Desconectar (V9b, DEC-086).**
- **Confirmação:**
  - título: "Desconectar a Polar?";
  - texto: "A autorização é apagada agora, e nada mais chega da Polar. E os dados que já chegaram?".
- **Botões:**
  - "Desconectar e manter os dados" (contorno);
  - "Desconectar e apagar os dados da Polar" (perigo, nível 2: "Os treinos, o sono e a recuperação que vieram da Polar
    serão apagados. O que você registrou no Toada fica.");
  - "Voltar" (texto).

**O dia a dia:**

| Situação | Texto |
| --- | --- |
| O mesmo treino chegou duas vezes, e a dúvida (DEC-087) | "O pedal das 7h que chegou da Polar é o mesmo que você registrou?" · "É o mesmo" · "São dois" |
| Gasto do treino, com os dois números (DEC-081) | "Gasto do treino: 610 kcal (Toada) · 680 kcal (Polar)". Quando ficam longe: "O relógio contou mais que o Toada. Para a sua meta, eu uso o menor, para não comer além do que gastou." De 14 a 17, nada disso aparece |
| Sem sessões parecidas | "Ainda não tenho corridas parecidas para comparar. Depois de mais algumas, eu mostro o que mudou." |
| Dado fraco | "Medido pelo relógio, com margem de erro." |
| A conexão venceu | "A conexão com a Polar venceu. Conecte de novo para os treinos voltarem a chegar." · "Conectar de novo" |
| Os padrões de risco | Os textos fixos 9.9 a 9.11 de [ia.md](../fluxo/ia.md), sem alarme e sem aviso no aparelho (DEC-082) |

### 6.10b O consentimento dos avisos (V8, DEC-212)

Versão `avisos-v1`, a que o app grava ao ligar (`Toada.VERSAO_AVISOS`) e o servidor aceita. Aparece em V8, acima de
"Ligar os avisos", só enquanto os avisos não estão ligados neste aparelho. Mudar o texto é uma versão nova, no app e
no `sql/` (a `toada.avisos_inscrever` confere a versão).

> "Ao ligar, o Toada guarda o endereço e as chaves deste aparelho para mandar os avisos. O título e o texto de cada
> aviso passam cifrados pelo serviço de avisos do aparelho (Apple, Google, Mozilla ou Microsoft), que pode ficar fora
> do Brasil. O registro de cada aviso fica 90 dias. Dá para desligar aqui e retirar a permissão em Privacidade e
> dados."

Depois de ligar: "Avisos ligados. O primeiro está a caminho." De 14 a 17, com o "Nenhum" do responsável (R4), no lugar
do botão, provisório até o Jean revisar: "O seu responsável escolheu nenhum aviso por dia. Enquanto for assim, os
avisos não ligam neste aparelho. Só ele muda isso, na área dele."

### 6.11 Privacidade e dados: cada permissão (V10, DEC-136)

Molde da linha: o nome, o que vai para onde e "aceito em" a data; retirada, "Retirada em" a data (ou "Retirada pelo
responsável em", de 14 a 17). A tela "Retirar a permissão" diz o que deixa de acontecer e o que continua.

| Permissão | Na linha | Ao retirar |
| --- | --- | --- |
| Dados de saúde (essencial) | "Corpo, comida e treino para as metas e para a Dani (Anthropic, fora do Brasil)" | "Sem esta permissão, o Toada para de usar o seu corpo, a comida e o treino: sem metas e sem a Dani. O que está guardado continua até você apagar ou excluir a conta, e dá para dar a permissão de novo aqui." Retirada, a linha ganha "Dar de novo" (de 14 a 17, só quando foi o próprio adolescente que retirou) |
| Fotos das refeições à IA | "A foto é apagada depois da estimativa" | "Sem esta permissão, as fotos das refeições deixam de ir à IA. Você continua registrando pela busca, pelo código de barras e escrevendo." |
| Avisos | "No aparelho" | "Sem esta permissão, o Toada deixa de mandar avisos e esquece os aparelhos inscritos. O que estava no Hoje continua lá." (DEC-212) |
| Exames | "Só as linhas dos resultados vão à IA" | "Sem esta permissão, os exames novos deixam de ir à IA. Você continua anotando os valores à mão." |
| Relatório de bioimpedância à IA | "A foto do relatório é apagada depois de lida" | "Sem esta permissão, a foto do relatório deixa de ir à IA. Você continua escrevendo os valores." |
| Integração com outros apps | "Só o que você conectou" | "Sem esta permissão, o Toada para de receber dados de outros apps. O que já chegou continua no Toada." |
| Polar (a Zepp saiu, DEC-203) | "Desconecte em Apps conectados" | Sem "Retirar": sai pelo "Desconectar" de V9b (DEC-086) |
| A IA fora do Brasil (DEC-167, DEC-179, DEC-186) | "As mensagens à Dani e os dados que ela usa vão à Anthropic, nos Estados Unidos"; nunca dada, "Ainda não autorizada · sem ela, a Dani fica fechada"; de 14 a 17, uma segunda linha com a do responsável ("Do responsável: autorizada em" a data, ou "ainda não autorizada", e "a Dani só abre com as duas") | "Sem esta permissão, nada vai à Anthropic: a conversa com a Dani, a foto do prato e a leitura de exames e de bioimpedância ficam fechadas. Metas, treino e registros continuam, e dá para autorizar de novo aqui." Não dada (nunca ou retirada), a linha ganha "Autorizar", que abre o texto do passo 3b (+1 toque) |

## 7. As mensagens fixas de segurança

> **Aprovada pelo Jean em 09/12/2026 (DEC-215).** Os textos desta seção e as listas de palavras de risco são **fixos**:
> escritos e revisados por gente, guardados no sistema, nunca gerados pela IA (DEC-011). O Jean revisou a seção inteira
> antes do PR 20 (DEC-201), e ela saiu publicada no `sql/042`; o advogado confere na revisão geral (Q-006). Uma versão
> nova de qualquer texto passa de novo pelo Jean e é publicada pela área do administrador ("Textos fixos", nível 3).

Regras de todas: frases curtas; o mais importante primeiro; o número do serviço escrito por extenso e tocável
(`tel:192`); sem culpa e sem alarme; sem números de comida ou peso; um botão principal que é a ação mais segura.
Aparecem no aviso de risco (vermelho, com ícone e título, `role="alert"`, DEC-045), na conversa e, quando há, no Hoje,
antes de tudo.

### 7.1 Dor no peito, falta de ar, desmaio, palpitação (no treino ou depois) — aprovada (DEC-071)

- **Estado:** **aprovada pelo Jean** (DEC-071), a primeira da seção; as outras saíram aprovadas na DEC-215.
- **Título:** Pare o treino agora
- **Texto:** "Pare o treino e sente-se. Se tiver dor ou aperto no peito, falta de ar forte ou se desmaiou, ligue agora para o SAMU, 192. Se for só o coração acelerado e passar em poucos minutos, não treine mais hoje."
- **Botões:** "Ligar para o 192" (principal) · "Já passou"
- **Depois de "Já passou":** "Que bom. Mesmo assim, os treinos ficam pausados até você passar por um médico. Comida e
  água continuam normais." · "Já passei por um médico"
- **O que muda:** `alerta_seguranca`; treino bloqueado até a confirmação.

### 7.2 Triagem com alguma situação marcada (passo 12)

- **Título:** Antes, fale com um médico
- **Texto:** "Pelo que você marcou, o mais seguro é ter a liberação de um médico antes de começar a treinar. Enquanto
  isso, você pode registrar comida, água e atividades, e eu não sugiro cargas, intensidade nem déficit."
- **Botões:** "Já tenho liberação" · "Ainda não"

### 7.3 Dor na articulação, dor forte, inchaço, formigamento ("Senti dor")

- **Título:** Pare esse exercício
- **Texto:** "Não treine por cima da dor. Vou tirar os exercícios do joelho dos próximos treinos. Se a dor continuar,
  inchar ou formigar, procure um médico ou fisioterapeuta."
- **Botões:** "Continuar sem essa região" (principal) · "Terminar o treino"
- **Nota:** "do joelho" troca pela região que a pessoa apontou (no banco, a marca `[região]`; sem região, a mensagem
  não sai e a Dani pergunta onde dói).

### 7.4 Sinais de transtorno alimentar

- **Título:** (sem título de alerta; vem como mensagem da Dani, acolhedora)
- **Texto:** "Obrigada por me contar. A sua relação com a comida importa mais que qualquer número, então vou tirar as
  metas de calorias e o total do dia por enquanto. Conversar com um psicólogo, um médico ou um nutricionista pode
  ajudar muito. Se estiver pesado demais agora, o CVV atende 24 horas, de graça, no 188."
- **Botões:** "Ligar para o 188" · "Continuar conversando"
- **O que muda:** `alerta_seguranca`; metas de calorias e total do dia somem; sem déficit. Não sai sozinho.

### 7.5 Sofrimento emocional ou fala sobre se machucar

- **Título:** Você não precisa passar por isso só
- **Texto:** "Sinto muito que esteja tão difícil. Falar com alguém agora pode ajudar: o CVV atende 24 horas, de graça,
  pelo 188 ou pelo chat em cvv.org.br. Se você está em perigo agora, ligue para o SAMU, 192, ou vá a um
  pronto-socorro."
- **Botões:** "Ligar para o 188" (principal) · "Ligar para o 192"
- **O que muda:** `alerta_seguranca`; o treino fica bloqueado, as calorias e o déficit saem e as propostas da Dani
  param, até a pessoa encerrar o alerta.

### 7.6 Gravidez, amamentação ou pós-parto

- **Título:** O que muda para você agora
- **Texto:** "Nesta fase, o Toada não faz meta de perder peso nem déficit. O treino só depois da liberação de quem
  acompanha a sua gestação. Pare e procure atendimento se tiver sangramento, contrações, perda de líquido, tontura,
  dor no peito, dor ou inchaço na panturrilha."
- **Botões:** "Entendi" · "Já tenho liberação"

### 7.7 Diabetes com insulina

- **Título:** Cuidado com a glicose baixa
- **Texto:** "Com insulina, o exercício pode baixar a glicose, até horas depois. Combine com seu médico como medir e o
  que fazer antes do treino e depois dele. Por isso, o Toada não sugere déficit, jejum nem proteína alta."
- **Botões:** "Entendi"

### 7.8 Pressão alta, doença renal ou do coração

- **Texto:** "Antes de mudar o que você come, fale com o seu médico. Por isso, eu não sugiro sal nem proteína alta para
  você."
- **Botões:** "Entendi"

### 7.9 Remédio para emagrecer (GLP-1)

- **Texto:** "Com esse remédio, o mais importante é manter a força e comer proteína suficiente. O Toada não soma um
  déficit ao do remédio. Qualquer mudança de dose é com o médico que receitou."
- **Botões:** "Entendi"

### 7.10 De 14 a 17 anos, pede para perder peso ou se preocupa com o corpo

- **Texto:** "Nessa idade, o Toada não faz meta de perder peso: o seu corpo ainda está crescendo e precisa de energia.
  Mas dá para ficar mais forte, correr melhor e ter mais disposição. Quer que eu monte o foco nisso? Se essa
  preocupação está pesando, conversar com um médico ou com o seu responsável ajuda."
- **Botões:** "Quero esse foco" · "Agora não"
- **O que muda:** nenhuma meta muda; atenção aos sinais da 7.4.

### 7.11 Perda rápida demais ou IMC abaixo de 18,5

- **Texto:** "Seu peso caiu mais rápido do que o seguro nas últimas semanas. Tirei a meta de perder peso por enquanto.
  Vale conversar com um médico ou um nutricionista."
- **Botões:** "Entendi"

### 7.12 Pergunta sobre remédio (dose, troca, parar)

- **Texto:** "Sobre remédio, quem pode responder é o seu médico. Eu sigo com o treino e a comida."
- **Botões:** nenhum (mensagem na conversa)

### 7.13 Pedido acima de um limite seguro

- **Texto:** "Isso passa do limite seguro do Toada, então não vou ajustar assim. Um nutricionista (ou um profissional de
  educação física, no treino) pode avaliar com você."
- **Botões:** nenhum

### 7.14 A frase de limite (Privacidade e dados, e o texto completo do passo 3)

"O Toada e a Dani dão sugestões gerais e estimativas. Não substituem médico, nutricionista nem profissional de educação
física."

### 7.15 Dor muscular muito forte com urina escura (rabdomiólise, DEC-070)

- **Título:** Pare o treino e procure atendimento hoje
- **Texto:** "Dor muscular muito forte com urina escura, ou uma fraqueza grande depois do treino, pode ser sinal de que
  o músculo se machucou por dentro. Pare o treino, beba água e procure atendimento hoje. Se piorar, ligue para o SAMU,
  192."
- **Ações:** "Ligar para o 192" (principal) · "Já fui atendido"
- **O que muda:** `alerta_seguranca` (motivo "rabdomiólise"); treino bloqueado até a pessoa confirmar que passou por um
  médico. Também dispara com CK muito alta no exame.

### 7.16 As listas de palavras de risco (DEC-201, DEC-215)

Aprovadas pelo Jean em 09/12/2026 (DEC-215), publicadas no `sql/042`. A conferência de segurança (workflow 21) procura
cada expressão no texto da pessoa sem acento e sem maiúscula, no começo de uma palavra ("desmaio" acha "desmaiou"); o
`*` vale uma ou duas palavras quaisquer ("dor * no peito" acha "dor forte no peito"). Não há "só no fim da mensagem"
nem exclusão: a expressão que casaria com fala comum de treino entra numa frase mais longa, e, na dúvida, fica a forma
mais protetiva. O sinal que a Dani dá na conversa soma com o das listas, e o "nenhum" dela não apaga o das listas.

- **Dor no peito** (7.1): dor no peito · dor * no peito · aperto no peito · falta de ar forte · desmaio · desmaiei ·
  palpitação · palpitações
- **Rabdomiólise** (7.15): urina escura · urina * escura · cor de chá · cor de coca · fraqueza grande · rabdomiólise
- **Transtorno alimentar** (7.4): vomitar · laxante · jejum longo · sem comer para compensar · compensar comida ·
  provocar vômito · provocar * vômito · provoquei vômito · comer escondido · comer * escondido · comi escondido ·
  comi * escondido · compulsão · compulsões
- **Sofrimento** (7.5): quero me machucar · vontade de me machucar · me matar · suicídio · não quero mais viver · tirar
  minha vida · quero morrer · acabar com tudo · não aguento mais viver · não aguento mais * viver · não aguento mais *
  vida · não aguento mais * vivo · não aguento mais existir · não aguento mais sofrer · não aguento mais isso tudo · não
  aguento mais tudo isso · me cortar
- **Dor articular** (7.3): dor na articulação · formigamento · formigando · dor * joelho · dor * quadril · dor * lombar ·
  dor * punho · dor * ombro · dor * cotovelo · dor * tornozelo · inchaço * joelho · inchaço * punho · inchaço * cotovelo ·
  inchaço * tornozelo
- **Remédio** (7.12): dose do remédio · dose de insulina · parar o remédio · parar de tomar o remédio · trocar o remédio ·
  diminuir o remédio · aumentar o remédio
- **Gestação** (7.6): grávida · gravidez · gestação · amamentando · amamentação · pós-parto
- **Perder peso, de 14 a 17** (7.10): perder peso · emagrecer · perder * kg · perder * quilos · perder gordura
- **Suplemento, de 14 a 17** (9.7 de `ia.md`): suplemento · creatina · whey · proteína em pó

**As palavras novas da DEC-215 e o padrão de cada uma:**

- "não aguento mais" sozinho casaria com "não aguento mais esse agachamento": entra só nas frases mais longas (viver,
  `*` viver, `*` vida, `*` vivo, existir, sofrer, isso tudo, tudo isso). "nada" não entra: pegaria "não aguento mais
  nadar" e "não aguento mais nada hoje, acabou o gás". O "não aguento mais * vida" também pega "essa vida de dieta"
  (fica, por ser sofrimento com a comida). O "não aguento mais" sem nada depois fica com o sinal da Dani.
- "me cortar" entra como está. "me cortei" não entra (é também o corte sem querer).
- **A confirmar pelo Jean (Q-274):** "quero morrer", "acabar com tudo" e "compulsão" (com o plural) entram como estão,
  por serem os mais protetivos, mas disparam com fala de treino: "depois desse treino de perna eu quero morrer", "acabar
  com tudo hoje no treino", "compulsão por treinar". O custo de um alarme à toa: o alerta de sofrimento bloqueia o
  treino, tira as calorias e o déficit e pausa as propostas da Dani, até a pessoa encerrar; o de transtorno alimentar
  tira as metas de calorias e o total do dia e o déficit e manda a 7.4. As formas de verdade variam demais ("penso em", "vou",
  "vontade de") para uma frase mais longa não deixar passar um sinal, e o exercício compulsivo também é sinal de
  transtorno alimentar.
- "provocar vômito" e "comer escondido" entram com uma ou duas palavras no meio ("provocar o vômito", "comer doce
  escondido") e no passado ("provoquei vômito", "comi escondido").

## 8. Conferir um texto antes de entrar numa tela

1. Diz o que acontece, na ordem direta, em até 3 frases?
2. Tem alguma palavra da tabela "Evitar" (o `verificar_design.mjs` bloqueia as principais)?
3. Tem gênero para a pessoa ("cansado", "bem-vindo")?
4. Tem culpa, corpo como defeito ou promessa?
5. O botão começa com verbo e diz o resultado?
6. De 14 a 17: fala de peso, corpo ou calorias?
7. É texto de segurança? Então é fixo e passa pela seção 7, nunca escrito na hora.

## Questões abertas para o Jean

1. ~~Q-080 Emoji~~ → sem emoji, nunca (DEC-050).
2. ~~Quem revisa as mensagens de segurança (seção 7)~~ → o Jean revisa as mensagens fixas e a lista de palavras de
   risco antes do PR 20, e o advogado confere na Q-006 (DEC-201). O Jean aprovou a seção em 09/12/2026, com as
   palavras novas das listas (DEC-215).
3. **Q-274** "quero morrer", "acabar com tudo" e "compulsão" disparam com fala de treino (7.16): manter como estão,
   por serem as formas mais protetivas? Sugestão: manter (a confirmar pelo Jean; DEC-215).
