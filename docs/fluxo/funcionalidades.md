# Funcionalidades

A lista única de tudo o que o Boora faz (DEC-026), com a entrega de cada item. Escrita em 19/11/2026, a partir do
esqueleto completo (DEC-010). Sem visual (ver [LEIA-ME.md](LEIA-ME.md)).

- **Quando muda:** todo PR que acrescenta, tira ou muda uma funcionalidade atualiza esta lista no mesmo PR (DEC-026).
  Um número que sai fica riscado e não é reaproveitado.
- **O detalhe** de cada item está no documento citado na coluna "Onde". As telas (H, C2, V13...) são as de
  [arvore.md](arvore.md); os workflows (pelo número) são os de [arquitetura.md](arquitetura.md).
- **Entrega** (DEC-027): **1** base (com assinatura e administrador) · **2** musculação · **3** corrida, caminhada e bike
  · **4** evolução · **5** voz e integrações.
- **Situação:** **desenhado** (o fluxo, Fase 1) → **desenhado na Fase 2** (as telas no protótipo, `docs/design/telas.md`)
  → "no ar" quando for implementado.
- **Quem:** pessoa (18 ou mais) · adolescente (14 a 17) · responsável · Jean · rotina (relógio do n8n).

## 1. Começo e conta

| # | Funcionalidade | O que faz | Onde | Quem | Entrega | Situação | DEC |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1.01 | Abrir direto no começo | O site abre no começo do app; sem página de venda | [entrada.md](entrada.md), passo 1 | pessoa, adolescente | 1 | desenhado na Fase 2 | DEC-023 |
| 1.02 | Idade mínima | Abaixo de 14, não segue e não guarda nada; de 14 a 17, modo adolescente | entrada, passo 2 | pessoa, adolescente | 1 | desenhado na Fase 2 | DEC-012 |
| 1.03 | Consentimento por finalidade | O essencial no começo (saúde, com a OpenAI citada); fotos, avisos e integrações antes do uso | entrada, passo 3 | pessoa, adolescente | 1 | desenhado na Fase 2 (o essencial; os outros nas seções 2 a 6) | DEC-012, DEC-016 |
| 1.04 | Perguntas do começo | Nome, objetivo, modalidades, experiência, dias, corpo, rotina, em uns 2 minutos | entrada, passos 4 a 10 | pessoa, adolescente | 1 | desenhado na Fase 2 | DEC-027 |
| 1.05 | Peso com "não sei agora" | As metas esperam e a IA pergunta no dia seguinte | entrada, passo 9 | pessoa, adolescente | 1 | desenhado na Fase 2 | DEC-027 |
| 1.06 | Triagem de segurança | Situações que pedem liberação médica; modo cuidado | entrada, passo 11 | pessoa, adolescente | 1 | desenhado na Fase 2 | DEC-027 |
| 1.07 | Proposta inicial no aparelho | Gasto, metas e uma primeira semana de modelo pronto, sem nada sair do aparelho | entrada, passo 12 | pessoa, adolescente | 1 | desenhado na Fase 2 | DEC-027 |
| 1.08 | Entrar pelo código no e-mail | Código de 6 dígitos; cria a conta e começa o teste | entrada, passos 13 e 14; workflow 10 | pessoa, adolescente | 1 | desenhado na Fase 2 | DEC-027 |
| 1.09 | Entrar com Apple ou Google | Troca os passos 13 e 14 por 1 toque | entrada, passo 13; workflow 10 | pessoa, adolescente | 5 | desenhado | DEC-027 |
| 1.10 | Perguntas aos poucos | No máximo uma por dia, com motivo e saída ("Agora não", "Prefiro não dizer") | entrada, "Aos poucos" | pessoa, adolescente | 1 | desenhado | DEC-027 |
| 1.11 | Instalar na Tela de Início | Explicado depois do primeiro registro | entrada; [jornadas.md](jornadas.md), jornada 1 | pessoa, adolescente | 1 | desenhado | — |

## 2. Hoje e a IA

| # | Funcionalidade | O que faz | Onde | Quem | Entrega | Situação | DEC |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 2.01 | Hoje | O que espera a pessoa, a mensagem do dia, o treino, comida e água; a ação principal muda com o momento | H; workflow 23 | pessoa, adolescente | 1 | desenhado | DEC-006, DEC-007, DEC-027 |
| 2.02 | Conversa com a IA | A 1 toque de qualquer tela, sem ser seção; sabe de onde a pessoa veio | P; workflow 20 | pessoa, adolescente | 1 | desenhado | DEC-007 |
| 2.03 | Nome próprio da IA | Nunca "personal trainer" nem "treinador" no que a pessoa lê | [ia.md](ia.md) | pessoa, adolescente | 1 | desenhado | DEC-008 |
| 2.04 | Tom parceiro, ajustável | Ajusta pela experiência e pelo pedido da pessoa; se adapta com o tempo, sem forçar | ia.md, seção 4 | pessoa, adolescente | 1 | desenhado | DEC-009, DEC-020 |
| 2.05 | Registrar pela conversa | "Comi um pão com ovo" vira registro, com "Desfazer" | P; workflow 20 | pessoa, adolescente | 1 | desenhado | DEC-028 |
| 2.06 | Propostas para aplicar | Mudanças de meta e de plano viram proposta com o porquê; uma por vez | P, H; workflow 22 | pessoa, adolescente | 1 | desenhado | DEC-028 |
| 2.07 | Memória que a pessoa vê | Fatos curtos com data e origem; a pessoa apaga | V7 | pessoa, adolescente | 1 | desenhado | — |
| 2.08 | Conferência de segurança | Limites e palavras de risco por regra fixa, antes de qualquer número | [motor.md](motor.md), peça 4; workflow 21 | rotina | 1 | desenhado | DEC-011 |
| 2.09 | Mensagens de segurança fixas | Texto escrito e revisado por gente; a IA só decide quando usar | ia.md, seção 7 | pessoa, adolescente | 1 | desenhado | DEC-011 |
| 2.10 | Funções limitadas | Gravidez, doença renal e insulina: sem déficit, sal nem proteína alta; sempre o médico | ia.md, seção 7; motor.md | pessoa | 1 | desenhado | DEC-022 |

## 3. Comida

| # | Funcionalidade | O que faz | Onde | Quem | Entrega | Situação | DEC |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 3.01 | Comida do dia | As refeições, o total e as metas | C | pessoa, adolescente | 1 | desenhado | — |
| 3.02 | Refeição por foto | A IA reconhece os itens e as porções; a base calcula; "conferir e Salvar" | C2, C3; workflow 31 | pessoa, adolescente | 1 | desenhado | DEC-016, DEC-027, DEC-029 |
| 3.03 | "~650 kcal" e a faixa ao tocar | Calorias da foto como número aproximado | C3 | pessoa, adolescente | 1 | desenhado | DEC-019 |
| 3.04 | Pergunta do óleo | Só quando a IA suspeita de fritura ou molho | C3 | pessoa, adolescente | 1 | desenhado | DEC-027 |
| 3.05 | Foto apagada | A foto do prato é apagada depois da estimativa | workflow 31 | rotina | 1 | desenhado | DEC-029 |
| 3.06 | Código de barras | Lê o código no Safari e busca o produto | C2, C4; workflow 32 | pessoa, adolescente | 1 | desenhado | — |
| 3.07 | Foto da tabela nutricional | Quando o código não está na base; entra na base própria | C4; workflow 32 | pessoa, adolescente | 1 | desenhado | DEC-030 |
| 3.08 | Busca e repetir | Buscar na TACO e no Open Food Facts; repetir uma refeição recente | C2; workflow 30 | pessoa, adolescente | 1 | desenhado | DEC-030 |
| 3.09 | Registrar falando | A voz vira texto e segue o caminho da conversa | C2; workflow 30 | pessoa, adolescente | 5 | desenhado | DEC-010 |
| 3.10 | Metas do dia | Calorias, proteína, carboidrato e gordura, com de onde vieram e o piso | C8; workflow 34 | pessoa, adolescente | 1 | desenhado | DEC-029 |

## 4. Água e sal

| # | Funcionalidade | O que faz | Onde | Quem | Entrega | Situação | DEC |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 4.01 | "+ água" | Um toque registra o copo ou a garrafa de sempre | H, C7; workflow 33 | pessoa, adolescente | 1 | desenhado | — |
| 4.02 | Meta de água do dia | Base, treino e calor, com o motivo e um teto | C7; workflow 34 | pessoa, adolescente | 1 | desenhado | — |
| 4.03 | Clima do dia | O calor da cidade entra na meta de água | workflow 63 | rotina | 3 | desenhado | — |
| 4.04 | Sugestão de sal | Só com treino longo ou calor, saúde respondida e sem impedimento; nunca de 14 a 17 | T5, C7; motor.md | pessoa | 3 | desenhado | DEC-029 |

## 5. Musculação

| # | Funcionalidade | O que faz | Onde | Quem | Entrega | Situação | DEC |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 5.01 | Plano de musculação | Divisão, exercícios, séries, cargas; a IA monta dentro de regras fixas | T, T9; workflow 40 | pessoa, adolescente | 2 | desenhado | — |
| 5.02 | Treino de hoje | A lista e "como você está?"; versão mais leve se preciso | T2 | pessoa, adolescente | 2 | desenhado | — |
| 5.03 | Treino em andamento | "Feita" com a carga sugerida; descanso; trocar exercício; "Senti dor" | T3; workflow 41 | pessoa, adolescente | 2 | desenhado | — |
| 5.04 | Fim do treino | Resumo, recordes, "como foi?" | T4 | pessoa, adolescente | 2 | desenhado | — |
| 5.05 | Histórico e exercício | Sessões passadas; como fazer; cargas de cada exercício | T7, T8 | pessoa, adolescente | 2 | desenhado | — |
| 5.06 | Progressão mais lenta de 14 a 17 | Sem teste de carga máxima nem série até a falha | motor.md, peça 5 | adolescente | 2 | desenhado | DEC-012 |

## 6. Corrida e caminhada

| # | Funcionalidade | O que faz | Onde | Quem | Entrega | Situação | DEC |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 6.01 | Plano de corrida | Sessões da semana; nenhum treino muito maior que o mais longo dos últimos 30 dias | T, T5; workflow 40 | pessoa, adolescente | 3 | desenhado | — |
| 6.02 | Preparo do dia | Comida, água e sal (se cabe) antes de um treino longo | T5 | pessoa, adolescente | 3 | desenhado | — |
| 6.03 | Registrar como foi | Distância, tempo, esforço; sem GPS | T6; workflow 42 | pessoa, adolescente | 3 | desenhado | DEC-027 |
| 6.04 | Importar | Strava e Atalhos do iPhone; os dados só para o próprio atleta | T6, V9; workflow 43 | pessoa, adolescente | 5 | desenhado | DEC-030 |

## 7. Bike

| # | Funcionalidade | O que faz | Onde | Quem | Entrega | Situação | DEC |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 7.01 | Plano de bike | Sessões da semana: tipo, tempo, intensidade | T, T5; workflow 40 | pessoa, adolescente | 3 | desenhado | — |
| 7.02 | Registrar o pedal | Rua, estrada, trilha, ergométrica, aula; distância, tempo, esforço | T6; workflow 42 | pessoa, adolescente | 3 | desenhado | — |
| 7.03 | Importar | Strava e Atalhos do iPhone | T6, V9; workflow 43 | pessoa, adolescente | 5 | desenhado | DEC-030 |

## 8. Evolução

| # | Funcionalidade | O que faz | Onde | Quem | Entrega | Situação | DEC |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 8.01 | Peso pela tendência | O peso do dia em segundo plano | E, E2; workflow 60 | pessoa, adolescente | 4 | desenhado | DEC-027 |
| 8.02 | Medidas e gordura estimada | Cintura e as outras; gordura pela fórmula da Marinha, nunca por foto | E2; workflow 60 | pessoa | 4 | desenhado | DEC-029 |
| 8.03 | Constância semanal | Dias com treino na semana e no mês, sem contar dias seguidos | E | pessoa, adolescente | 4 | desenhado | DEC-027 |
| 8.04 | Força, corrida e bike | Recordes, cargas, volume por semana | E3, E4 | pessoa, adolescente | 4 | desenhado | — |
| 8.05 | Resumo da semana | Domingo às 19h: o que andou, o que travou, o que muda | E, E5; workflow 61 | pessoa, adolescente | 4 | desenhado | DEC-028 |
| 8.06 | Ajuste da semana | Gasto real pelo peso depois de 3 semanas, até 150 kcal por semana; vira proposta | motor.md, peça 7; workflow 61 | rotina | 4 | desenhado | DEC-029 |
| 8.07 | Ciclo menstrual | Opcional, para todas; explica disposição e o sobe e desce do peso; de 14 a 17, nunca ligado a meta | V6, H | pessoa, adolescente | 4 | desenhado | DEC-021 |

## 9. Avisos

| # | Funcionalidade | O que faz | Onde | Quem | Entrega | Situação | DEC |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 9.01 | Avisos no aparelho | Web Push com o app na Tela de Início | workflows 50 a 52 | pessoa, adolescente | 1 | desenhado | — |
| 9.02 | Limite e silêncio | Até 2 por dia (adultos), 1 de 14 a 17; nada à noite | ia.md, seção 3; workflow 50 | rotina | 1 | desenhado | DEC-028 |
| 9.03 | Lembrete de treino | 1 hora antes do horário de treinar | workflow 50 | pessoa, adolescente | 2 | desenhado | — |
| 9.04 | Quem some | Mensagem em 2 e 5 dias; silêncio depois de 7; e-mail se a pessoa permitiu | jornadas, jornada 6; workflow 50 | pessoa, adolescente | 1 | desenhado | DEC-028 |
| 9.05 | Bom dia | O plano do dia em duas frases; desligado por padrão | workflow 50 | pessoa | 1 | desenhado | DEC-028 |
| 9.06 | Água baixa, preparo de treino longo | Lembretes ligados ao dia | workflow 50 | pessoa, adolescente | 3 | desenhado | — |

## 10. Você e privacidade

| # | Funcionalidade | O que faz | Onde | Quem | Entrega | Situação | DEC |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 10.01 | Corpo, objetivos, comida, treino | Ver e mudar tudo o que o Boora sabe | V2 a V5 | pessoa, adolescente | 1 | desenhado | — |
| 10.02 | Mudar de objetivo | Antes e depois, para confirmar | V3, P | pessoa, adolescente | 1 | desenhado | — |
| 10.03 | Saúde e segurança | Triagem, condições, remédios, lesões, gravidez | V6 | pessoa, adolescente | 1 | desenhado | DEC-022 |
| 10.04 | Avisos | Canal, limite, horários de silêncio, tipos | V8 | pessoa, adolescente | 1 | desenhado | DEC-028 |
| 10.05 | Integrações | Conectar e desconectar o Strava e os Atalhos | V9 | pessoa, adolescente | 5 | desenhado | DEC-030 |
| 10.06 | Consentimentos e meus dados | Retirar cada consentimento; baixar todos os dados | V10; workflows 12 e 13 | pessoa, adolescente | 1 | desenhado | — |
| 10.07 | Excluir a conta | 7 dias para desfazer; cancela a assinatura | V11; workflow 14 | pessoa, adolescente | 1 | desenhado | DEC-030 |
| 10.08 | Foto do corpo | Só para 18 ou mais, por iniciativa da pessoa | V2 | pessoa | 4 | desenhado | DEC-029 |
| 10.09 | Aparência | O tema segue o aparelho; a pessoa pode fixar claro ou escuro | V14 | pessoa, adolescente | 1 | desenhado | DEC-044 |

## 11. Modo adolescente e responsável

| # | Funcionalidade | O que faz | Onde | Quem | Entrega | Situação | DEC |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 11.01 | Modo adolescente | Sem perda de peso, déficit, peso-alvo, foto do corpo nem sal; configuração mais protetiva | entrada; motor.md; ia.md | adolescente | 1 | desenhado na Fase 2 (o começo; o resto em cada seção) | DEC-012 |
| 11.02 | Equações de energia para adolescentes | NASEM 2023, sem Mifflin-St Jeor | motor.md, peças 1 e 2 | rotina | 1 | desenhado | DEC-012 |
| 11.03 | Convite ao responsável | De 14 a 17; até confirmar, a IA, as fotos e os avisos ficam fechados | entrada, passo 15; workflow 15 | adolescente, responsável | 1 | desenhado na Fase 2 | DEC-012, DEC-035 |
| 11.04 | Área do responsável | A mesma de 14 a 17: vínculo, configurações, consentimentos, avisos, tempo de uso, assinatura, encerrar | R a R6 | responsável | 1 | desenhado | DEC-012, DEC-035 |
| 11.05 | Responsável na conta | Quem é, o estado do vínculo, "Compartilhar com o responsável" | V12 | adolescente | 1 | desenhado | DEC-012 |
| 11.06 | Aos 18 anos | Avisa os dois, encerra o vínculo, oferece rever os objetivos e assumir a assinatura | entrada; [assinatura.md](assinatura.md) | adolescente, responsável | 1 | desenhado | DEC-012, DEC-024 |

## 12. Assinatura

| # | Funcionalidade | O que faz | Onde | Quem | Entrega | Situação | DEC |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 12.01 | Teste de 7 dias | Sem cartão, tudo liberado; avisos nos dias 5 e 7 | assinatura.md; workflow 71 | pessoa, adolescente | 1 | desenhado | DEC-013, DEC-032 |
| 12.02 | Assinar | Mensal (R$ 19,90) ou anual (R$ 149,90); Pix ou cartão, pagos no Asaas | V13; workflow 70 | pessoa | 1 | desenhado | DEC-013, DEC-014 |
| 12.03 | O responsável paga | De 14 a 17; o adolescente nunca vê o pagamento | R6; workflow 70 | responsável | 1 | desenhado | DEC-024 |
| 12.04 | Atraso | 7 dias funcionando, avisos, depois pausa; volta ao pagar | assinatura.md; workflows 70 e 71 | pessoa, responsável | 1 | desenhado | DEC-014 |
| 12.05 | Cancelar | Vale até o fim do período pago; sem pressão para ficar; devolução inteira só nos 7 dias de arrependimento | V13; workflow 70 | pessoa, responsável | 1 | desenhado | DEC-013, DEC-034 |
| 12.06 | Trocar de plano ou de forma | Plano no próximo ciclo; forma pela página do Asaas | V13; workflow 70 | pessoa, responsável | 1 | desenhado | DEC-014 |
| 12.07 | Pagamentos e recibos | A lista com o recibo do Asaas | V13 | pessoa, responsável | 1 | desenhado | DEC-014 |
| 12.08 | Conta pausada | Só para ver, baixar e excluir; os dados ficam 90 dias, com e-mails 30 e 7 dias antes | assinatura.md; workflow 71 | pessoa, adolescente | 1 | desenhado | DEC-033 |

## 13. Administrador

| # | Funcionalidade | O que faz | Onde | Quem | Entrega | Situação | DEC |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 13.01 | Entrada do administrador | Senha, código no e-mail, aparelho lembrado, bloqueio, registro | [administrador.md](administrador.md); workflow 75 | Jean | 1 | desenhado | DEC-025 |
| 13.02 | Hoje do administrador | Falhas, atrasos, números do dia e do mês, custo de IA sobre a receita | administrador.md; workflow 76 | Jean | 1 | desenhado | DEC-025 |
| 13.03 | Pessoas | Busca, ficha sem conteúdo de saúde, ações com nível de confirmação | administrador.md; workflow 76 | Jean | 1 | desenhado | DEC-025 |
| 13.04 | Assinaturas | Receita, testes convertidos, atrasos, cancelamentos | administrador.md; workflow 76 | Jean | 1 | desenhado | DEC-025 |
| 13.05 | Custo de IA | Por função, modelo e pessoa; preço por milhão ajustável | administrador.md; workflow 77 | Jean | 1 | desenhado | DEC-025 |
| 13.06 | Falhas | O único lugar dos avisos de falha | administrador.md; workflow 01 | Jean | 1 | desenhado | DEC-018 |
| 13.07 | Segurança em número | Alertas por tipo e semana, sem pessoa; menos de 5 aparece como "menos de 5" | administrador.md | Jean | 1 | desenhado | DEC-025 |
| 13.08 | Textos fixos | Versões das mensagens de segurança e das palavras de risco; rascunho e "Publicar" | administrador.md | Jean | 1 | desenhado | DEC-011, DEC-025 |
| 13.09 | Chaves | Cobrança em teste ou produção; desligar a foto numa emergência de custo | administrador.md | Jean | 1 | desenhado | DEC-025 |

## 14. Sistema

| # | Funcionalidade | O que faz | Onde | Quem | Entrega | Situação | DEC |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 14.01 | Porteiro | Confere a sessão em todo pedido do app | workflow 03 | rotina | 1 | desenhado | DEC-005 |
| 14.02 | Ligação com o GitHub | Cópia diária dos workflows e publicação no Merge; os SQL aplicados pelo workflow 00 | workflow 00; Actions | rotina | 1 | desenhado | DEC-005 |
| 14.03 | Limpeza | Sessões, códigos e contas excluídas depois de 7 dias | workflow 02 | rotina | 1 | desenhado | DEC-030 |
| 14.04 | Registro de falhas | Só o tipo do erro, sem dado de saúde | workflow 01 | rotina | 1 | desenhado | DEC-018 |
| 14.05 | Custo de IA por chamada | Tokens e custo de cada chamada, sem o texto | workflows 20, 31, 50, 61 e 77 | rotina | 1 | desenhado | DEC-025 |

## O que o Boora não faz (decidido)

- Página de venda (DEC-023).
- Recurso social: treinar junto, encontros, ranking (DEC-017).
- Gravar a corrida com GPS (DEC-027).
- WhatsApp ou Telegram para avisos; avisos de falha fora da área do administrador (DEC-018, DEC-028).
- Guardar a foto do prato (DEC-029).
- Estimar gordura por foto (DEC-029).
- Foto do corpo de 14 a 17 anos; meta de perda de peso, déficit ou sal de 14 a 17 (DEC-012, DEC-029).
- Contar dias seguidos (DEC-027).
- Guardar o número do cartão ou o CPF ([assinatura.md](assinatura.md)).

## Questões abertas para o Jean

Nenhuma. As questões de produto da Fase 1 estão zeradas (DEC-032 a DEC-035).
