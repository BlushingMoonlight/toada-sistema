# Questões abertas

O que falta o Jean decidir, juntado de todos os documentos. Cada documento também termina com as suas questões, no
lugar em que elas aparecem.

Como funciona:

- cada questão tem um número (`Q-NNN`), o documento de onde veio e, quando dá, uma sugestão;
- quando o Jean responde, a resposta vira uma decisão (`DEC-NNN` em [decisoes.md](decisoes.md)) e a questão sai
  daqui, no mesmo PR;
- a lista completa da Fase 1 está na Issue "Fase 1 — índice".

Próximo número livre: **Q-165**. (A Q-129 ficou sem uso.)

Entre parênteses, os documentos de onde a questão veio. Cada um tem as suas questões no fim, com mais contexto.

## Em aberto

- **Q-080 Emoji** (`docs/design/voz.md`, seção 2). A Dani e os textos fixos usam emoji? Sugestão: **não**, porque o
  leitor de tela lê o nome do emoji e o visual calmo não pede; no máximo um, quando a pessoa usar primeiro.

## Em aberto: o encaixe da frente profissional

Questões novas que apareceram ao encaixar a frente no fluxo (20/11/2026). O contexto de cada uma está no fim do
documento citado.

- **Q-157** ([entrada.md](fluxo/entrada.md)) Quem diz no passo 13 que já teve ou trata transtorno alimentar continua
  vendo as calorias? Sugestão: elas somem por padrão.
- **Q-158** ([entrada.md](fluxo/entrada.md)) "Prefiro não dizer" no passo 13 segue com o ritmo "devagar" e um lembrete,
  ou vale como "sim"? Sugestão: segue com o ritmo "devagar" e um lembrete.
- **Q-159** ([motor.md](fluxo/motor.md)) Energia disponível sem gordura medida: usar a gordura estimada e, sem ela, a
  regra substituta de `nutricao-profissional.md`?
- **Q-160** ([motor.md](fluxo/motor.md)) Os tetos de suplemento de 14 a 17 (o zinco de 14 a 18 anos parece ser 34 mg,
  não 40): conferir e pôr no limite 13 de `ciencia.md`.
- **Q-161** ([motor.md](fluxo/motor.md)) A bioimpedância e as dobras passam a usar a Katch-McArdle no gasto em repouso?
  Sugestão: não, até o protocolo de necessidades dizer.
- **Q-162** ([administrador.md](fluxo/administrador.md)) Ao desligar o Modo profissional, quem usava um item dele volta
  na hora às regras de fora? Sugestão: volta na próxima abertura do app, com uma mensagem da Dani explicando a troca.
- **Q-163** ([cenarios.md](fluxo/cenarios.md)) Na primeira semana, qual valor da faixa do maior treino recente vale para
  o limite 9 (a corrida)? Sugestão: o começo da faixa, até o primeiro registro.
- **Q-164** ([cenarios.md](fluxo/cenarios.md)) Doença renal fora de "perder gordura": hoje ela só é perguntada antes da
  primeira sugestão de sal, e a pergunta 1 do passo 13 junta insulina e doença renal. Sugestão: separar as duas e
  perguntar a doença renal antes da primeira meta de proteína; a meta de água com doença renal segue o nefrologista.

## Tarefas fora do esqueleto (DEC-031)

Não mudam o fluxo; são coisas a fazer.

**Do Jean**
- **Q-061** Ver no painel da Hostinger em que país fica a VPS (LGPD: fora do Brasil, o banco é transferência
  internacional).
- **Q-009** Ver no registro.br se o `boora.com.br` está livre; senão, o `boora.app` ou parecido (DEC-038). O desenho
  não depende disso.
- **Q-060** Testar num iPhone e num iPad de verdade antes de cada entrega.
- **Q-155** Levar os protocolos de `conhecimento/` (Parte 2 da frente) ao CRN e ao CREF para revisão e assinatura, a
  cada mudança e uma vez por ano (DEC-058).
- **Q-153** A revisão da lista de valores críticos dos exames por um médico (patologista clínico ou clínico), junto com
  o CRN e o CREF (DEC-058, DEC-065).
- **Q-152** Pedir à PAR-Q+ Collaboration a licença para usar a PAR-Q+ brasileira no app (os termos pedem autorização
  por escrito, e pode haver taxa). Com ela, a triagem passa para a PAR-Q+ (DEC-061).

**Tarefas jurídicas do Jean (DEC-036)**
- **Q-006** Revisão geral de proteção de dados e saúde antes do lançamento (fortemente recomendada pelos 14 anos),
  incluindo o texto da devolução (DEC-034).
- **Q-064** Como aferir a idade além da autodeclaração (ECA Digital e Decreto 12.880/2026).
- **Q-065** O que o responsável pode ver. O Boora já aplica o vínculo de 14 a 17 (DEC-035), mais do que a leitura
  mínima da lei; falta confirmar o limite do que ele vê (a proposta: não vê a conversa nem os registros de comida e
  peso).
- **Q-013** Quem é o encarregado de dados (DPO).
- **Q-016** Quem escreve e revisa as mensagens fixas de segurança e a lista de palavras de risco. Os rascunhos para
  revisar estão em `docs/design/voz.md`, seção 7 (DEC-049).
- **Q-018** A vigência da Res. CFN 856/2026 e o PL 2338/2023.
- **Q-011** O pedido da marca no INPI (pessoa física ou CNPJ; com ou sem agente), e a busca de "Dani" (o nome da IA,
  DEC-041) nas classes 9, 41 e 44.
- As cláusulas-padrão da ANPD com a OpenAI (DEC-016) e com o Asaas, se for o caso.
- **Q-156** O instrumento para mandar as linhas do exame de sangue à OpenAI (fora do Brasil) e o pedido de retenção
  zero (DEC-065).
- **Q-154** Pedir à USP a autorização de uso comercial da TBCA (licença NC-ND). Até lá, B12, vitamina D e folato ficam
  sem estimativa (DEC-064).

**De pesquisa**
- **Q-032** Segunda rodada para conferir os números marcados [não confirmado], incluindo o NASEM 2023. Uma rodada foi
  feita em 20/11/2026 (DEC-057); o NASEM 2023 e os coeficientes da Marinha seguem sem abrir. O preço da OpenAI
  não entra: o custo real é medido na prática pela área do administrador (DEC-037).
- A pesquisa visual da Fase 2: `docs/pesquisa/design-visual.md`.

## Respondidas

| Questão | Decisão |
| --- | --- |
| Q-001 Público | DEC-009 |
| Q-002 Escopo (e Q-025, Q-026, Q-043) | DEC-010 |
| Q-003 Preço | DEC-013 |
| Q-004 Cobrança | DEC-014 |
| Q-005 Profissionais | DEC-011 |
| Q-007 Social | DEC-017 |
| Q-008 Nome da IA | DEC-008 |
| Q-010 Subtítulo de loja | Saiu da lista (DEC-031) |
| Q-012 Idade mínima | DEC-012 |
| Q-014 Gravidez, renal, insulina | DEC-022 |
| Q-015 e Q-066 Sal | DEC-029 |
| Q-017, Q-035 a Q-039, Q-041, Q-042, Q-044, Q-045, Q-062, Q-067 Começo e telas | DEC-027 |
| Q-019 a Q-021, Q-023, Q-024, Q-027 a Q-032 Dados e motor | DEC-029 |
| Q-022 Ciclo menstrual | DEC-021 |
| Q-033 Direção de design | DEC-006 |
| Q-034 Início | DEC-007 |
| Q-040 Calorias da foto | DEC-019 |
| Q-046 a Q-050, Q-052 A IA e os avisos | DEC-028 |
| Q-051 Tom | DEC-020 |
| Q-053 Onde servir o app | DEC-015 |
| Q-054 Hospedagem | DEC-003 |
| Q-055 IA | DEC-016 |
| Q-056 a Q-058, Q-059 Técnica | DEC-030 (e DEC-018, avisos de falha) |
| Q-068 Teste sem cartão | DEC-032 |
| Q-069 Conta pausada | DEC-033 |
| Q-070 Devolução | DEC-034 |
| Q-071 Responsável aos 17 | DEC-035 |
| Q-063 e Q-073 Nome da IA | DEC-041 (Dani) |
| Q-072 Direção visual | DEC-040 |
| Q-074 Gênero da IA | DEC-042 |
| Q-075 Trocar o nome | DEC-043 |
| Q-076 Tema | DEC-044 |
| Q-077 Vermelho | DEC-045 |
| Q-078 Ícones | DEC-046 |
| Q-079 Marca | DEC-047 |
| Q-081 e Q-150 Gestação e lactação | DEC-054 |
| Q-082 Modo profissional | DEC-052 |
| Q-083 Baixa energia | DEC-055 |
| Q-084, Q-085 e Q-148 Suplementos, rim e teto | DEC-056 |
| Q-086, Q-095, Q-128 e Q-151 Conferir os números | DEC-057 |
| Q-087, Q-096 a Q-101 e Q-104 O começo novo | DEC-061 (a PAR-Q+ pede licença: tarefa do Jean) |
| Q-088 e Q-120 O que os profissionais assinam e a revisão médica | DEC-058 |
| Q-089, Q-091 a Q-094 Treino | DEC-059 |
| Q-090 Teste de campo | DEC-060 |
| Q-102, Q-103 e Q-105 a Q-107 Inferir e campos novos | DEC-062 |
| Q-108 a Q-117 Informações novas | DEC-063 |
| Q-118, Q-141 a Q-147 e Q-149 Micronutrientes | DEC-064 |
| Q-119 a Q-127 Exames | DEC-065 |
| Q-130 a Q-140 Medidas corporais | DEC-066 |
