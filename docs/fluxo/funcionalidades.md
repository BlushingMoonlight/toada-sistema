# Funcionalidades

A lista única de tudo o que o Toada faz (DEC-026), com a entrega de cada item. Escrita em 19/11/2026, a partir do
esqueleto completo (DEC-010). Os relógios (seção 17) entraram em 20/11/2026 (DEC-080 a DEC-088). Atualizado em 20/11/2026 (frente profissional): itens novos e mudados com as DEC-051 a
DEC-067, e as seções 15 e 16; e em 20/11/2026 (Fase 2, Comida), a Situação dos itens 3, 4 e 15 que ganharam tela; e em 21/11/2026 (Fase 2, Treino), a dos itens 5, 6, 7 e 17 que ganharam tela; e em 21/11/2026 (Fase 2, Evolução), a dos itens 8, 16 e 17.11; (Fase 2, Você e responsável), a dos itens 10, 11, 12, 16.07 e 17.01 a 17.05; (Fase 2, Administrador), a dos itens 13, 15.04, 15.05 e 17.18; e em 21/11/2026 (fechamento da Fase 2), a coluna "Tela" e todos os itens desenhados na Fase 2; e em 01/12/2026, as ações rápidas do Hoje (itens 2.01 e 2.02, DEC-113); e em 08/12/2026, a Situação dos itens 3.01, 3.02, 3.06, 3.08, 3.10, 4.01 e 4.05 (o servidor da comida e da água, DEC-182); e em 09/12/2026, a Zepp saiu (17.02, DEC-203). Sem visual (ver [LEIA-ME.md](LEIA-ME.md)).

- **Quando muda:** todo PR que acrescenta, tira ou muda uma funcionalidade atualiza esta lista no mesmo PR (DEC-026).
  Um número que sai fica riscado e não é reaproveitado.
- **O detalhe** de cada item está no documento citado na coluna "Onde". A coluna **"Tela"** diz onde o item aparece no
  protótipo, com os códigos de [arvore.md](arvore.md) (H, C2, V13, `passo-N` do começo, AE a AY do administrador); entre
  parênteses, o estado da tela. Os workflows (pelo número) são os de [arquitetura.md](arquitetura.md). O
  `scripts/conferir_fase2.mjs` confere que toda tela citada existe.
- **Entrega** (DEC-027): **1** base (com o pedido de acesso e o administrador; a assinatura saiu, DEC-150) · **2** musculação · **3** corrida, caminhada e bike
  · **4** evolução · **5** voz. A Polar entra na entrega 3. A entrega **6** (a Zepp, DEC-084) saiu (DEC-203).
- **Situação:** **desenhado** (o fluxo; na Fase 3, "desenhado em" a data, até a tela entrar no protótipo) →
  **desenhado na Fase 2** (as telas no protótipo, `docs/design/telas.md`) →
  "no ar", quando cada item for implementado. Os primeiros "no ar" são os do sistema (14.01 a 14.04, entrega 1, item 1,
  em 01/12/2026, DEC-106).
- **Modo profissional (DEC-052):** os itens 15.07 a 15.15 só existem com a chave ligada **e** o protocolo do item
  aprovado. "Plano alimentar", "cardápio" e "dieta" só aparecem nesses itens. Os limites fixos e as regras de 14 a 17
  ficam por cima de tudo (DEC-051).
- **Quem:** pessoa (18 ou mais) · adolescente (14 a 17) · responsável · Jean · rotina (relógio do n8n).

## 1. Começo e conta

| # | Funcionalidade | O que faz | Onde | Tela | Quem | Entrega | Situação | DEC |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| ~~1.01~~ | ~~Abrir direto no começo~~ | Saiu: o site de apresentação é a porta (DEC-151), e o passo 1 do app abre pelo e-mail de aceite (12.10) | [entrada.md](entrada.md), passo 1 | passo-1 | pessoa, adolescente | 1 | desenhado na Fase 2 (fora do caminho) | DEC-023, DEC-151 |
| 1.02 | Idade mínima | Abaixo de 14, não segue e não guarda nada; de 14 a 17, modo adolescente | entrada, passo 2 | passo-2 | pessoa, adolescente | 1 | no ar a tela real (`app/comeco/`, PR 7), fechada até o Hoje (PR 20) | DEC-012, DEC-133 |
| 1.03 | Consentimento por finalidade | O essencial no começo (saúde, com a Anthropic citada, DEC-186); fotos, avisos e integrações antes do uso | entrada, passo 3 | passo-3 | pessoa, adolescente | 1 | no ar o workflow 11 (o consentimento de saúde, com a versão) e a tela real (PR 7); os outros nas seções 2 a 6 | DEC-012, DEC-016, DEC-130, DEC-133 |
| 1.04 | Perguntas do começo | Nome, objetivo, modalidades, experiência por modalidade (com o maior treino recente na corrida e na bike), onde treina (só musculação), dias, corpo, rotina, em uns 2 minutos e meio | entrada, passos 4 a 11 | passo-4 a passo-11 | pessoa, adolescente | 1 | no ar o workflow 11 e as telas reais (PR 7) | DEC-027, DEC-061, DEC-130, DEC-133 |
| 1.05 | Peso com "não sei agora" | As metas esperam e a IA pergunta no dia seguinte | entrada, passo 10 | passo-10 | pessoa, adolescente | 1 | no ar o workflow 11 e as telas reais (PR 7) | DEC-027, DEC-130, DEC-133 |
| 1.06 | Triagem de segurança | A lista própria do Toada (não é a PAR-Q+, que pede licença), com outra doença crônica e remédio para doença crônica; situações que pedem liberação médica; modo cuidado | entrada, passo 12 | passo-12 | pessoa, adolescente | 1 | no ar o workflow 11 e as telas reais (PR 7) | DEC-027, DEC-061, DEC-130, DEC-133 |
| 1.07 | Proposta inicial no aparelho | Gasto, metas e uma primeira semana de modelo pronto, sem nada sair do aparelho | entrada, passo 14 | passo-14 | pessoa, adolescente | 1 | no ar no aparelho (`app/motor.js`, PR 7), com as regras dos protocolos em rascunho | DEC-027, DEC-133 |
| 1.08 | Entrar pelo código no e-mail | Código de 6 dígitos; cria a conta e começa o teste | entrada, passos 15 e 16; workflow 10 | passo-15, passo-16 | pessoa, adolescente | 1 | no ar o workflow; as telas reais em `app/` (PR 5), fechadas até o Hoje (PR 20) | DEC-027, DEC-126, DEC-132 |
| 1.09 | Entrar com Apple ou Google | Troca os passos 15 e 16 por 1 toque | entrada, passo 15; workflow 10 | passo-15 (entrega 5) | pessoa, adolescente | 5 | desenhado na Fase 2 | DEC-027 |
| 1.10 | Perguntas aos poucos | No máximo uma por dia, com motivo e saída ("Agora não", "Prefiro não dizer"); pescoço e quadril saem do calendário e ficam nas medidas | entrada, "Aos poucos" | H (a pergunta do dia) | pessoa, adolescente | 1 | desenhado na Fase 2; no servidor, fora do Hoje do PR 19c; entra num servidor próprio, sem IA (DEC-198) | DEC-027, DEC-062 |
| 1.11 | Instalar na Tela de Início | Explicado depois do primeiro registro | entrada; [jornadas.md](jornadas.md), jornada 1 | H (instalar) | pessoa, adolescente | 1 | desenhado na Fase 2 | — |
| 1.12 | Antes do déficit | Só para "perder gordura": diabetes com insulina (a doença renal está na triagem, DEC-068), remédio para emagrecer, transtorno alimentar (sim, não, "Prefiro não dizer"); qualquer sim, sem déficit até falar com o profissional, com mensagem fixa | entrada, passo 13; workflow 11 | passo-13 | pessoa | 1 | no ar o workflow 11 e as telas reais (PR 7) | DEC-061, DEC-130, DEC-133 |
| 1.13 | Inferir com confirmação | Horários de acordar e dormir, como come hoje e os melhores dias e horários de treino saem dos registros e a pessoa confirma | entrada, "Aos poucos"; [ia.md](ia.md) | H (a pergunta do dia) | pessoa, adolescente | 1 | desenhado na Fase 2 | DEC-062 |
| 1.14 | Histórico de peso | Opcional: maior e menor peso adulto e tentativas anteriores de perder peso, no dia do peso-alvo | entrada, "Aos poucos"; V6 | V6 | pessoa | 1 | desenhado na Fase 2; o servidor saiu no PR 17b (`sql/022`, workflow 11, DEC-175), a tela no PR 18 | DEC-062, DEC-175 |
| 1.15 | A IA fora do Brasil | O consentimento próprio da transferência à Anthropic (DEC-186; LGPD, art. 33, VIII), separado do de saúde, com "Agora não"; sem ele, o app segue sem a Dani; de 14 a 17, valem as duas: a do adolescente, no passo 3b, e a do responsável, na confirmação do vínculo | entrada, passo 3b; árvore, R1 | passo-3 (o 3b), R1 | pessoa, adolescente, responsável | 1 | desenhado em 06/12/2026; a trava no servidor saiu (`sql/019`, a base única da transferência, DEC-172); de 14 a 17, abre com as duas autorizações (`sql/020`, DEC-173); a tela saiu antes do PR 19: o passo 3b, dar e retirar em V10 e a caixa própria do responsável em R1 e em R3 (`sql/023`, DEC-179) | DEC-167, DEC-168, DEC-172, DEC-173, DEC-179 |

## 2. Hoje e a IA

| # | Funcionalidade | O que faz | Onde | Tela | Quem | Entrega | Situação | DEC |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 2.01 | Hoje | O que espera a pessoa, a mensagem do dia, o treino, comida e água; a ação principal muda com o momento; as ações rápidas são "Registrar refeição" e "+ água", e "Falar com a Dani" fica só no acesso de toda tela (DEC-113). De 14 a 17, sem calorias: proteína, refeições feitas e água; na gestação e na lactação fora do Modo profissional, sem meta de calorias | H; workflow 23 | H | pessoa, adolescente | 1 | desenhado na Fase 2; o servidor saiu no PR 19c (`sql/025`, workflow 23, sem IA): o que espera a pessoa (os alertas com o texto fixo, a conta pausada ou aguardando o responsável), as metas sem calorias de 14 a 17, na gestação e com transtorno alimentar, e se a Dani está aberta; a proposta chega com o PR 19b, a mensagem do dia pela IA, uma vez por dia (DEC-198), o treino com a entrega 2, a comida e a água com os PRs 21 e 22; a tela real saiu no PR 20 (DEC-211), e o 23 passou a mandar também o primeiro nome ("Oi, Ana"), o que a pessoa comeu e a água de hoje, sem o Hoje chamar o 30 (`sql/045`, DEC-216) | DEC-006, DEC-007, DEC-027, DEC-054, DEC-063, DEC-113, DEC-181, DEC-211, DEC-216 |
| 2.02 | Conversa com a IA | A 1 toque de qualquer tela, pelo acesso de toda tela (no Hoje, só por ele, DEC-113), sem ser seção; sabe de onde a pessoa veio | P; workflow 20 | P | pessoa, adolescente | 1 | desenhado na Fase 2; o servidor saiu no PR 19b (o 20, `sql/031`, com o Claude, a janela e o resumo, e a falha que diz "a Dani volta logo"), ligado no PR da credencial (DEC-193) e com as instruções em rascunho até o Jean publicar (J8); o "Tentar de novo" sem mensagem em dobro, pelo `id_local` (`sql/041`, DEC-210); a tela no PR 20 | DEC-007, DEC-113, DEC-186, DEC-188, DEC-210 |
| 2.03 | Nome próprio da IA | Nunca "personal trainer" nem "treinador" no que a pessoa lê | [ia.md](ia.md) | P | pessoa, adolescente | 1 | desenhado na Fase 2 | DEC-008 |
| 2.04 | Tom parceiro, ajustável | Ajusta pela experiência e pelo pedido da pessoa; se adapta com o tempo, sem forçar | ia.md, seção 4 | P | pessoa, adolescente | 1 | desenhado na Fase 2 | DEC-009, DEC-020 |
| 2.05 | Registrar pela conversa | "Comi um pão com ovo" vira registro, com "Desfazer" | P; workflow 20 | P | pessoa, adolescente | 1 | desenhado na Fase 2 | DEC-028 |
| 2.06 | Propostas para aplicar | Mudanças de meta e de plano viram proposta com o porquê; uma por vez | P, H; workflow 22 | P, H | pessoa, adolescente | 1 | desenhado na Fase 2; o servidor saiu no PR 19b (o 22 e a proposta no Hoje, `sql/031`; só as metas, em um passo fixo, J3; as de plano com a entrega 2); a tela no PR 20 | DEC-028, DEC-187, DEC-188 |
| 2.07 | Memória que a pessoa vê | Fatos curtos com data e origem; a pessoa apaga | V7 | V7 | pessoa, adolescente | 1 | desenhado na Fase 2; a tela real de V7 saiu com o vazio, porque a `memoria` ainda não existe no servidor (DEC-198, DEC-217) | DEC-217 |
| 2.08 | Conferência de segurança | Limites e palavras de risco por regra fixa, antes de qualquer número | [motor.md](motor.md), peça 4; workflow 21 | H (alertas) | rotina | 1 | desenhado na Fase 2; o alerta de segurança no banco saiu no PR 17b (`sql/022`, DEC-175); a conferência no servidor saiu no PR 19a (o 21, `sql/024`, DEC-180) | DEC-011, DEC-175, DEC-180 |
| 2.09 | Mensagens de segurança fixas | Texto escrito e revisado por gente; a IA só decide quando usar | ia.md, seção 7 | H, P | pessoa, adolescente | 1 | desenhado na Fase 2; os textos no banco saíram no PR 19a (`sql/024`), e a seção 7 do `voz.md` inteira, com as listas de palavras de risco, saiu publicada no `sql/042` (DEC-215) | DEC-011, DEC-180, DEC-201, DEC-215 |
| 2.10 | Funções limitadas | Gravidez, doença renal, insulina e problema no coração (mesmo com a liberação): sem déficit, sal nem proteína alta; sempre o médico. Gestação e lactação sem meta de calorias fora do Modo profissional; doença renal sem meta de proteína; remédio para emagrecer: com meta, sem déficit do app; IMC abaixo de 18,5: sem déficit | ia.md, seção 7; motor.md | C8, H | pessoa | 1 | desenhado na Fase 2 | DEC-022, DEC-054, DEC-056, DEC-062, DEC-134 |
| 2.11 | Por que este número | De qualquer número (meta, gasto, tendência, carga sugerida, zona): a conta em palavras, os dados usados, o protocolo (ou "regra fixa") e a última mudança; +1 toque | PQ; workflow 34 | PQ | pessoa, adolescente | 1 | desenhado na Fase 2 (calorias, proteína e água do Hoje; os outros números nas seções 3 a 5); o servidor saiu no PR 17 (`sql/021`, workflow 34; a conta do Começo, DEC-174), a tela no PR 18 | DEC-063, DEC-174 |
| 2.12 | Energia disponível baixa | O que a pessoa come menos o gasto do exercício, por quilo de massa magra; abaixo do corte vira alerta de segurança (limite fixo) | motor.md; workflows 21 e 61 | H (energia baixa) | rotina | 1 | desenhado na Fase 2; o "Entendi" do Hoje saiu no `sql/045` (o aviso sai do Hoje, e o alerta continua valendo, sem déficit, até sair; workflow 23, DEC-216) | DEC-055, DEC-216 |
| 2.13 | Suplementos | A Dani explica a evidência; sem dose fora do Modo profissional; de 14 a 17, resposta fixa que indica pediatra ou nutricionista | ia.md; V6 | V6 | pessoa, adolescente | 1 | desenhado na Fase 2 | DEC-056 |
| 2.14 | Teto de suplemento | Suplemento registrado acima do teto de ingestão (ferro, vitamina D, zinco) gera um aviso e a indicação do profissional (limite fixo) | motor.md; workflow 21 | H (teto) | pessoa | 1 | desenhado na Fase 2 | DEC-056 |
| 2.15 | Perguntas de transtorno alimentar só com sinal | O SCOFF aparece só quando há sinal na conversa | ia.md, seção 7; workflow 20 | P (com cuidado) | pessoa | 1 | desenhado na Fase 2 | DEC-061 |
| 2.16 | Apagar a conversa | No fim de "O que a Dani sabe", separado: saem as mensagens, o resumo e as propostas da Dani, e as metas ficam; confirmação de nível 2; o teto de mensagens do dia continua contando com as de hoje que saíram | V7; workflow 11 | V7 | pessoa, adolescente | 1 | no ar a tela real (`app/voce/dani-sabe.html`) e a contagem do teto (`sql/046`); o apagar no banco já existia (`sql/031`) | DEC-198, DEC-217 |

## 3. Comida

| # | Funcionalidade | O que faz | Onde | Tela | Quem | Entrega | Situação | DEC |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 3.01 | Comida do dia | As refeições, o total e as metas; ver, mudar e apagar uma refeição (C6, com "Desfazer") | C, C6; workflow 30 | C, C6 | pessoa, adolescente | 1 | desenhado na Fase 2; o servidor saiu no PR 21a (`sql/026` e `sql/027`, workflow 30; DEC-182), a tela no PR 22 (DEC-183) | DEC-182, DEC-183 |
| 3.02 | Refeição por foto | A IA reconhece os itens e as porções; a base calcula; "conferir e Salvar" | C2, C3; workflow 31 | C2, C3 | pessoa, adolescente | 1 | desenhado na Fase 2; no servidor e no app (DEC-190): o workflow 31, o `sql/032` e C2 e C3 com a foto; liga com a credencial e o ensaio das 50 fotos (até lá, C2 abre na busca); a pergunta do óleo entra depois do ensaio (DEC-198) | DEC-016, DEC-027, DEC-029, DEC-182, DEC-190 |
| 3.03 | "~650 kcal" e a faixa ao tocar | Calorias da foto como número aproximado | C3 | C3 | pessoa, adolescente | 1 | desenhado na Fase 2; na foto, a faixa de 40% (DEC-190) | DEC-019, DEC-190 |
| 3.04 | Pergunta do óleo | Só quando a IA suspeita de fritura ou molho | C3 | C3 | pessoa, adolescente | 1 | desenhado na Fase 2 | DEC-027 |
| 3.05 | Foto apagada | A foto do prato é apagada depois da estimativa | workflow 31 | C2 (consentimento das fotos) | rotina | 1 | desenhado na Fase 2; no workflow 31 (DEC-190), a foto nunca entra no banco e nenhuma execução é guardada | DEC-029, DEC-190 |
| 3.06 | Código de barras | Lê o código no Safari (ou digita) e busca o produto na base própria e no Open Food Facts, com a porção sugerida e o crédito da ODbL | C2, C4; workflow 32 | C2, C4 | pessoa, adolescente | 1 | desenhado na Fase 2; saiu no PR 21b (`sql/028`, workflow 32 e a tela C4; DEC-184) | DEC-182, DEC-184 |
| 3.07 | Foto da tabela nutricional | Quando o código não está na base; entra na base própria | C4; workflow 32 | C4 | pessoa, adolescente | 1 | desenhado na Fase 2; entra num PR próprio, depois do ensaio das 50 fotos (DEC-198): até lá, C4 sem o produto leva à busca (DEC-184) | DEC-030, DEC-184 |
| 3.08 | Busca e repetir | Buscar na base (a TACO, com as medidas caseiras do IBGE, e os produtos que já entraram pelo código); repetir uma refeição recente; a busca nunca vai ao Open Food Facts na hora (DEC-198) | C2; workflow 30 | C2 | pessoa, adolescente | 1 | desenhado na Fase 2; o servidor saiu no PR 21a (`sql/026` e `sql/027`, workflow 30; DEC-182), a tela no PR 22 (DEC-183) | DEC-030, DEC-182, DEC-183 |
| 3.09 | Registrar falando | A voz vira texto e segue o caminho da conversa | C2; workflow 30 | C2 | pessoa, adolescente | 5 | desenhado na Fase 2 | DEC-010 |
| 3.10 | Metas do dia | Calorias, proteína, carboidrato e gordura, com de onde vieram e o piso; pelos protocolos aprovados, com o protocolo de cada número; o carboidrato e a gordura só para ver, com o "Por que este número" (DEC-182, DEC-198) | C8; workflow 34 | C8 | pessoa, adolescente | 1 | desenhado na Fase 2; o servidor saiu no PR 17 (`sql/021`, workflow 34; a conta do Começo, DEC-174), a tela no PR 18; o carboidrato e a gordura no PR 21a (`sql/026`, DEC-182) | DEC-029, DEC-053, DEC-174, DEC-182 |
| 3.11 | Gasto estimado visível | O gasto estimado, com a linha das semanas e o porquê de cada mudança | C8, PQ; workflow 34 | C8, PQ | pessoa | 1 | desenhado na Fase 2; o servidor saiu no PR 17 (`sql/021`, workflow 34; a conta do Começo, DEC-174), a tela no PR 18 | DEC-063, DEC-174 |
| 3.12 | Ideias de refeição do dia | Por horário e por grupos, com trocas da mesma família, respeitando restrições, escolhas e o que não gosta; "Registrar o almoço" (o nome da próxima refeição, DEC-073) e "Registrar esta" com "Desfazer"; a proteína por refeição como comentário da Dani | C9; workflow 35 | C9 | pessoa, adolescente | 1 | desenhado na Fase 2 | DEC-063 |
| 3.13 | Grupos da semana | Dias com fonte de ferro, porções de frutas e verduras e os grupos do Guia Alimentar; de 14 a 17, só os grupos, e o responsável não vê (DEC-200) | C10; workflow 36 | C10 | pessoa, adolescente | 1 | desenhado na Fase 2; saiu no PR dos nutrientes (`sql/029`, workflow 36 e a tela C10; sem a comida de verdade, que entra quando o CRN marcar a base, DEC-198) | DEC-064, DEC-185 |

## 4. Água e sal

| # | Funcionalidade | O que faz | Onde | Tela | Quem | Entrega | Situação | DEC |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 4.01 | "+ água" | Um toque registra o copo ou a garrafa de sempre; os registros do dia, para mudar ou apagar | H, C7; workflow 33 | H, C7 | pessoa, adolescente | 1 | desenhado na Fase 2; o servidor saiu no PR 21a (`sql/026`, workflow 33; DEC-182), a tela no PR 22 (DEC-183) | DEC-182, DEC-183 |
| 4.02 | Meta de água do dia | Base, treino e calor, com o motivo e um teto | C7; workflow 34 | C7 | pessoa, adolescente | 1 | desenhado na Fase 2; o servidor saiu no PR 17 (`sql/021`, workflow 34; a conta do Começo, DEC-174), a tela no PR 18 | DEC-174 |
| 4.03 | Clima do dia | O calor da cidade (pelo Open-Meteo, só o nome da cidade sai) entra no preparo do dia e na meta de água | workflow 63 | T5 (calor) | rotina | 3 | desenhado em 09/12/2026; o servidor e a tela saíram no PR E3-3 (`sql/040`, o 63, o passo da cidade em T5); a meta de água com o calor, no 34 (entrega 1) | DEC-252 |
| 4.04 | Sugestão de sal | Só com treino longo ou calor, saúde respondida e sem impedimento; nunca de 14 a 17 | T5, C7; motor.md | T5, C7 | pessoa | 3 | desenhado na Fase 2 | DEC-029 |
| 4.05 | Sódio pela lupa | O sódio só pelos industrializados com a lupa, com o aviso de que o sal de casa não entra; de 14 a 17, só a lupa explicada; o número fica no Modo profissional (15.10) | C10; workflow 36 | C10 | pessoa, adolescente | 1 | desenhado na Fase 2; a lupa de cada alimento e o sal do dia em C7 saíram no PR 21a (`sql/026` e `sql/027`, DEC-182); e o sal da semana em C10 saiu com o 36 (`sql/029`, DEC-185) | DEC-064, DEC-182, DEC-185 |

## 5. Musculação

| # | Funcionalidade | O que faz | Onde | Tela | Quem | Entrega | Situação | DEC |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 5.01 | Plano de musculação | Divisão, exercícios, séries, cargas; a IA monta dentro de regras fixas, pelos protocolos aprovados e pelo lugar onde a pessoa treina; "Mudar o dia" em T9 | T, T9; workflow 40 | T, T9 | pessoa, adolescente | 2 | desenhado na Fase 2; o servidor saiu na entrega 2 (`sql/037`, workflow 40), por regra fixa e sem IA (a mesma semana do modelo do app, o molde de 5 padrões, DEC-231), com o catálogo em rascunho até o CREF (DEC-232); as telas reais no par do `toada`; a IA do plano fica para depois | DEC-053, DEC-061, DEC-161, DEC-231, DEC-232 |
| 5.02 | Treino de hoje | A lista e "como você está?"; versão mais leve se preciso; trocar, encurtar e reordenar antes de começar | T2; workflow 41 | T2 | pessoa, adolescente | 2 | desenhado na Fase 2; o servidor saiu na entrega 2 (`sql/037`, workflow 41: `/treino/hoje`, `/treino/trocas`, `/treino/comecar`), com o que saiu por lesão | DEC-231 |
| 5.03 | Treino em andamento | "Feita" com a carga sugerida; descanso; trocar exercício; "Senti dor" | T3; workflow 41 | T3 | pessoa, adolescente | 2 | desenhado na Fase 2; o servidor saiu na entrega 2 (`sql/037`, workflow 41: `/treino/serie`, sem duplicar pela fila sem internet, e `/treino/dor`, com texto fixo e sem IA, DEC-234) | DEC-231, DEC-234 |
| 5.04 | Fim do treino | Resumo, recordes, "como foi?" | T4; workflow 41 | T4 | pessoa, adolescente | 2 | desenhado na Fase 2; o servidor saiu na entrega 2 (`sql/037`, workflow 41: `/treino/fim` e `/treino/desfazer-fim`), com a carga da sessão pelo esforço (DEC-233) | DEC-233 |
| 5.05 | Histórico e exercício | Sessões passadas; como fazer; cargas de cada exercício | T7, T8; workflow 41 | T7, T8 | pessoa, adolescente | 2 | desenhado na Fase 2; o servidor saiu na entrega 2 (`sql/037`, workflow 41: `/treino/historico`, `/treino/sessao`, `/treino/exercicio`) | — |
| 5.06 | Progressão mais lenta de 14 a 17 | Sem teste de carga máxima nem série até a falha | motor.md, peça 5 | T10 (14 a 17) | adolescente | 2 | desenhado na Fase 2; no servidor da entrega 2 (`sql/037`): 2 × 10 a 15 com 3 de folga, só os exercícios liberados, a carga no máximo a cada 2 semanas, ciclo de 4 semanas | DEC-012, DEC-231 |
| 5.07 | O ciclo do treino | A fase, a semana do ciclo, a próxima semana leve, a data da troca e as séries por músculo na semana contra a faixa | T10; workflow 44 | T10 | pessoa, adolescente | 2 | desenhado na Fase 2; o servidor saiu na entrega 2 (`sql/038`, workflow 44: `/treino/ciclo`), com as séries por grupo (peito, costas, pernas, ombros) contra a faixa do nível | DEC-059, DEC-063, DEC-235 |
| 5.08 | Semana leve (deload) | Pelo calendário e pelos sinais (os dois) | T10, motor.md; workflow 44 | T10 | pessoa, adolescente | 2 | desenhado na Fase 2; o servidor saiu na entrega 2 (`sql/038`, workflow 44: `/treino/ciclo/semana-leve`): a última do ciclo e, pelos sinais, a proposta para a semana seguinte; na semana leve, o treino é a versão mais leve | DEC-059, DEC-235, DEC-236 |
| 5.09 | Catálogo com padrão de movimento e região | Cada exercício com o padrão de movimento e a região que carrega; publicado de `conhecimento/` | T8; workflow 04 | T8 | rotina | 2 | desenhado na Fase 2 | DEC-059 |

## 6. Corrida e caminhada

| # | Funcionalidade | O que faz | Onde | Tela | Quem | Entrega | Situação | DEC |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 6.01 | Plano de corrida | Sessões da semana; nenhum treino muito maior que o mais longo dos últimos 30 dias; começa do maior treino recente; até 21 km (maratona e ultra só no Modo profissional, 15.12) | T, T5; workflow 42 (DEC-250) | T, T5 | pessoa, adolescente | 3 | desenhado na Fase 2; o servidor saiu no PR E3-2 (`sql/039`, workflow 42, DEC-251) | DEC-059, DEC-061, DEC-250, DEC-251 |
| 6.02 | Preparo do dia | Comida, água e sal (se cabe) antes de um treino longo | T5 | T5 | pessoa, adolescente | 3 | desenhado na Fase 2; o servidor saiu no PR E3-2 (`sql/039`, workflow 42, DEC-251) | DEC-251 |
| 6.03 | Registrar como foi | Distância, tempo, esforço; sem GPS | T6; workflow 42 | T6 | pessoa, adolescente | 3 | desenhado na Fase 2; o servidor saiu no PR E3-2 (`sql/039`, workflow 42, DEC-251) | DEC-027 |
| 6.04 | Importar | Da Polar (entrega 3); os dados só para a própria pessoa; ver a seção 17 | T6, T11, V9; workflows 43, 45, 47 a 49 | T6, T11, V9 | pessoa, adolescente | 3 | desenhado na Fase 2 | DEC-075 a DEC-088 |
| 6.05 | Zonas pela fala e pelo esforço | As zonas pela fala e pelo esforço percebido; a frequência cardíaca por fórmula é opcional, com aviso | T5, PQ; workflow 42 | T5, PQ | pessoa, adolescente | 3 | desenhado na Fase 2; o servidor saiu no PR E3-2 (`sql/039`, workflow 42, DEC-251) | DEC-059 |
| 6.06 | Longão de 14 a 17 | O treino longo sobe no máximo 5% por vez | motor.md; workflow 42 | T5 (14 a 17) | adolescente | 3 | desenhado na Fase 2; o servidor saiu no PR E3-2 (`sql/039`, workflow 42, DEC-251) | DEC-059 |
| 6.07 | Teste de campo | Oferta única e opcional depois de 2 semanas: correr ou caminhar 12 minutos em ritmo confortável; só 18 ou mais e sem triagem positiva | entrada, "Aos poucos"; T5 | T5 | pessoa | 2 | desenhado na Fase 2; o servidor saiu na entrega 2 (`sql/038`, workflow 44: `/treino/teste-campo`, `/responder`, `/resultado`; a tela no `toada`); a oferta no Hoje espera a sessão da base chamar a `toada.teste_campo_oferta`, com o resultado virando a experiência de corrida | DEC-060, DEC-237 |

## 7. Bike

| # | Funcionalidade | O que faz | Onde | Tela | Quem | Entrega | Situação | DEC |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 7.01 | Plano de bike | Sessões da semana: tipo, tempo, intensidade; começa do maior treino recente | T, T5; workflow 42 (DEC-250) | T, T5 | pessoa, adolescente | 3 | desenhado na Fase 2; o servidor saiu no PR E3-2 (`sql/039`, workflow 42, DEC-251) | DEC-061, DEC-250, DEC-251 |
| 7.02 | Registrar o pedal | Rua, estrada, trilha, ergométrica, aula; distância, tempo, esforço | T6; workflow 42 | T6 | pessoa, adolescente | 3 | desenhado na Fase 2; o servidor saiu no PR E3-2 (`sql/039`, workflow 42, DEC-251) | DEC-251 |
| 7.03 | Importar | Da Polar (entrega 3), com a potência na bike; ver a seção 17 | T6, T11, V9; workflows 43, 45, 47 a 49 | T6, T11, V9 | pessoa, adolescente | 3 | desenhado na Fase 2 | DEC-075 a DEC-088 |

## 8. Evolução

| # | Funcionalidade | O que faz | Onde | Tela | Quem | Entrega | Situação | DEC |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 8.01 | Peso pela tendência | O peso do dia em segundo plano | E, E2; workflow 60 | E, E2 | pessoa, adolescente | 4 | desenhado na Fase 2 | DEC-027 |
| 8.02 | Cintura e gordura estimada | A cintura no ponto médio entre a última costela e o topo do osso do quadril; gordura pela fórmula da Marinha, nunca por foto; as outras medidas foram para E6 (16.01) | E2; workflow 60 | E2 | pessoa | 4 | desenhado na Fase 2 | DEC-029, DEC-066 |
| 8.03 | Constância semanal | Dias com treino na semana e no mês, sem contar dias seguidos | E | E | pessoa, adolescente | 4 | desenhado na Fase 2 | DEC-027 |
| 8.04 | Força, corrida e bike | Recordes, cargas, volume por semana; o maior treino dos últimos 30 dias | E3, E4 | E3, E4 | pessoa, adolescente | 4 | desenhado na Fase 2 | DEC-063 |
| 8.05 | Resumo da semana | Domingo às 19h: o que andou, o que travou, o que muda | E, E5; workflow 61 | E, E5 | pessoa, adolescente | 4 | desenhado na Fase 2 | DEC-028 |
| 8.06 | Ajuste da semana | Gasto real pelo peso depois de 3 semanas, até 150 kcal por semana, sem os dias incompletos; vira proposta | motor.md, peça 7; workflow 61 | E (a proposta) | rotina | 4 | desenhado na Fase 2 | DEC-029, DEC-062 |
| 8.07 | Ciclo menstrual | Opcional, para todas; explica disposição e o sobe e desce do peso; de 14 a 17, nunca ligado a meta | V6, H | V6, H | pessoa, adolescente | 4 | desenhado na Fase 2 | DEC-021 |
| 8.08 | Cintura no ponto médio | A cintura é medida desde o começo no ponto da faixa do NICE; o umbigo vira `abdomen`; quem mediu no umbigo começa uma série nova | V2, E2 | V2, E2 | pessoa | 1 | desenhado na Fase 2; a cintura no servidor saiu no PR 17b (`sql/022`, workflow 11, DEC-175), a tela no PR 18 | DEC-066, DEC-175 |
| 8.09 | Cintura pela altura | A cintura dividida pela altura, com a faixa e o aviso | E2, PQ; workflow 60 | E2, PQ | pessoa | 4 | desenhado na Fase 2 | DEC-063 |
| 8.10 | Carga da semana | A carga de cada sessão (esforço × minutos) de todas as modalidades, somada na semana e comparada com as 4 semanas anteriores | E4; workflow 44 | E4 | pessoa, adolescente | 4 | desenhado na Fase 2 | DEC-063 |
| 8.11 | Retorno do mês | O começo e o fim do mês (medidas, força, corrida, constância), o que foi difícil e o que muda, com "Aplicar" a proposta do mês | E8; workflow 66 | E8 | pessoa, adolescente | 4 | desenhado na Fase 2 | DEC-063 |
| 8.12 | Relatório para o profissional | A pessoa escolhe o que entra e baixa, para levar ao nutricionista, ao médico ou ao profissional de educação física | E8; workflow 66 | E8 | pessoa | 4 | desenhado na Fase 2 | DEC-063 |
| 8.13 | Testes repetidos | Flexões, prancha, caminhada de 1 km e cintura, a cada 4 semanas, opcionais, com a comparação; só 18 ou mais | E9; workflow 64 | E9 | pessoa | 4 | desenhado na Fase 2 | DEC-063 |

## 9. Avisos

| # | Funcionalidade | O que faz | Onde | Tela | Quem | Entrega | Situação | DEC |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 9.01 | Avisos no aparelho | Web Push com o app na Tela de Início; ligar e desligar por aparelho em V8, com o "Avisos ligados" | workflows 50 a 52 | V8 | pessoa, adolescente | 1 | desenhado na Fase 2; o servidor saiu no PR 25 (`sql/043`, workflows 50 a 52) e a tela no PR 26 (DEC-212) | DEC-212 |
| 9.02 | Limite e silêncio | Até 2 por dia (adultos), 1 de 14 a 17; nada à noite; das 21h às 8h até os horários serem confirmados | ia.md, seção 3; workflow 50 | V8 | rotina | 1 | desenhado na Fase 2; no ar com os PRs 25 e 26 (DEC-212) | DEC-028, DEC-062, DEC-212 |
| 9.03 | Lembrete de treino | 1 hora antes do horário de treinar | workflow 50 | V8, H | pessoa, adolescente | 2 | desenhado na Fase 2 | — |
| 9.04 | Quem some | Mensagem em 2 e 5 dias; silêncio depois de 7; e-mail se a pessoa permitiu | jornadas, jornada 6; workflow 50 | H (a volta) | pessoa, adolescente | 1 | desenhado na Fase 2 | DEC-028 |
| 9.05 | Bom dia | O plano do dia em duas frases; desligado por padrão | workflow 50 | V8, H | pessoa | 1 | desenhado na Fase 2 | DEC-028 |
| 9.06 | Água baixa, preparo de treino longo | Lembretes ligados ao dia. A água baixa (das 14h às 15h59, menos de 35% da meta) veio para a entrega 1; o preparo de treino longo continua na 3 | workflow 50 | V8, C7 | pessoa, adolescente | 1 (a água) e 3 | desenhado na Fase 2; a água saiu nos PRs 25 e 26 (DEC-212) | DEC-212 |

## 10. Você e privacidade

| # | Funcionalidade | O que faz | Onde | Tela | Quem | Entrega | Situação | DEC |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 10.01 | Corpo, objetivos, comida, treino | Ver e mudar tudo o que o Toada sabe; em V5, a experiência por modalidade, o maior treino recente e onde treina | V2 a V5 | V2, V3, V4, V5 | pessoa, adolescente | 1 | desenhado na Fase 2 | DEC-061 |
| 10.02 | Mudar de objetivo | Antes e depois, para confirmar | V3, P | V3, P | pessoa, adolescente | 1 | desenhado na Fase 2 | — |
| 10.03 | Saúde e segurança | Triagem, condições, remédios, lesões, gravidez; transtorno alimentar (já teve ou trata), histórico de peso (opcional) e suplementos com a dose | V6 | V6 | pessoa, adolescente | 1 | desenhado na Fase 2; as lesões, o histórico de peso e o "Já fui atendido" no servidor saíram no PR 17b (`sql/022`, workflow 11, DEC-175); a tela no PR 18 | DEC-022, DEC-056, DEC-061, DEC-062, DEC-175 |
| 10.04 | Avisos | Canal, limite, horários de silêncio, tipos | V8 | V8 | pessoa, adolescente | 1 | desenhado na Fase 2 | DEC-028 |
| 10.05 | Apps conectados | Conectar e desconectar a Polar; ver a seção 17 | V9, V9a, V9b; workflow 43 | V9, V9a, V9b | pessoa, adolescente | 3 | desenhado na Fase 2 | DEC-075, DEC-083, DEC-084, DEC-086, DEC-300 |
| 10.06 | Consentimentos e meus dados | Retirar cada consentimento, inclusive o dos dados de saúde, que se dá de novo na própria V10 (de 14 a 17, só se o próprio adolescente retirou); baixar todos os dados | V10; workflows 12 e 13 | V10 | pessoa, adolescente | 1 | no ar os workflows 12 e 13 (PR 8) e as telas reais (`app/voce/`, PR 9), fechadas até o Hoje (PR 20) | DEC-135, DEC-136 |
| 10.07 | Excluir a conta | 7 dias para desfazer pelo "Desfazer" do e-mail | V11, V11a; workflow 14 | V11, V11a | pessoa, adolescente | 1 | no ar o workflow 14 (PR 8) e as telas reais (`app/voce/` e `app/desfazer.html`, PR 9), fechadas até o Hoje (PR 20); "Mandar o e-mail de novo" no banco e no workflow 14 (PR 11a), a tela na entrada pelo código (PR 11b, DEC-141, DEC-142, DEC-144); a exclusão pedida pelo responsável no workflow 15, com o "Baixar meus dados" nos 7 dias pelo 13 (PR 11a) e na entrada (PR 11b) | DEC-030, DEC-135, DEC-136, DEC-141, DEC-142, DEC-143, DEC-144 |
| 10.08 | Foto do corpo | Só para 18 ou mais, por iniciativa da pessoa; nunca vai à IA; cifrada, sem lembrete; lado a lado só quando a pessoa pede | V2, E6 | V2, E6 | pessoa | 4 | desenhado na Fase 2 | DEC-029, DEC-066 |
| 10.09 | Aparência | O tema segue o aparelho; a pessoa pode fixar claro ou escuro | V14 | V14 | pessoa, adolescente | 1 | desenhado na Fase 2 | DEC-044 |

## 11. Modo adolescente e responsável

| # | Funcionalidade | O que faz | Onde | Tela | Quem | Entrega | Situação | DEC |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 11.01 | Modo adolescente | Sem perda de peso, déficit, peso-alvo, foto do corpo nem sal; configuração mais protetiva; sem calorias no Hoje; nas medidas, só a altura; sem testes; suplementos com resposta fixa | entrada; motor.md; ia.md | passo-2, H | adolescente | 1 | desenhado na Fase 2 (o começo; o resto em cada seção); no banco, as regras do começo (workflow 11); nas telas reais do começo (PR 7) | DEC-012, DEC-056, DEC-063, DEC-066, DEC-130, DEC-133 |
| 11.02 | Equações de energia para adolescentes | NASEM 2023, sem Mifflin-St Jeor | motor.md, peças 1 e 2 | PQ (14 a 17) | rotina | 1 | desenhado na Fase 2 | DEC-012 |
| 11.03 | Convite ao responsável | De 14 a 17; até confirmar, a IA, as fotos e os avisos ficam fechados | entrada, passo 15; workflow 15 | passo-17, R1 | adolescente, responsável | 1 | desenhado na Fase 2; no banco e no workflow 15 (PR 10); nas telas reais, o passo 17 e o e-mail com o código (PR 11), fechadas até o Hoje (PR 20) | DEC-012, DEC-035, DEC-137, DEC-138 |
| 11.04 | Área do responsável | A mesma de 14 a 17: vínculo, configurações, consentimentos, avisos, tempo de uso, encerrar; enviar e ver os exames (16.07, entrega 4; os mesmos textos fixos que o adolescente vê, DEC-206); os avisos de segurança chegam por um e-mail fixo, sem conteúdo de saúde (DEC-198); nunca a conversa com a Dani, a comida nem o peso (DEC-200) | R a R7 | R, R2, R3, R4, R5, R7 | responsável | 1 | desenhado na Fase 2; no banco e no workflow 15, a entrada, a área e a confirmação (PR 10); nas telas reais (`app/responsavel/`), a entrada, R, a confirmação e R2 só com a conta e as permissões (PR 11); o fluxo de R3 a R5 na árvore; no banco e nos workflows 15, 13, 14 e 02, as permissões, os ajustes, o tempo de uso, encerrar, excluir e os 90 dias sem responsável (PR 11a); nas telas reais, R2 com os ajustes, R3, R4 e R5 (encerrar e excluir), V12 com os ajustes e a contagem do tempo de uso com o aviso do limite no app (PR 11b); as respostas das Q-198 a Q-204: o tempo de uso por aparelho e por 14 dias, a saúde que o adolescente retirou fica com ele, o responsável novo dá de novo o que outro retirou (PR 11c); os exames (R7) na entrega 4; a assinatura (R6) saiu (DEC-150) | DEC-012, DEC-035, DEC-065, DEC-137, DEC-138, DEC-139, DEC-140, DEC-142, DEC-143, DEC-144, DEC-145, DEC-200, DEC-206 |
| 11.05 | Responsável na conta | Quem é, o estado do vínculo e o que ele vê (o vínculo, os avisos de segurança e os exames, DEC-206) e controla | V12 | V12 | adolescente | 1 | desenhado na Fase 2; no banco e no workflow 15, o estado do vínculo (PR 10); na tela real V12, o estado e "Reenviar convite" (PR 11); "Compartilhar com o responsável" saiu: o responsável não vê a conversa, a comida nem o peso, nem compartilhados (DEC-200); "Trocar e-mail" a qualquer hora, antes ou depois do vínculo confirmado (o convite com o código vai ao e-mail novo; depois do vínculo, a troca vale quando a pessoa do e-mail novo confirma, com as autorizações dela, e um aviso vai ao e-mail antigo, DEC-208); no banco (`sql/044`, a troca no estado `trocando`), no workflow 15 (o aviso ao e-mail antigo) e na tela real V12 ("Trocar e-mail" e a troca que espera), com os textos provisórios da Q-297 (DEC-213) | DEC-012, DEC-137, DEC-138, DEC-200, DEC-206, DEC-208, DEC-213 |
| 11.06 | Aos 18 anos | Avisa os dois, encerra o vínculo e oferece rever os objetivos | entrada | H (18 anos) | adolescente, responsável | 1 | desenhado na Fase 2; no banco, o fim do vínculo pela limpeza (PR 10); os avisos com o 50 | DEC-012, DEC-024, DEC-137 |
| 11.07 | IMC por idade, só para segurança | Calculado pela OMS e nunca mostrado; abaixo de −2 desvios, pausa e indica o pediatra | motor.md; workflows 21 e 64 | H (14 a 17) | rotina | 1 | desenhado na Fase 2 | DEC-066 |
| ~~11.08~~ | ~~O e-mail do responsável, trocado por ele~~ | Saiu: quem troca o e-mail do responsável é o adolescente, em V12, a qualquer hora (11.05, DEC-208); a área do responsável não tem "Trocar e-mail" (o desenho) | arvore.md (V12) | V12 | adolescente | 1 | saiu (09/12/2026) | DEC-207, DEC-208 |

## 12. Acesso por convite

O Toada é gratuito e só por convite (DEC-150): a assinatura saiu, e os itens 12.01 a 12.08 ficam riscados (os
protótipos deles continuam em `prototipo/`, fora do caminho). O fluxo do acesso está em [acesso.md](acesso.md).

| # | Funcionalidade | O que faz | Onde | Tela | Quem | Entrega | Situação | DEC |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| ~~12.01~~ | ~~Teste de 7 dias~~ | Sem cartão, tudo liberado; avisos nos dias 5 e 7 | assinatura.md; workflow 71 | V13, H | pessoa, adolescente | 1 | desenhado na Fase 2 (fora do caminho, DEC-150) | DEC-013, DEC-032 |
| ~~12.02~~ | ~~Assinar~~ | Mensal (R$ 19,90) ou anual (R$ 149,90); Pix ou cartão, pagos no Asaas | V13; workflow 70 | V13 | pessoa | 1 | desenhado na Fase 2 (fora do caminho, DEC-150) | DEC-013, DEC-014 |
| ~~12.03~~ | ~~O responsável paga~~ | De 14 a 17; o adolescente nunca vê o pagamento | R6; workflow 70 | R6 | responsável | 1 | desenhado na Fase 2 (fora do caminho, DEC-150) | DEC-024 |
| ~~12.04~~ | ~~Atraso~~ | 7 dias funcionando, avisos, depois pausa; volta ao pagar | assinatura.md; workflows 70 e 71 | V13, H | pessoa, responsável | 1 | desenhado na Fase 2 (fora do caminho, DEC-150) | DEC-014 |
| ~~12.05~~ | ~~Cancelar~~ | Vale até o fim do período pago; sem pressão para ficar; devolução inteira só nos 7 dias de arrependimento | V13; workflow 70 | V13 | pessoa, responsável | 1 | desenhado na Fase 2 (fora do caminho, DEC-150) | DEC-013, DEC-034 |
| ~~12.06~~ | ~~Trocar de plano ou de forma~~ | Plano no próximo ciclo; forma pela página do Asaas | V13; workflow 70 | V13 | pessoa, responsável | 1 | desenhado na Fase 2 (fora do caminho, DEC-150) | DEC-014 |
| ~~12.07~~ | ~~Pagamentos e recibos~~ | A lista com o recibo do Asaas | V13 | V13 | pessoa, responsável | 1 | desenhado na Fase 2 (fora do caminho, DEC-150) | DEC-014 |
| ~~12.08~~ | ~~Conta pausada~~ | Só para ver, baixar e excluir; os dados ficam 90 dias, com e-mails 30 e 7 dias antes | assinatura.md; workflow 71 | H (pausada), V13 | pessoa, adolescente | 1 | desenhado na Fase 2 (fora do caminho, DEC-150) | DEC-033 |
| 12.09 | Pedir para entrar | No site, o e-mail e "Tenho 14 anos ou mais"; a mesma resposta para qualquer e-mail; o e-mail de confirmação (24 horas) | [acesso.md](acesso.md); workflow 16 | passo-1 (o pedido no site: SI2 a SI5 de site.md, DEC-151) | pessoa, adolescente | 1 | no ar (o servidor no PR 14; o pedido no site em 06/12/2026, ligado ao workflow 16) | DEC-150, DEC-151 |
| 12.10 | Entrar depois do aceite | O e-mail de aceite abre o passo 1 com "Começar"; só o e-mail aceito recebe o código de conta nova; sem o link, o passo 1 tem "Pedir para entrar" | [acesso.md](acesso.md); [entrada.md](entrada.md); workflow 10 | passo-1, passo-15 | pessoa, adolescente | 1 | desenhado em 05/12/2026 (o fluxo); o servidor no PR 14 e a tela no PR 15 | DEC-150 |

## 13. Administrador

| # | Funcionalidade | O que faz | Onde | Tela | Quem | Entrega | Situação | DEC |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 13.01 | Entrada do administrador | Senha, código no e-mail, aparelho lembrado, bloqueio, registro; o primeiro acesso e "Esqueci a senha" pelo código; o e-mail do segredo `ADMIN_EMAIL` | [administrador.md](administrador.md); workflow 75 (PR 12) | AE | Jean | 1 | no ar o workflow 75, o `013_admin_entrada` e as telas AE e AH (`app/admin/`; o Hoje, por enquanto, só com "Sair"), PRs 12 e 13 | DEC-025, DEC-146, DEC-147 |
| 13.02 | Hoje do administrador | Falhas, os pedidos de acesso que esperam, números do dia e do mês, custo de IA | administrador.md; workflow 76 | AH | Jean | 1 | desenhado na Fase 2 | DEC-025 |
| 13.03 | Pessoas | Busca, ficha sem conteúdo de saúde, ações com nível de confirmação; a pausa e a volta de quem tem de 14 a 17 avisam também o responsável confirmado, sem o motivo | administrador.md; workflow 76 | AP, AP2 | Jean | 1 | desenhado na Fase 2 | DEC-025, DEC-160 |
| ~~13.04~~ | ~~Assinaturas~~ | Receita, testes convertidos, atrasos, cancelamentos | administrador.md; workflow 76 | AA, AA2 | Jean | 1 | desenhado na Fase 2 (fora do caminho, DEC-150) | DEC-025 |
| 13.05 | Custo de IA | Por função, modelo e pessoa; preço por milhão ajustável | administrador.md; workflow 77 | AI, AI2 | Jean | 1 | desenhado na Fase 2 | DEC-025 |
| 13.06 | Falhas | O único lugar dos avisos de falha | administrador.md; workflow 01 | AF, AF2 | Jean | 1 | desenhado na Fase 2 | DEC-018 |
| 13.07 | Segurança em número | Alertas por tipo e semana, sem pessoa; menos de 5 aparece como "menos de 5"; com energia baixa, valor crítico de exame, teto de suplemento e IMC por idade | administrador.md | AS | Jean | 1 | desenhado na Fase 2; a contagem no servidor saiu no PR 19a (`sql/024`, DEC-180) | DEC-025, DEC-055, DEC-056, DEC-065, DEC-066, DEC-180 |
| 13.08 | Textos fixos | Versões das mensagens de segurança e das palavras de risco; rascunho e "Publicar"; com os textos novos: exames por marcador, valor crítico, B12, gestação, teto de suplemento, energia baixa | administrador.md | AT, AT2 | Jean | 1 | desenhado na Fase 2; os textos de segurança e as listas de risco no banco saíram no PR 19a (`sql/024`, DEC-180) | DEC-011, DEC-025, DEC-054, DEC-055, DEC-056, DEC-064, DEC-065, DEC-180 |
| 13.09 | Chaves | Desligar a foto numa emergência de custo; a chave Modo profissional (15.04) | administrador.md; workflow 76 | AY3 | Jean | 1 | desenhado na Fase 2 | DEC-025, DEC-052 |
| 13.10 | Pedidos de acesso | Os pedidos confirmados, do mais antigo para o mais novo, só com o e-mail e a data; "Aceitar" (nível 1) e "Recusar" (nível 2); o número em "Espera por você" | [administrador.md](administrador.md); [acesso.md](acesso.md); workflow 76 | AH (o número; a lista AQ ganha tela no PR 15) | Jean | 1 | desenhado em 05/12/2026 (o fluxo); o servidor no PR 14 e a tela no PR 15 | DEC-150 |

## 14. Sistema

| # | Funcionalidade | O que faz | Onde | Tela | Quem | Entrega | Situação | DEC |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 14.01 | Porteiro | Confere a sessão em todo pedido do app | workflow 03 | passo-15 (sessão acabou) | rotina | 1 | no ar | DEC-005, DEC-106, DEC-125 |
| 14.02 | Ligação com o GitHub | Cópia diária dos workflows e publicação no Merge; os SQL aplicados pelo workflow 00 | workflow 00; Actions | AY | rotina | 1 | no ar | DEC-005, DEC-106 |
| 14.03 | Limpeza | Sessões, códigos e contas excluídas depois de 7 dias | workflow 02 | AY | rotina | 1 | no ar (as regras da conta, no `004_conta`; as dos outros grupos entram com as tabelas deles) | DEC-030, DEC-106, DEC-125 |
| 14.04 | Registro de falhas | Só o tipo do erro, sem dado de saúde | workflow 01 | AF | rotina | 1 | no ar | DEC-018, DEC-106 |
| 14.05 | Custo de IA por chamada | Tokens e custo de cada chamada, sem o texto | workflows 20, 31, 50, 61, 64, 65, 66 e 77 | AI | rotina | 1 | desenhado na Fase 2 | DEC-025 |

## 15. Base profissional e Modo profissional

| # | Funcionalidade | O que faz | Onde | Tela | Quem | Entrega | Situação | DEC |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 15.01 | Base técnica | Os protocolos de nutrição e de treino e o catálogo em `conhecimento/`, com id, versão, para quem vale, regras, fontes e estado; assinados por CRN e CREF; revisão a cada mudança e uma vez por ano | [arquitetura.md](arquitetura.md), "A base técnica" | AR | Jean | 1 | desenhado na Fase 2 | DEC-051, DEC-058 |
| 15.02 | Publicar o conhecimento | No Merge, os arquivos de `conhecimento/` vão ao banco; só `estado: aprovado` vale para o motor e para a Dani; o rascunho fica guardado | workflow 04; Action "Publicar no banco e no n8n" | AR | rotina | 1 | no ar | DEC-051, DEC-124 |
| 15.03 | A Dani consulta a base | Antes de responder, busca nos protocolos aprovados, explica com eles, cita o protocolo e nunca sai dele; sem protocolo, as regras fixas e o profissional | ia.md; workflow 24 | P, PQ | pessoa, adolescente | 1 | desenhado na Fase 2; a busca no servidor saiu no PR 19a (o 24, `sql/024`, DEC-180) | DEC-053, DEC-180 |
| 15.04 | Modo profissional | Chave geral, desligada no começo, que só o Jean liga (nível 3); mostra quantos itens têm protocolo aprovado e quais ficam escondidos | administrador.md, Sistema › Chaves; workflow 76 | AY3 | Jean | 1 | desenhado na Fase 2 | DEC-052 |
| 15.05 | Protocolos e Amostras | A lista por área com o estado, a versão, quem aprovou e quando; dentro, o texto, as versões e as Amostras dos cenários; aprovar é no GitHub | administrador.md, Protocolos; workflow 78 | AR, AR2 | Jean | 1 | desenhado na Fase 2; o servidor no PR 16 (workflow 78, `sql/017`) | DEC-051, DEC-058, DEC-067, DEC-158 |
| 15.06 | Cenários de personas | De 10 a 15 personas com o resultado esperado; toda mudança de protocolo roda os cenários antes do Merge | `cenarios.md`; workflow 78 | AR2 | rotina | 1 | desenhado na Fase 2 | DEC-067 |
| 15.07 | Plano de refeições com substituições | No Modo profissional, as ideias de refeição viram o plano de refeições com os equivalentes e as substituições | C9; workflow 35 | C9 | pessoa | 4 | desenhado na Fase 2 | DEC-052, DEC-063 |
| 15.08 | Proteína por refeição | No Modo profissional, a proteína por refeição vira meta | C8, C9; workflows 34 e 35 | C8, C9 | pessoa | 4 | desenhado na Fase 2 | DEC-052, DEC-063 |
| 15.09 | Micronutrientes em miligramas | Ferro, cálcio, vitamina D, B12, folato, sódio, potássio, magnésio, zinco e fibra, com a faixa de erro e "base completa" ou "base incompleta"; pelas DRIs | C10; workflow 36 | C10 | pessoa | 4 | desenhado na Fase 2 | DEC-052, DEC-064 |
| 15.10 | Sódio em número | O sódio em miligramas, além da lupa | C10; workflow 36 | C10 | pessoa | 4 | desenhado na Fase 2 | DEC-064 |
| 15.11 | Dose de suplemento | A dose sai do protocolo do CRN; o teto continua por cima | P; ia.md | P (Modo profissional) | pessoa | 4 | desenhado na Fase 2 | DEC-052, DEC-056 |
| 15.12 | Maratona e ultra | Planos acima de 21 km, só com plano assinado pelo CREF | T5; workflow 40 | T5 (Modo profissional) | pessoa | 4 | desenhado na Fase 2 | DEC-052, DEC-059 |
| 15.13 | Dobras uma a uma | As dobras, a equação e o avaliador (CRN ou CREF) | E6; workflow 64 | E6 (Modo profissional) | pessoa | 4 | desenhado na Fase 2 | DEC-052, DEC-066 |
| 15.14 | Sugestão por exame | Sugestão de comida ou de suplemento por causa de um exame, com protocolo do CRN | E7; workflow 65 | C10 (Modo profissional), E7 | pessoa | 4 | desenhado na Fase 2 | DEC-052, DEC-065 |
| 15.15 | Acréscimo da gestação | O acréscimo de energia na gestação e na lactação, por regra fixa do protocolo assinado | C8; workflow 34 | C8 (Modo profissional) | pessoa | 4 | desenhado na Fase 2 | DEC-052, DEC-054 |

## 16. Medidas e exames

| # | Funcionalidade | O que faz | Onde | Tela | Quem | Entrega | Situação | DEC |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 16.01 | Medidas do corpo | As medidas que a pessoa escolhe (cintura sugerida a todos de 18 ou mais; abdômen, quadril, pescoço, tórax, braço, antebraço, coxa e panturrilha disponíveis), com o guia de como medir e o lado guardado; "mudou" só acima de 2 cm na tendência de 3 medidas; de 14 a 17, só a altura | E6; workflow 64 | E6 | pessoa, adolescente | 4 | desenhado na Fase 2 | DEC-066 |
| 16.02 | Bioimpedância pela foto | "Importar relatório": a pessoa confere cada número e salva; a foto é apagada; sem idade metabólica, tipo físico nem escore; só 18 ou mais | E6, E6a; workflow 64 | E6, E6a | pessoa | 4 | desenhado na Fase 2 | DEC-066 |
| 16.03 | Dobras como resultado | Fora do Modo profissional, só o resultado, como gordura informada | E6; workflow 64 | E6 | pessoa | 4 | desenhado na Fase 2 | DEC-066 |
| 16.04 | Enviar exame | Só por iniciativa da pessoa (a Dani nunca pede); o laudo é lido, a pessoa confere cada valor e salva, e o arquivo é apagado | E7, E7a; workflow 65 | E7, E7a | pessoa | 4 | desenhado na Fase 2 | DEC-065 |
| 16.05 | Exames por marcador | A linha do tempo de cada marcador com a faixa do laudo e o texto fixo (o que mede, o que mexe nele, o profissional), sem "você tem"; o exame e o diário lado a lado, sem sugestão; testosterona e estradiol sem faixa nem texto | E7, E7b; workflows 36 e 65 | E7, E7b | pessoa | 4 | desenhado na Fase 2 | DEC-064, DEC-065 |
| 16.06 | Valor crítico e fora da faixa | Valor crítico confirmado: mensagem fixa, médico na hora e pausa das metas até a pessoa dizer que foi atendida; fora da faixa sem ser crítico: mostra e indica o profissional, e com TFG, glicemia ou HbA1c pergunta de novo as condições e tira o déficit | E7; workflows 21 e 65 | E7 | pessoa | 4 | desenhado na Fase 2 | DEC-065 |
| 16.07 | Exame de 14 a 17 pelo responsável | Só o responsável envia, com indicação ao pediatra ou hebiatra, sem hormônios; o laudo vai à IA só para ser lido, como o de adulto, e a Dani não conversa sobre ele (DEC-209); fora da primeira entrega dessa faixa; o responsável vê os mesmos textos fixos que o adolescente (DEC-206) | R, R7, V12; workflow 65 | R, R7, V12 | responsável, adolescente | 4 | desenhado na Fase 2 | DEC-064, DEC-065, DEC-069, DEC-206, DEC-209 |

## 17. Relógios (a Polar)

O levantamento está em [integracoes-relogios.md](../pesquisa/integracoes-relogios.md). A Polar entra na entrega 3. A
Zepp, desenhada igual para a entrega 6 (DEC-084), saiu (DEC-203): a parceria dela só aceita empresa, e o Toada não tem
CNPJ; quem usa Amazfit registra à mão. Onde um item abaixo ainda cita um dado só da Zepp, ele fica só como registro.

| # | Funcionalidade | O que faz | Onde | Tela | Quem | Entrega | Situação | DEC |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 17.01 | Conectar a Polar | OAuth 2.0 pela AccessLink, com o consentimento próprio; 4 toques no Toada | V9, V9a; workflow 43 | V9, V9a | pessoa, adolescente | 3 | desenhado na Fase 2 | DEC-075, DEC-086, DEC-300, DEC-304 |
| ~~17.02~~ | ~~Conectar a Zepp~~ | Saiu: a parceria da Zepp só aceita empresa, e o Toada não tem CNPJ; quem usa Amazfit registra à mão | V9, V9a; workflows 43 e 46 | V9, V9a | pessoa, adolescente | 6 | desenhado na Fase 2 (fora do caminho, DEC-203) | DEC-075, DEC-084, DEC-203 |
| 17.03 | Consentimento de cada relógio | Lista todos os dados que entram, para quê, a fonte e a Anthropic como destino (DEC-186); um botão só | V9a; workflows 12 e 43 | V9a | pessoa, adolescente | 3 | desenhado na Fase 2 | DEC-086, DEC-300 |
| 17.04 | Adolescente conecta sozinho | De 14 a 17, sem autorização do responsável; vê pelas regras do modo adolescente | V9a | V9a | adolescente | 3 | desenhado na Fase 2 | DEC-083, DEC-300, DEC-304 |
| 17.05 | Desconectar | Revoga no fabricante, apaga o token na hora e deixa escolher entre manter ou apagar os dados importados | V9b; workflow 43 | V9b | pessoa, adolescente | 3 | desenhado na Fase 2 | DEC-086, DEC-300 |
| 17.06 | A fonte em todo dado | "Polar" ao lado de todo número que veio do relógio, no PQ e na fala da Dani (acordo da API da Polar) | todas as telas; dados.md (`fonte`) | T11, E4, T7 | pessoa, adolescente | 3 | desenhado na Fase 2 | DEC-085 |
| 17.07 | Treino importado | Treino, amostras, zonas e rota chegam sozinhos pelo webhook (as voltas e os arquivos FIT, TCX e GPX, num PR seguinte) | T6, T7; workflow 45 | T6, T7 | pessoa, adolescente | 3 | desenhado na Fase 2 | DEC-082, DEC-301 |
| 17.08 | Juntar treinos repetidos | O digitado e o importado (ou de dois relógios) viram um registro só; na dúvida, a Dani pergunta | T6, H; o banco (`sql/049`, os gatilhos; `sql/050`, a pergunta); workflow 47; motor.md, peça 15 | T6 | pessoa, adolescente | 3 | desenhado na Fase 2 | DEC-087, DEC-302, DEC-303 |
| 17.09 | Gasto com os dois números | O do Toada (com os dados reais) e o do relógio, com a fonte; combinados pela regra do protocolo; de 14 a 17, nenhum | T11; o banco (`sql/049`, `toada.gasto_atividade`); motor.md, peça 16 | T11 | pessoa | 3 | desenhado na Fase 2 | DEC-081, DEC-302 |
| 17.10 | Análise da sessão | Compara com as sessões parecidas e diz o que mudou acima da menor mudança que importa, com o que explica | T11; workflow 48 e o banco (`sql/052`); ia.md, seção 10 | T11 | pessoa, adolescente | 3 | desenhado na Fase 2 | DEC-088, DEC-305 |
| 17.11 | Evolução da corrida e da bike | FC no mesmo ritmo, cadência, passada, potência, Running Index e VO2 máx como tendência | E4; workflow 62 | E4 | pessoa, adolescente | 4 | desenhado na Fase 2 | DEC-088 |
| 17.12 | Sono, recuperação e o dia | Sono (com as fases e a nota), VFC, FC de repouso, respiração, Nightly Recharge, "bateria do corpo", passos, FC de 24 h, SleepWise, estresse | H, P; workflows 45 e 49 | T11, H | pessoa, adolescente | 3 | desenhado na Fase 2 | DEC-082 |
| 17.13 | A Dani cruza os dados | As associações de cada dado, com a confiança, sempre sem diagnosticar | P, T11; ia.md, seção 11 | P, T11 | pessoa, adolescente | 3 | desenhado na Fase 2 | DEC-082 |
| 17.14 | SpO2, ECG e temperatura | Entram e ficam para a pessoa; o Toada não lê o traçado do ECG nem classifica o ritmo | V9b; workflow 49 | V9b | pessoa, adolescente | 3 | desenhado na Fase 2 | DEC-082 |
| 17.15 | Padrões de risco do relógio | SpO2 baixa repetida, FC de repouso alta por 3 noites, ritmo irregular indicado pelo relógio: mensagem fixa indicando o médico, sem alarme | H; workflow 47 e o banco (`sql/050`, a FC de repouso; a SpO2 e o ritmo esperam o dado); motor.md, peça 17 | H (relógio) | pessoa, adolescente | 3 | desenhado na Fase 2 | DEC-082, DEC-303 |
| 17.16 | Sinais do deload com o relógio | VFC e FC de repouso contra a linha de base, FC maior no mesmo ritmo | T10; workflow 44 | T10 | pessoa, adolescente | 3 | desenhado na Fase 2 | DEC-082, DEC-088 |
| 17.17 | Conferência diária | O que o webhook perdeu, os dados sem webhook, as autorizações a vencer, o webhook desligado | workflow 49 | AG | rotina | 3 | desenhado na Fase 2 | DEC-084 |
| 17.18 | Relógios no administrador | O estado de cada fabricante, as entregas, as falhas, o limite de uso e as conexões, sem dado de saúde | Administrador; workflow 76 | AG, AG2 | Jean | 3 | desenhado na Fase 2 | DEC-084 |

## O que o Toada não faz (decidido)

- Preço, assinatura ou plano pago (DEC-150).
- Recurso social: treinar junto, encontros, ranking (DEC-017).
- Gravar a corrida com GPS (DEC-027).
- WhatsApp ou Telegram para avisos; avisos de falha fora da área do administrador (DEC-018, DEC-028).
- Guardar a foto do prato (DEC-029).
- Estimar gordura por foto (DEC-029).
- Foto do corpo de 14 a 17 anos; meta de perda de peso, déficit ou sal de 14 a 17 (DEC-012, DEC-029).
- Contar dias seguidos (DEC-027).
- Pedir exame; guardar o arquivo do laudo ou a foto do relatório de bioimpedância; dizer "você tem" sobre um exame
  (DEC-065, DEC-066).
- Mandar a foto do corpo à IA (DEC-066).
- Guardar "idade metabólica", "tipo físico" ou "escore" da bioimpedância (DEC-066).
- "Plano alimentar", "cardápio" ou "dieta", dose de suplemento, maratona e ultra fora do Modo profissional (DEC-052,
  DEC-056, DEC-059).
- Um protocolo passar por cima dos limites fixos ou das regras de 14 a 17 (DEC-051).
- Usar a PAR-Q+ sem a licença (DEC-061).
- Integrar outro relógio ou app além da Polar: sem Zepp, sem Strava, sem Atalho do iPhone, sem Apple Saúde (DEC-075 a
  DEC-077, DEC-203).
- Diagnosticar pelos dados do relógio, ler o traçado do ECG ou dar alarme por um número do relógio (DEC-082).
- Usar a razão de carga do relógio como risco de lesão (DEC-063).

## Questões abertas para o Jean

Nenhuma. As questões de produto da Fase 1 estão zeradas (DEC-032 a DEC-035), e as da frente profissional viraram as
DEC-051 a DEC-067.
