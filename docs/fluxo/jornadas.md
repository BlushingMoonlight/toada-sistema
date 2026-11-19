# Jornadas

Escrito em 19/11/2026. Sem visual (ver [LEIA-ME.md](LEIA-ME.md)). As telas são as de [arvore.md](arvore.md) (H, C2,
T3...), os dados são os de [dados.md](dados.md) e o personal segue [ia.md](ia.md).

Em cada jornada: a situação, os passos (quem faz o quê e onde), **a conta dos toques** e o que pode dar errado. Conta-se
como em [LEIA-ME.md](LEIA-ME.md): cada toque, incluindo o de confirmar; escrever um texto conta 1; tirar a foto conta 1.

Os exemplos usam uma pessoa inventada, a Ana: 32 anos, quer perder gordura, faz musculação 3 vezes por semana e corre
aos sábados.

## 1. O primeiro dia

**Situação:** a Ana abre o link do Boora pela primeira vez, no iPhone.

| # | Onde | O que acontece | Toques |
| --- | --- | --- | --- |
| 1 | Entrada | O começo inteiro ([entrada.md](entrada.md)): idade, consentimento, nome, objetivo, modalidades, experiência, dias, corpo, rotina, triagem, proposta, e-mail e código | 22 |
| 2 | Hoje (H) | A mensagem do personal: "Hoje é dia de treino A. Antes dele, quero saber onde você treina." | 0 |
| 3 | Hoje (H) | A pergunta antes do uso: onde treina (academia completa), quanto tempo (1 hora), alguma dor agora (não) | 3 |
| 4 | Hoje (H) | O personal ajusta o treino A e mostra: "Pronto. Quando for treinar, é só tocar em Começar." | 0 |
| 5 | Hoje (H) | Na hora do almoço, a Ana registra a primeira refeição por foto (jornada 2). Por ser a primeira, antes da câmera vem o consentimento das fotos ([entrada.md](entrada.md), "Antes do uso") | 4 (3 da foto + 1 do consentimento) |
| 6 | Hoje (H) | Depois do primeiro registro, o personal explica como pôr o Boora na Tela de Início, com os passos do iPhone | 3 (fora do app: compartilhar, "Adicionar à Tela de Início", "Adicionar") |
| 7 | Hoje (H), já aberto pela Tela de Início | "Posso te lembrar do treino amanhã às 18h?" → "Sim" (é o consentimento dos avisos) → a permissão do iPhone → "Permitir" | 2 |
| 8 | Treino | O primeiro treino (jornada 5) | ver jornada 5 |

**Total até ter o app instalado e os avisos ligados:** 22 + 3 + 4 + 3 + 2 = **34 toques**, espalhados pelo dia. Nada
disso é pedido de uma vez. Antes do passo 6 há uma coisa de cada vez na tela.

**O que pode dar errado:**
- **O código não chega no e-mail**: reenviar (depois de 30 segundos) ou corrigir o e-mail. As respostas continuam no aparelho.
- **Ela pula o passo 6**: o personal volta ao assunto uma vez, no dia seguinte, e não insiste mais. Os avisos ficam por
  e-mail se ela quiser (ver a questão 3).
- **A triagem pede cuidado**: o Início abre no modo cuidado ([entrada.md](entrada.md)).

## 2. Registrar uma refeição por foto

**Situação:** a Ana vai almoçar: arroz, feijão, frango grelhado e salada.

| # | Onde | O que acontece | Toques |
| --- | --- | --- | --- |
| 1 | Hoje (H) | "Registrar refeição" (é a ação principal na hora do almoço) | 1 |
| 2 | Registrar refeição (C2) | A câmera já está aberta; a refeição sugerida é "almoço" pela hora. Tira a foto | 1 |
| 3 | O que foi entendido (C3) | A IA mostra: arroz (4 colheres), feijão (1 concha), frango grelhado (1 filé médio), salada de alface e tomate; o total como "~650 kcal" (a faixa aparece ao tocar, DEC-019) e a confiança "baixa a média". Sem fritura nem molho, a pergunta do óleo não aparece (DEC-027) | 0 |
| 4 | C3 | Confere e toca "Salvar" | 1 |
| 5 | Hoje (H) | Volta ao Início com o total do dia atualizado e, se fizer sentido, uma frase do personal ("boa de proteína!") | 0 |

**Total: 3 toques** (1 para abrir, 1 da foto, 1 para salvar). Com a pergunta do óleo: **4**. Só na primeira foto:
+1 do consentimento das fotos. Se a IA errar um item:
+2 (abrir o item, mudar a quantidade).

**O que pode dar errado:**
- **Foto escura ou sem comida**: a IA diz o que não entendeu e oferece tirar de novo ou buscar pelo nome.
- **Comida que a IA não conhece** (um prato regional): a IA diz o nome mais provável e pergunta; a pessoa pode
  escrever o nome. O personal guarda para a próxima vez.
- **A IA demora**: a refeição fica salva como "estimando" e o total se atualiza quando a resposta chega; a pessoa não
  precisa esperar na tela.
- **Sem internet**: a foto fica na fila e é enviada quando a conexão voltar.

## 3. Registrar pelo código de barras

**Situação:** a Ana come uma barra de proteína no lanche.

| # | Onde | O que acontece | Toques |
| --- | --- | --- | --- |
| 1 | Hoje (H) | "Registrar refeição" | 1 |
| 2 | Registrar refeição (C2) | Troca para "Código de barras" | 1 |
| 3 | C2 | Aponta para o código; a leitura é sozinha | 0 |
| 4 | Produto do código (C4) | Nome, tabela por porção, porção sugerida (1 unidade). "Salvar" | 1 |

**Total: 3 toques.** Se mudar a porção: +1. Da segunda vez, o produto aparece em "repetir recente": 3 toques sem câmera.

**O que pode dar errado:**
- **Código não encontrado na base**: tirar foto da tabela nutricional (a IA lê os números, a pessoa confere) ou buscar
  pelo nome. O produto lido entra na base própria do Boora para a próxima vez (ver a questão 4).
- **A câmera não lê** (luz ruim, código amassado): digitar os números do código.
- **Permissão da câmera negada**: o app explica como liberar e oferece buscar pelo nome.

## 4. Dia de corrida, com água e sal

**Situação:** sábado, a Ana tem uma corrida de 10 km às 7h. Faz calor (32 °C previsto). Ontem ela comeu pouco sal, e
na triagem não marcou pressão alta, doença renal nem problema no coração.

| # | Quando | Onde | O que acontece | Toques |
| --- | --- | --- | --- | --- |
| 1 | Sexta, 20h | Aviso no iPhone | "Amanhã tem 10 km às 7h e vai fazer calor. Separei como se preparar." | 1 (abrir) |
| 2 | Sexta | Corrida de hoje (T5) | O preparo: o que comer no jantar e no café, a água antes, e a dica de sal, com o porquê (treino de mais de 1 hora, calor, pouco sal ontem). As quantidades seguem [ciencia.md](../pesquisa/ciencia.md) | 0 |
| 3 | Sábado, 6h | Hoje (H) | A meta de água do dia já subiu, com o motivo ("corrida + calor"). A mensagem do personal lembra a água antes de sair | 0 |
| 4 | Sábado, 6h | Hoje (H) | "+ água" duas vezes | 2 |
| 5 | Sábado, 8h30 | Hoje (H) | "Registrar como foi" (a ação principal depois do horário da corrida) | 1 |
| 6 | | Registrar atividade (T6) | Distância (10), tempo (62 min), esforço (7); "Salvar". Se veio do Strava ou de um Atalho, já está preenchido e só confirma | 4 (ou 1) |
| 7 | | Hoje (H) | O personal comenta a corrida, sugere repor água e comer, e a meta de calorias do dia sobe com metade do gasto estimado da corrida (DEC-029) | 0 |

**Total no sábado: 7 toques** (4 se a corrida foi importada). Sexta: 1.

**O que pode dar errado:**
- **A pessoa marcou pressão alta ou doença renal**: não há dica de sal, nunca. O personal fala só de água e indica
  conversar com o médico sobre sal no treino.
- **Não respondeu às perguntas de saúde** (`condicoes_saude` vazio): antes da primeira dica de sal, o personal pergunta
  ([entrada.md](entrada.md), "Antes do uso"). Sem resposta, não há dica.
- **Corrida curta e sem calor**: não há dica de sal. Água normal.
- **Excesso de água**: a meta tem um teto (ver [ciencia.md](../pesquisa/ciencia.md), hiponatremia). O personal não
  incentiva beber além dela.
- **Ela não registra a corrida**: no dia seguinte, o personal pergunta uma vez se a corrida aconteceu.

## 5. Treino de musculação

**Situação:** segunda, 18h, treino A (6 exercícios, 3 séries cada).

| # | Onde | O que acontece | Toques |
| --- | --- | --- | --- |
| 1 | Hoje (H) | "Começar o treino" (ação principal no horário de treinar) | 1 |
| 2 | Treino de hoje (T2) | A lista e "como você está?". Responde "bem" (opcional) e toca "Começar" | 1 a 2 |
| 3 | Treino em andamento (T3) | Exercício 1, série 1: 3 × 10 com 20 kg sugeridos, e o que fez da última vez. Faz a série e toca "Feita" | 1 por série |
| 4 | T3 | O descanso conta sozinho. Na série 3 do supino, só fez 8: muda as repetições antes de "Feita" | +1 |
| 5 | T3 | Troca a puxada, porque a máquina está ocupada, por um substituto | +2 |
| 6 | Fim do treino (T4) | Resumo, um recorde, "como foi?" (4) e "Salvar" | 2 |
| 7 | Hoje (H) | O personal comenta o treino e, se for o caso, anota uma `proposta` de carga para a próxima vez ("subir o agachamento para 25 kg?") | 0 |

**Total: 1 + 2 + 18 séries + 1 + 2 + 2 = 26 toques** para um treino de 18 séries, quase todos "Feita". O mínimo por
série é 1.

**O que pode dar errado:**
- **"Senti dor" no meio do treino**: o personal pergunta onde e como é a dor. Dor muscular comum: segue, com cuidado.
  Dor na articulação, dor aguda ou dor que piora: para o exercício, não sugere carga para aquela região, registra
  `lesoes_dores` e indica um profissional. Dor no peito, falta de ar desproporcional ou tontura: **para o treino e
  orienta procurar atendimento (SAMU 192)** ([ia.md](ia.md)).
- **Saiu do app no meio do treino**: ao voltar, o treino continua de onde parou.
- **Não terminou**: o que foi feito fica salvo; o personal não cobra.

## 6. O dia em que a pessoa esqueceu de abrir o app

**Situação:** a Ana não abriu o Boora na quarta nem na quinta.

| Quando | O que o personal faz | Canal |
| --- | --- | --- |
| Quarta, sem uso | Nada. Um dia sem abrir é normal | — |
| Quinta, 12h (2 dias sem uso, dentro do horário permitido) | Uma mensagem curta, sem culpa e sem números: "Oi, Ana! Como estão as coisas? Se a semana apertou, a gente ajusta o plano." | Aviso no aparelho (ou o `canal_aviso`) |
| Se ela responder ou abrir | O personal pergunta o que houve, num toque ("semana corrida", "não estou bem", "perdi o ritmo", "outra coisa"), e propõe um ajuste. Não pede para registrar o que passou | — |
| Domingo (5 dias sem uso, sem resposta) | Uma segunda mensagem, com outro motivo: o resumo da semana está pronto | Mesmo canal |
| 7 dias sem resposta | O personal para de mandar mensagens e avisa na última: "Vou ficar quieto. Quando quiser voltar, estou aqui." | Mesmo canal |
| Quando ela volta (qualquer dia) | O Início abre com uma frase de boas-vindas e o plano ajustado para recomeçar devagar, sem cobrar o que ficou para trás | — |

**Toques para a Ana: 1** (abrir o aviso) ou **2** (abrir e responder num toque).

**Regras** (detalhe em [ia.md](ia.md)): nunca à noite; no máximo o `limite_avisos` por dia; nada de "você perdeu X dias
seguidos"; sem números de peso ou caloria nas mensagens de quem sumiu.

**O que pode dar errado:**
- **Avisos não ligados**: só o e-mail, se ela permitiu; senão, nada (a mensagem fica esperando no Início).
- **Ela sumiu porque está mal** (doente, de luto, com sinais de transtorno alimentar na conversa): o personal muda o
  tom, não fala de metas e oferece ajuda (ver [ia.md](ia.md), "Quando indica um profissional").

## 7. Mudar de objetivo

**Situação:** depois de 3 meses perdendo gordura, a Ana quer ganhar massa.

Dois caminhos:

**Pela conversa (o mais natural):**

| # | Onde | O que acontece | Toques |
| --- | --- | --- | --- |
| 1 | Qualquer tela | "Falar com o personal" | 1 |
| 2 | Conversa (P) | Escreve: "quero começar a ganhar massa" | 1 |
| 3 | P | O personal faz uma ou duas perguntas (`ritmo_objetivo`, se quer manter a corrida) e mostra a `proposta`: o objetivo, as metas novas (o antes e o depois), o plano novo e o porquê | 1 a 2 |
| 4 | P | "Aplicar" | 1 |

**Total: 4 a 5 toques.**

**Pelo perfil:** Você (1) → Objetivos (2) → "Mudar objetivo" (3) → escolher (4) → ver o antes e o depois e "Aplicar"
(5). **Total: 5 toques.**

O que muda: `objetivo`, `meta_*`, `plano_*`, e uma linha nova em `historico_metas`. O histórico fica: a evolução
mostra a data da mudança.

**O que pode dar errado:** um objetivo que esbarra num limite seguro (perder peso com IMC já baixo, perder peso
na gravidez, perder peso de 14 a 17 anos) é recusado com explicação e indicação de profissional.

## 8. Ver a evolução da semana

**Situação:** domingo à noite, o resumo da semana fica pronto.

| # | Onde | O que acontece | Toques |
| --- | --- | --- | --- |
| 1 | Aviso (domingo, 19h) | "Seu resumo da semana está pronto." | 1 (abrir) |
| 2 | Evolução (E) | O resumo do personal: o que andou (3 treinos de 3, uma corrida de 10 km, proteína na meta em 5 dias), o que travou (água baixa em dois dias), o que muda na semana que vem (uma `proposta`, se houver). Depois, o peso pela tendência, a constância, a força e a corrida | 0 |
| 3 | E | Se houver proposta: "Aplicar" | 1 |
| 4 | E | Para ver o detalhe do peso: "Peso e medidas" | 1 |

**Total: 1 a 3 toques.** Sem o aviso, pelo app: Evolução (1).

## 9. Excluir a conta e os dados

**Situação:** a Ana decide sair do Boora.

| # | Onde | O que acontece | Toques |
| --- | --- | --- | --- |
| 1 | Hoje (H) | "Você" | 1 |
| 2 | Você (V) | "Privacidade e dados" | 1 |
| 3 | Privacidade e dados (V10) | No fim e separado: "Excluir conta". Antes dele, a opção "Baixar meus dados" | 1 |
| 4 | Excluir conta (V11) | O que será apagado (tudo: perfil, corpo, comida, treinos, conversa, memória, fotos), que a assinatura é cancelada junto, que há **7 dias para desfazer** (DEC-030) e que um pedido pela conversa também vale | 0 |
| 5 | V11 | Escreve a palavra pedida ("EXCLUIR") e toca "Excluir conta e dados" | 2 |
| 6 | | Sai da conta. Chega um e-mail confirmando o pedido, com "Desfazer" válido por 7 dias; no 8º dia, a exclusão | 0 |

**Total: 5 toques.** Pela conversa ("quero apagar minha conta"), o personal leva direto à tela V11: 3 toques.

**O que acontece por trás** (detalhe em [arquitetura.md](arquitetura.md)): a conta é bloqueada na hora e a assinatura é
cancelada no Asaas; os dados são apagados do banco depois dos 7 dias para desfazer (DEC-030); as cópias de segurança expiram no ciclo delas; o que a lei obriga a guardar (o registro
de que houve consentimento e exclusão) fica sem dados de saúde. Ver [regulacao.md](../pesquisa/regulacao.md).

## 10. Um adolescente de 15 anos começa (com o responsável)

**Situação:** o Lucas, 15 anos, quer ganhar massa e correr melhor. A mãe dele é a responsável legal. Pela DEC-012, a
conta dele fica no modo adolescente, vinculada à mãe ([entrada.md](entrada.md)).

| # | Quem | Onde | O que acontece | Toques |
| --- | --- | --- | --- | --- |
| 1 | Lucas | Entrada | O começo inteiro, com as diferenças da idade: sem "perder gordura", meta de energia sem déficit, modelo de treino para adolescentes | 22 |
| 2 | Lucas | Entrada, passo 15 | O e-mail da mãe, com o motivo (a lei pede o vínculo); "Mandar convite" | 2 |
| 3 | Lucas | Hoje (H) | Modo "aguardando o responsável": vê as metas e a semana de treino calculadas no aparelho e registra água e treino ali; a conversa, as fotos e os avisos ficam fechados, com o porquê | 0 |
| 4 | Mãe | E-mail | O convite: quem pediu, o que é o Boora, o que ela vai ver e controlar e o que não vai ver | 1 (abrir) |
| 5 | Mãe | Área do responsável (R) | Digita o código que chegou no e-mail | 1 |
| 6 | Mãe | R | Confere a configuração (já no nível mais protetivo) e os consentimentos; "Confirmar o vínculo" | 1 |
| 7 | Lucas | Hoje (H) | Tudo abre. Os registros do aparelho sobem, e a IA se apresenta pelo nome (DEC-008) e propõe ajustes à primeira semana | 0 |

**Total: 24 toques do Lucas, 3 da mãe.**

**O que muda no dia a dia do Lucas:** no máximo 1 aviso por dia, nunca à noite; nada sobre peso ou corpo nas
mensagens; a evolução mostra primeiro a constância, a força e a corrida; nunca há déficit nem peso-alvo.

**O que pode dar errado:**
- **A mãe não confirma em 7 dias:** o app lembra o Lucas uma vez e oferece reenviar ou trocar o e-mail. Os registros
  continuam só no aparelho.
- **E-mail errado:** "Reenviar convite" em Você › Responsável (V12) deixa trocar o e-mail.
- **O Lucas pede para perder peso:** a IA explica, sem números, que nessa idade o Boora não faz meta de perda de peso, e
  propõe outro foco (força, corrida, comer bem). Se aparecerem sinais de transtorno alimentar, vale a seção 7 de
  [ia.md](ia.md).
- **A data digitada parece falsa** (por exemplo, um adulto que se comporta como alguém mais novo): o procedimento da
  aferição de idade (Q-064).
- **O Lucas faz 18 anos:** o app avisa os dois, o vínculo termina e ele pode rever os objetivos.

## 11. O fim do teste e assinar

**Situação:** a Ana está no 5º dia do teste ([assinatura.md](assinatura.md)).

| # | Quando | Onde | O que acontece | Toques |
| --- | --- | --- | --- | --- |
| 1 | Dia 5 | Hoje (H) | Primeiro na tela, depois de qualquer alerta: o teste acaba em 2 dias, o que ela fez na semana e os dois planos | 0 |
| 2 | Dia 6 | Hoje (H) | "Assinar" | 1 |
| 3 | | Assinatura (V13) | Escolhe o anual (R$ 149,90) | 1 |
| 4 | | V13 | Escolhe Pix | 1 |
| 5 | | V13 | Nome e CPF; "Ir para o pagamento" | 2 |
| 6 | | Página do Asaas | Copia o código Pix e paga no app do banco (fora do Boora), autorizando o Pix Automático | fora do app |
| 7 | | Hoje (H) | O Asaas confirma; a assinatura fica ativa e a IA agradece em uma frase | 0 |

**Total: 5 toques no Boora**, mais o pagamento no banco.

**O que pode dar errado:**
- **Ela não assina:** no dia 7, o último aviso; no dia 8, a conta fica pausada, com tudo visível e "Assinar" como ação
  principal do Hoje.
- **O Pix não chega:** o pagamento fica pendente; o Hoje mostra "Pagar agora" com o mesmo código, até o Asaas confirmar.
- **Ela pagou, mas o aviso do Asaas atrasou:** o estado só muda com o aviso do Asaas, nunca pela resposta imediata; a
  rotina diária (workflow 71) confere as pendentes.

## 12. Pagamento atrasado

**Situação:** o cartão do Bruno (assinatura mensal) foi recusado no vencimento.

| # | Quando | Onde | O que acontece | Toques |
| --- | --- | --- | --- | --- |
| 1 | Dia do atraso | Aviso no aparelho | "O pagamento do Boora não passou. Dá para resolver em um minuto." | 1 (abrir) |
| 2 | | Hoje (H) | Primeiro: o pagamento não passou, com "Pagar agora" e "Trocar a forma de pagamento". Tudo continua funcionando | 0 |
| 3 | | Hoje (H) | "Trocar a forma de pagamento" | 1 |
| 4 | | Página do Asaas | Outro cartão (fora do Boora) | fora do app |
| 5 | | Hoje (H) | O Asaas confirma; tudo volta ao normal, sem mensagem de culpa | 0 |

**Total: 2 toques no Boora.** Sem resolver: um aviso no dia 5 e, no dia 8, a conta pausada. Pagou depois: volta na hora.

## 13. O responsável assina para um adolescente de 15 anos

**Situação:** o Lucas (jornada 10) está no 5º dia do teste. Quem paga é a mãe (DEC-024).

| # | Quem | Onde | O que acontece | Toques |
| --- | --- | --- | --- | --- |
| 1 | Lucas | Hoje (H) | O teste acaba em 2 dias, e o pagamento é com a responsável; ele vê só isso, sem valores de pagamento | 0 |
| 2 | Mãe | E-mail | O teste do Lucas acaba em 2 dias, com os planos e o link para a área do responsável | 1 (abrir) |
| 3 | Mãe | Área do responsável (R6) | "Assinar"; escolhe o plano e a forma | 3 |
| 4 | Mãe | R6 | Nome e CPF **dela**; "Ir para o pagamento" | 2 |
| 5 | Mãe | Página do Asaas | Paga (fora do Boora) | fora do app |
| 6 | Lucas | Hoje (H) | A conta segue ativa; ele vê "assinatura paga pela responsável" em Você › Assinatura | 0 |

**Total: 6 toques da mãe, 0 do Lucas.** Aos 17, sem vínculo de supervisão, o Lucas tocaria "Pedir para o responsável
assinar" (1 toque e o e-mail dela), e ela assinaria como só quem paga (Q-071).

## Resumo

| Jornada | Toques |
| --- | --- |
| 1. Primeiro dia (até instalar e ligar avisos) | 34, espalhados pelo dia (22 no começo) |
| 2. Refeição por foto | 3 (4 com a pergunta do óleo) |
| 3. Código de barras | 3 |
| 4. Dia de corrida | 7 no dia (4 com importação) |
| 5. Treino de musculação | 1 por série; 26 num treino de 18 séries |
| 6. Esqueceu de abrir | 1 a 2 |
| 7. Mudar de objetivo | 4 a 5 |
| 8. Evolução da semana | 1 a 3 |
| 9. Excluir conta | 5 (3 pela conversa) |
| 10. Adolescente de 15 anos começa | 24 do adolescente e 3 do responsável |
| 11. Fim do teste e assinar | 5, mais o pagamento no banco |
| 12. Pagamento atrasado | 2, mais o novo cartão no Asaas |
| 13. O responsável assina (15 anos) | 6 do responsável, 0 do adolescente |

## Questões abertas para o Jean

Todas respondidas:

1. ~~Quem some~~ → 2 e 5 dias, silêncio depois de 7 (DEC-028).
2. ~~Resumo da semana~~ → domingo às 19h (DEC-028).
3. ~~Sem avisos ligados~~ → e-mail para quem some, se a pessoa permitiu; sem WhatsApp (DEC-028).
4. ~~Produtos lidos pela foto da tabela~~ → base própria; sem enviar ao Open Food Facts por enquanto (DEC-030).
5. ~~Prazo da exclusão~~ → 7 dias para desfazer (DEC-030).
6. ~~Calorias do exercício~~ → 50% (DEC-029).

As questões da assinatura (Q-068 a Q-071) estão em [assinatura.md](assinatura.md).
