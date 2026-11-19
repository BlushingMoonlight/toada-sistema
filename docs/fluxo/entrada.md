# Entrada: o começo do app

Escrito em 19/11/2026. Sem visual (ver [LEIA-ME.md](LEIA-ME.md)). Os nomes dos dados vêm de [dados.md](dados.md).

## A ideia

O começo pede **só o mínimo para o personal montar a primeira semana**, em uns 2 minutos. Tudo o mais é perguntado
**aos poucos**, nos dias seguintes, quando a pergunta faz sentido (antes de montar o primeiro treino, antes da primeira
sugestão de comida, antes da primeira dica de sal). É assim que o Boora fica completo e simples ao mesmo tempo: o app
sabe muito, mas a pessoa nunca preenche um formulário longo.

Três regras:

1. **Valor antes do cadastro.** A pessoa vê a primeira semana proposta antes de criar a conta. A conta é pedida para
   guardar o que já foi feito.
2. **Segurança antes dos números.** Idade, consentimento e triagem vêm antes de qualquer meta. Se algo na triagem pede
   cuidado, o personal não mostra números até a pessoa ter a liberação de um profissional (ver
   [regulacao.md](../pesquisa/regulacao.md)).
3. **Toda pergunta tem saída.** "Agora não" (pergunta de novo depois) ou "Prefiro não dizer" (não pergunta mais),
   exceto as obrigatórias do começo.

## O começo, passo a passo

Cada passo é uma tela com uma pergunta e uma ação principal ("Continuar"). Quando a resposta é uma escolha única,
escolher já avança (não precisa de "Continuar").

| # | O que a pessoa vê | O que ela faz | Dado | Toques |
| --- | --- | --- | --- | --- |
| 1 | O que é o Boora, em uma frase, e que leva uns 2 minutos. **O site abre direto aqui:** não há página de venda (DEC-023) | "Começar" | — | 1 |
| 2 | Data de nascimento. **Menos de 14 anos:** o Boora é a partir de 14, e o app não segue (não guarda nada). **De 14 a 17:** segue no modo adolescente (DEC-012; ver abaixo) | Escreve a data, "Continuar" | `data_nascimento`, `faixa_etaria` | 2 |
| 3 | O consentimento essencial, em poucas linhas: o Boora usa dados de saúde (corpo, comida, treino) para calcular metas e para a IA conversar; quem recebe os dados (o servidor do Boora e o provedor de IA, a OpenAI, fora do Brasil; DEC-016); a pessoa vê, corrige e apaga tudo; o texto completo a um toque. Uma caixa, **desmarcada**, para essa finalidade só | Marca a caixa, "Continuar" | `consentimentos` (saúde) | 2 |
| 4 | Como quer ser chamado | Escreve, "Continuar" | `nome` | 2 |
| 5 | O que quer agora: ser mais saudável, perder gordura (só para 18 ou mais), ganhar massa, melhorar na corrida ou na bike, manter | Escolhe um | `objetivo` | 1 |
| 6 | O que faz ou quer fazer: musculação, corrida, caminhada, bike (mais de um) | Marca, "Continuar" | `modalidades` | 2 |
| 7 | Como está hoje: começando, voltando depois de um tempo, já treina | Escolhe um | `experiencia` | 1 |
| 8 | Quantos dias por semana dá para treinar (de 1 a 7) | Escolhe um | `dias_treino` | 1 |
| 9 | O corpo: sexo usado nos cálculos (com "prefiro não dizer"), altura, peso (com "não sei agora": as metas esperam, e a IA pergunta o peso no dia seguinte, DEC-027) | Escolhe, escreve dois números, "Continuar" | `sexo_calculo`, `altura`, `peso` | 4 |
| 10 | Fora do treino, o dia é: mais sentado, mais em pé, trabalho braçal | Escolhe um | `rotina_trabalho` | 1 |
| 11 | Triagem: uma lista curta de situações (dor no peito, tontura ou desmaio, problema no coração, pressão alta sem controle, médico já disse para evitar exercício, problema nos ossos ou articulações que piora com exercício). Se `sexo_calculo` for feminino ou "prefiro não dizer", também: grávida, amamentando ou no pós-parto | "Nenhuma destas" ou marca as que valem e "Continuar" | `triagem_seguranca`, `gestacao` | 1 (nenhuma) ou 3 |
| 12 | A proposta inicial, **calculada no próprio aparelho**: quanto a pessoa gasta por dia (estimado, e de onde veio), as metas do dia (calorias, proteína, água), a primeira semana de treino (um modelo pronto, escolhido pelas modalidades, pelos dias e pela experiência, sem IA) e o que o personal vai perguntar nos próximos dias | "Gostei, vamos" (ou mudar qualquer número) | metas e plano inicial (ver [motor.md](motor.md)) | 1 |
| 13 | Para guardar: o e-mail (ou, na entrega 5, "Entrar com Apple" ou "Entrar com Google", que trocam os passos 13 e 14 por 1 toque, DEC-027) | Escreve, "Mandar código" | `email` | 2 |
| 14 | O código de 6 dígitos que chegou no e-mail. A conta é criada e **começa o teste grátis de 7 dias**, tudo liberado ([assinatura.md](assinatura.md); de 14 a 17 anos, o teste começa quando o responsável confirma) | Escreve (avança sozinho no 6º dígito) | sessão | 1 |
| 15 | Só de 14 a 17 anos (DEC-035): o e-mail do responsável legal, com o motivo (a lei pede o vínculo) | Escreve, "Mandar convite" | `responsavel` | 2 |
| 16 | Início, já com o dia de hoje (de 14 a 17, no modo "aguardando o responsável"; ver abaixo) | — | — | 0 |

**Total no caminho mais curto: 22 toques**, cerca de 2 minutos (24 de 14 a 17 anos, com o e-mail do responsável). O e-mail fica no fim porque pedir antes faria a pessoa
sair do app para buscar o código antes de ver qualquer valor.

**Nada sai do aparelho antes da conta.** As metas do passo 12 são fórmulas fixas ([motor.md](motor.md)), e a triagem
é uma regra fixa; as duas rodam no próprio aparelho. A primeira semana de treino é um modelo pronto, sem IA. Só depois
do passo 14 as respostas vão para o servidor (de 14 a 17 anos, só depois que o responsável confirmar); aí a IA ajusta a primeira semana ao que a pessoa disse, e o que mudar
chega como `proposta`. Se a pessoa fechar o app antes do passo 14, nada foi enviado.

**Os outros consentimentos são pedidos antes do uso**, cada um com a sua caixa desmarcada (ver a tabela "Antes do uso"):
mandar fotos à IA, receber avisos, conectar uma integração. Recusar um deles não impede o resto do app.

### Quando a triagem pede cuidado (passo 11)

- **Marcou alguma situação**: o passo 12 muda. O personal explica, sem alarde, que antes de propor treino e metas a
  pessoa deve conversar com um médico, e pergunta se ela já tem liberação. "Já tenho liberação" segue para o passo 12
  normal, com o registro da resposta. "Ainda não" leva ao Início no modo cuidado: a pessoa pode registrar comida, água
  e atividades, mas o personal não sugere números de déficit, cargas nem intensidade, e lembra da liberação depois de
  alguns dias.
- **Grávida, amamentando ou no pós-parto**: nunca há meta de perder peso. O personal oferece acompanhar e registrar, e
  indica falar com quem acompanha a gestação antes de mudar o treino.
- **Dor no peito ou desmaio agora**: a resposta é parar e procurar atendimento (SAMU 192). Ver [ia.md](ia.md).

### De 14 a 17 anos: o modo adolescente (DEC-012)

O começo é o mesmo, com estas diferenças:

- **Passo 3:** o texto do consentimento é escrito para a idade e diz que um responsável vai ser avisado.
- **Passo 5:** não há "perder gordura". Os outros objetivos ficam.
- **Passo 11:** a triagem é a mesma; a pergunta de gravidez também aparece (feminino ou "prefiro não dizer").
- **Passo 12:** a meta de energia usa as equações para adolescentes, **sem déficit** ([motor.md](motor.md)); não há
  peso-alvo nem ritmo de perda. A primeira semana de treino usa o modelo pronto para adolescentes (sem teste de carga
  máxima, progressão mais lenta).
- **Passo 15 (de 14 a 17, DEC-035):** o e-mail do responsável. O responsável recebe um convite, cria a própria conta de
  responsável (código no e-mail) e confirma o vínculo e os consentimentos. A confirmação dele também serve de
  conferência da idade; o método para adultos com sinais de ser mais novos é a tarefa Q-064 (advogado).
- **Até o responsável confirmar ("aguardando o responsável"):** a conta existe, mas só com o e-mail, a faixa etária e o
  e-mail do responsável no servidor. O app funciona com o que é calculado no aparelho (metas, modelo de treino,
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

1. **Instalar na Tela de Início** (no iPhone e no iPad): o personal explica que assim o app abre como um app e pode
   mandar avisos. É pedido depois do primeiro registro, não antes (ver [tecnico.md](../pesquisa/tecnico.md)).
2. **Avisos**: só pedidos com o app já na Tela de Início, e com o motivo ("posso te lembrar do treino de amanhã às
   7h?"). A permissão do aparelho só aparece depois do "sim" da pessoa.

## Aos poucos: o que o personal pergunta depois

Regras:

- **No máximo uma pergunta por dia** que o personal faz sem ser chamado (fora as que aparecem "antes do uso").
- A pergunta vem junto de um motivo ("para eu acertar a água dos dias de corrida, ...").
- "Agora não": volta em 7 dias. "Prefiro não dizer": não volta mais. Duas vezes "Agora não" na mesma pergunta: não volta
  mais; a informação fica editável no perfil.
- A pessoa pode responder tudo de uma vez quando quiser, no perfil ("Você" na [arvore.md](arvore.md)).

### Antes do uso (pedidas na hora em que a função precisa)

| Quando | O que pergunta | Dados |
| --- | --- | --- |
| Antes do primeiro treino de musculação | Onde treina; se não for academia completa, o que tem; quanto tempo por treino; se tem alguma dor ou lesão agora | `local_treino`, `equipamentos`, `tempo_por_treino`, `lesoes_dores` |
| Antes da primeira corrida ou pedal planejado | Se tem alguma dor ou lesão agora; a maior distância ou tempo que fez no último mês | `lesoes_dores`, histórico inicial |
| Antes da primeira foto de refeição | Se autoriza mandar a foto à IA para estimar a refeição (quem recebe e em que país; a foto é apagada depois) | `consentimentos` (fotos) |
| Antes de ligar os avisos | Se autoriza o Boora a mandar mensagens fora do app, por qual canal e em que horários | `consentimentos` (avisos), `canal_aviso` |
| Antes de conectar uma integração | O que a integração traz e para quê | `consentimentos` (integração) |
| Antes da primeira sugestão de comida | O que não pode comer; escolhas (vegetariano, vegano, outras) | `restricoes`, `escolhas_alimentares` |
| Antes da primeira dica de sal ou de déficit maior | Se tem pressão alta, doença renal, diabetes ou problema no coração | `condicoes_saude` |
| No primeiro registro de água | O tamanho do copo ou da garrafa que mais usa | `recipiente_padrao` |
| Antes do primeiro treino longo (mais de 1 hora, ver [ciencia.md](../pesquisa/ciencia.md)) | Se quer se pesar antes e depois para ver quanto suou | `peso_antes_depois` |

### Calendário sugerido (sem ser chamado)

| Quando | O que pergunta | Por que agora |
| --- | --- | --- |
| Dia 2 | Horário de acordar e de dormir | Para não falar à noite e acertar os lembretes |
| Dia 3 | Cidade | Para o calor do dia entrar na meta de água |
| Dia 4 | Como come hoje: quantas refeições, horários, onde come | Para as sugestões caberem na vida real |
| Dia 5 | Cintura (e como medir) | Para a evolução não depender só da balança |
| Dia 7 (fim da primeira semana) | Como foi a semana; quais dias e horários são melhores para treinar | O resumo da semana pede isso |
| Dia 9 (só 18 ou mais) | Peso-alvo, se quiser dizer; ritmo | Depois da primeira semana a pessoa já sabe o que é possível |
| Dia 11 | Uma prova ou data especial no horizonte | Para o plano ter um alvo |
| Dia 14 | Por que quer isso (com as palavras dela) | O personal usa para animar nos dias difíceis |
| Depois do primeiro treino longo | Se sua muito, se o suor deixa marca branca | Para a dica de sal |
| Mês 1 | Pescoço e quadril; se tem % de gordura de algum exame | Para a estimativa de gordura |
| Mês 1 (`sexo_calculo` feminino ou "prefiro não dizer") | Se quer registrar o ciclo menstrual (opcional, DEC-021) | Explica dias de menos disposição e o sobe e desce do peso; de 14 a 17, nunca ligado a meta de peso |
| Dia 3 depois de muitas mensagens | Se o tom está bom ou se prefere mais leve ou mais direto (DEC-020) | A IA se adapta com o tempo, sem forçar |
| Mês 1 | Remédios que mudam o plano; suplementos | Para o personal não sugerir o que não combina |

Se a pessoa contar algo na conversa antes da hora ("sou vegetariano"), o personal guarda e não pergunta de novo.

## Questões abertas para o Jean

Todas respondidas:

1. ~~Conta no fim ou no começo~~ → no fim, pelo código por e-mail (DEC-027).
2. ~~Entrar com Apple ou Google~~ → desenhado no passo 13, na entrega 5 (DEC-027).
3. ~~Triagem no começo~~ → fica como está (DEC-027).
4. ~~Idade~~ → 14 anos, com o modo adolescente (DEC-012). Aferição e vínculo: tarefas do advogado (DEC-031).
5. ~~Calendário "aos poucos"~~ → fica como está (DEC-027), com o ciclo menstrual (DEC-021) e o tom (DEC-020).
6. ~~Peso no começo~~ → obrigatório, com "não sei agora" (DEC-027).
7. ~~Primeira semana sem IA~~ → modelo pronto, calculado no aparelho (DEC-027).
8. ~~Provedor de IA no consentimento~~ → a OpenAI, fora do Brasil (DEC-016); as cláusulas-padrão são tarefa do advogado.
